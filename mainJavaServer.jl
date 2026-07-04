using DataFrames

include("RealtimeData.jl")
include("Utils.jl")
recData()




checkDataTime()





cDay = Dates.today()-Dates.Day(0) 
visitedIndex = Dict()
function addToIndices(name,data)
    sz  = length(data)
    sz < 2 && return nothing
    name = "$(name)"
    if data[end].numTrans != data[end-1].numTrans && ( !haskey(visitedIndex,name) || visitedIndex[name] != sz)
        price = convert(Float64,data[end].last)
        volume = data[end].volume - data[end-1].volume
        time = DateTime( cDay , data[end].time)
        addValueToDaily(name,price,time,volume,true)
        addValueTo(name,price,time,volume,true)
        visitedIndex[name] = sz
    end  
end

addMonitor(addToIndices)



function buyOnTable(name,data)
    name = "$(name)"
   
    tnow = Time(Dates.now())
    if tnow>Time(9,15,0) || tnow < Time(9,0,6)
        return nothing
    end 
    symb = name
    yfi = data[end].yfinal 
    price = data[end].priceSell1
    amount =  data[end].volSell1
    data[end].priceSell1 > data[end].lowest && return nothing
    data[end].priceSell1 == data[end-1].priceSell2 && return nothing
    data[end].priceSell1 == data[end-1].priceSell1 && return nothing
    data[end].priceBuy1 == 0 && return nothing
    rond = 0
    if data[end].priceSell1 % 50 == 0 && yfi % 50 == 0 && data[end].priceSell2 % 50 ==0 && data[end].priceBuy1 % 50 ==0
        rond = 50
    elseif  data[end].priceSell1 % 10 == 0 && yfi % 10 == 0 && data[end].priceSell2 % 10 ==0 && data[end].priceBuy1 % 10 ==0
        rond = 10
    end
    percSell1 = givePercentSigned(data[end].priceSell1,yfi)
    percSell2 = givePercentSigned(data[end].priceSell2,yfi)
    diff = percSell2-percSell1
    nem = returnNemad(name)
     
    !isnothing(nem) && nem.group ∈ [1,2] && begin
        if  -7< percSell1 < 7 &&  -7 < percSell2 < 7 && ( 14 > diff >= 3.75  || (percSell1 < -4 && 14 > diff >= 3.5) )
             
            @info "buying $(symb) at $(price)"
            @async buyAs1("$(symb)","$(price)","$(amount)","$(rond)","$(yfi)",diff)
            
        end
        return nothing
    end
    # !isnothing(nem) && nem.group == 3 && begin
    #     if  -3<= percSell1 <= 3 &&  -3 <= percSell2 <= 3 && 8 > diff >= 3.5
    #         @info "buying $(symb) at $(price)"
    #         @async buyAs1("$(symb)","$(price)","$(amount)","$(rond)","$(yfi)",diff)
    #     end
    # end
    

end

 
addMonitor( buyOnTable)


deleteat!(monitorFuncs,length(monitorFuncs))



buyNotify = Dict()
buyIncrease = Vector{String}()

function addToBuyNotify(name)
    name = "$(name)"
     ( name ∈ buyIncrease) && return
    push!(buyIncrease,name)
    showIncreases()
    @async begin
        sleep(10)
        filter!( r -> r != name ,buyIncrease)
    end
end

 
 

function twoBuyOnRow(name,data)
    length(data) ∈ [0,1] && return nothing  
    data[end].lowest != data[end].first && return nothing
    name = "$(name)"
    name ∈ ["اكالا","ومشان"] && return nothing
    if data[end].priceSell1 > data[end-1].priceSell3
        perc = givePercentSigned(data[end].last,data[end].yfinal)
        nem = returnNemad("$(name)")
        isnothing(nem) && return
        if nem.group ∈ [1,2] && perc > 3
            return nothing
        end
        if (nem.group == 3 && perc > 1) || nem.group == 4
            return nothing
        end
         
        if !haskey(buyNotify,name)
            buyNotify[name] = [] 
        else
            if timeToSecs( data[end].time ) -  buyNotify[name][end]  < 60
                @info "$(name) is increasing"
                addToBuyNotify(name) 
                @async playSound()
            end
        end
        push!(buyNotify[name],timeToSecs( data[end].time ))
    end
end
 
 


addMonitor( twoBuyOnRow)


temp[1] = false


tookSellAction



tookSellAction = Set()
tookBuyAction = Set() 
push!(tookBuyAction,"سكارون")
# push!(tookBuyAction,"بميلا")
# push!(tookBuyAction,"سكرما")
# push!(tookBuyAction,"سيستم")

# push!(tookBuyAction,"ثفارس")

# push!(tookSellAction,"فسوژ")

# push!(tookSellAction,"شاروم")
push!(tookSellAction,"ثعمرا")
# push!(tookSellAction,"سكرما")

