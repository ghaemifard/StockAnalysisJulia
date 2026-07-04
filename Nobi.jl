include("Utils.jl")
using DataFrames
include("datafetcher.jl")
import .DataFetch

using JSON
using Dates

using WAV 
function playSound()
    y, fs = wavread("/Users/ghaemifard/Code/-WPTBEEP.WAV")
    wavplay(y, fs)
end


qus = DataFrame()
prices = DataFrame()

prevQ = DataFrame()

function getEtheriumData()
    global  prevQ

    data = DataFetch.fetchUrl("https://api.nobitex.net/v2/orderbook/ETHIRT")
 
    dic1 = JSON.parse(data)
 
    
    iTime = parse(Int64,"$(dic1["lastUpdate"])")
    price = parse(Int64,"$(dic1["lastTradePrice"])") 
    if nrow(prices) == 0
        push!(prices,(;price = price,time = iTime))
    elseif    prices.price[end] != price  
        push!(prices,(;price = price,time = iTime))
    end

    quTable = DataFrame(map(r -> (;priceBuy=parse(Int64,r[1]),volBuy=parse(Float64,r[2])), dic1["asks"]))
     
    quTable.priceSell= parse.(Int64,map(r->r[1],dic1["bids"]))
    quTable.volSell= parse.(Float64,map(r->r[2],dic1["bids"]))
    

    nrow(prevQ) > 0 && prevQ == quTable && return
    quTable2 = copy(quTable[1:5,:])
    quTable2.time .= iTime 
    quTable2.id = 1:5
    append!(qus,quTable2)

    
    prevQ = quTable


end

 
function completeQu(base=41_122_000_0)
    len = nrow(qus)
    df = copy(qus[len-4:len,:])
    
    df.diff = givePercentSigned.(df.priceSell,df.priceBuy)
    df.buyPerc = givePercentSigned.(df.priceBuy,base)
    df.sellPerc = givePercentSigned.(df.priceSell,base) 
    df = select(df,[:priceBuy,:buyPerc,:diff,:sellPerc,:priceSell])
    return df 
end

function completePrice(base=41_122_000_0)
    cPrices = copy(prices)
    cPrices.perc = givePercentSigned.(cPrices.price,base)
    cPrices.realTime = Time.(Dates.unix2datetime.(cPrices.time/1000))
   
    return cPrices
end

function evalMyPercentage(base=41_122_000_0)
    perc = givePercentSigned(prices.price[end],base)
    @info perc
    if  ! (-1 <= perc <= 1)
        playSound()
    end
end
 
getEtheriumData()

evalMyPercentage()

42_346_4990
Base.run(`clear`)
@info completeQu(42_346_4990)
@info "---"
@info completePrice(42_346_4990)[end,:]
 

plc =  completePrice(42_346_4990)

foreach(r->println("$(r.perc) $(r.realTime) $(r.price)"),eachrow(plc))

onEther = true
@async begin
    while onEther
        @async getEtheriumData()
        sleep(2)
    end
end

@async begin
    while onEther
        @async evalMyPercentage(42_346_4990)
        sleep(3)
    end
end


onEther = false









