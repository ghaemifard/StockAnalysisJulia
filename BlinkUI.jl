module MyUI

using Blink
using DataFrames
include("QuHistoryDetails.jl")
include("Utils.jl")
include("HistoryTrans.jl")
using .QuHistory
using .StockHistory
include("Utils.jl")
include("DetailedTransactions.jl")
using TimeSeries 
import .TransactionFetch

export  generateSimplePlot,initHistoryUI,StatUI,devTools,my_windows
win = nothing
priceTable=nothing
quTable = nothing
infoTable = nothing

completedQu = nothing
name = nothing
dahsedDate= nothing

Base.@kwdef mutable struct StatUI
    name::String
    dahsedDate::String
    win
    priceTableYest::DataFrame = DataFrame()
    priceTable::DataFrame = DataFrame()
    quTable::DataFrame = DataFrame()
    infoTable::DataFrame = DataFrame()
    history::DataFrame = DataFrame()

    completedQu = Dict()
    timeLs = []
    rnemad=nothing
end

const my_windows = []
 
function prepareData(su::StatUI)

    
    priceTable, quTable, infoTable = loadQuHistory(su.name , su.dahsedDate,true)
    
    if(isnothing(priceTable))
        @error "Table dosnt exists"
        return
    end
    su.priceTable = priceTable
    su.infoTable = infoTable
    su.quTable = quTable
 
    # dt = prevDate(su.dahsedDate)

    # for i in 1:10
    #     if isdir("$(savePath)"/$(dt))
    #         _ , su.priceTableYest, _ = loadQuHistory(su.name , makeDate_UnDashed("$(dt)"),false)
    #     break
    #     end
    #     dt = dt + Dates.Day(-1)
    # end


    t0 = Time(9,0,0)  
    filter!(r -> r.time >= t0, su.priceTable)

    su.completedQu = completeRowsOfQu(quTable)
    
    hs = loadHistory(su.name)
    sz = nrow(hs)
    if(sz>365)
        hs = hs[sz-365:sz,:]
    end
    su.history =  hs
    

end

function calculatePrev(su::StatUI, period::Int64)
    nrow(su.priceTableYest) == 0 && return nothing

    tempt = su.priceTableYest.time[2]

    tend = Time(12,30,0)
    if(su.priceTableYest.time[end]>Time(12,46,0))
        tend = Time(13,0,0)
    elseif (su.priceTableYest.time[end]>Time(12,31,0))
        tend = Time(12,45,0)
    end

    startList = []
    closeList = Vector{Float64}()
    highList = []
    lowList = []
    timeList = Vector{Time}()
    volList = []
    while tempt<=tend
        tempt2 = tempt + Dates.Minute(period)
        flt = filter(r->  tempt  <=  r.time < tempt2 ,su.priceTableYest)
        
        sz = nrow(flt)
        if sz >0
            push!(startList,flt.last[1])
            push!(closeList,flt.last[sz])
            push!(highList,maximum(flt.last))
            push!(lowList,minimum( flt.last))
            push!(volList,flt.volume[sz]-flt.volume[1])
        else
            flt2 = filter(r-> r.time < tempt2 ,su.priceTableYest)
            
            price = -1
            if nrow(flt2) > 0 
                price = flt2.last[nrow(flt2)]
            end
            push!(startList,price)
            push!(closeList,price)
            push!(highList,price)
            push!(lowList,price) 
            push!(volList,0)
        end
        push!(timeList,tempt)
        tempt = tempt2
    end
    return closeList
