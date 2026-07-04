module RunningUI

using Blink
using DataFrames
include("QuHistoryDetails.jl")
include("Utils.jl")
include("HistoryTrans.jl")
include("BlinkUI.jl")
using .QuHistory
using .StockHistory
import .MyUI
include("QuDetails.jl")
using .QuDetails
include("DetailedTransactions.jl")
import .TransactionFetch
using Dates
include("MofidTrade.jl")
import .Mofid

Base.@kwdef mutable struct OnlineStatUI
    name::String 
    win
   
    history::DataFrame = DataFrame()
    running = false
    rnemad = nothing
end

buyPrice = 5_200_000

const my_windows = []
 
function prepareData(su::OnlineStatUI)
    try
        hs = loadHistory(su.name)
        sz = nrow(hs)
        if(sz>365)
            hs = hs[sz-365:sz,:]
        end
        su.history =  hs 
    catch(ex)
        @warn ex
        su.history = DataFrame()

    end

    
end

function summerizeTrans(su::OnlineStatUI,period=5)
    if(isnothing(su.rnemad))
        su.rnemad = returnNemad(su.name)
        if(isnothing(su.rnemad))
            @warn "rnemad is nothing"
            return
        end
    end
     
    df = TransactionFetch.getDetailedTrans(su.rnemad.ticker)
     
    resDf = DataFrame()
    currTime = Time(9,0,0)
    endTime =  df.time[end] 
    while currTime < endTime 
         
        nextTime = currTime + Dates.Minute(period)
        flt = filter( r -> currTime <= r.time < nextTime ,df)
        if(nrow(flt)>0)
            
            max = maximum(flt.price)
            min = minimum(flt.price)
            first0 = flt.price[1]
            close0 = flt.price[nrow(flt)]
            volume0  = sum(flt.volume)
            push!(resDf, (;time = currTime, first = first0,close = close0, high=max, low = min, volume = volume0))
        else
             
            flt = filter( r ->   r.time < nextTime ,df)
            val = 0
            if nrow(flt) > 0
                val = flt.price[end]
            end
            push!(resDf, (;time = currTime, first = val,close = val, high=val, low = val, volume = 0))
        end
        
        currTime = nextTime
        
    end
      
    @js_ su.win plotMe($(resDf.time),$(resDf.first),$(resDf.close),$(resDf.high),$(resDf.low),$(resDf.volume))

end

function generateSimplePlot(su::OnlineStatUI, period::Int64)
    
    
    # if nrow(su.history) > 0
    # hs = reverse(su.history)
    
    # @js_ su.win plotHistory($(hs.dates),$(hs.adj_firsts),$(hs.adj_lasts),$(hs.adj_highests),$(hs.adj_lowests),$(hs.volumes))
    # end

    bars = Main.loadDailyData(su.name)
    barCount = length(bars)

   
    Main.alarms(su.name)
    xa = Main.dailyIndicatorStatus[su.name]

    nms = map(x-> replace("$(x)","Stat"=>"") ,collect(keys(xa)))
    
    @js_ su.win drawDailyStatus($(collect(Main.dailyIndicatorStatus[su.name])),$(collect(Main.dailyIndicatorStatus1[su.name])),$(nms) )
 


    zlma = Main.getZlemaRaw("$(su.name)")
    zlma2 = Main.getZlemaMedRaw("$(su.name)")
    zlma3 = Main.getZlemaLongRaw("$(su.name)")
    # chand1 = Main.getChandelierRaw("$(su.name)")
    # chand2 = Main.getChandelierRaw("$(su.name)",false)
    supert = Main.getSuperTrendRaw("$(su.name)")

    
    # if isnothing(zlma) || isnothing(chand1) || isnothing(chand2) || isnothing(supert) 
    if isnothing(zlma) ||  isnothing(supert) 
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


        # @js_ su.win plotHistory2($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)),$(map(b->b.open , bars)),$(map(b->b.close , bars)),$(map(b->b.high , bars)),$(map(b->b.low , bars)),$(map(b->b.volume , bars)), $(zlma),$(zlma2),$(zlma3),$( chand1[2] ),$( chand1[1] ),$( chand2[2] ),$( chand2[1] ), $( supert[1] ), $( supert[2] ),"myDiv5",800,true )
        @js_ su.win plotHistory2($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)),$(map(b->b.open , bars)),$(map(b->b.close , bars)),$(map(b->b.high , bars)),$(map(b->b.low , bars)),$(map(b->b.volume , bars)), $(zlma),$(zlma2),$(zlma3), $( supert[1] ), $( supert[2] ),"myDiv5",800,true )
    end
    return bars
