module  TransactionFetch
include("datafetcher.jl")
using EzXML
using .DataFetch
using Dates
using  CSV
using DataFrames
using JSON
export DetailedTrans, parseDetailedTransactions,saveDetailedTrans,loadNemadtoDataFrame, saveTransByDates, getDetailedTrans

include("Utils.jl")

mutable struct DetailedTrans
    id::Int32
    time::String
    volume::Int32
    price::Float32
end


function toString(trans::DetailedTrans)
    return "$(trans.id),$(trans.time),$(trans.volume),$(trans.price)"
end

function saveTransByDates(nemad::String,ticker::String,dArray)
    for dt in dArray
        saveTransUsingJson(nemad,ticker,"$dt")
    end
end

function saveTransUsingJson(nemad::String,ticker::String,dt::String)
    @info "working on $(nemad) on date $dt"
    url = "http://cdn.tsetmc.com/api/Trade/GetTradeHistory/$(ticker)/$(dt)/false"
    pdt = "$(dt[1])$(dt[2])$(dt[3])$(dt[4])-$(dt[5])$(dt[6])-$(dt[7])$(dt[8])"
    path = "$(savePath)/$(pdt)/$(nemad)-det.csv"
    mkpath(dirname(path))
    json = fetchUrl(url,true)
    if isnothing(json)
        println("json is nothing: $(url)")
        return
    end 
    list = parseTransToJson(json)
    if length(list) == 0
        return
    end
    df = DataFrame(list)
    sort!(df,:id)
    CSV.write(path,df) 
end

function parseTransToJson(rawJson::String)
    list = []
    rawJson = replace(rawJson,"\u0000"=>"")
    par = JSON.parse(rawJson)

    for d in par["tradeHistory"]
        if d["canceled"] == 0
            push!(list,(id = d["nTran"], time= parseJsonTime("$(d["hEven"])"), volume=  d["qTitTran"] , price =  d["pTran"]  ))
        end 
    end 
    return list
end

function parseJsonTime(str::String)
    if length(str) == 5
        str = "0"*str  
    end

    return "$(str[1])$(str[2]):$(str[3])$(str[4]):$(str[5])$(str[6])"
end
     

function saveDetailedTrans(nemad::String,ticker::String)
    url = "http://old.tsetmc.ir/tsev2/data/TradeDetail.aspx?i=$(ticker)"
    path = "$(savePath)/$(Dates.today())/$(nemad)-det.csv"
    mkpath(dirname(path))

    html = fetchUrl(url) 
    list = parseDetailedTransactions(html)

    open(path,"w") do fout
       write(fout,"id,time,volume,price\n")
       foreach(f->write(fout,"$(toString(f))\n"),list)
    end 
end

function getDetailedTrans(ticker::String)
    url = "http://old.tsetmc.com/tsev2/data/TradeDetail.aspx?i=$(ticker)"
     

    html = fetchUrl(url) 
    list = parseDetailedTransactions(html)
    df = DataFrame()
    for item in list
        push!(df,(; id=item.id , time= parse(Time,item.time), volume = item.volume, price=item.price )) 
    end
    return df
end

function loadNemadtoDataFrame(nemad::String, theDate::String, dl=true)
    path = "$(savePath)/$(theDate)/$(nemad)-det.csv"
    if !isfile(path)
        !dl && return nothing
        saveTransUsingJson(nemad,returnNemad(nemad).ticker ,makeDate_UnDashed(theDate))
        return loadNemadtoDataFrame(nemad,theDate,false)
    end
    df =CSV.read(path,DataFrame)
    return df
end


function parseDetailedTransactions(xml::String)
    rows = parsexml(xml)
    rows = root(rows)
    list = Vector{DetailedTrans}()
    for r in eachelement(rows) 
        det = DetailedTrans(0,"",0,0)
        for (ind,el) in enumerate(eachelement(r)) 
            content = nodecontent(el)
            if ind == 1
                det.id = parse(Int32,content)
            elseif ind == 2
                det.time = content
            elseif ind == 3
                det.volume = parse(Int32,content)
            else
                det.price = parse(Float32,content)
            end 
        end 
        push!(list,det)
    end 
    return list  
end
end





