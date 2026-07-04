 
using DataFrames,CairoMakie
include("QuHistoryDetails.jl")
using  .QuHistory
include("NemadLocator.jl")
using  .NemadLocator
using Dates
include("Utils.jl")
include("HistoryTrans.jl")
import .StockHistory




function findSellQu(diffDay=0)
    res = []
    minusDashToday = makeDate_UnDashed("$(Dates.today()+Dates.Day(diffDay))")
    from = Time(8,59,0)
    to = Time(11,0,0)
    for n in allNemads()
        priceTable, quTable, infoTable = QuHistory.loadQuHistory(n.shortname , minusDashToday)
        isnothing(quTable) && continue
        quTable = filterTableByTime(quTable;from=from,to=to)
        quTable = filter(r-> r.number == 1,quTable)
        
        for r in eachrow(quTable)
            if r.priceSell == infoTable.minPrice[1] && r.volSell > 500_000
                push!(res,n.shortname)
                break
            end
        end

    end
    return res
end

function lowestNemadsWithPeriod(period=7,nemads=allNemads())
    res = []
    for n in nemads
        try
            hist = StockHistory.loadHistory(n.shortname)
            if nrow(hist)>period
                upperDay = hist.adj_highests[end-period]
                lowerDay = hist.adj_lowests[end]
                perc = (lowerDay-upperDay) / upperDay * 100
                push!(res,(;name=n.shortname, perc=perc))
            end
        catch
        end
    end
    return res
end
function lowestNemads(prevdays=0)
    res=[]
    for n in allNemads() 
        try
            hist = StockHistory.loadHistory(n.shortname)
             
            # @info hist[end,:]
            bl = true
            price = hist.adj_finals[end-prevdays] - hist.adj_finals[end-prevdays]*.1
            for r in hist.adj_finals[1:end-1-prevdays]
                if r <= price
                    bl=false
                    break
                end
            end
            bl && push!(res,n)
        catch
        end 
    end
    res
end
function alwaysGrowFromTheStart(period::Int64)
    ls = []
    for n in allNemads()
        df = nothing
        try
            df = StockHistory.loadHistory(n.shortname)
        catch
            @info "bad nemad: $(n.shortname)"
            continue

        end
        
        ok = true
        sz = nrow(df)
        if(sz<period)
            @warn "bad nemad: $(n.shortname)"
            continue
        end
        for i in sz-period:sz
            fPer = givePercentSigned(df[i,:firsts],df[i,:yfinals])
            fHigh = givePercentSigned(df[i,:highests],df[i,:yfinals])
            @info "date: $(df.dates[i]) first: $(fPer) High: $(fHigh)"

            if fPer <= -1 && (fHigh-fPer) <2.4
            
                ok = false
                break
            end 
        end
        ok && push!(ls,n) 
    end
    return ls
end
function getNemadsWithIncrease(dayDiff,percentLimit,minPeriod,nemads)
     
    mydate = Dates.today()+Dates.Day(dayDiff)
    myDateMinesDash = makeDate_UnDashed("$(mydate)")
    ls = []
    tStart = Time(9,0,0)
    tEnd = Time(12,30,0)
    for n in nemads
        priceTable, quTable,infoTable = QuHistory.loadQuHistory(n.shortname , myDateMinesDash)
        yfinal = infoTable.yfinal[1]
        if(isnothing(priceTable))
            continue
        end
        for row in eachrow(priceTable)
            t0 = row.time
            t1 = row.time + Dates.Minute(minPeriod)
            if t1 > tEnd
                break
            end
            flt = filterTableByTime(priceTable;from=t0,to=t1)
            if(nrow(flt)<=1)
                continue
            end
            min = flt.last[begin]
            max = maximum(flt.last)
            minPerc = givePercentSigned(min,yfinal)
            maxPerc = givePercentSigned(max,yfinal)
            diff = maxPerc-minPerc
            if(diff >= percentLimit)
                push!(ls,n)
                break
            end
        end
    end
    return ls
end 


function getNemadWithHighestIncrease(dayDiff::Int64,nemads)
      
    mydate = Dates.today()+Dates.Day(dayDiff)
    myDateMinesDash = replace("$(mydate)","-"=>"")
    myDateMinesDash2 = replace("$(mydate+Dates.Day(1))","-"=>"")
    res = DataFrame()
    for nem in nemads
        priceTable, quTable,infoTable = loadQuHistory(nem.shortname , myDateMinesDash)
        if(isnothing(priceTable) || nrow(priceTable)<2)
            continue
        end
        fs = priceTable.last[2]
        yfinal = infoTable.yfinal[1]
        mx = maximum(priceTable.last[2:end])

        p0 = givePercentSigned(fs,yfinal)
        p1 = givePercentSigned(mx,yfinal)
        push!(res,(name=nem.shortname, diff = (p1 - p0)))

    end
    sort!(res,:diff)
    return res
