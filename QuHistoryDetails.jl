 
module QuHistory
    
include("datafetcher.jl")
include("Utils.jl")
using EzXML
using .DataFetch
using Dates
using  CSV
using DataFrames
using JSON
 
export  loadQuHistory, getQuHistory
 

mutable struct SimData
    quTableDict::Dict
    priceTable::DataFrame
    infoTable::DataFrame
    sec::Int64
    dt::String 
 end

 function iniSimulation(name::String,dt::String)
    priceTable1, quTable1,infoTable1 = QuHistory.loadQuHistory(name , dt)
    dic = completeRowsOfQu(quTable1)
    res = SimData(dic,priceTable1,infoTable1,timeToSecs(quTable1.time[2]),dt)
    @info res
    return res
 end
 function getDataOfSim(sm::SimData)
     res = []
     time = secToTime(sm.sec)
     push!(res,"$(time)")
     pFilter = filterTableByTime(sm.priceTable;to=time)
     nrow(pFilter) ==0 && begin
         @error "Pfilter has no row"
         pFilter = DataFrame(;final=0,last=0,time=time,volume=0,numTrans=0)
     end
     
     push!(res,pFilter.final[end])
     push!(res,sm.infoTable.first[1])
     push!(res,sm.infoTable.yfinal[1])
     push!(res, maximum(pFilter.last) )
     push!(res, minimum(pFilter.last) )
     push!(res, pFilter.numTrans[end] )
     push!(res, pFilter.volume[end] )

     push!(res, pFilter.volume[end] * pFilter.final[end] )
    
     num = sm.sec
     while( !haskey(sm.quTableDict,num) )
        num = num -1
     end
     df = sm.quTableDict[num]
     sort!(df,:number)

     push!(res,df[1,:numBuy])
     push!(res,df[1,:volBuy])
     push!(res,df[1,:priceBuy])
     push!(res,df[1,:priceSell])
     push!(res,df[1,:volSell])
     push!(res,df[1,:numSell])

     push!(res,df[2,:numBuy])
     push!(res,df[2,:volBuy])
     push!(res,df[2,:priceBuy])
     push!(res,df[2,:priceSell])
     push!(res,df[2,:volSell])
     push!(res,df[2,:numSell])

     push!(res,df[3,:numBuy])
     push!(res,df[3,:volBuy])
     push!(res,df[3,:priceBuy])
     push!(res,df[3,:priceSell])
     push!(res,df[3,:volSell])
     push!(res,df[3,:numSell])

     push!(res,df[4,:numBuy])
     push!(res,df[4,:volBuy])
     push!(res,df[4,:priceBuy])
     push!(res,df[4,:priceSell])
     push!(res,df[4,:volSell])
     push!(res,df[4,:numSell])


     push!(res,df[5,:numBuy])
     push!(res,df[5,:volBuy])
     push!(res,df[5,:priceBuy])
     push!(res,df[5,:priceSell])
     push!(res,df[5,:volSell])
     push!(res,df[5,:numSell])

     

     push!(res, pFilter.last[end] )

     return map(r->"$(r)",res)
 end

 function nextData(sm::SimData)
     sm.sec += 1
     return getDataOfSim(sm)
 end


 function prevData(sm::SimData)
     sm.sec -= 1
     return getDataOfSim(sm)
 end
 

function parseTime(str::String)
    if length(str)==5
        return Time(parse(Int8,"$(str[1])"),parse(Int8,"$(str[2])$(str[3])"),parse(Int8,"$(str[4])$(str[5])"))
    elseif length(str) == 6
        return Time(parse(Int8,"$(str[1])$(str[2])"),parse(Int8,"$(str[3])$(str[4])"),parse(Int8,"$(str[5])$(str[6])"))
    end
    return nothing
end

function convertDate(dt::String)
    return "$(dt[1])$(dt[2])$(dt[3])$(dt[4])-$(dt[5])$(dt[6])-$(dt[7])$(dt[8])"
end