theBanned = ["ثاباد","آباد","","","سكارون","","","ولتجار","",""]
function controlPrice(name,data)
    length(data) == 0 && return nothing
    data[end].time < Time(9,0,30) && return nothing
    name = "$(name)"
    name ∈ theBanned && return nothing
    nem = returnNemad(name)
    if  !isnothing(nem) && haskey(RunningUI.Mofid.portfolio, nem.isin) && data[end].first != 0
        avgPrice = parse(Int64,"$(RunningUI.Mofid.portfolio[nem.isin].averagePrice)")
        amount = parse(Int64,"$(RunningUI.Mofid.portfolio[nem.isin].amount)")
        (amount == 0 || avgPrice == 0 ) && return nothing
        last = data[end].last
        buy = data[end].priceBuy1
        sell = data[end].priceSell1
        darsad = ((last-avgPrice) / avgPrice) *100
        now = Time(Dates.now())

        nm = "$(name)"
        zlema = getZlemaRaw(nm)
        sp = getSuperTrendRaw(nm)
        
        isZL = false 
        isSp == false
        
        if haskey(boxMap,nm)
            series = boxMap[nm].daily
            if isnothing(zlema) || length(zlema) <3
                isZl = true
            else
                if  zlema[end] > series.bars[end].close  
                    isZl = true
                end
            end

            if isnothing(sp) || length(sp[2]) < 10
                isSp = true
            else
                sp = sp[2]

                if sp[end] == 0 && sp[end-1] == 1
                    isSp = true
                end
            end
        else
            isZl = true
        end
         



        !(name ∈ tookBuyAction) && darsad <= -5 && (timeToSecs(now) - timeToSecs(RunningUI.Mofid.portfolio[nem.isin].time))   > 60*4 && begin
            @info " Buy: $(nem.shortname) it's now: $(darsad) "
            # @async RunningUI.Mofid.sellOnMoifd(last, amount ,nem.isin)
            if (((sell-avgPrice) / avgPrice) *100) <=-5
                daraei = amount * last
                # if daraei>12_000_000
                if daraei>1_000_000
                    @async RunningUI.Mofid.sellOnMoifd(last, amount ,nem.isin)
                else
                    @async RunningUI.Mofid.buyOnMoifd(sell, amount*2 ,nem.isin)
                end
                push!(tookBuyAction,name)
            end
            
        end



        !(name ∈ tookSellAction) &&  (isZl || isSp)   && darsad > 2 && begin
            @info "Sell: $(nem.shortname) it's now: $(darsad) "
            yfi = data[end].yfinal
            rond = 1
            if data[end].priceSell1 % 50 == 0 && yfi % 50 == 0 && data[end].priceSell2 % 50 ==0 && data[end].priceBuy1 % 50 ==0
                rond = 50
            elseif  data[end].priceSell1 % 10 == 0 && yfi % 10 == 0 && data[end].priceSell2 % 10 ==0 && data[end].priceBuy1 % 10 ==0
                rond = 10
            end
            

            if givePercentSigned(last,yfi) < 6
                @async RunningUI.Mofid.sellOnMoifd(last-rond, amount ,nem.isin)
                push!(tookSellAction,name)
            else
                @info "better wait for $(name). it's $(givePercentSigned(last,yfi))"
            end
        end
    end
end
addMonitor( controlPrice)




tookSellAction = Set()
tookBuyAction = Set() 

# push!(tookSellAction,"ثعمرا")  

theBanned = ["","","","","سكارون","","","","",""]

function controlPrice2(name,data)
    length(data) == 0 && return nothing
    data[end].time < Time(9,0,30) && return nothing
    name = "$(name)"
    name ∈ theBanned && return nothing
    nem = returnNemad(name)
    if  !isnothing(nem) && haskey(RunningUI.Mofid.portfolio, nem.isin) && data[end].first != 0
        avgPrice = parse(Int64,"$(RunningUI.Mofid.portfolio[nem.isin].averagePrice)")
        amount = parse(Int64,"$(RunningUI.Mofid.portfolio[nem.isin].amount)")
        (amount == 0 || avgPrice == 0 ) && return nothing
        last = data[end].last
        buy = data[end].priceBuy1
        sell = data[end].priceSell1
        darsad = ((last-avgPrice) / avgPrice) *100
        now = Time(Dates.now())
 

        !(name ∈ tookSellAction) &&  shouldSell(nem.isin,name,data)  && begin
            @info "Sell: $(nem.shortname) it's now: $(darsad) at : $(data[end].time) "
            yfi = data[end].yfinal
            rond = 1
            if data[end].priceSell1 % 50 == 0 && yfi % 50 == 0 && data[end].priceSell2 % 50 ==0 && data[end].priceBuy1 % 50 ==0
                rond = 50
            elseif  data[end].priceSell1 % 10 == 0 && yfi % 10 == 0 && data[end].priceSell2 % 10 ==0 && data[end].priceBuy1 % 10 ==0
                rond = 10
            end
            
            @async RunningUI.Mofid.sellOnMoifd(last-rond, amount ,nem.isin)
            push!(tookSellAction,name)
            
        end
    end
