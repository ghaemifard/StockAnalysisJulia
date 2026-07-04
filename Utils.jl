 
using Dates
using TimeSeries
 
using  DataFrames
include("NemadLocator.jl")
using .NemadLocator
import WAV
using Base64
const savePath = "$(homedir())/Code/tsetmc"

function givePercent(a,b)
    res =   givePercentVal(a,b)
    return (str="$(res)%",val=res)
end

function playSound()
    y, fs = WAV.wavread("/Users/ghaemifard/Code/-WPTBEEP.WAV")
    WAV.wavplay(y, fs)
end


function givePercent(a::Vector,b::Vector)
    res = []
    for i in 1:length(a)
        push!(res,givePercent(a[i],b[i]).val)
    end
    return res
end

function givePercent(a::Vector,f::Float64)
    return givePercentVal.(a,f)
end
function givePercentVal(a,b)
    res =   trunc((b-a)/b*10000)/100
    return res
end

function givePercentSigned(a,b)
    if(b>a)
        return -givePercentVal(a,b) 
    elseif(a>b)
        return trunc((a-b)/b*10000)/100
    else
        return 0.0
    end 
end




function parseJsonTime(str::String)
    if length(str) == 5
        str = "0"*str  
    end 
    return "$(str[1])$(str[2]):$(str[3])$(str[4]):$(str[5])$(str[6])"
end

function reshapeTime(dt::String)
    if(length(dt)==8)
        return "$(dt[1])$(dt[2])$(dt[3])$(dt[4])-$(dt[5])$(dt[6])-$(dt[7])$(dt[8])"
    end
    return dt
end

function timeToSecs(t)
    return Dates.hour(t) * 3600 + Dates.minute(t) * 60 + Dates.second(t)
end
function secToTime(num)
    h= trunc(Int64, num / 3600)
    m = trunc(Int64, (num-h*3600) / 60)
    s =  (num-(h*3600+m*60))  
    return Time(h,m,s)
end

function addInfoToQu(quTable::DataFrame,yfinal::Float64)
    quTable.drsBuy = givePercentSigned.(quTable.priceBuy,yfinal)
    quTable.drsSell = givePercentSigned.(quTable.priceSell,yfinal)
    quTable.diff = quTable.drsSell .- quTable.drsBuy
end



function completeRowsOfQu( quTable::DataFrame)
    
t0 = Time(8,29,59)
t1 = Time(13,30,0)
filter!( r -> t0 < r.time < t1 ,quTable)
tzx = nrow(quTable)
if(tzx < 5)
    @error "table is so small"
end
prevTime = Time(8,29,55)
prevDf = DataFrame()
push!(prevDf ,( time=prevTime, number=1,refId=11221122, volBuy=0, priceBuy=0, numBuy=0, volSell=0, priceSell=0, numSell=0 ))
push!(prevDf ,( time=prevTime, number=2,refId=11221122, volBuy=0, priceBuy=0, numBuy=0, volSell=0, priceSell=0, numSell=0 ))
push!(prevDf ,( time=prevTime, number=3,refId=11221122, volBuy=0, priceBuy=0, numBuy=0, volSell=0, priceSell=0, numSell=0 ))
push!(prevDf ,( time=prevTime, number=4,refId=11221122, volBuy=0, priceBuy=0, numBuy=0, volSell=0, priceSell=0, numSell=0 ))
push!(prevDf ,( time=prevTime, number=5,refId=11221122, volBuy=0, priceBuy=0, numBuy=0, volSell=0, priceSell=0, numSell=0 ))

  
gdp = groupby(quTable,:refId)
 
list = Dict()
list[timeToSecs(prevTime)] = prevDf
for g in gdp
    df = DataFrame()

    flt = filter(r -> r.number ∉  g.number, prevDf)
    
    if nrow(flt) >0  
        flt.time .= g.time[1] 
        append!(df,flt)
    end
    append!(df,g)
    list[timeToSecs(df.time[1])] = df
    prevDf = df 
end
return list
end


function filterTableByTime(table::DataFrame;from=nothing, to=nothing)
    if !isnothing(from) && !isnothing(to)
        return filter( r -> from <= r.time <= to ,table)
      
    elseif isnothing(from) && !isnothing(to)
        return filter( r ->  r.time <= to ,table)
    elseif !isnothing(from) && isnothing(to)
        return filter( r -> from <= r.time   ,table)
    end
    return table
end

function getTransCountByTime(priceTable::DataFrame,t0::Time)
    from = t0 + Dates.Second(-1)
    to = t0 + Dates.Second(2)
    res = filter(r-> from <= r.time <= to, priceTable)
    # @info reverse(res[1:5],:)
    sz = nrow(res)
    if(sz == 0)
        return true
    end
    return false
end

function makeDateDahsed(str::String)
    return "$(str[1])$(str[2])$(str[3])$(str[4])-$(str[5])$(str[6])-$(str[7])$(str[8])"
    
end
function makeDate_UnDashed(str::String)
    return replace(str,"-"=>"")
end

function loadNemadsFromFile(dayDiff::Int64;bourse=true,farabourse=true,zard=true,narenji=true)
    if(bourse)
    NemadLocator.loadBourse("$(Dates.today()+Dates.Day(dayDiff) )")
    end
    if(farabourse)
    NemadLocator.loadFaraBourse("$(Dates.today()+Dates.Day(dayDiff))")
    end
    if (zard)
    NemadLocator.loadZardBourse("$(Dates.today()+Dates.Day(dayDiff))")
    end
    if(narenji)
    NemadLocator.loadNarenjiBourse("$(Dates.today()+Dates.Day(dayDiff))")
    end
    return NemadLocator.getAllNemads()