function loadQuHistory(nemad::String,dt::String,dlData = false)
    # @info "starting"
    convDate = convertDate(dt)
    # @info "date converted: $(convDate)"
    qpath = "$(savePath)/$(convDate)/$(nemad)-q.csv"
    ppath = "$(savePath)/$(convDate)/$(nemad)-p.csv"
    ipath = "$(savePath)/$(convDate)/$(nemad)-i.csv"

    if !isfile(qpath)
        if dlData
            nemads = nothing
            i = 1
            @info "about to download"
            while isnothing(nemads)
                i = i-1
                @info "i is $(i)"
                try
                    nemads = loadNemadsFromFile(i)
                catch
                end
                if i==10
                    @error "can't load nemads for 10 times"
                    return  (priceTable=nothing,quTable=nothing,infoTable = nothing)
                end
            end
            n = findfirst(a-> a.shortname == nemad, nemads)
            if isnothing(n)
                @warn "cant locate the nemad: $(nemad)"
                return  (priceTable=nothing,quTable=nothing,infoTable = nothing)
            end
            nm = nemads[n]
            getQuHistory(nm.shortname,nm.ticker,dt)
            return loadQuHistory(nm.shortname,dt)
        else
            return  (priceTable=nothing,quTable=nothing,infoTable = nothing)    
        end
        
    end
    # @info "before loading files"
    idf = CSV.read(ipath,DataFrame)
    # @info "l-1"
    qdf = CSV.read(qpath,DataFrame)
    # @info "l-2"
    pdf = CSV.read(ppath,DataFrame)
    # @info "l-end"
    return  (priceTable=pdf,quTable=qdf,infoTable = idf)
end
function getQuHistory(nemad::String,ticker::String,dt::String)

    convDate = convertDate(dt)
    qpath = "$(savePath)/$(convDate)/$(nemad)-q.csv"
    ppath = "$(savePath)/$(convDate)/$(nemad)-p.csv"
    ipath = "$(savePath)/$(convDate)/$(nemad)-i.csv"
    mkpath(dirname(qpath))
    # @info "bef fetch 1" * "http://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceHistory/$(ticker)/$(dt)"
    strClosing = fetchUrl("http://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceHistory/$(ticker)/$(dt)")
     
    strQu = fetchUrl("http://cdn.tsetmc.com/api/BestLimits/$(ticker)/$(dt)")
    
    strStatic = fetchUrl("http://cdn.tsetmc.com/api/ClosingPrice/GetClosingPriceDaily/$(ticker)/$(dt)")
     

    strClosingParse = JSON.parse(strClosing)
    priceList = []
    for e in strClosingParse["closingPriceHistory"]
        push!(priceList,(time=parseTime("$(e["hEven"])"), final=e["pClosing"], last=e["pDrCotVal"], numTrans=e["zTotTran"], volume=e["qTotTran5J"]))
    end
    if isempty(priceList)
        return return (priceTable=nothing,quTable=nothing,infoTable = nothing)
    end
    df = DataFrame(priceList)
    sort!(df,:time)


    strStaticParse = JSON.parse(strStatic)
    staticHead = strStaticParse["closingPriceDaily"]

    # minPrice = staticHead["priceMin"]
    # maxPrice = staticHead["priceMax"]
    # yfinal =  staticHead["priceYesterday"]
    # first =  staticHead["priceFirst"]
    # final =  staticHead["pClosing"]
    # priceChange = staticHead["priceChange"]


    strQuParse = JSON.parse(strQu)

    quList = []
    for e in strQuParse["bestLimitsHistory"]
        push!(
            quList,(
                time=parseTime("$(e["hEven"])"),
                number = e["number"],
                refId = e["refID"],

                volBuy = e["qTitMeDem"],
                priceBuy = e["pMeDem"],
                numBuy = e["zOrdMeDem"],

                volSell = e["qTitMeOf"],
                priceSell = e["pMeOf"],
                numSell = e["zOrdMeOf"]
            )

        )
    end

    dfQu = DataFrame(quList)

    nrow(dfQu) > 0 && sort!(dfQu,:time) 
  
    idf = DataFrame( minPrice = staticHead["priceMin"], maxPrice = staticHead["priceMax"],
    yfinal =  staticHead["priceYesterday"], final =  staticHead["pClosing"],
    first =  staticHead["priceFirst"], priceChange = staticHead["priceChange"]
    )
    # @info "Before writing"
    CSV.write(qpath,dfQu)
    CSV.write(ppath,df)
    CSV.write(ipath,idf)
    # @info "after writing"
    return (priceTable=df,quTable=dfQu,infoTable = idf)

end

end