end
 """
 prints the nemad which yesterdat last price is lower than 
 the beginning sell qu at 9 O Clock 
 myDateMinesDash is for today
    myDateMinesDash2 is for yesterday
        dayDiff is for loading Nemads
 """ 
function signalNemads1(myDateMinesDash,myDateMinesDash2,dayDiff,nemads)
     
    
    t0 = Time(9,0,0)
    for n in nemads
        priceTable0, quTable0,infoTable0 = loadQuHistory(n.shortname , myDateMinesDash)
        priceTable1, quTable1,infoTable1 = loadQuHistory(n.shortname , myDateMinesDash2)

        if(isnothing(infoTable0) || isnothing(infoTable1))
            continue
        end
        indx = nrow(priceTable0)
        lastp = priceTable0.last[indx]
        finalp = priceTable0.final[indx]

        fl = filter(r-> r.time > t0,quTable1)
        
        if(nrow(fl)>0 && fl.priceSell[1] < lastp && length(priceTable1.last) >1 )
            yfinal = infoTable1.yfinal[1]
            mxm = maximum(priceTable1.last[2:end])
            p0 = givePercentSigned(priceTable1.last[2],yfinal)
            p1 = givePercentSigned(mxm,yfinal)
            @info "$(n.shortname)  $(p0)% ta $(p1)% "
        end

    end

end
"""
find Nemads based on qu in which some conditions can be met so the nemad 
can be marked as a buy signal. Saf Forush ba hajme bala hast va kharidar nadarad
amma yek dafea ab mishavad
"""
function signalNemads2(dayDiff,nemads)
     
    t0 = Time(9,0,0)
    t1 = Time(12,29,20)
    dres = Dict() 
    loadNemadsFromFile(dayDiff)
    mydate = Dates.today()+Dates.Day(dayDiff)
    myDateMinesDash = replace("$(mydate)","-"=>"")

    for nem in nemads
        # priceTable, quTable,infoTable = loadQuHistory(nem.shortname , "20220802")
        priceTable, quTable,infoTable = loadQuHistory(nem.shortname , myDateMinesDash)
        
        if isnothing(priceTable)
            continue
        end
        ftable = filter(a-> 1 == a.number && t1 > a.time > t0, quTable)
       
        times = []
        for i in 2:nrow(ftable)
            prev = i-1
            valSellPrev = ftable.priceSell[prev] * ftable.volSell[prev] 
            valBuyPrev = ftable.priceBuy[prev] *  ftable.volBuy[prev]

            if ftable.volSell[prev] > ftable.volBuy[prev] &&
                ftable.priceSell[prev] > ftable.priceBuy[prev] &&
                ftable.priceSell[prev] < ftable.priceSell[i] &&
                valSellPrev / valBuyPrev > 3 &&
                ftable.priceBuy[prev] < ftable.priceBuy[i] &&
                givePercentSigned(ftable.priceSell[prev],infoTable.yfinal[1]) < 0 &&
                valBuyPrev > 20_000_000
    
                newTime = ftable.time[i] + Dates.Second(7)
                pt = filter(a ->  newTime > a.time > ftable.time[i], ftable)
                if(nrow(pt)==0 || pt.priceSell[1] < ftable.priceSell[i])
                    continue
                end

                fl = filter(p -> p.time > ftable.time[i] , priceTable )
                num1 = ftable.priceSell[i]
                if nrow(fl) > 0
                    num1 = maximum(fl.last)
                else
                    @warn nem.shortname
                end
                push!(times,(t=ftable.time[i], start=givePercentSigned(ftable.priceSell[i] , infoTable.yfinal[1] )  ,   stop=givePercentSigned(num1 , infoTable.yfinal[1] ) , cprice =  ftable.priceSell[i] ))
                
                # if(nrow(pt)>5)
                #     ok = true
                #     prev = pt.priceSell[1]
                    
                #     for i in 2:length(pt.priceSell)
                #         if(pt.priceSell[i]< prev)
                #             ok = false
                #             break
                #         end
                #         prev =pt.priceSell[i]
                #     end

                #     perc1 = givePercentSigned(pt.priceSell[1] ,infoTable.yfinal[1])
                #     perc2 = givePercentSigned(pt.priceSell[nrow(pt)] ,infoTable.yfinal[1])
                    
                #     if ok && (perc2 - perc1) > .2
                #         pt.percSell = givePercentSigned.(pt.priceSell,infoTable.yfinal[1])
                #         @info nem.shortname
                #         println(pt)

                #         push!(times,ftable.time[i])
                #     end
                # end


                # @info " $(nem.shortname) - $(ftable.time[i])"

            end
            if(length(times) > 0)
                dres[nem.shortname] = times
            end
        end
    end
    return dres 