end


addMonitor( controlPrice2)



 

for (name,data) in dataDic
    if "$(name)" == "وبملت"
        # sumv = 0
        for i in 1: length(data)
            # if data[i].numTrans != data[i-1].numTrans 
            #     volume = data[i].volume - data[i-1].volume
            #     sumv += volume
            # end
            addToIndices(name,data[1:i])
            # controlPrice2(name,data[1:i])
        end
        # @info "Volume: $(sumv)"
    end
end

# name1 = "ثعمرا"
# nem1 = returnNemad(name1)

# dataDic[name1]

# shouldSell(nem1.isin,name1,dataDic[name1])

# isPriceAbove(name1)

quDict = Dict()
quActed = []
function quControl(name,data)
    length(data) ==0 && return nothing
    data[end].time < Time(9,0,40) && return nothing
    name = "$(name)"
    name ∈ quActed && return nothing

    !haskey(quDict,name) && return  nothing
    val = quDict[name]

    nem = returnNemad(name)
    isnothing(nem) && return  nothing
    
    

    val.type == "Sell" && begin 
        data[end].volBuy1 < val.limit && begin
            @async RunningUI.Mofid.sellOnMoifd(data[end].priceBuy1, val.amount ,nem.isin)
            @info "Selling $(name) at $(data[end].time)"
            push!(quActed,name)
        end
    end

    val.type == "Buy" && begin
         data[end].volSell1 < val.limit && begin
            @async RunningUI.Mofid.buyOnMoifd(val.price , val.amount ,nem.isin)
            @info "Buying $(name) at $(data[end].time)"
            push!(quActed,name)
         end
    end 
end


addMonitor(quControl)


quDict["وكغدير"] = (;type="Sell",limit =  60_000_000,amount = 939,price=18820)

quDict["ولتجار"] = (;type="Sell",limit =  2_000_000,amount = 2200,price=2634)


quDict["ثفارس"] = (;type="Sell",limit =  2_000_000,amount = 1330,price=8500)

quDict["باران"] = (;type="Sell",limit =  1_500_000,amount = 24376,price=3568)

 
 
quDict["خفنر"] = (;type="Buy",limit =  1_000_000,amount = 1500,price=13830)


quDict["ثغرب"] = (;type="Buy",limit =  600_000,amount = 2000,price=8520)

quDict["وسديد"] = (;type="Buy",limit =  10_00_000,amount = 60000,price=1118)

quDict["ولتجار"] = (;type="Buy",limit =  100_000,amount = 4000,price=0)

quDict["وحكمت"] = (;type="Buy",limit =  200_000,amount = 3400,price=0)

quDict["وپسا"] = (;type="Buy",limit =  0,amount = 0,price=0)

quDict["فافزا"] = (;type="Buy",limit =  0,amount = 0,price=0)

quDict["وهنر"] = (;type="Buy",limit =  600_000,amount = 30000,price=2141)


quDict["تمحركه"] = (;type="Buy",limit =  0,amount = 0)
quDict["سكارون"] = (;type="Buy",limit =  0,amount = 0)
quDict["خعمرا"] = (;type="Buy",limit =  0,amount = 0)
quDict["حبندر"] = (;type="Buy",limit =  0,amount = 0)

quDict["بهير"] = (;type="Buy",limit =  500_000,amount = 10000,price=9100)

 
quDict["كايتا"] = (;type="Buy",limit =  0,amount = 0)

quDict["كايتا"] = (;type="Buy",limit =  0,amount = 0)




 

for (name,data) in dataDic
    isnothing(data) && continue 
    for i in 1:length(data)
        addToIndices(name,data[1:i])
    end
end



using CSV
function writeRealtimeData()
    path = "/Users/ghaemifard/Code/tsetmc/realtime-2023-05-27/"
    for (k,v) in dataDic
        df = DataFrame(v)
        CSV.write("$(path)$(k).csv",df)
    end
end

 writeRealtimeData()


 



dataDic = Dict()
dataDic2 = Dict()

using CSV
function loadRealdata()
    path = "/Users/ghaemifard/Code/tsetmc/realtime-2023-04-10/"
    ls = readdir(path)
    for n in ls
        df = CSV.read("$(path)$(n)",DataFrame)
        dataDic[splitext(n)[1]] = NamedTuple.(eachrow(df))
    end
end

loadRealdata()



dataDic = dataDic2