end

function loadIndicators(su::OnlineStatUI)
    bars = Main.loadDailyData(su.name)
    barCount = length(bars)

    

    zlma = Main.getZlemaRaw("$(su.name)")
    zlma2 = Main.getZlemaMedRaw("$(su.name)")
    zlma3 = Main.getZlemaLongRaw("$(su.name)")
    # chand1 = Main.getChandelierRaw("$(su.name)")
    # chand2 = Main.getChandelierRaw("$(su.name)",false)
    supert = Main.getSuperTrendRaw("$(su.name)")

 
        
    
    

    # if isnothing(zlma) || isnothing(chand1) || isnothing(chand2) || isnothing(supert) 
    if isnothing(zlma) ||   isnothing(supert) 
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


        # @js_ su.win plotHistory2($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)),$(map(b->b.open , bars)),$(map(b->b.close , bars)),$(map(b->b.high , bars)),$(map(b->b.low , bars)),$(map(b->b.volume , bars)), $(zlma),$(zlma2),$(zlma3),$( chand1[2] ),$( chand1[1] ),$( chand2[2] ),$( chand2[1] ), $( supert[1] ), $( supert[2] ),"myDiv5",800,true )
        @js_ su.win plotHistory2($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)),$(map(b->b.open , bars)),$(map(b->b.close , bars)),$(map(b->b.high , bars)),$(map(b->b.low , bars)),$(map(b->b.volume , bars)), $(zlma),$(zlma2),$(zlma3), $( supert[1] ), $( supert[2] ),"myDiv5",800,true )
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



    chalkin = Main.getChalkinRaw("$(su.name)")
    !isnothing(chalkin) && begin
        length(chalkin) > barCount && begin
            chalkin = chalkin[end-barCount+1:end]
        end
        @js_ su.win plotOneLine($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(chalkin), $("myDiv5-chalkin"),$("Daily Chalkin") )
    end

    obv = Main.getAdxRaw("$(su.name)")
    !isnothing(obv) && begin
        length(obv) > barCount && begin
            obv = obv[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(obv),$(map(a->30.0,obv)), $("myDiv5-ADX"),$("Daily ADX") )
    end


    frc = Main.getForceRaw("$(su.name)")
    !isnothing(frc) && begin
        length(frc) > barCount && begin
            frc = frc[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(frc),$(map(a->0.0,frc)), $("myDiv5-FRC"),$("Daily Force") )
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

    kst = Main.getKSTRaw("$(su.name)")
    !isnothing(kst) && begin
        length(kst[1]) > barCount && begin
        kst[1] = (kst[1])[end-barCount+1:end]
        kst[2] = (kst[2])[end-barCount+1:end]
        end
        @js_ su.win plotTwoLines($(map(b->makeDate_UnDashed("$(Date(b.time))") , bars)), $(kst[1]),$(kst[2]), $("myDiv5-ROV"),$("Daily Know Sure Thing") )
    end
    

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

    

    rsi = Main.getRsiRaw(su.name)
    !isnothing(rsi) && begin
        if length(rsi) > barCount
            strt = length(rsi) - barCount +1
            rsi = rsi[strt:end] 
            
        end 
        
        @js_ su.win drawRsiName($(map(b->Date(b.time) , bars)), $(rsi) , "myDiv6-rsi")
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


    isnothing(Main.boxMap[su.name].oneMin.bars) || length(Main.boxMap[su.name].oneMin.bars) == 0 && begin
        Main.loadMinutesData(su.name) 
    end
    
    bars = Main.boxMap[su.name].oneMin.bars
    barCount = 300
    

    currentDt = Dates.today()
    

    # currentDt = Dates.today() - Dates.Day(1)

    # Time(Dates.now()) < Time(5,40,0) && begin
    #     currentDt -= Dates.Day(1)
    # end
    
    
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
            # @js_ su.win plotHistory2($(times),$(map(b->b.open , bars[indx])),$(map(b->b.close , bars[indx])),$(map(b->b.high , bars[indx])),$(map(b->b.low , bars[indx])),$(map(b->b.volume , bars[indx])), $(zlma),$(zlma2),$(zlma3),$( chand1[2] ),$( chand1[1] ),$( chand2[2] ),$( chand2[1] ), $( supert[1] ), $( supert[2] ),"myDiv7-candle",400,false )
            @js_ su.win plotHistory2($(times),$(map(b->b.open , bars[indx])),$(map(b->b.close , bars[indx])),$(map(b->b.high , bars[indx])),$(map(b->b.low , bars[indx])),$(map(b->b.volume , bars[indx])), $(zlma),$(zlma2),$(zlma3), $( supert[1] ), $( supert[2] ),"myDiv7-candle",400,false )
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


     
    
    macd = Main.getRawMacd(su.name,60*1000)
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
            # @js_ su.win plotHistory2($(times),$(map(b->b.open , bars[indx])),$(map(b->b.close , bars[indx])),$(map(b->b.high , bars[indx])),$(map(b->b.low , bars[indx])),$(map(b->b.volume , bars[indx])), $(zlma), $(zlma2), $(zlma3),$( chand1[2] ),$( chand1[1] ),$( chand2[2] ),$( chand2[1] ), $( supert[1] ), $( supert[2] ),"myDiv8-candle",400,false )
            @js_ su.win plotHistory2($(times),$(map(b->b.open , bars[indx])),$(map(b->b.close , bars[indx])),$(map(b->b.high , bars[indx])),$(map(b->b.low , bars[indx])),$(map(b->b.volume , bars[indx])), $(zlma), $(zlma2), $(zlma3), $( supert[1] ), $( supert[2] ),"myDiv8-candle",400,false )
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
    !isnothing(frc) && begin
        theTime = []
        theFRC = []
        for i in 1:length(bars)
            bar = bars[i]
            if Date(bar.time) == currentDt
                push!(theTime,bar.time)
                push!(theFRC,frc[i])
            end

        end
        length(theTime) > 0 && begin
            @js_ su.win plotTwoLines2( $(theTime), $(theFRC), $(map(a->0,theFRC)) , "myDiv8-FRC" ,"Five-Minute Force Index")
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
    #     if length(theTime) > 0   
    #         @js_ su.win plotOneLine2( $(theTime), $(theAtr) , "myDiv8-ROV" ,"Five-Minute Return of V ")
        
    #     end 

    # end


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