end
"""
checking if someone decided to not sell shares in huge amount.
it works best for days in which the value of most nemads are increasing.
in negative days it's the worst.

It was actually worst
"""
function signalNemads3(dayDiff,nemads)
    t0 = Time(9,0,0)
    t1 = Time(12,29,20)
    dres = Dict() 
    loadNemadsFromFile(dayDiff)
    mydate = Dates.today()+Dates.Day(dayDiff)
    myDateMinesDash = replace("$(mydate)","-"=>"")
    list = Dict()
    for nem in nemads
        # priceTable, quTable,infoTable = loadQuHistory(nem.shortname , "20220802")
        priceTable, quTable,infoTable = loadQuHistory(nem.shortname , myDateMinesDash)
        
        if isnothing(priceTable)
            continue
        end 
        t1 = Time(12,30,0)
        t0 = Time(9,0,0)
        filter!( r->   t0 < r.time < t1  ,quTable)
        qus = completeRowsOfQu(quTable)
        if(length(qus) > 1)
            qus = collect(values(qus))
            sort!(qus,by=z->z.time[1])
            prevQ = qus[1]
            sort!(prevQ,:number)
            for i in 2:length(qus)
                cqu = qus[i]
                sort!(cqu,:number)
                if (prevQ.volSell[1] / prevQ.volBuy[1]) > 4 && 
                    cqu.priceSell[1] > prevQ.priceSell[1] &&
                    cqu.volSell[1] != prevQ.volSell[1] &&
                    prevQ.numSell[1] == 1  
 
                    transed = getTransCountByTime(priceTable,cqu.time[1])
                     
                    if(transed)
                         
                        if(!haskey(list,nem.shortname))
                            list[nem.shortname] = [] 
                        end
                        push!(list[nem.shortname], cqu.time[1] )
                    end
                end

                prevQ = cqu
            end
        end

        if(length(list)>20)
            break
        end
        
    end

    return list 
end

function signalTmplQ(dayDiff,from::Time,to::Time,anal::Function,nemads)
     
    dres = Dict() 
    allNems = nemads
    mydate = Dates.today()+Dates.Day(dayDiff)
    myDateMinesDash = replace("$(mydate)","-"=>"")
    list = Dict()
    for nem in allNems
        # priceTable, quTable,infoTable = loadQuHistory(nem.shortname , "20220802")
        priceTable, quTable,infoTable = loadQuHistory(nem.shortname , myDateMinesDash)
        
        if isnothing(priceTable)
            continue
        end   
        yfinal = infoTable.yfinal[1]
        min = 0
        max = 0

        if nem.group ∈ [1,2]
            if !isnothing(findfirst("اول",nem.fullname))  
                max = yfinal + (yfinal*7/100)
                min = yfinal - (yfinal*7/100)
            else
                max = yfinal + (yfinal*5/100)
                min = yfinal - (yfinal*5/100)
            end 
        elseif nem.group == 3
            max = yfinal + (yfinal*3/100)
            min = yfinal - (yfinal*3/100)
        else
            continue
        end

        quTable = filterTableByTime(quTable,from,to)

        qus = completeRowsOfQu(quTable)

        if(length(qus) > 1)
            qus = collect(values(qus))
            sort!(qus,by=z->z.time[1])
            prevQ = qus[1]
            sort!(prevQ,:number)

            for i in 2:length(qus)
                cqu = qus[i]
                sort!(cqu,:number)
                tm = anal(cqu,prevQ,priceTable,yfinal,min,max)
                
                if !isnothing(tm)
                    if(!haskey(list,nem.shortname))
                        list[nem.shortname] = [] 
                    end
                    push!(list[nem.shortname], tm )
                end 
                prevQ = cqu
            end
        end

        # if(length(list)>20)
        #     break
        # end
        
    end 
    return list 
end