end
function generateSimplePlot(su::StatUI, period::Int64)
    tempt = su.priceTable.time[2]

    tend = Time(12,30,0)
    if(su.priceTable.time[end]>Time(12,46,0))
        tend = Time(13,0,0)
    elseif (su.priceTable.time[end]>Time(12,31,0))
        tend = Time(12,45,0)
    end 

    startList = []
    closeList = Vector{Float64}()
    highList = []
    lowList = []
    timeList = Vector{Time}()
    volList = []
    while tempt<=tend
        tempt2 = tempt + Dates.Minute(period)
        flt = filter(r->  tempt  <=  r.time < tempt2 ,su.priceTable)
        sz = nrow(flt)
        if sz >0
            push!(startList,flt.last[1])
            push!(closeList,flt.last[sz])
            push!(highList,maximum(flt.last))
            push!(lowList,minimum( flt.last))
            
            push!(volList,flt.volume[sz]-flt.volume[1])
            push!(timeList,tempt)
        # else
        #     flt2 = filter(r-> r.time < tempt2 ,su.priceTable)
            
        #     price = su.infoTable.yfinal[1]
        #     if nrow(flt2) > 0 
        #         price = flt2.last[nrow(flt2)]
        #     end
        #     push!(startList,price)
        #     push!(closeList,price)
        #     push!(highList,price)
        #     push!(lowList,price) 
        #     push!(volList,0)
        end
        
        tempt = tempt2
    end


    # rsi = getRsi(closeList,timeList)

    # @js_ su.win drawRsi($(timeList), $(rsi) )

    @js_ su.win plotMe($timeList, $startList, $closeList, $highList, $lowList,$volList)
    bars = Main.loadDailyData(su.name)
    barCount = length(bars)
    @js_ su.win historyTable($(su.history.dates),$(su.history.lasts),$(su.history.finals),$(su.history.firsts),$(su.history.yfinals),$(su.history.lowests),$(su.history.highests),$(su.history.volumes))
    # @js_ su.win historyTable($(map(b->b.time , bars)),$(map(b->b.close , bars)),$(su.history.finals),$(su.history.firsts),$(su.history.yfinals),$(su.history.lowests),$(su.history.highests),$(su.history.volumes))
    
    hs = reverse(su.history)
    # @js_ su.win plotHistory($(hs.dates),$(hs.adj_firsts),$(hs.adj_lasts),$(hs.adj_highests),$(hs.adj_lowests),$(hs.volumes))
    
    zlma = Main.getZlemaRaw("$(su.name)")
    zlma2 = Main.getZlemaMedRaw("$(su.name)")
    zlma3 = Main.getZlemaLongRaw("$(su.name)")
    # chand1 = Main.getChandelierRaw("$(su.name)")
    # chand2 = Main.getChandelierRaw("$(su.name)",false)
    supert = Main.getSuperTrendRaw("$(su.name)")

    
    

    # if isnothing(zlma) || isnothing(chand1) || isnothing(chand2) || isnothing(supert) 
    if isnothing(zlma)   || isnothing(supert) 
        @js_ su.win plotHistory($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)),$(map(b->b.open , bars)),$(map(b->b.close , bars)),$(map(b->b.high , bars)),$(map(b->b.low , bars)),$(map(b->b.volume , bars)))
    else
        length(zlma) > barCount && begin
            zlma = zlma[end-barCount+1:end]
            zlma2 = zlma2[end-barCount+1:end]
            zlma3 = zlma3[end-barCount+1:end]
            # chand1 = [chand1[1][end-barCount+1:end],chand1[2][end-barCount+1:end]]
            # chand2 = [chand2[1][end-barCount+1:end], chand2[2][end-barCount+1:end] ]
            supert = [supert[1][end-barCount+1:end] , supert[2][end-barCount+1:end]  ]
        end


        # @js_ su.win plotHistory2($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)),$(map(b->b.open , bars)),$(map(b->b.close , bars)),$(map(b->b.high , bars)),$(map(b->b.low , bars)),$(map(b->b.volume , bars)), $(zlma), $(zlma2), $(zlma3) ,$( chand1[2] ),$( chand1[1] ),$( chand2[2] ),$( chand2[1] ), $( supert[1] ), $( supert[2] ),"myDiv5",800,true )
        @js_ su.win plotHistory2($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)),$(map(b->b.open , bars)),$(map(b->b.close , bars)),$(map(b->b.high , bars)),$(map(b->b.low , bars)),$(map(b->b.volume , bars)), $(zlma), $(zlma2), $(zlma3) , $( supert[1] ), $( supert[2] ),"myDiv5",800,true )
    end

    chalkin = Main.getChalkinRaw("$(su.name)")
    !isnothing(chalkin) && begin
        length(chalkin) > barCount && begin
            chalkin = chalkin[end-barCount+1:end]
        end
        @js_ su.win plotOneLine($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(chalkin), $("myDiv5-chalkin"),$("Daily Chalkin") )
    end

    weis = Main.getWeisRaw("$(su.name)")
    !isnothing(weis) && begin
        length(weis[1]) > barCount && begin
            weis[1] = weis[1][end-barCount+1:end]
            weis[2] = weis[2][end-barCount+1:end]
            weis[3] = weis[3][end-barCount+1:end]
        end
        @js_ su.win plotWeiz($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(weis[1]),$(weis[2]), $("myDiv6-weis"),$("Daily Weis Wave") )
    end


    hawk = Main.getHawkRaw("$(su.name)")
    !isnothing(hawk) && begin
        length(hawk[1]) > barCount && begin
            hawk[1] = hawk[1][end-barCount+1:end]
            hawk[2] = hawk[2][end-barCount+1:end] 
        end
        
        greenVol = []
        redVol = []
        whiteVol = []

        for i in 1:length(hawk[1])
            if hawk[1][i] == 1
                push!(greenVol,bars[i].volume)
                push!(redVol,0)
                push!(whiteVol,0)
            elseif hawk[1][i] == -1
                push!(greenVol,0)
                push!(redVol,bars[i].volume)
                push!(whiteVol,0)
            elseif hawk[1][i] == 0
                push!(greenVol,0)
                push!(redVol,0)
                push!(whiteVol,bars[i].volume)
            end
        end

        @js_ su.win plotHawkeye($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(greenVol),$(redVol),$(whiteVol), $("myDiv6-hawk"),$("Daily Hawkeye") )
    end

    
    


    obv = Main.getAdxRaw("$(su.name)")
    !isnothing(obv) && begin
        length(obv) > barCount && begin
            obv = obv[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(obv),$(map(a->30.0,obv)), $("myDiv5-ADX"),$("Daily ADX") )
    end

    obv = Main.getObvRaw("$(su.name)")
    !isnothing(obv) && begin
        length(obv) > barCount && begin
            obv = obv[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(obv),$(map(a->30.0,obv)), $("myDiv5-OBV"),$("Daily On-Balance") )
    end
    

    accDist = Main.getAccDistRaw("$(su.name)")
    !isnothing(accDist) && begin
        length(accDist) > barCount && begin
        accDist = accDist[end-barCount+1:end]
        end
        @js_ su.win plotOneLine($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(accDist), $("myDiv5-AccDist"),$("Daily Accumulatin / Distribution") )
    end
    


    atrd = Main.getAtrRaw("$(su.name)")
    !isnothing(atrd) && begin
        length(atrd) > barCount && begin
            atrd = atrd[end-barCount+1:end]
        end
        @js_ su.win plotOneLine($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(atrd), $("myDiv5-ATC"),$("Daily Average True Index") )
    end



    scff = Main.getSchaffRaw("$(su.name)")
    !isnothing(scff) && begin
        length(scff) > barCount && begin
            scff = scff[end-barCount+1:end]
        end
        @js_ su.win plotOneLine($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(scff), $("myDiv5-SCFF"),$("Daily Schaff Indicator") )
    end


    # roc = Main.getRoCVRaw("$(su.name)")
    # !isnothing(roc) && begin
    #     length(roc) > barCount && begin
    #         roc = roc[end-barCount+1:end]
    #     end
    #     @js_ su.win plotOneLine($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(roc), $("myDiv5-ROV"),$("Daily Return of V") )
    # end

    

    iii = Main.getIIIRaw("$(su.name)")
    !isnothing(iii) && begin
        length(iii) > barCount && begin
        iii = iii[end-barCount+1:end]
        end
        @js_ su.win plotOneLine($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(iii), $("myDiv5-III"),$("Daily Intra Intense") )
    end
    

    cci = Main.getCCIRaw("$(su.name)")
    !isnothing(cci) && begin
        length(cci) > barCount && begin
        cci = cci[end-barCount+1:end]
        end
        @js_ su.win plotOneLine($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(cci), $("myDiv5-CCI"),$("Daily CCI") )
    end
    
    
    


    didi = Main.getDiDIRaw("$(su.name)")
    !isnothing(didi) && begin
        length(didi[1]) > barCount && begin
        didi[1] = (didi[1])[end-barCount+1:end]
        didi[2] = (didi[2])[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(didi[2]),$(didi[1]), $("myDiv5-DIDI"),$("Daily DiDi") )
    end

    rvi = Main.getRVIRaw("$(su.name)")
    !isnothing(rvi) && begin
        length(rvi[1]) > barCount && begin
            rvi[1] = (rvi[1])[end-barCount+1:end]
            rvi[2] = (rvi[2])[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(rvi[1]),$(rvi[2]), $("myDiv5-RVI"),$("Daily Relative Vigor Index") )
    end

    kst = Main.getKSTRaw("$(su.name)")
    !isnothing(kst) && begin
        length(kst[1]) > barCount && begin
        kst[1] = (kst[1])[end-barCount+1:end]
        kst[2] = (kst[2])[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(kst[1]),$(kst[2]), $("myDiv5-ROV"),$("Daily Know Sure Thing") )
    end
    

   

    kov = Main.getKlingerRaw("$(su.name)")
    !isnothing(kov) && begin
        length(kov[1]) > barCount && begin
        kov[1] = (kov[1])[end-barCount+1:end]
        kov[2] = (kov[2])[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(kov[1]),$(kov[2]), $("myDiv5-KOV"),$("Daily Klinger") )
    end


    stch = Main.getStochasticRaw("$(su.name)")
    !isnothing(stch) && begin
        length(stch[1]) > barCount && begin
        stch[1] = (stch[1])[end-barCount+1:end]
        stch[2] = (stch[2])[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(stch[1]),$(stch[2]), $("myDiv5-STCH"),$("Daily Stochastic") )
    end

    
   

    frc = Main.getForceRaw("$(su.name)")
    !isnothing(frc) && begin
        length(frc) > barCount && begin
            frc = frc[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(frc),$(map(a->0.0,frc)), $("myDiv5-FRC"),$("Daily Force Index") )
    end
    

    

    rsi = Main.getRsiRaw(su.name)
    !isnothing(rsi) && begin
        if length(rsi) > barCount
            strt = length(rsi) - barCount +1
            rsi = rsi[strt:end] 
            
        end 
        @js_ su.win drawRsiName($(map(b->Date(b.time) , bars)), $(rsi) , "myDiv6-rsi")
         
        
        # @js_ su.win drawRsiName($(bars.time), $(rsi) , "myDiv6-rsi")

    end
    
    macd = Main.getRawMacd(su.name)
    !isnothing(macd) && begin
        l1 = length(macd[1])
        if l1 > barCount
            l1 -= barCount
            l1 += 1
            macd[1] = macd[1][l1:end]
            macd[2] = macd[2][l1:end]
            macd[3] = macd[3][l1:end]
        end
        @js_ su.win drawMacdName($(map(b->Date(b.time) , bars)), $(macd[1]) ,$(macd[2]) ,$(macd[3]) , "myDiv6-macd")
    end

    Main.loadMinutesData(su.name)
    bars = Main.boxMap[su.name].oneMin.bars
    barCount = 300
    currentDt = Date(makeDateDahsed(su.dahsedDate))
    if isnothing(bars)
        @warn "bars is nothing"
        return
    end


    zlma = Main.getZlemaRaw("$(su.name)",60*1000)
    zlma2 = Main.getZlemaMedRaw("$(su.name)",60*1000)
    zlma3 = Main.getZlemaLongRaw("$(su.name)",60*1000)
    # chand1 = Main.getChandelierRaw("$(su.name)",true,60*1000)
    # chand2 = Main.getChandelierRaw("$(su.name)",false,60*1000)
    supert = Main.getSuperTrendRaw("$(su.name)",60*1000)
 

    # if ! (isnothing(zlma) || isnothing(chand1) || isnothing(chand2) || isnothing(supert) )
    if ! (isnothing(zlma) ||   isnothing(supert) )
        series = Main.boxMap["$(su.name)"].oneMin
        indx =  Main.getIndexByPeriod(series,DateTime(currentDt,Time(8,0,0)),DateTime(currentDt,Time(13,0,0)))
        length(indx) > 0 && begin
            zlma = zlma[indx]
            zlma2 = zlma2[indx]
            zlma3 = zlma3[indx]
            # chand1 = [chand1[1][indx],chand1[2][indx]]
            # chand2 = [chand2[1][indx], chand2[2][indx] ]
            supert = [supert[1][indx] , supert[2][indx]  ]
            times = map(bar -> Time(bar.time), bars[indx])
            # @js_ su.win plotHistory2($(times),$(map(b->b.open , bars[indx])),$(map(b->b.close , bars[indx])),$(map(b->b.high , bars[indx])),$(map(b->b.low , bars[indx])),$(map(b->b.volume , bars[indx])), $(zlma), $(zlma2), $(zlma3),$( chand1[2] ),$( chand1[1] ),$( chand2[2] ),$( chand2[1] ), $( supert[1] ), $( supert[2] ),"myDiv7-candle",400,false )
            @js_ su.win plotHistory2($(times),$(map(b->b.open , bars[indx])),$(map(b->b.close , bars[indx])),$(map(b->b.high , bars[indx])),$(map(b->b.low , bars[indx])),$(map(b->b.volume , bars[indx])), $(zlma), $(zlma2), $(zlma3), $( supert[1] ), $( supert[2] ),"myDiv7-candle",400,false )
        end 
    end

    weis = Main.getWeisRaw("$(su.name)",60*1000)
    !isnothing(weis) && begin
       
        theTime = []
        greenVol = []
        redVol = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(greenVol,weis[1][i])
                push!(redVol,weis[2][i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotWeiz2( $(theTime), $(greenVol), $(redVol) , "myDiv7-weis" ,"One-Minute Weis wave ")
        end 
     end


    hawk = Main.getHawkRaw("$(su.name)",60*1000)
    !isnothing(hawk) && begin
         
        theTime = []
        greenVol = []
        redVol = []
        whiteVol = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                if hawk[1][i] == 1
                    push!(greenVol,bar.volume)
                    push!(redVol,0)
                    push!(whiteVol,0)
                elseif hawk[1][i] == -1
                    push!(greenVol,0)
                    push!(redVol,bar.volume)
                    push!(whiteVol,0)
                elseif hawk[1][i] == 0
                    push!(greenVol,0)
                    push!(redVol,0)
                    push!(whiteVol,bar.volume)
                end
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotHawkeye2($(theTime), $(greenVol),$(redVol),$(whiteVol), $("myDiv7-hawk"),$("One-Minute Hawkeye") )
        end 
        
    end

    



    rsi = Main.getRsiRaw(su.name,60*1000)
    !isnothing(rsi) && begin
        theTime = []
        theRsi = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRsi,rsi[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win drawRsiName( $(theTime), $(theRsi) , "myDiv7-rsi")
        end 
    end


    adx = Main.getAdxRaw(su.name,60*1000)
    !isnothing(adx) && begin
        theTime = []
        theAdx = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theAdx,adx[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theAdx), $(map(a->40,theAdx)) , "myDiv7-adx" ,"One-Minute ADX ")
        end 
    end





    frc = Main.getForceRaw(su.name,60*1000)
    !isnothing(frc) && begin
        theTime = []
        theFrc = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theFrc,frc[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theFrc), $(map(a->0,theFrc)) , "myDiv7-FRC" ,"One-Minute Force Index ")
        end 
    end


    

    chkin = Main.getChalkinRaw(su.name,60*1000)
    !isnothing(chkin) && begin
        theTime = []
        thechkin = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(thechkin,chkin[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(thechkin) , "myDiv7-chalkin" ,"One-Minute Chalkin macd ")
        end 
    end



    obv = Main.getObvRaw(su.name,60*1000)
    !isnothing(obv) && begin
        theTime = []
        theobv = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theobv,obv[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theobv) , "myDiv7-obv" ,"One-Minute On-Balance ")
        end 
    end


    scff = Main.getSchaffRaw(su.name,60*1000)
    !isnothing(scff) && begin
        theTime = []
        theobv = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theobv,scff[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theobv) , "myDiv7-SCFF" ,"One-Minute Schaff ")
        end 
    end


    iii = Main.getIIIRaw(su.name,60*1000)
    !isnothing(iii) && begin
        theTime = []
        theobv = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theobv,iii[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theobv) , "myDiv7-III" ,"One-Minute Intra Intense ")
        end 
    end

    


    cci = Main.getCCIRaw(su.name,60*1000)
    !isnothing(cci) && begin
        theTime = []
        theobv = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theobv,cci[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theobv) , "myDiv7-CCI" ,"One-Minute CCI ")
        end 
    end

    

    
    # roc = Main.getRoCVRaw(su.name,60*1000)
    # !isnothing(roc) && begin
    #     theTime = []
    #     theobv = []
    #     for i in 1:length(bars)
    #         bar = bars[i]
    #         if Date(bar.time) == currentDt
    #             push!(theTime,bar.time)
    #             push!(theobv,roc[i])
    #         end

    #     end
    #     length(theTime) > 0 && begin
    #         @js_ su.win plotOneLine2( $(theTime), $(roc) , "myDiv7-ROV" ,"One-Minute Return of V ")
    #     end 
    # end


        
    didi = Main.getDiDIRaw(su.name,60*1000)
    !isnothing(didi) && begin
        theTime = []
        theFrc = []
        theFrc2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theFrc,(didi[1])[i])
                push!(theFrc2,(didi[2])[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theFrc2), $(theFrc) , "myDiv7-DIDI" ,"One-Minute DiDi ")
        end 
    end


    rvi = Main.getRVIRaw(su.name,60*1000)
    !isnothing(rvi) && begin
        theTime = []
        theRvi = []
        theRvi2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRvi,(rvi[1])[i] )
                push!(theRvi2,(rvi[2])[i] )
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theRvi), $(theRvi2) , "myDiv7-RVI" ,"One-Minute Relative Vigor Index ")
        end 
    end



    kst = Main.getKSTRaw(su.name,60*1000)
    !isnothing(kst) && begin
        theTime = []
        theRvi = []
        theRvi2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRvi,(kst[1])[i] )
                push!(theRvi2,(kst[2])[i] )
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theRvi), $(theRvi2) , "myDiv7-ROV" ,"One-Minute Know Sure Thing ")
        end 
    end

    

    kov = Main.getKlingerRaw(su.name,60*1000)
    !isnothing(kov) && begin
        theTime = []
        theRvi = []
        theRvi2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRvi,(kov[1])[i] )
                push!(theRvi2,(kov[2])[i] )
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theRvi), $(theRvi2) , "myDiv7-KOV" ,"One-Minute Klinger ")
        end 
    end

    

    stch = Main.getStochasticRaw(su.name,60*1000)
    !isnothing(stch) && begin
        theTime = []
        theRvi = []
        theRvi2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRvi,(stch[1])[i] )
                push!(theRvi2,(stch[2])[i] )
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theRvi), $(theRvi2) , "myDiv7-STCH" ,"One-Minute Stochastic ")
        end 
    end


    


    accDist = Main.getAccDistRaw(su.name,60*1000)
    !isnothing(obv) && begin
        theTime = []
        theaccDist = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theaccDist,accDist[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theaccDist) , "myDiv7-AccDist" ,"One-Minute Acc Dist ")
        end 
    end

    

    


    atr = Main.getAtrRaw(su.name,60*1000)
    !isnothing(atr) && begin
        theTime = []
        theAtr = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theAtr,atr[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theAtr) , "myDiv7-atr" ,"One-Minute ATR ")
        end 
    end

    

    
     
    
    macd = Main.getRawMacd(su.name,60*1000)
    !isnothing(macd) && begin
        # if length(macd[1]) > barCount
        #     strt = length(macd[1]) - barCount +1
        #     amacd = macd[1][strt:end]
        #     bmacd = macd[2][strt:end]
        #     cmacd = macd[3][strt:end] 
        #     @js_ su.win drawMacdName($(map(b-> b.time  , bars[strt:end])), $(amacd) ,$(bmacd) ,$(cmacd) , "myDiv7-macd")
        # else 
        #     @js_ su.win drawMacdName($(map(b-> b.time  , bars)), $(macd[1]) ,$(macd[2]) ,$(macd[3]) , "myDiv7-macd")
        # end
        
        theTime = []
        theAmac = []
        theBmac = []
        theCmac = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt 
                push!(theTime,bar.time)
                push!(theAmac,macd[1][i] )
                push!(theBmac,macd[2][i] )
                push!(theCmac,macd[3][i] )
            end
        end

        length(theTime) > 1 && begin
            @js_ su.win drawMacdName($(theTime), $(theAmac) ,$(theBmac) ,$(theCmac) , "myDiv7-macd")
        end
    end


    bars = Main.boxMap[su.name].fiveMin.bars
    
    if isnothing(bars)
        @warn "bars is nothing"
        return
    end


    zlma = Main.getZlemaRaw("$(su.name)",60*1000*5)
    zlma2 = Main.getZlemaMedRaw("$(su.name)",60*1000*5)
    zlma3 = Main.getZlemaLongRaw("$(su.name)",60*1000*5)
    # chand1 = Main.getChandelierRaw("$(su.name)",true,60*1000*5)
    # chand2 = Main.getChandelierRaw("$(su.name)",false,60*1000*5)
    supert = Main.getSuperTrendRaw("$(su.name)",60*1000*5)
 

    # if ! (isnothing(zlma) || isnothing(chand1) || isnothing(chand2) || isnothing(supert) )
    if ! (isnothing(zlma) ||   isnothing(supert) )
        series = Main.boxMap["$(su.name)"].fiveMin
        indx =  Main.getIndexByPeriod(series,DateTime(currentDt,Time(8,0,0)),DateTime(currentDt,Time(13,0,0)))
        length(indx) > 0 && begin
            zlma = zlma[indx]
            zlma2 = zlma2[indx]
            zlma3 = zlma3[indx]
            # chand1 = [chand1[1][indx],chand1[2][indx]]
            # chand2 = [chand2[1][indx], chand2[2][indx] ]
            supert = [supert[1][indx] , supert[2][indx]  ]
            times = map(bar -> Time(bar.time), bars[indx])
            # @js_ su.win plotHistory2($(times),$(map(b->b.open , bars[indx])),$(map(b->b.close , bars[indx])),$(map(b->b.high , bars[indx])),$(map(b->b.low , bars[indx])),$(map(b->b.volume , bars[indx])), $(zlma), $(zlma2), $(zlma3) ,$( chand1[2] ),$( chand1[1] ),$( chand2[2] ),$( chand2[1] ), $( supert[1] ), $( supert[2] ),"myDiv8-candle",400,false )
            @js_ su.win plotHistory2($(times),$(map(b->b.open , bars[indx])),$(map(b->b.close , bars[indx])),$(map(b->b.high , bars[indx])),$(map(b->b.low , bars[indx])),$(map(b->b.volume , bars[indx])), $(zlma), $(zlma2), $(zlma3) , $( supert[1] ), $( supert[2] ),"myDiv8-candle",400,false )
        end 
    end


    weis = Main.getWeisRaw("$(su.name)",60*1000*5)
    !isnothing(weis) && begin
       
        theTime = []
        greenVol = []
        redVol = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(greenVol,weis[1][i])
                push!(redVol,weis[2][i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotWeiz2( $(theTime), $(greenVol), $(redVol) , "myDiv8-weis" ,"Five-Minute Weis wave ")
        end 
     end


    hawk = Main.getHawkRaw("$(su.name)",60*1000*5)
    !isnothing(hawk) && begin
         
        theTime = []
        greenVol = []
        redVol = []
        whiteVol = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                if hawk[1][i] == 1
                    push!(greenVol,bar.volume)
                    push!(redVol,0)
                    push!(whiteVol,0)
                elseif hawk[1][i] == -1
                    push!(greenVol,0)
                    push!(redVol,bar.volume)
                    push!(whiteVol,0)
                elseif hawk[1][i] == 0
                    push!(greenVol,0)
                    push!(redVol,0)
                    push!(whiteVol,bar.volume)
                end
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotHawkeye2($(theTime), $(greenVol),$(redVol),$(whiteVol), $("myDiv8-hawk"),$("Five-Minute Hawkeye") )
        end 
        
    end



    rsi = Main.getRsiRaw(su.name,60*1000*5)
    !isnothing(rsi) && begin
        # if length(rsi) > barCount
        #     strt = length(rsi) - barCount +1
        #     rsi = rsi[strt:end]
        #     @js_ su.win drawRsiName($(map(b-> b.time  , bars[strt:end])), $(rsi) , "myDiv8-rsi")
         
        # else
        #     @js_ su.win drawRsiName($(map(b-> b.time  , bars)), $(rsi) , "myDiv8-rsi")
         
        # end  

        theTime = []
        theRsi = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRsi,rsi[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win drawRsiName( $(theTime), $(theRsi) , "myDiv8-rsi")
        end
    end
     
    obv = Main.getObvRaw(su.name,60*1000*5)
    !isnothing(obv) && begin
        theTime = []
        theobv = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theobv,obv[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theobv) , "myDiv8-obv" ,"Five-Minute On-Balance ")
        end 
    end


    accDist = Main.getAccDistRaw(su.name,60*1000*5)
    !isnothing(obv) && begin
        theTime = []
        theaccDist = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theaccDist,accDist[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theaccDist) , "myDiv8-AccDist" ,"Five-Minute Acc Dist ")
        end 
    end




    adx = Main.getAdxRaw(su.name,60*1000*5)
    !isnothing(adx) && begin
        theTime = []
        theAdx = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theAdx,adx[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theAdx), $(map(a->30,theAdx)) , "myDiv8-adx" ,"Five-Minute ADX ")
        end 
    end


    frc = Main.getForceRaw(su.name,60*1000*5)
    !isnothing(adx) && begin
        theTime = []
        theFrc = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theFrc,frc[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theFrc), $(map(a->0,theFrc)) , "myDiv8-FRC" ,"Five-Minute Force Index ")
        end 
    end


    

    chkin = Main.getChalkinRaw(su.name,60*1000*5)
    !isnothing(chkin) && begin
        theTime = []
        thechkin = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(thechkin,chkin[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(thechkin) , "myDiv8-chalkin" ,"Five-Minute Chalkin macd ")
        end 
    end


    atr = Main.getAtrRaw(su.name,60*1000*5)
    !isnothing(atr) && begin
        theTime = []
        theAtr = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theAtr,atr[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theAtr) , "myDiv8-atr" ,"Five-Minute ATR ")
        end 
    end


    

    scff = Main.getSchaffRaw(su.name,60*1000*5)
    !isnothing(scff) && begin
        theTime = []
        theAtr = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theAtr,scff[i])
            end 
        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theAtr) , "myDiv8-SCFF" ,"Five-Minute Schaff ")
        end 
    end

    iii = Main.getIIIRaw(su.name,60*1000*5)
    !isnothing(iii) && begin
        theTime = []
        theAtr = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theAtr,iii[i])
            end 
        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theAtr) , "myDiv8-III" ,"Five-Minute Intra Intense ")
        end 
    end


    cci = Main.getCCIRaw(su.name,60*1000*5)
    !isnothing(cci) && begin
        theTime = []
        theAtr = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theAtr,cci[i])
            end 
        end
        length(theTime) > 0 && begin
            @js_ su.win plotOneLine2( $(theTime), $(theAtr) , "myDiv8-CCI" ,"Five-Minute CCI ")
        end 
    end
    

    

    # roc = Main.getRoCVRaw(su.name,60*1000*5)
    # !isnothing(roc) && begin
    #     theTime = []
    #     theAtr = []
    #     for i in 1:length(bars)
    #         bar = bars[i]
    #         if Date(bar.time) == currentDt
    #             push!(theTime,bar.time)
    #             push!(theAtr,roc[i])
    #         end 
    #     end
    #     length(theTime) > 0 && begin
    #         @js_ su.win plotOneLine2( $(theTime), $(theAtr) , "myDiv8-ROC" ,"Five-Minute Return of V ")
    #     end 
    # end

    
    rvi = Main.getRVIRaw(su.name,60*1000*5)
    !isnothing(rvi) && begin
        theTime = []
        theRvi = []
        theRvi2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRvi,(rvi[1])[i])
                push!(theRvi2,(rvi[2])[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theRvi), $(theRvi2) , "myDiv8-RVI" ,"Five-Minute Relative Vigor Index ")
        end 
    end
    
    
    kst = Main.getKSTRaw(su.name,60*1000*5)
    !isnothing(kst) && begin
        theTime = []
        theRvi = []
        theRvi2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRvi,(kst[1])[i])
                push!(theRvi2,(kst[2])[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theRvi), $(theRvi2) , "myDiv8-ROV" ,"Five-Minute Know Sure Thing ")
        end 
    end
    




    didi = Main.getDiDIRaw(su.name,60*1000*5)
    !isnothing(rvi) && begin
        theTime = []
        theRvi = []
        theRvi2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRvi,(didi[1])[i])
                push!(theRvi2,(didi[2])[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theRvi2), $(theRvi) , "myDiv8-DIDI" ,"Five-Minute DiDi ")
        end 
    end
    
    

    kov = Main.getKlingerRaw(su.name,60*1000*5)
    !isnothing(kov) && begin
        theTime = []
        theRvi = []
        theRvi2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRvi,(kov[1])[i])
                push!(theRvi2,(kov[2])[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theRvi), $(theRvi2) , "myDiv8-KOV" ,"Five-Minute Klinger ")
        end 
    end
    

    stch = Main.getStochasticRaw(su.name,60*1000*5)
    !isnothing(stch) && begin
        theTime = []
        theRvi = []
        theRvi2 = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theRvi,(stch[1])[i])
                push!(theRvi2,(stch[2])[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theRvi), $(theRvi2) , "myDiv8-STCH" ,"Five-Minute Stochastic ")
        end 
    end
    



    
    macd = Main.getRawMacd(su.name,60*1000*5)
    !isnothing(macd) && begin 
        theTime = []
        theAmac = []
        theBmac = []
        theCmac = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt 
                push!(theTime,bar.time)
                push!(theAmac,macd[1][i] )
                push!(theBmac,macd[2][i] )
                push!(theCmac,macd[3][i] )
            end
        end

        length(theTime) > 1 && begin
            @js_ su.win drawMacdName($(theTime), $(theAmac) ,$(theBmac) ,$(theCmac) , "myDiv8-macd")
        end 
    end
    
    el1 = """ <td class="tdElem cccc"></td> """
    mainEl = """
        <tr>
        <td>nnnn</td>
        llll
        </tr>
        """

    sr = Main.boxMap[su.name].fiveMin
    indx5 = Main.getIndexByPeriod(sr,DateTime(currentDt,Time(8,0,0)),DateTime(currentDt,Time(13,0,0)))
    theGird = ""
    if !isnothing(indx5) && length(indx5) > 0
        bars = Main.boxMap[su.name].fiveMin.bars



        stch = Main.getZlemaRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            diff1 = bars[i-1].close - stch[i-1]
            diff0 = bars[i].close - stch[i]
            if stch[i] < bars[i].close
                #green
                if abs(diff0) >= abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgG")
                else 
                    resEl *= replace(el1,"cccc"=>"tdBgLG")
                end
            else
                #red
                if abs(diff0) >= abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgR")
                else 
                    resEl *= replace(el1,"cccc"=>"tdBgLR")
                end
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"ZLM")
        theGird *= m1



        stch = Main.getSuperTrendRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            if stch[2][i] == 1
                #green
                resEl *= replace(el1,"cccc"=>"tdBgG")
            else
                #red
                resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"SUP")
        theGird *= m1



        stch = Main.getStochasticRaw(su.name,60*1000*5)
        
        resEl = ""
        for i in indx5
            diff1 = stch[1][i-1] - stch[2][i-1] 
            diff0 = stch[1][i] - stch[2][i] 
            if stch[1][i] >= stch[2][i]
                #green
                if abs(diff0) > abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgG")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLG")
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgR")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLR")
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"STK")
        theGird *= m1
        

        stch = Main.getRVIRaw(su.name,60*1000*5)
        resEl = ""
        for i in indx5
            diff1 = stch[1][i-1] - stch[2][i-1] 
            diff0 = stch[1][i] - stch[2][i] 
            if stch[1][i] >= stch[2][i]
                #green
                if abs(diff0) >= abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgG")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLG")
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgR")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLR")
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"VGR")
        theGird *= m1

        
        

        stch = Main.getSchaffRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            if stch[i] >= 50
                #green
                if stch[i] > 80
                    resEl *= replace(el1,"cccc"=>"tdBgG")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLG")
                end
                
            else
                #red
                if stch[i] <30 
                    resEl *= replace(el1,"cccc"=>"tdBgR")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLR")
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"SHF")
        theGird *= m1




        stch = Main.getDiDIRaw(su.name,60*1000*5)
        resEl = ""
        for i in indx5
            diff1  = stch[2][i-1] - stch[1][i-1]
            diff0  = stch[2][i] - stch[1][i]
            if stch[1][i] < stch[2][i]
                #green
                if abs(diff0) >= abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgG")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLG")
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgR")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLR")
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"DDi")
        theGird *= m1

        

        stch = Main.getKlingerRaw(su.name,60*1000*5)
        resEl = ""
        for i in indx5
            diff1 = stch[1][i-1] - stch[2][i-1] 
            diff0 = stch[1][i] - stch[2][i] 
            if stch[1][i] >= stch[2][i]
                #green
                if abs(diff0) > abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgG")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLG")
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgR")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLR")
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"KLG")
        theGird *= m1

        
        

        stch = Main.getRawMacd(su.name,60*1000*5)
        
        resEl = ""
        for i in indx5
            if stch[1][i] >= stch[2][i]
                #green
                if stch[3][i] >= abs(stch[3][i-1])
                    resEl *= replace(el1,"cccc"=>"tdBgG")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLG")
                end 
                
            else
                #red
                if abs(stch[3][i]) >= abs(stch[3][i-1])
                    resEl *= replace(el1,"cccc"=>"tdBgR")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLR")
                end 
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"MAC")
        theGird *= m1
        



        stch = Main.getHawkRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            if stch[1][i] == 1
                #green
                resEl *= replace(el1,"cccc"=>"tdBgG")
            elseif stch[1][i] == 0 
                #red
                resEl *= replace(el1,"cccc"=>"tdBgN")
            else    
                resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"HWK")
        theGird *= m1

        
        


        stch = Main.getWeisRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            if stch[3][i] == 1
                #green
                resEl *= replace(el1,"cccc"=>"tdBgG")
            else
                #red
                resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"WIS")
        theGird *= m1



        
        stch = Main.getForceRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            if stch[i] >= 0
                #green
                resEl *= replace(el1,"cccc"=>"tdBgG")
            else
                #red
                resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"FRC")
        theGird *= m1




        stch = Main.getChalkinRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            if stch[i] >= 0
                #green
                resEl *= replace(el1,"cccc"=>"tdBgG")
            else
                #red
                resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"CHK")
        theGird *= m1



        stch = Main.getRsiRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            if stch[i] >= 50
                #green
                if stch[i] > 60
                    resEl *= replace(el1,"cccc"=>"tdBgG")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLG")
                end
                
            else
                #red
                if stch[i] <40
                    resEl *= replace(el1,"cccc"=>"tdBgR")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLR")
                end
                
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"RSI")
        theGird *= m1
        



        stch = Main.getCCIRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            if stch[i] >= 90
                #green
                resEl *= replace(el1,"cccc"=>"tdBgG")
            else
                #red
                resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"CCI")
        theGird *= m1


        stch = Main.getObvRaw(su.name,60*1000*5) 
        resEl = ""
        for i in indx5
            if stch[i] >= 0
                #green
                resEl *= replace(el1,"cccc"=>"tdBgG")
            else
                #red
                resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"OBV")
        theGird *= m1




        stch = Main.getKSTRaw(su.name,60*1000*5)
        resEl = ""
        for i in indx5
            diff1 = stch[1][i-1] - stch[2][i-1] 
            diff0 = stch[1][i] - stch[2][i] 
            if stch[1][i] >= stch[2][i]
                #green
                if abs(diff0) > abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgG")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLG")
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1)
                    resEl *= replace(el1,"cccc"=>"tdBgR")
                else
                    resEl *= replace(el1,"cccc"=>"tdBgLR")
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        m1 = replace(mainEl,"llll"=> resEl)
        m1 = replace(m1,"nnnn"=>"KST")
        theGird *= m1





        @js_ su.win inGrid($(theGird))
    end


   