@async begin
    temp = Time(8,45,0)
    endt = Time(13,0,0)
    while temp < endt
        @async begin
            empty!(dataDic)
            for (name,data) in dataDic2
                l = 0
                for i in 1:length(data)
                    if data[i].time< temp
                        l = i
                    else
                        break
                    end
                end
                l != 0 && begin
                    dataDic[name] = data[1:l]
                end
            end
        end
        sleep(1)
        @info temp
        @async addOrUpdateOverall()
        temp += Dates.Minute(1)
    end
end

for (name,data) in dataDic
    isempty(data) && continue
    for i in 1:length(data)
        
        if data[i].time > Time(10,40,0)
            twoBuyOnRow(name,data[1:i])
        end
    end
end

for (name,data) in dataDic
    # buyOnTable("$(name)",data)
    controlPrice(name,data)
    # for i in 1:length(data)
    #     if Time(9,0,20) <data[i].time <Time(10,0,0)
            
    #         buyOnTable(name,data[1:i])
    #     end
    # end
end
 


using Peaks

underWatch = []
function isAtFirst(df)
    minimum(df.last) == df.first[1] && return true
    # minTime=nothing
    # min = 999999999
    # for r in eachrow(df)
    #     if r.last < min
    #         min = r.last
    #         minTime = r.time
    #     end
    # end
    
    # !isnothing(minTime) && minTime < Time(9,10,0) && return true
    return false
end

function isNearMax(df)
    maxPerc = givePercentSigned(maximum(df.last),df.yfinal[1])
    lastPerc = givePercentSigned(df.last[end],df.yfinal[1])
    if lastPerc >= maxPerc || (maxPerc-lastPerc) < .6
        return true
    end

    return false
end

for (name,rdata) in dataDic
    # rdata = NamedTuple.(eachrow(rdata))
    nem = returnNemad("$(name)")
    isnothing(nem) && continue
    nem.group ∈ [3,4] && continue
    givePercentSigned(rdata[end].last,rdata[end].yfinal) > 3 && continue
    data = filter( r ->  Time(9,0,0) <= r.time   ,rdata)
    start = 1
    while start <= length(data) &&  data[start].first == 0
        start += 1
    end
    data = data[start:end]

    df = DataFrame(data)

    nrow(df) > 2 && isAtFirst(df)  && begin
    res = []
    temp = Time(9,0,0)
    minLs = 0
    longcandle = 0
    while temp < df.time[end]    
        next = temp + Dates.Second(3*60)
        flt = filter(r-> temp <= r.time < next,df)
        nrow(flt) > 0 && begin
            push!(res,(; start=flt.last[1], stop = flt.last[end], max= maximum(flt.last), min = minimum(flt.last) ))
        end
        nrow(flt) <= 1 && begin
            minLs += 1
        end 
        temp = next
    end
    avgList = []
    for r in res
        push!(avgList,((r.max-r.min) / 2)+ r.min)
        pMax = givePercentSigned(r.max,df.yfinal[1])
        pMin = givePercentSigned(r.min,df.yfinal[1])
        if (pMax-pMin) > 1.2
            longcandle += 1
        end
    end
    mins = argminima(avgList)

    bl = true
    for i in 2:length(mins)
        c = mins[i]
        p = mins[i-1]
        res[c].min - res[p].min < 0 && (bl = false)
    end

    bl && longcandle < 4 && minLs <5 && begin

        length(mins) == 2  && begin
            push!(underWatch,name)
        end 
        length(mins) > 2  && begin
            @info name
        end 
    end
 
 end
end

foreach( e -> println(e) ,underWatch)






 
using Peaks

for (name,rdata) in dataDic
    # rdata = NamedTuple.(eachrow(rdata))
    givePercentSigned(rdata[end].last,rdata[end].yfinal) > 3 && continue
    data = filter( r ->  Time(9,0,0) <= r.time   ,rdata)
    start = 1
    while start <= length(data) && data[start].first == 0
        start += 1
    end
    data = data[start:end]

    df = DataFrame(data)

    nrow(df) > 2  && begin
    res = []
    temp = Time(9,0,0)
    
    while temp < df.time[end]    
        next = temp + Dates.Second(3*60)
        flt = filter(r-> temp <= r.time < next,df)
        nrow(flt) > 0 && begin
            push!(res,(; start=flt.last[1], stop = flt.last[end], max= maximum(flt.last), min = minimum(flt.last) ))
        end
         
        temp = next
    end
    avgList = []
    for r in res
        push!(avgList,((r.max-r.min) / 2)+ r.min)
         
    end
    mins = argminima(avgList)
    length(mins) >= 4 && begin
        bl = false
        i = length(mins)
        c = mins[i]
        p = mins[i-1]
        p2 = mins[i-2]
        avgList[p2] < avgList[p] < avgList[c] && begin
            bl = true 
        end
        bl && begin 
            @info name
        end
    end 
 
 end
end