function signalTmplQ_v2(dayDiff,from::Time,to::Time,anal::Function,nemads)
     
    dres = Dict() 
    allNems = nemads
    mydate = Dates.today()+Dates.Day(dayDiff)
    myDateMinesDash = replace("$(mydate)","-"=>"")
    list = Dict()
    for nem in allNems
        # priceTable, quTable,infoTable = loadQuHistory(nem.shortname , "20220802")
        priceTable, quTable,infoTable = QuHistory.loadQuHistory(nem.shortname , myDateMinesDash)
        
        if isnothing(priceTable)
            continue
        end   
        yfinal = infoTable.yfinal[1]
        min = 0
        max = 0

        if nem.group ∈ [1,2]
            if !isnothing(findfirst("اول",nem.fullname))  
                max = yfinal + (yfinal*7/100)
                min = yfinal - (yfinal*7/100)
            else
                max = yfinal + (yfinal*5/100)
                min = yfinal - (yfinal*5/100)
            end 
        elseif nem.group == 3
            max = yfinal + (yfinal*3/100)
            min = yfinal - (yfinal*3/100)
        else
            continue
        end


        quTable = filterTableByTime(quTable;from=from,to=to)

        qus = completeRowsOfQu(quTable)

        if(length(qus) > 1)
            qus = collect(values(qus))
            sort!(qus,by=z->z.time[1])
            prevQ = qus[1]
            sort!(prevQ,:number)

            for i in 2:length(qus)
                cqu = qus[i]
                sort!(cqu,:number)
                
                tm = anal(cqu,prevQ,priceTable,yfinal,min,max)
                # if (nem.shortname == "ودي")
                #     if Time(9,5,55) <cqu.time[1] < Time(9,6,14)
                #         @info cqu
                #         @info "yfinal : $(yfinal)"
                #         @info "min : $(min)"
                #         @info "max : $(max)"
                #         !isnothing(tm) && begin
                #             @warn tm
                #         end
                #     end
                # end
                if !isnothing(tm)
                    if(!haskey(list,nem.shortname))
                        list[nem.shortname] = [] 
                    end

                    ppt = filterTableByTime(priceTable;from=tm)
                    if nrow(ppt) > 0 
                        max = maximum(ppt.last)
                        p1 = givePercentSigned(cqu.priceSell[1],yfinal)
                        p2 = givePercentSigned(max,yfinal)
                        
                        push!(list[nem.shortname], (time=tm,maxChange=(p2-p1)) )
                    else
                        push!(list[nem.shortname], (time=tm,maxChange=-9999) )
                    end
                    
                end 
                prevQ = cqu
            end
        end
    end 
    return list 
end


"""
when the difference between sell[1] and sell[2] is high
"""
function signal4(dayDiff,drsDiff,nemads)
    function compare(curr::DataFrame,prev::DataFrame,priceTable::DataFrame,yfinal,min,max)
        
        if( !(min <= curr.priceSell[1] <= max && min <= curr.priceSell[2] <= max  ) )
            return nothing
        end 
        addInfoToQu(curr,yfinal)
        # if(  Time(9,13,1)   < curr.time[1] < Time(9,13,21))
        #     @info curr
        # end
        
        value = curr.priceSell[1] * curr.volSell[1]
        if curr.drsSell[2]-curr.drsSell[1] > drsDiff && value>10_000_000
            # @info "OK $(curr.time[1])"
            return curr.time[1]
        end
        return nothing
    end
    return signalTmplQ_v2(dayDiff,Time(9,1,0),Time(10,0,0),compare,nemads)
    
end


"""
when the sell[1] new is the sell[3:5] prev.
"""
function signal5(dayDiff,nemads)
    function compare(curr::DataFrame,prev::DataFrame,priceTable::DataFrame,yfinal,min,max)
        
        if( !(min <= curr.priceSell[1] <= max && min <= curr.priceSell[2] <= max  ) )
            return nothing
        end 
        # addInfoToQu(curr,yfinal)

        if givePercentSigned(curr.priceSell[1],yfinal) > 2
            return nothing
        end
        maxVl = 400_000_000
        val = prev.priceSell .* prev.volSell
        if  ( curr.priceSell[1] == prev.priceSell[3] && sum(val[1:2]) > maxVl ) ||
            ( curr.priceSell[1] == prev.priceSell[4] && sum(val[1:3]) > maxVl ) ||
            ( curr.priceSell[1] == prev.priceSell[5] && sum(val[1:4]) > maxVl ) 
            
           
            return curr.time[1]
        end
        return nothing
    end
    return signalTmplQ_v2(dayDiff,Time(9,0,0),Time(12,30,0),compare,nemads)