function defineHandlers(su::OnlineStatUI)

    handle(su.win,"reNewLoad") do (name,dt)
        @async MyUI.initHistoryUI("$(name)","$(dt)")
    end

    handle(su.win,"loadByPeriod") do num
        @async summerizeTrans(su,num)
    end

    handle(su.win,"loadDiag") do argss...
       @async summerizeTrans(su)
    end 

    handle(su.win,"loadIndicators") do argss...
       @async loadIndicators(su)
    end 

    

    handle(su.win,"refBuyMon") do argss...
        global buyPrice
        @js_ su.win gotBuyMoney($(buyPrice/10_000))
    end 


    handle(su.win,"setBuyMon") do mon
        global buyPrice
        buyPrice = parse(Int32,"$(mon)") * 10_000
    end 
    
    handle(su.win,"buyNow") do price
        try
            # filter!(z->z != su.name, Main.tookSellAction)
            delete!(Main.tookSellAction,su.name)
        catch
        end
        global buyPrice
        Mofid.buyOnMoifd(price, trunc(Int64,buyPrice/price) , su.rnemad.isin )
    end 
    
    

    handle(su.win,"plsLoadHostory") do argss...
        if nrow(su.history) > 0
            @js_ su.win historyTable($(su.history.dates),$(su.history.lasts),$(su.history.finals),$(su.history.firsts),$(su.history.yfinals),$(su.history.lowests),$(su.history.highests),$(su.history.volumes))
        end
    end 
     
    handle(su.win,"loaded") do args...
        if(isnothing(su.rnemad))
            su.rnemad = returnNemad(su.name)
        end
        global buyPrice
        @js_ su.win gotBuyMoney($(buyPrice/10_000))
        @js_ su.win fillTitle($(su.name),$(su.rnemad.fullname),$(su.rnemad.group),$(su.rnemad.category))
        if nrow(su.history) > 0
            @js_ su.win historyTable($(su.history.dates),$(su.history.lasts),$(su.history.finals),$(su.history.firsts),$(su.history.yfinals),$(su.history.lowests),$(su.history.highests),$(su.history.volumes))
        end
        try
            (tmoney , bmoney, umoney) = Mofid.moneyStatus()
            @js_ su.win loadMoney($tmoney,$bmoney,$umoney)
        catch(error)
            @warn error
        end 
        @async getDataOnline(su)
        generateSimplePlot(su,5)
        @js_ su.win changeBackColor()
        if haskey( Mofid.portfolio, su.rnemad.isin) && parse(Int64,"$(Mofid.portfolio[su.rnemad.isin].amount)") != 0
            @js_ su.win changeTitleToNotBuy()
        end
    end

    handle(su.win,"loadOrders") do args...
        df = Mofid.openOrders() 
        if(nrow(df)>0)
            @js_ su.win loadOpenOrders($(df.symbol),$(df.qunatity),$(df.orderId),$(df.orderPrice),$(df.time))
        end
    end

    handle(su.win,"loadPort") do args...
        loadPortf(su)
    end

    handle(su.win,"startDL") do args...
        @async getDataOnline(su)
    end

    handle(su.win,"stopDL") do args...
        su.running = false
    end

    handle(su.win,"loadNemad") do n
        @async initRunningUI(n)
    end
     
    handle(su.win,"remOrder") do orderId
        Mofid.deleteOnMoifd(orderId)
    end
     
    handle(su.win,"exitMe") do type
        type = parse(Int64,"$(type)")
        if type == 1
            Main.addExitRecord(su.rnemad.isin,[Main.Below_NegFive],Main.intraday_exit)
        elseif type == 2
            Main.addExitRecord(su.rnemad.isin,[Main.Above_PosTwo],Main.intraday_exit)
        elseif type == 3
            Main.addExitRecord(su.rnemad.isin,[Main.Zlema_Short],Main.daily_exit)
        elseif type == 4
            Main.addExitRecord(su.rnemad.isin,[Main.Stochastic_Down],Main.daily_exit)
        elseif type == 5
            Main.addExitRecord(su.rnemad.isin,[Main.Schaff_Down],Main.daily_exit)
        elseif type == 6
            Main.addExitRecord(su.rnemad.isin,[Main.Vigor_Down],Main.daily_exit)
        elseif type == 7
            Main.addExitRecord(su.rnemad.isin,[Main.Stochastic_Down5],Main.intraday_exit)
        elseif type == 8
            Main.addExitRecord(su.rnemad.isin,[Main.Vigor_Down5],Main.intraday_exit)
        end
    end


    handle(su.win,"sellAt") do price
        res = Mofid.dailyPortfolio()
        filter!( r -> r.symbol == su.name ,res)
        if nrow(res) > 0 
            Mofid.sellOnMoifd(price, res.amount[1] ,su.rnemad.isin)
        else
            @warn "Can't sell $(su.name)"
        end
    end

    handle(su.win,"buyAt") do (price,yfi,rond)
        try
            # filter!(z->z != su.name, Main.tookSellAction)
            delete!(Main.tookSellAction,su.name)
        catch
        end
        Mofid.buyOnMoifd(price, trunc(Int64,5200000/price) , su.rnemad.isin, yfi,rond )
    end
 
    handle(su.win,"devel") do args...
        devTools(su)
    end

    handle(su.win,"loadDet") do (h,m,s)
        dt = TransactionFetch.getDetailedTrans(su.rnemad.ticker)
        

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
        
      
        @js_ su.win detLoading($(times),$(prices),$(markers),$(sum(dt.volume)),$(nrow(dt)))
   end
     
