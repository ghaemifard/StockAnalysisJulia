include("MyBar.jl")
include("Utils.jl")

function isTimeToBuy(index::Int64,series::Seriess,buySellList,zlema,super,adx,cci,zlema2,ddi,schaff)
    res = false
    if length(buySellList) == 0 || buySellList[end].type == 's'
        bar = series.bars[index]
        prevBar = series.bars[index-1]
        # if zlema[index] < bar.low  && zlema[index-1] >  prevBar.low && super[end] == 1 && (bar.close-bar.open)>=0
        # if   (zlema[index] < bar.close  && zlema[index-1] >  prevBar.close && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  ))   
        # if   (zlema[index] < bar.close  && zlema[index-1] >  prevBar.close && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  ))   
            # || (zlema2[index] < bar.close  && zlema2[index-1] >  prevBar.close && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  ))  
        # if cci[index] >= 90 && cci[index-1] <= 90  
        # if ddi[1][index] >= ddi[2][index] && ddi[1][index-1] <= ddi[2][index-1] 
        if schaff[index] >= 50 && schaff[index-1] <= 50
        # if 
            return true
        end
    end
    return res
end
 
function isTimeToSell(index::Int64,series::Seriess,buySellList,zlema,super,adx,cci,ddi,schaff)
    res = false
    if length(buySellList) > 0 && buySellList[end].type == 'b'
        bar = series.bars[index]
        prevBar = series.bars[index-1]
        buyPrice = buySellList[end].price
        # dt = Date(buySellList[end].date)
        if buySellList[end].date != prevBar.time 
            perc = givePercentSigned(bar.close,buyPrice)
            # if   (zlema[index] > bar.close  )
            # if   (cci[index] <= 90 && cci[index-1] >= 90   )
            # if   ddi[1][index] <= ddi[2][index] && ddi[1][index-1] >= ddi[2][index-1] 
            if schaff[index] <= 50 && schaff[index-1] >= 50
                return true
            end
            if   perc < -5  
                return true
            end
        end
        # if zlema[index] > bar.close  && zlema[index-1] <  prevBar.close
        #     res = true
        # end
    end
    return res
end


df = DataFrame()
straMap = Dict()
for name in  keys(boxMap) 
# for name in ["شستا"]
nem = returnNemad(name)
isnothing(nem) && continue
nem.group ∈ [3,4] && continue
series = boxMap[name].daily
zl = getZlemaRaw(name)
zlMed = getZlemaMedRaw(name)
zlLong = getZlemaLongRaw(name)
adx = getAdxRaw(name)
sp = getSuperTrendRaw(name)[2]
cci = getCCIRaw(name)
ddi = getDiDIRaw(name)
ddi = getKlingerRaw(name)
ddi = getStochasticRaw(name)
ddi = getRVIRaw(name)
schaff = getSchaffRaw(name)
buySell = []
for i in 22:length(series.bars)
      
    if  isTimeToBuy(i,series,buySell,zl,sp,adx,cci,zlMed,ddi,schaff) 
        push!( buySell,(;type='b',date =  series.bars[i].time, price =  series.bars[i].close, name=name ) )
    elseif  isTimeToSell(i,series,buySell,zl,sp,adx,cci,ddi,schaff)
        push!( buySell,(;type='s',date =  series.bars[i].time, price =  series.bars[i].high, name=name )  )
    end
end
straMap[name] = buySell
# for n in buySell
#     @info n
# end
 
sump =0.0 
for i in 1:length(buySell)
    if i+1 < length(buySell) && i % 2 == 1 &&  Date(2023,1,1) >= Date(buySell[i].date) >= Date(2022,1,1)
        pBuy = buySell[i].price
        pSell = buySell[i+1].price
        p = givePercentVal(pBuy,pSell)
        sump += p
        # @info "$(i) => for $(pBuy) and $(pSell) is  $(p)"
    end
end

push!(df,(;name=name,val=sump))
end


 


sort!(df,:val)

 
@info df[end-50:end,:]





@info df[1:50,:]


straMap2 = Dict()
for (name,buySell) in straMap
    firstIndx = 1
    dt = Date(2022,1,1) 
    length(buySell) == 0 && continue
    for i in 1:length(buySell)
        buySell[i].type == 'b' && Date(buySell[i].date) >= dt && begin
            firstIndx = i
            break
        end 
    end
    
    if buySell[end].type == 's'
        straMap2[name] = buySell[firstIndx:end]
    else
        straMap2[name] = buySell[firstIndx:end-1]
    end
end

straMap2["وملل"]


straMap3 = Dict()
startDt = Date(2022,1,1)
endDt = Date(2023,1,1)
tempDt = startDt

while  tempDt < endDt

    buyList = []
    sellList = []

    for (name,buySell) in straMap2
        for bs in buySell
            if Date(bs.date) == tempDt
                if bs.type == 'b'
                    push!(buyList,bs)
                else
                    push!(sellList,bs)
                end
            end
        end
    end
    
    straMap3[tempDt] = (;bList=buyList,sList = sellList)

    tempDt += Dates.Day(1)
end

straMap3[Date(2022,1,3)]


totalMoney = 900_000_000
portfo = []
moneyMap = Dict()


startDt = Date(2022,1,1)
endDt = Date(2023,1,1)
tempDt = startDt

while  tempDt < endDt
    
    if haskey(straMap3,tempDt)
        dt = tempDt
        bsList = straMap3[dt]
        delItems =[]
        for s in bsList.sList
            itemi = findfirst( a->a.name==s.name,portfo)
            
            if !isnothing(itemi) && !(itemi ∈ delItems)
                item = portfo[itemi]
                realPrice = item.amount * s.price
                totalMoney += realPrice 
                push!(delItems,itemi) 
            end 
        end
        deleteat!(portfo,sort(delItems))

        for b in bsList.bList
            amount = trunc(Int64,5_200_000 / b.price)
            realPrice = amount * b.price
            ii = findfirst(a->a.name == b.name,portfo)
            !isnothing(ii) && continue
            if totalMoney > realPrice
                totalMoney -= realPrice
                push!(portfo,(;name=b.name,amount=amount))
            else
                @warn "money isn't enough at $(dt)"
            end
        end

        moneyMap[dt] = trunc(Int64,totalMoney)

    end
    tempDt += Dates.Day(1)
end

 
for dt in sort(collect(moneyMap),by=x-> x[1])
 
    @info "$(dt[1]) => $(dt[2])"
end


 
name = "شستا"
Main.getSchaffRaw(name,60*1000*5)
 