end
"""
the diff between buy[1] and sell[1] is more than 4,
wasnt good at all
"""
function signal6(dayDiff,nemads)
    function compare(curr::DataFrame,prev::DataFrame,priceTable::DataFrame,yfinal,min,max)
        
        if( !(min <= curr.priceSell[1] <= max && min <= curr.priceSell[2] <= max  ) )
            return nothing
        end 
        addInfoToQu(curr,yfinal)

        
        if  curr.diff[1] >= 4 
           
            return curr.time[1]
        end
        return nothing
    end
    return signalTmplQ_v2(dayDiff,Time(9,0,0),Time(12,30,0),compare,nemads)
end


"""
when the difference between sell[1] and last is high
"""
function signal4_1(dayDiff,drsDiff,nemads)
    function compare(curr::DataFrame,prev::DataFrame,priceTable::DataFrame,yfinal,min,max)
        
        if( !(min <= curr.priceSell[1] <= max && min <= curr.priceSell[2] <= max  ) )
            return nothing
        end 
        # addInfoToQu(curr,yfinal)
        value = curr.priceSell[1] * curr.volSell[1]
        
        flt = filter(r-> r.time<curr.time[1] ,priceTable)
        if(nrow(flt) ==0)
            return nothing
        end
        p0 = givePercentSigned(curr.priceSell[1],yfinal)
        p1 = givePercentSigned(flt.last[end],yfinal)
        

        if p1-p0 > drsDiff && value>5_000_000
            return curr.time[1]
        end
        return nothing
    end
    return signalTmplQ_v2(dayDiff,Time(9,0,0),Time(12,30,0),compare,nemads)
    
end

"""
when last day was negative but today at 8:45:00 the first qu of buy and sell are at maximum
"""
function signal8(minusDashToday,minusDashYesterday)
     
    ls = []
    for nem in allNemads()
        priceTable1, quTable1,infoTable1 = QuHistory.loadQuHistory(nem.shortname , minusDashToday)
        priceTable0, quTable0,infoTable0 = QuHistory.loadQuHistory(nem.shortname , minusDashYesterday)
        if isnothing(priceTable0) || isnothing(priceTable1)
            continue
        end
        t0 = Time(8,45,0)
        t1 = Time(8,45,5)
        if(givePercentSigned(priceTable0.last[end],infoTable0.yfinal[1])<=0)
            quTable1 = filterTableByTime(quTable1;from=t0,to=t1)
            if(length(quTable1.priceBuy)>0 && givePercentSigned(maximum(quTable1.priceBuy),infoTable1.yfinal[1]) > 4)
                push!(ls,nem.shortname)
            end
        end 
    end 
    return ls
end

"""
when lthere is a qu with more than a million offer
"""
function signal9(dayDiff,nemads)
    function compare(curr::DataFrame,prev::DataFrame,priceTable::DataFrame,yfinal,min,max)
         
        amount = 900_000
        (curr.volBuy[1] > amount || curr.volBuy[2] > amount || curr.volBuy[3] > amount)  && begin
            sumBuy = 0
            sumSell = 0
            for i in 1:3
                sumBuy += curr.volBuy[i]
                sumSell += curr.volSell[i]
            end

            ( (sumBuy/sumSell) > 15 ) &&  -4 < givePercentSigned( curr.priceBuy[1],yfinal) < 4 && return curr.time[1]
        end 
        return nothing
    end
    return signalTmplQ_v2(dayDiff,Time(9,2,0),Time(13,0,0),compare,nemads)
    
end

"""
when price sell and buy is equal and vol buy is much larger
"""
function signal10(dayDiff,nemads)
    function compare(curr::DataFrame,prev::DataFrame,priceTable::DataFrame,yfinal,min,max)
          
        curr.priceBuy[1] == curr.priceSell[1] && curr.volBuy[1] > curr.volSell[1] * 5 && curr.priceSell[1] * curr.volSell[1] > 90_000_000 && return  curr.time[1]
        return nothing
    end
    return signalTmplQ_v2(dayDiff,Time(8,59,50),Time(9,30,0),compare,nemads)
    
end



"""
Engulfing
"""
function dailySignal1()
    
    res = []
    for n in allNemads()
        df = nothing
        try
            df = StockHistory.loadHistory(n.shortname)
        catch
            continue
        end
        
        sz = nrow(df)
        sz < 20 && continue
        diff = 0 
        mLast = df[sz-diff,:]
        mBefLast = df[sz-1-diff,:]
        mBefLast.firsts[1] > mBefLast.lasts[1] && mLast.firsts[1] < mBefLast.lasts[1] && mLast.lasts[1] > mBefLast.firsts[1] && push!(res,n) 
        # df.firsts[2] > df.firsts[1] && df.lasts[1] > df.lasts[2] && push!(res,n) 

    end
    res