end
function loadDet(su::StatUI)
        dt = TransactionFetch.loadNemadtoDataFrame(su.name,makeDateDahsed(su.dahsedDate))
         


        nrow(dt) == 0 && return
         times=[]
         prices=[]
         markers=[]
        gdp = groupby(dt,:time)
        for d in gdp
            volume = sum(d.volume)
            num = nrow(d)
            push!(times,"$(d.time[1])")
            push!(prices,d.price[end])
            push!(markers,volume/num)
        end 
       
         @js_ su.win detLoading($(times),$(prices),$(markers),$(sum(dt.volume)),$(nrow(dt)),$(su.infoTable.yfinal[1]))
end
function defineHandlers(su::StatUI)

    handle(su.win,"reNewLoad") do (name,dt)
        @async  initHistoryUI("$(name)","$(dt)")
    end

    handle(su.win,"loadNemad") do (name)
        @async  initHistoryUI("$(name)",makeDate_UnDashed(su.dahsedDate))
    end

    
    handle(su.win,"devel") do args...
        devTools(su)
    end
    
    handle(su.win,"loadByPeriod") do num
        generateSimplePlot(su,num)
    end
    handle(su.win,"loaded") do args...
        @js_ su.win updateFirstData($(su.infoTable.yfinal[1]), $(su.infoTable.first[1]), $(su.infoTable.minPrice[1]), $(su.infoTable.maxPrice[1]))
        @js_ su.win fillTitle($(su.name), $(makeDateDahsed(su.dahsedDate)), $(su.timeLs), $(su.rnemad.fullname), $(su.rnemad.group), $(su.rnemad.category))
        generateSimplePlot(su,10)
        @js_ su.win changeBackColor()
        loadDet(su)
    end
    handle(su.win,"timeChanged") do (h,m,s) 
        y = h * 3600+m*60+s
        while !haskey(su.completedQu,y)
            y -= 1
        end
        df = su.completedQu[y] 
        for (i,d) in enumerate( eachrow(df))
            number = d.number
            nomBuy = d.numBuy
            volBuy = d.volBuy
            pBuy = d.priceBuy

            nomSell = d.numSell
            volSell = d.volSell
            pSell = d.priceSell
            
            @js_ su.win updateQu($number,$nomBuy,$volBuy,$pBuy, $nomSell, $volSell, $pSell)
        end 

        tm = Time(h,m,s)
        pll = filter(r->r.time<=tm,su.priceTable)
        spll = nrow(pll)
        if(spll>0)
            final = pll.final[spll]
            last = pll.last[spll]
            time = pll.time[spll]
            total = pll.numTrans[spll]
            volu = pll.volume[spll]
            low = minimum(pll.last)
            high = maximum(pll.last)
            @js_ su.win updatePrice($time,$final,$last,$total,$volu,$low,$high)
        else
            @js_ su.win updatePrice(0,0,0,0,0,0,0)
        end
    end
 
end

function devTools(su::StatUI)
    tools(su.win)
end

 

function initHistoryUI(shortname::String, dtMinusDash::String,timeList = [])
    # global win,name,dahsedDate
    d= Dict()
    d["fullscreen"] = true
    w = Window(d)
    # title(w,shortname)
    su = StatUI(name=shortname, dahsedDate=dtMinusDash, win = w)
    if(length(timeList)>0)
        append!(su.timeLs,timeList)
    end
    su.rnemad = returnNemad(shortname)

    prepareData(su)
    
    defineHandlers(su) 
     
    
    loadFiles(su)
    push!(my_windows,su)
    return su
    # tools(win)
end

function loadFiles(su::StatUI)
    loadjs!(su.win,"https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js")
    loadjs!(su.win,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/js/bootstrap.min.js")
    loadjs!(su.win,"https://cdn.plot.ly/plotly-2.12.1.min.js")
    
    loadcss!(su.win,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/css/bootstrap.min.css") 
    body!(su.win,read("/Users/ghaemifard/Code/julia/test0/test.html",String))
end

end