end

function allNemads()
    nems = NemadLocator.getAllNemads()
    if length(nems)==0
        i=1
        while true
            try
                i = i-1
                nems = loadNemadsFromFile(i)
                break
            catch
            end
        end
    end

    return nems
end
secNemads = Dict()
function returnNemad(name::String)
    haskey(secNemads,name) && return secNemads[name]
    fl = filter(n->n.shortname == name,allNemads())
    if length(fl)>0
        secNemads[name] = fl[1]
        return fl[1]
    end
    return nothing
end

thrNemads = Dict()
function returnNemadByIsin(isin::String)
    haskey(thrNemads,isin) && return thrNemads[isin]
    fl = filter(n->n.isin == isin,allNemads())
    if length(fl)>0
        thrNemads[isin] = fl[1]
        return fl[1]
    end
    return nothing
end


function prevDate(undashed::String)
    dts = makeDateDahsed(undashed)
    cdt = parse(Date, dts)
    pdt = cdt - Dates.Day(1)
    return pdt 
end

 
function to_timearray(df::DataFrame; timestamp=:Date, colnames=Symbol[])
    if length(colnames) == 0
        colnames = names(df)
        colnames = filter(s->s!=timestamp, colnames)
    end
    colnames_str = ["Open","Close","Low","High"]
    a_timestamp = Array(parse.(Date,df[:,timestamp]))
    a_values = Array(df[:,colnames])
    ta = TimeArray(a_timestamp, a_values, colnames_str)
    ta
end


function getRsi(ta::TimeArray,num::Int64=14)
    rsi = []
    timearr = timestamp(ta);
    lgdata = (date=[timearr[1]],loss=[0],gain=[0])
    # push!(lgdata,(;date=timearr[1],loss=0,gain=0));

    for i in 2:length(ta)
        cVal = values(ta[i,:Close])[1]
        pVal = values(ta[i-1,:Close])[1]
        diff = cVal - pVal
        push!(lgdata.date,timearr[i])

        if(diff>0)
            # push!(lgdata,(;date=timearr[i],loss=0,gain= diff ))
            push!(lgdata.loss,0)
            push!(lgdata.gain,diff)
        elseif  diff< 0 
            push!(lgdata.loss,abs(diff))
            push!(lgdata.gain,0)
        else
            push!(lgdata.loss,0)
            push!(lgdata.gain,0)
        end
    end

    
    
    taTemp = TimeArray(lgdata;timestamp = :date)

    lossEma = MarketTechnicals.ema(taTemp[:loss],num)

    gainEma = MarketTechnicals.ema(taTemp[:gain],num)

    @info values(lossEma) 
    @info values(gainEma) 
    @info "$(length(lossEma)) $(length(gainEma)) $(length(ta))"


    rsi = []
    for i in 1:length(ta)
        if i < num
            push!(rsi,0.0)
        else
            gVal = values(gainEma[i-num+1,:gain_ema_14])[1]
            lVal = values(lossEma[i-num+1,:loss_ema_14])[1]
            res = -1
            if(lVal == 0)
                if gVal == 0
                    res = 0
                else
                    res = 100
                end
            else
                res = 100 - (100/(1+ ( gVal/lVal ) ))
            end
            push!(rsi,res)
        end
    end
    return rsi
end

function getRsi(closeList=[100.1,111.1],timeList=[Time(9,0,0),Time(10,0,0)])
    ta = TimeArray(Array(timeList),Array(closeList),["Close"])
    length(closeList) != length(timeList) && begin
        @error " rsi data sizes are not equal"
        return nothing
    end

    return getRsi(ta,14)

end

 


function getRsi(df::DataFrame;stamp=:dates, cols=[:open,:close,:low,:high], num::Int64=14)
    ta = to_timearray(df,timestamp=stamp,colnames=cols) 

    rsi = []
    timearr = timestamp(ta);
    lgdata = (date=[timearr[1]],loss=[0],gain=[0])
     

    for i in 2:length(ta)
        cVal = values(ta[i,:Close])[1]
        pVal = values(ta[i-1,:Close])[1]
        diff = cVal - pVal
        push!(lgdata.date,timearr[i])

        if(diff>0)
            # push!(lgdata,(;date=timearr[i],loss=0,gain= diff ))
            push!(lgdata.loss,0)
            push!(lgdata.gain,diff)
        elseif  diff< 0 
            push!(lgdata.loss,abs(diff))
            push!(lgdata.gain,0)
        else
            push!(lgdata.loss,0)
            push!(lgdata.gain,0)
        end
    end

    lgdata.loss

    
    taTemp = TimeArray(lgdata;timestamp = :date)

    lossEma = MarketTechnicals.ema(taTemp[:loss],num)

    gainEma = MarketTechnicals.ema(taTemp[:gain],num)

    rsi = []
    for i in 1:length(ta)
        if i < num
            push!(rsi,0)
        else
            gVal = values(gainEma[i-num+1,:gain_ema_14])[1]
            lVal = values(lossEma[i-num+1,:loss_ema_14])[1]
            res = -1
            if(lVal == 0)
                if gVal == 0
                    res = 0
                else
                    res = 100
                end
            else
                res = 100 - (100/(1+ ( gVal/lVal ) ))
            end
            push!(rsi,res)
        end
    end
    return rsi
end

function encodeBase64(str)
    
    io = IOBuffer();
    iob64_encode = Base64EncodePipe(io);
    write(iob64_encode, str)
    close(iob64_encode);

    # @js_ overallWindow  appendToBody($(item))
    str1 = String(take!(io))
    return str1
end
 