end


"""
macd5 crossed at the beginning of the day
"""
function findMacd5Crossed(dayDiff=0,nemads=allNemads())
    res = []
    for n in nemads
        macs = getRawMacd(n.shortname,60*1000*5)
        isnothing(macs) || length(macs) !=3 && continue
        length(macs[3]) < 10 && continue
        series = boxMap[n.shortname].fiveMin
        dt = Dates.today() + Dates.Day(dayDiff)
        
        index5 = getFirstIndexByDay(series,dt)
        if index5 > 0
            if macs[3][index5-1] <=0 && macs[3][index5] >0  && macs[1][index5-1] <=0 && macs[1][index5] >0
                push!(res,n.shortname)
            end
        end
    end
    return res
end


"""
macd1 crossed at the beginning of the day
"""
function findMacd1Crossed(dayDiff=0,nemads=allNemads(),len=0)
    res = []
    for n in nemads
        macs = getRawMacd(n.shortname,60*1000)
        isnothing(macs) || length(macs) !=3 && continue
        length(macs[3]) < 10 && continue
        series = boxMap[n.shortname].oneMin
        dt = Dates.today() + Dates.Day(dayDiff)
        
        index1 = getFirstIndexByDay(series,dt)
        if index1 > 0
            for i in 0:len
                if macs[3][index1-i-1] <=0 && macs[3][index1-i] >0  && macs[1][index1-i-1] <=0 && macs[1][index1] >0
                    push!(res,n.shortname)
                    break
                end
            end
            
        end
    end
    return res
end


"""
rsid1 in the last minuts of the yersterdays days is below than the number
"""
function findLastRsi1ByDay(dayDiff=0,nemads=allNemads(),len=5,amount=20)
    res = []
    for n in nemads
        rsi = getRsiRaw(n.shortname,60*1000)
        isnothing(rsi) || length(rsi) < 20 && continue
         
        series = boxMap[n.shortname].oneMin
        dt = Dates.today() + Dates.Day(dayDiff)
        
        index1 = getFirstIndexByDay(series,dt)
        if index1 > len
            for i in 0:len
                if rsi[index1-1-i] < amount
                    push!(res,n.shortname)
                    break
                end
            end
            
        end
    end
    return res
end





"""
Signal 9, where we can see the are 3 Engulfing
"""

# groupMin = 3
# minusDashToday = "20220829"
# startTime = Time(9,0,0)
# endTime = Time(12,30,0)
# res = Dict()
# for n in allNemads()[1:9]
#     priceTable, quTable, infoTable = QuHistory.loadQuHistory(n.shortname , minusDashToday)
#     priceTable = filterTableByTime(priceTable; from = startTime,to = endTime)
#     temp = startTime
#     @info n.shortname
#     while(temp<endTime)
#         next = temp + Dates.Minute(groupMin)
#         flt = filterTableByTime(priceTable,from=temp,to=next)
#         nrow(flt)==0 && continue
         
#         !haskey(res,n.shortname) && begin
#             res[n.shortname] = []
#         end 
#         rmax = -1
#         rmin = 99999999
#         for r in eachrow(priceTable)
#             r.time > flt.time[end] && break
#             rmax = r.last > rmax ? r.last : rmax
#             rmin = r.last < rmin ? r.last : rmin
#         end
#         push!(res[n.shortname], (; yfi = infoTable.yfinal[1] ,rmin = rmin, rmax=rmax, rstart = infoTable.first[1],  start = flt.last[1], stop = flt.last[end], max=maximum(flt.last), min=minimum(flt.last), time = flt.time[1]))

#         temp = next
#     end 
# end

# for (k,v) in res
#     length(v)>3 && begin
#         for i in 3:length(v)
#             p = v[i-1]
#             c = v[i]
#             p.start-p.stop > 2 && 
#             c.stop - c.start > 2
#             p.stop < c.start && 
#             (c.stop-c.start)> 2 * (p.max-p.min) && 
#             c.stop > p.start  && begin
#                 @info "$(k) at $(v[i-2].time)"
#             end 
#         end
#     end
# end

 
"""
pfirst == tmin till 10 oclock. 
"""
# from = Time(9,0,0)
# to = Time(10,0,0)
# minusDashToday = "20220829"
# for n in allNemads()
#     try
#         priceTable, quTable ,infoTable = QuHistory.loadQuHistory(n.shortname , minusDashToday)
#         priceTable = filterTableByTime(priceTable;from=from,to=to)