end

function loadPortf(su::OnlineStatUI)
    df = Mofid.dailyPortfolio() 
    if(nrow(df)>0)
        @js_ su.win loadPortfolio($(df.symbol),$(df.amount),$(df.averagePrice),$(df.isin))
    end
end



 

function devTools(su::OnlineStatUI)
    tools(su.win)
end

function initRunningUI(shortname::String )
     
    d= Dict()
    d["fullscreen"] = true
    w = Window(d)
    # title(w,shortname)
    su = OnlineStatUI(name=shortname, win = w)
    if(isnothing(su.rnemad))
        su.rnemad = returnNemad(su.name)
    end
    prepareData(su)
    
    defineHandlers(su) 
     
    loadFiles(su)
    push!(my_windows,su)
    # tools(w)
    return su
    
end

function updateData(su::OnlineStatUI,data...)
    @js_ su.win updateAllData($(collect(data)))
end

function getDataOnline(su::OnlineStatUI)
    su.running = true
    
    if(isnothing(su.rnemad))
        su.rnemad = returnNemad(su.name)
    end
    
    @async while su.running
        @async updateData(su,fetchQuDetails(su.name))
        sleep(1)
    end
end

function loadFiles(su::OnlineStatUI)
    loadjs!(su.win,"https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js")
    loadjs!(su.win,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/js/bootstrap.min.js")
    loadjs!(su.win,"https://cdn.plot.ly/plotly-2.12.1.min.js")
    
    loadcss!(su.win,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/css/bootstrap.min.css") 
    body!(su.win,read("/Users/ghaemifard/Code/julia/test0/running.html",String))
end

    
end