#         if infoTable.first[end] <= minimum(priceTable.last) && givePercentSigned(maximum(priceTable.last),infoTable.yfinal[end]) < 3
#             @info n.shortname
#         end
#     catch
#     end 
# end


# for n in allNemads()
# minusDashToday = "20220829"
# priceTable, quTable, infoTable = QuHistory.loadQuHistory(n.shortname , minusDashToday)
# isnothing(priceTable) && continue
# priceTable = filterTableByTime(priceTable; from = Time(9,0,0),to = Time(12,30,0))
# nrow(priceTable) == 0 && continue
# if(givePercentSigned(priceTable.last[end],infoTable.yfinal[1]) > 4.7 && givePercentSigned(infoTable.first[1],infoTable.yfinal[1]) < 1)
#     @info n.shortname
# end

# end

# n = returnNemad("سپيد")

# for n in allNemads()
# minusDashToday = "20220829"
# priceTable, quTable, infoTable = QuHistory.loadQuHistory(n.shortname , minusDashToday)
# isnothing(priceTable) && continue
# priceTable = filterTableByTime(priceTable; from = Time(9,0,0),to = Time(10,0,0))
# nrow(priceTable) == 0 && continue

# res = []

# temp = Time(9,0,0)

# minimum(priceTable.last) != infoTable.first[1] && continue

# givePercentSigned(infoTable.first[1],infoTable.yfinal[1]) >= 1 && continue
# minLs = 0
# nrow(priceTable) > 0 && while temp <priceTable.time[end]
#     next = temp + Dates.Second(3*60)
#     flt = filter(r-> temp <= r.time < next,priceTable)
#     nrow(flt) > 0 && begin
#         push!(res,(; start=flt.last[1], stop = flt.last[end], max= maximum(flt.last), min = minimum(flt.last) ))
#     end
#     nrow(flt) <= 1 && begin
#         minLs += 1
#     end
#     temp = next
# end


# avgList = []

# for r in res
#     push!(avgList,((r.max-r.min) / 2)+ r.min)
# end
 

# using Peaks

# maxs = argmaxima(avgList)

# mins = argminima(avgList)

# bl = true
# for i in 2:length(mins)
#     c = mins[i]
#     p = mins[i-1]
#     res[c].min - res[p].min < 0 && (bl = false)
# end
 
 

# bl && minLs <5 && length(mins) > 2  && begin
#     @info n.shortname
# end 
# end



# from = Time(9,40,0)
# to = Time(12,30,0)
# minusDashToday = "20220904"
# for n in allNemads()
#     !(n.group ∈ [1,2] ) && continue
#     priceTable, quTable, infoTable = QuHistory.loadQuHistory(n.shortname , minusDashToday)
#     isnothing(priceTable) && continue
#     quTable = filterTableByTime(quTable;from=from,to=to) 
#     # if minimum(filterTableByTime(priceTable;to=Time(10,0,0)).last ) != infoTable.first[1]
#     #     continue
#     # end
#     qus = completeRowsOfQu(quTable)
#     ls = []
#     prev = nothing
#     ks = collect(keys(qus))
#     sort!(ks)
#     for t in ks
#         df = qus[t]

#         isnothing(prev) && begin
#             prev = df
#             sort!(prev, :number )
#             continue
#         end
#         sort!(df,:number)
#         p1 = givePercentSigned(df.priceSell[1],infoTable.yfinal[1])
#         p2 = givePercentSigned(prev.priceSell[3],infoTable.yfinal[1])
#         if p1 > 3
#             prev = df
#             continue
#         end
#          -7 < p1 < 7 && -7 < p2 < 7 && df.priceSell[1] > prev.priceSell[3] && begin
#             length(ls) > 0 && begin
#                 flt = filter( p ->  Time(9,0,0) <= p.time <= df.time[1]  ,priceTable)
#                 t-ls[end] <60 && maximum(flt.last) == flt.last[end] && begin
#                     @info "$(n.shortname) : $(secToTime(t)),  $( secToTime(ls[end]) ) "
#                 end
#             end
#             push!(ls,t)
#         end

#         prev = df
#     end
# end



# minDic = Dict()


# minusDashToday = "20220827"

# for minusDashToday in [ "20220828","20220829","20220830","20220831","20220903","20220904","20220905","20220906"]
# for n in allNemads()
#     n.group ∈ [3,4] && continue
# priceTable, quTable, infoTable = QuHistory.loadQuHistory(n.shortname , minusDashToday)
# (isnothing(priceTable) || nrow(priceTable) < 3) && continue

# perMin = givePercentSigned(minimum(priceTable.last[2:end]),infoTable.yfinal[1])
# perMax = givePercentSigned(maximum( priceTable.last[2:end]),infoTable.yfinal[1])

# !(perMin<=-1 && 1<=perMax )  && continue
# (perMax-perMin) <2 && continue
# pMin = 99999999
# tMin = nothing


# for i in 2:length(priceTable.last)
#     priceTable.last[i] < pMin && begin
#         pMin = priceTable.last[i]
#         tMin = priceTable.time[i]
#     end 
# end
# !haskey(minDic,n.shortname) && begin
#     minDic[n.shortname] = []
# end
# push!(minDic[n.shortname],(;date=minusDashToday, time=tMin))
# end
# end



# for (k,v) in minDic
#     length(v) == 8 && begin
#         @warn k
#         for t in v
#             @info t
#         end
#     end

# end

 
using TimeSeries
using MarketTechnicals
using CairoMakie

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

function intToStr(i)
    return "$(i)"
end


function getRsi(ta::TimeArray,num::Int64)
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


function tst()
    
 

df = StockHistory.loadHistory("سمايه")
 
num = nrow(df)

# df = df[num-200:num,:]


df.dates = makeDateDahsed.(intToStr.(df.dates))

ta = to_timearray(df,timestamp=:dates,colnames=[:adj_firsts,:adj_lasts,:adj_lowests,:adj_highests]) 
# ta = to_timearray(df,timestamp=:dates,colnames=[:firsts,:lasts,:lowests,:highests]) 
 

 
rsi = getRsi(ta[ :Close ],14)

@info rsi


dd =  MarketTechnicals.rsi(ta,14)

@info values(dd)

res = MarketTechnicals.macd(ta; wilder=true)


longEma = MarketTechnicals.ema(ta[:Close],26)
shortEma = MarketTechnicals.ema(ta[:Close],12)
macd = shortEma .- longEma;
 
signal = MarketTechnicals.ema(macd,9)


dMacd = DataFrame(macd)

dSignal = DataFrame(signal)

diff = nrow(dMacd)-nrow(dSignal)

@info DataFrame(shortEma)

res3 = MarketTechnicals.ema(TimeArray(res[:Close_macd]),9)


res = DataFrame(res)

res2 = DataFrame(res2)


f = Figure(resolution=(1700,700))
ax = Axis(f[1,1])

x = range(1,nrow(dSignal))

closeSigList = Vector{Float64}()
closeMacList = Vector{Float64}()

 
 

for i in x
    push!(closeMacList,parse(Float64,"$(dMacd[i+diff,2])"))
    push!(closeSigList,parse(Float64,"$(dSignal[i,2])"))
end


CairoMakie.lines!( ax, x,closeMacList,color=:blue)
CairoMakie.lines!( ax, x,closeSigList,color=:red)

save("/Users/ghaemifard/Code/figs/vcx.png",f)
 
@info res[nrow(res)-20:nrow(res),[:timestamp,:Close_macd,:Close_signal,:Close_dif]]



macList=[]
for n in allNemads()
try 
    df = StockHistory.loadHistory(n.shortname)
    
    num = nrow(df)
    num <=60  && continue

    df.dates = makeDateDahsed.(intToStr.(df.dates))

    # ta = to_timearray(df,timestamp=:dates,colnames=[:adj_firsts,:adj_lasts,:adj_lowests,:adj_highests]) 
    ta = to_timearray(df,timestamp=:dates,colnames=[:firsts,:lasts,:lowests,:highests]) 

  

    longEma = MarketTechnicals.ema(ta[:Close],26)
    shortEma = MarketTechnicals.ema(ta[:Close],12)
    macd = shortEma .- longEma;
        
    signal = MarketTechnicals.ema(macd,9)

    dMacd = DataFrame(macd)
    dSignal = DataFrame(signal)
    diff = nrow(dMacd) - nrow(dSignal)
    
    offset = 1 

    push!(macList, string(offset) )
    if dMacd[end-1-offset,2] <= dSignal[end-1-offset,2] && dMacd[end-offset,2] > dSignal[end-offset,2]
        @warn n.shortname
    end
    

    # rsi = getRsi(ta[:Close],14)
    # if(rsi[end] < 30)
    #     @info n.shortname
    # end

catch
    continue
end

end
 
end
