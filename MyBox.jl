
include("HistoryTrans.jl")
import .StockHistory
using DataFrames

include("QuHistoryDetails.jl")
import  .QuHistory

include("MyIndicator.jl")
include("Utils.jl")
using Dates

include("DetailedTransactions.jl")
import .TransactionFetch


mutable struct TheBox
    name::String
    oneMin::Seriess
    fiveMin::Seriess
    daily::Seriess
end
showIndAlarm = false

function showAlarm(val::Bool)
    showIndAlarm = val
end

function loadDailyData(name::String,len=365)
    

    loadData = false
    if haskey(boxMap,name)  
        if   length(boxMap[name].daily.bars) == 0
            loadData = true
        end
    else
        loadData = true
    end

    loadData && begin
        try
            df = StockHistory.loadHistory(name) 
            tmStart = Time(6,0,0)
            tmLow = Time(6,1,0)
            tmHigh = Time(6,2,0)
            tmClose = Time(6,3,0)
            # nrow(df) > 3 && begin
            #     df = df[1:end-1,:]
            # end
            for r in eachrow(df)
                v = trunc(Int64,r.adj_volumes/4)
                addValueToDaily(name,r.adj_firsts,DateTime(parse(Date, makeDateDahsed(string(r.dates)) ),tmStart),v)
                addValueToDaily(name,r.adj_highests,DateTime(parse(Date, makeDateDahsed(string(r.dates)) ),tmLow),v)
                addValueToDaily(name,r.adj_lowests,DateTime(parse(Date, makeDateDahsed(string(r.dates)) ),tmHigh),v)
                addValueToDaily(name,r.adj_lasts,DateTime(parse(Date, makeDateDahsed(string(r.dates)) ),tmClose), v)
                # addValueToDaily(name,r.adj_lasts,DateTime(parse(Date, makeDateDahsed(string(r.dates)) ),tmClose), trunc(Int64,r.adj_volumes)-4)
                # addValueToDaily(name,r.adj_lasts,DateTime(parse(Date, makeDateDahsed(string(r.dates)) ),tmClose), trunc(Int64,r.volumes)-4)
            end
        catch e
            @error "can't load history of $(name)"
            @error e
            return nothing
        end
        
    end
    if haskey(boxMap,name)
        sz = length(boxMap[name].daily.bars)
        if sz > len
            return boxMap[name].daily.bars[end-len:end]
        end
        return boxMap[name].daily.bars
    end
    
end

function loadMinutesData(name::String)
    loadData = false
    if haskey(boxMap,name)  
        if   length(boxMap[name].oneMin.bars) == 0
            loadData = true
        end
    else
        loadData = true
    end

    loadData && begin
        try
            # @info "try loading history"
            df = StockHistory.loadHistory(name)
            sz = nrow(df) 

            for i in sz-11:sz
                
                # @info "Coeff at $(i)"
                coeff = df.r_coeff[i]
                rawdt = "$(df.dates[i])"  
                 
                priceTable, _ , _ = QuHistory.loadQuHistory(name ,rawdt,true)
                vol = 0
                if isnothing(priceTable)
                    @warn "$(name) has no price table at $(rawdt)"
                    continue
                end
                # @info "Price table size: $(nrow(priceTable))"
                dt = Date(makeDateDahsed(rawdt))
                for k in 2:nrow(priceTable)
                    volume = trunc(Int64,priceTable.volume[k] * (1.0/coeff)  )
                    # volume = trunc(Int64,priceTable.volume[k]  )
                    addValueTo(name, priceTable.last[k] * coeff, DateTime(dt,priceTable.time[k]), volume-vol)
                    vol = volume 
                end
                
            end
 
        catch e
            @error "can't load minute history of $(name)"
            @error e
        end 
    end 
end

 
function loadTodaysTransaction(num=0)
    dt = Dates.today() + Dates.Day(num)
    dts = "$(dt)"
    for n in allNemads()
        isnothing(n) && continue 
        df = TransactionFetch.loadNemadtoDataFrame(n.shortname,dts)
        for r in eachrow(df)
            addValueTo(n.shortname,r.price,DateTime(dt,r.time),r.volume)
            addValueToDaily(n.shortname,r.price,DateTime(dt,r.time),r.volume)
        end 
    end
end

 

function getZlemaRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawZLEMA22")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawZLEMA22")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawZLEMA22")
        end
    end 
end

function getRVIRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getRelativeVigorResult(box.oneMin,"rawRVI")
        elseif period == 60 * 1000 * 5
            return getRelativeVigorResult(box.fiveMin,"rawRVI")
        elseif period == 60 * 1000 * 60 * 23
            return getRelativeVigorResult(box.daily,"rawRVI")
        end
    end 
end


function getZlemaMedRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawZLEMA44")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawZLEMA44")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawZLEMA44")
        end
    end 
end

function getZlemaLongRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawZLEMA66")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawZLEMA66")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawZLEMA66")
        end
    end 
end



function getKlingerRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getKlingerResult(box.oneMin,"rawKlinger")
        elseif period == 60 * 1000 * 5
            return getKlingerResult(box.fiveMin,"rawKlinger")
        elseif period == 60 * 1000 * 60 * 23
            return getKlingerResult(box.daily,"rawKlinger")
        end
    end 
end

function getStochasticRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getKlingerResult(box.oneMin,"rawStoch")
        elseif period == 60 * 1000 * 5
            return getKlingerResult(box.fiveMin,"rawStoch")
        elseif period == 60 * 1000 * 60 * 23
            return getKlingerResult(box.daily,"rawStoch")
        end
    end 
end




function getChalkinRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawChalkin")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawChalkin")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawChalkin")
        end
    end 
end

function getAtrRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawATR")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawATR")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawATR")
        end
    end 
end


function getObvRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawOBV")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawOBV")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawOBV")
        end
    end 
end

function getSchaffRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawSCFF")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawSCFF")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawSCFF")
        end
    end 
end

 
function getAccDistRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawAccDist")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawAccDist")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawAccDist")
        end
    end 
end

 

function getRsiRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawRSI")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawRSI")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawRSI")
        end
    end 
end

 

function getAdxRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawADX")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawADX")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawADX")
        end
    end 
end


function getRoCVRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawROCV")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawROCV")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawROCV")
        end
    end 
end



function getForceRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawForce")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawForce")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawForce")
        end
    end 
end

function getIIIRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawIII")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawIII")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawIII")
        end
    end 
end
function getCCIRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getIndicatorResult(box.oneMin,"rawCCI")
        elseif period == 60 * 1000 * 5
            return getIndicatorResult(box.fiveMin,"rawCCI")
        elseif period == 60 * 1000 * 60 * 23
            return getIndicatorResult(box.daily,"rawCCI")
        end
    end 
end


function getDiDIRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getDidiResult(box.oneMin,"rawDIDI")
        elseif period == 60 * 1000 * 5
            return getDidiResult(box.fiveMin,"rawDIDI")
        elseif period == 60 * 1000 * 60 * 23
            return getDidiResult(box.daily,"rawDIDI")
        end
    end 
end

function getKSTRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getKSTResult(box.oneMin,"rawKST")
        elseif period == 60 * 1000 * 5
            return getKSTResult(box.fiveMin,"rawKST")
        elseif period == 60 * 1000 * 60 * 23
            return getKSTResult(box.daily,"rawKST")
        end
    end 
end






function getChandelierRaw(name::String,high=true,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if high
            if period == 60 * 1000
                return getChandelierResult(box.oneMin,"rawChandelHigh")
            elseif period == 60 * 1000 * 5
                return getChandelierResult(box.fiveMin,"rawChandelHigh")
            elseif period == 60 * 1000 * 60 * 23
                return getChandelierResult(box.daily,"rawChandelHigh")
            end
        else
            if period == 60 * 1000
                return getChandelierResult(box.oneMin,"rawChandelLow")
            elseif period == 60 * 1000 * 5
                return getChandelierResult(box.fiveMin,"rawChandelLow")
            elseif period == 60 * 1000 * 60 * 23
                return getChandelierResult(box.daily,"rawChandelLow")
            end
        end
        
    end 
end

function getSuperTrendRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getSuperTrendResult(box.oneMin,"rawSuper1")
        elseif period == 60 * 1000 * 5
            return getSuperTrendResult(box.fiveMin,"rawSuper1")
        elseif period == 60 * 1000 * 60 * 23
            return getSuperTrendResult(box.daily,"rawSuper1")
        end
    end 
end

function getSuperTrendRawMed(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getSuperTrendResult(box.oneMin,"rawSuper2")
        elseif period == 60 * 1000 * 5
            return getSuperTrendResult(box.fiveMin,"rawSuper2")
        elseif period == 60 * 1000 * 60 * 23
            return getSuperTrendResult(box.daily,"rawSuper2")
        end
    end 
end

function getSuperTrendRawLong(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getSuperTrendResult(box.oneMin,"rawSuper")
        elseif period == 60 * 1000 * 5
            return getSuperTrendResult(box.fiveMin,"rawSuper")
        elseif period == 60 * 1000 * 60 * 23
            return getSuperTrendResult(box.daily,"rawSuper")
        end
    end 
end
function getHawkRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getHawkeyeResult(box.oneMin,"rawHawk")
        elseif period == 60 * 1000 * 5
            return getHawkeyeResult(box.fiveMin,"rawHawk")
        elseif period == 60 * 1000 * 60 * 23
            return getHawkeyeResult(box.daily,"rawHawk")
        end
    end 
end
function getWeisRaw(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return getWeisWaveResult(box.oneMin,"rawHWeis")
        elseif period == 60 * 1000 * 5
            return getWeisWaveResult(box.fiveMin,"rawHWeis")
        elseif period == 60 * 1000 * 60 * 23
            return getWeisWaveResult(box.daily,"rawHWeis")
        end
    end 
end




function getRawMacd(name::String,period::Int64=60 * 1000 * 60 * 23)
    haskey(boxMap,name) && begin
        box = boxMap[name]
        if period == 60 * 1000
            return  getMacdResult(box.oneMin,"rawMACD")
        elseif period == 60 * 1000 * 5
            return  getMacdResult(box.fiveMin,"rawMACD")
        elseif period == 60 * 1000 * 60 * 23
            return  getMacdResult(box.daily,"rawMACD")
        end
    end 
end


function emptyBoxMap(key)
    try
        haskey(boxMap,key) && begin
            box = boxMap[key]
            deleteIndicators(box.oneMin)
            deleteIndicators(box.fiveMin)
            deleteIndicators(box.daily)
            return pop!(boxMap,key)
        end
        
    catch
        return nothing
    end 
end

boxMap = Dict{String,TheBox}()

function initBox(name::String)
    if !haskey(boxMap,name)
        s5m = createSeries(5*60*1000)
        s1m = createSeries(60*1000)
        d1 = createSeries(60*1000*60*23)
        
        # addIndicator(s1m, EmaIndicator(Vector{Float64}(),s1m,14))
        # addIndicator(s5m, EmaIndicator(Vector{Float64}(),s5m,14)) 
        indS1m = createRsi("rawRSI",s1m,16)
        addIndicator(s1m,indS1m)
        indS5m = createRsi("rawRSI",s5m,16)
        addIndicator(s5m, indS5m )
        indD1 = createRsi("rawRSI",d1,16)
        addIndicator(d1, indD1 )

    #  /// 


        # mac1m = createMacd(s1m,12,26)
        # macd5m = createMacd(s5m,12,26)
        # mac1d = createMacd(d1,12,26)
        # hist1m = createHistogramMacd("rawMACD",mac1m,9)
        # hist5m = createHistogramMacd("rawMACD",macd5m,9)
        # hist1d = createHistogramMacd("rawMACD",mac1d,9)
        # addIndicator(s1m,hist1m)
        # addIndicator(s5m,hist5m)
        # addIndicator(d1,hist1d)



        mac1m = createMacd(s1m,17,32)
        macd5m = createMacd(s5m,17,32)
        mac1d = createMacd(d1,17,32)
        hist1m = createHistogramMacd("rawMACD",mac1m,15)
        hist5m = createHistogramMacd("rawMACD",macd5m,15)
        hist1d = createHistogramMacd("rawMACD",mac1d,15)
        addIndicator(s1m,hist1m)
        addIndicator(s5m,hist5m)
        addIndicator(d1,hist1d)

        

        obvd = createOBVIndicator("rawOBV",d1)
        obv1 = createOBVIndicator("rawOBV",s1m)
        obv5 = createOBVIndicator("rawOBV",s5m)
        addIndicator(d1,obvd)
        addIndicator(s1m,obv1)
        addIndicator(s5m,obv5)

        chalkind = createChalkinIndicator("rawChalkin",d1)
        chalkin1 = createChalkinIndicator("rawChalkin",s1m)
        chalkin5 = createChalkinIndicator("rawChalkin",s5m)
        addIndicator(d1,chalkind)
        addIndicator(s1m,chalkin1)
        addIndicator(s5m,chalkin5)

        accdistd = createAccDistIndicator("rawAccDist",d1)
        accdist1 = createAccDistIndicator("rawAccDist",s1m)
        accdist5 = createAccDistIndicator("rawAccDist",s5m)
        addIndicator(d1,accdistd)
        addIndicator(s1m,accdist1)
        addIndicator(s5m,accdist5)

        zlmad = createZLEMA("rawZLEMA66",d1,99)
        zlma5 = createZLEMA("rawZLEMA66",s5m,99)
        zlma1 = createZLEMA("rawZLEMA66",s1m,99)
        addIndicator(d1,zlmad)
        addIndicator(s5m,zlma5)
        addIndicator(s1m,zlma1)


        zlmad = createZLEMA("rawZLEMA44",d1,44)
        zlma5 = createZLEMA("rawZLEMA44",s5m,44)
        zlma1 = createZLEMA("rawZLEMA44",s1m,44)
        addIndicator(d1,zlmad)
        addIndicator(s5m,zlma5)
        addIndicator(s1m,zlma1)



        zlmad = createZLEMA("rawZLEMA22",d1,22)
        zlma5 = createZLEMA("rawZLEMA22",s5m,22)
        zlma1 = createZLEMA("rawZLEMA22",s1m,22)
        addIndicator(d1,zlmad)
        addIndicator(s5m,zlma5)
        addIndicator(s1m,zlma1)
#////
        

        

        # chandd = createChandelierExit("rawChandelHigh",d1,15,4,1)
        # chand5 = createChandelierExit("rawChandelHigh",s5m,15,4,1)
        # chand1 = createChandelierExit("rawChandelHigh",s1m,15,4,1)
        # addIndicator(d1,chandd)
        # addIndicator(s5m,chand5)
        # addIndicator(s1m,chand1)
        
        # chandd = createChandelierExit("rawChandelLow",d1,15,4,-1)
        # chand5 = createChandelierExit("rawChandelLow",s5m,15,4,-1)
        # chand1 = createChandelierExit("rawChandelLow",s1m,15,4,-1)
        # addIndicator(d1,chandd)
        # addIndicator(s5m,chand5)
        # addIndicator(s1m,chand1)



        
# /////
        spd = createSuperTrend("rawSuper",d1)
        sp5 = createSuperTrend("rawSuper",s5m)
        sp1 = createSuperTrend("rawSuper",s1m)
        addIndicator(d1,spd)
        addIndicator(s5m,sp5)
        addIndicator(s1m, sp1)

        spd = createSuperTrend("rawSuper2",d1,10,2)
        sp5 = createSuperTrend("rawSuper2",s5m,10,2)
        sp1 = createSuperTrend("rawSuper2",s1m,10,2)
        addIndicator(d1,spd)
        addIndicator(s5m,sp5)
        addIndicator(s1m, sp1)


        spd = createSuperTrend("rawSuper1",d1,10,1)
        sp5 = createSuperTrend("rawSuper1",s5m,10,1)
        sp1 = createSuperTrend("rawSuper1",s1m,10,1)
        addIndicator(d1,spd)
        addIndicator(s5m,sp5)
        addIndicator(s1m, sp1)

        
        

        atrd = createAverageTrueIndicator("rawATR",d1,14)
        atr5 = createAverageTrueIndicator("rawATR",s5m,14)
        atr1 = createAverageTrueIndicator("rawATR",s1m,14)
        addIndicator(d1,atrd)
        addIndicator(s5m,atr5)
        addIndicator(s1m,atr1)

        adxd = createADXIndicator("rawADX",d1,14,14)
        adx5 = createADXIndicator("rawADX",s5m,14,14)
        adx1 = createADXIndicator("rawADX",s1m,14,14)
        addIndicator(d1, adxd)
        addIndicator(s5m, adx5)
        addIndicator(s1m, adx1)

        forced = createForceIndex("rawForce",d1,14)
        force5 = createForceIndex("rawForce",s5m,14)
        force1 = createForceIndex("rawForce",s1m,14)
        addIndicator(d1,forced)
        addIndicator(s5m,force5)
        addIndicator(s1m,force1)
         
         
        rvid = createRealtiveVigor("rawRVI",d1,14)
        rvi5 = createRealtiveVigor("rawRVI",s5m,14)
        rvi1 = createRealtiveVigor("rawRVI",s1m,14)
        addIndicator(d1,rvid)
        addIndicator(s5m,rvi5)
        addIndicator(s1m,rvi1)

        scfd = createSchaffIndicator("rawSCFF",d1)
        scf5 = createSchaffIndicator("rawSCFF",s5m)
        scf1 = createSchaffIndicator("rawSCFF",s1m)
        addIndicator(d1,scfd)
        addIndicator(s5m,scf5)
        addIndicator(s1m,scf1)

        iiid = createIntraIntenseIndex("rawIII",d1)
        iii5 = createIntraIntenseIndex("rawIII",s5m)
        iii1 = createIntraIntenseIndex("rawIII",s1m)
        addIndicator(d1,iiid)
        addIndicator(s5m,iii5)
        addIndicator(s1m,iii1)

        rocvd = createRoCVIndicator("rawROCV",d1,5)
        rocv5 = createRoCVIndicator("rawROCV",s5m,5)
        rocv1 = createRoCVIndicator("rawROCV",s1m,5)
        addIndicator(d1,rocvd)
        addIndicator(s5m,rocv5)
        addIndicator(s1m,rocv1)

        didid = createDiDiIndicator("rawDIDI",d1)
        didi5 = createDiDiIndicator("rawDIDI",s5m)
        didi1 = createDiDiIndicator("rawDIDI",s1m)
        addIndicator(d1,didid)
        addIndicator(s5m,didi5)
        addIndicator(s1m,didi1)

        klingd = createKlinger("rawKlinger",d1)
        kling5 = createKlinger("rawKlinger",s5m)
        kling1 = createKlinger("rawKlinger",s1m)
        addIndicator(d1,klingd)
        addIndicator(s5m,kling5)
        addIndicator(s1m,kling1)

        kstd = createKnowSureThing("rawKST",d1)
        kst5 = createKnowSureThing("rawKST",s5m)
        kst1 = createKnowSureThing("rawKST",s1m)
        addIndicator(d1,kstd)
        addIndicator(s5m,kst5)
        addIndicator(s1m,kst1)

        stchd = createStochasticsIndicator("rawStoch",d1,20,3)
        stch5 = createStochasticsIndicator("rawStoch",s5m,20,3)
        stch1 = createStochasticsIndicator("rawStoch",s1m,20,3)
        addIndicator(d1,stchd)
        addIndicator(s5m,stch5)
        addIndicator(s1m,stch1)

        ccid = createCCI("rawCCI",d1)
        cci5 = createCCI("rawCCI",s5m)
        cci1 = createCCI("rawCCI",s1m)
        addIndicator(d1,ccid)
        addIndicator(s5m,cci5)
        addIndicator(s1m,cci1)

        hawkd = createHawkeye("rawHawk",d1)
        hawk5 = createHawkeye("rawHawk",s5m)
        hawk1 = createHawkeye("rawHawk",s1m)
        addIndicator(d1,hawkd)
        addIndicator(s5m,hawk5)
        addIndicator(s1m,hawk1)

        wwd = createWeiseWave("rawHWeis",d1)
        ww5 = createWeiseWave("rawHWeis",s5m)
        ww1 = createWeiseWave("rawHWeis",s1m)
        addIndicator(d1,wwd)
        addIndicator(s5m,ww5)
        addIndicator(s1m,ww1)
# /////


        box = TheBox(name,s1m,s5m,d1) 
        boxMap[name] = box   
    end
end

function addValueToDaily(name,value,time,vol,al=false)
    if(!haskey(boxMap,name))
        initBox(name)
    end
    box = boxMap[name]
    addToSeries(box.daily,time,value,vol)
    evalIndList(box.daily)
    al && begin
        alarms(name)
    end
end

function addValueTo(name,value,time,vol,al=false)
    if(!haskey(boxMap,name))
        initBox(name)
    end
    box = boxMap[name]
    addToSeries(box.fiveMin,time,value,vol)
    evalIndList(box.fiveMin)

    al && begin
        alarms(name,60 * 1000 * 5 )
    end 

    addToSeries(box.oneMin,time,value,vol)
    evalIndList(box.oneMin)

    al && begin
        alarms(name,60 * 1000 )
    end
     
end

dailyIndicatorStatus2 = Dict()
dailyIndicatorStatus1 = Dict()
dailyIndicatorStatus = Dict()

function dailyIndicators(name,pevDays=0)
    try
        price = boxMap[name].daily.bars[end-pevDays].close
        pprice = boxMap[name].daily.bars[end-1-pevDays].close
        volume = boxMap[name].daily.bars[end-pevDays].volume


        zlema = getZlemaRaw(name) 
        zlemaMed = getZlemaMedRaw(name)
        zlemaLong = getZlemaLongRaw(name)
        super = getSuperTrendRaw(name)
        superMed = getSuperTrendRawMed(name)
        superLong = getSuperTrendRawLong(name)

        stoch = getStochasticRaw(name)
        vigor = getRVIRaw(name)
        know = getKSTRaw(name)

        weis = getWeisRaw(name)
        hawk = getHawkRaw(name)
        klinger = getKlingerRaw(name)
        force = getForceRaw(name)
        
        schaff = getSchaffRaw(name)
        cci = getCCIRaw(name)
        didi = getDiDIRaw(name)
        mac = getRawMacd(name)
        chalkin = getChalkinRaw(name)
        rsi = getRsiRaw(name) 

        zlemaStat = -1
        diff1 = pprice - zlema[end-pevDays-1]
        diff0 = price - zlema[end-pevDays]
        if price > zlema[end-pevDays]
            
            if abs(diff0) >= abs(diff1)
                zlemaStat = 1
            else
                zlemaStat = 2
            end
        else
            if abs(diff0) >= abs(diff1)
                zlemaStat = -1
            else
                zlemaStat = -2
            end 
        end



        zlemaMedStat = -1
        diff1 = pprice - zlemaMed[end-pevDays-1]
        diff0 = price - zlemaMed[end-pevDays]
        if price > zlemaMed[end-pevDays]
            
            if abs(diff0) >= abs(diff1)
                zlemaMedStat = 1
            else
                zlemaMedStat = 2
            end
        else
            if abs(diff0) >= abs(diff1)
                zlemaMedStat = -1
            else
                zlemaMedStat = -2
            end 
        end

        

        zlemaLongStat = -1
        diff1 = pprice - zlemaLong[end-pevDays-1]
        diff0 = price - zlemaLong[end-pevDays]
        if price > zlemaLong[end-pevDays]
            
            if abs(diff0) >= abs(diff1)
                zlemaLongStat = 1
            else
                zlemaLongStat = 2
            end
        else
            if abs(diff0) >= abs(diff1)
                zlemaLongStat = -1
            else
                zlemaLongStat = -2
            end 
        end

        


        superStat = -1
        if super[2][end-pevDays]==1
            superStat = 1
        end

        diff1 = stoch[1][end-pevDays-1] - stoch[2][end-pevDays-1] 
        diff0 = stoch[1][end-pevDays] - stoch[2][end-pevDays]
        stockStat = -1
        if stoch[1][end-pevDays] >= stoch[2][end-pevDays]
            if abs(diff0) >= abs(diff1)
                stockStat = 1
            else
                stockStat = 2
            end
        else
            if abs(diff0) >= abs(diff1)
                stockStat = -1
            else
                stockStat = -2
            end 
        end

        diff1 = vigor[1][end-pevDays-1] - vigor[2][end-pevDays-1] 
        diff0 = vigor[1][end-pevDays] - vigor[2][end-pevDays]
        vigorStat = -1
        if vigor[1][end-pevDays] >= vigor[2][end-pevDays]
            if abs(diff0) >= abs(diff1)
                vigorStat = 1
            else
                vigorStat = 2
            end 
        else
            if abs(diff0) >= abs(diff1)
                vigorStat = -1
            else
                vigorStat = -2
            end 
        end

        diff1 = klinger[1][end-pevDays-1] - klinger[2][end-pevDays-1] 
        diff0 = klinger[1][end-pevDays] - klinger[2][end-pevDays]
        klingerStat = -1
        if klinger[1][end-pevDays] >= klinger[2][end-pevDays]
            if abs(diff0) >= abs(diff1)
                klingerStat = 1
            else
                klingerStat = 2
            end 
        else
            if abs(diff0) >= abs(diff1)
                klingerStat = -1
            else
                klingerStat = -2
            end 
            
        end


        hawkStat = hawk[1][end-pevDays]

        volumeStat = volume >= hawk[3][end-pevDays] ? 1 : -1

        weisStat = weis[3][end-pevDays] == 1 ? 1 : -1


        diff1 = mac[1][end-pevDays-1] - mac[2][end-pevDays-1] 
        diff0 = mac[1][end-pevDays] - mac[2][end-pevDays]
        macStat = -1
        if mac[1][end-pevDays] >= mac[2][end-pevDays]
            if mac[3][end-pevDays] >= abs(mac[3][end-pevDays-1])
                macStat = 1
            else
                macStat = 2
            end
        else
            if abs(mac[3][end-pevDays]) >= abs(mac[3][end-pevDays-1])
                macStat = -1
            else
                macStat = -2
            end
        end

        schaffStat = -1
        if schaff[end-pevDays] >= 50
            if schaff[end-pevDays] >= 70
                schaffStat = 1
            else
                schaffStat = 2
            end
        else
            if schaff[end-pevDays] <= 30
                schaffStat = -1
            else
                schaffStat = -2
            end
            
        end

        rsiStat = -1
        if rsi[end-pevDays] >= 50
            if rsi[end-pevDays] >= 60
                rsiStat = 1
            else
                rsiStat = 2
            end
        else
            if rsi[end-pevDays] <= 40
                rsiStat = -1
            else
                rsiStat = -2
            end
            
        end

        


        didiStat = -1
        diff1  = didi[2][end-pevDays-1] - didi[1][end-pevDays-1]
        diff0  = didi[2][end-pevDays] - didi[1][end-pevDays]
        if didi[2][end-pevDays] >= didi[1][end-pevDays]
            if abs(diff0) >= abs(diff1)
                didiStat = 1
            else
                didiStat = 2
            end
        else
            if abs(diff0) >= abs(diff1)
                didiStat = -1
            else
                didiStat = -2
            end
        end

        forceStat = -1
        if force[end-pevDays] >=0
            forceStat = 1
        end

        chalkinStat = -1
        if chalkin[end-pevDays] >= 0
            chalkinStat = 1
        end

        cciStat = -1
        if cci[end-pevDays] >= 90
            cciStat = 1
        end

        knowStat = -1
        diff1 = know[1][end-pevDays-1] - know[2][end-pevDays-1] 
        diff0 = know[1][end-pevDays] - know[2][end-pevDays] 
        if know[1][end-pevDays] >= know[2][end-pevDays]
            if abs(diff0) >= abs(diff1)
                knowStat = 1
            else
                knowStat = 2
            end
        else
            if abs(diff0) >= abs(diff1)
                knowStat = -1
            else
                knowStat = -2
            end 
        end

        return (; zlemaLongStat = zlemaLongStat, zlemaMedStat = zlemaMedStat ,zlemaStat = zlemaStat, superStat = superStat, stockStat = stockStat, vigorStat = vigorStat, macStat = macStat, forceStat = forceStat, chalkinStat = chalkinStat, didiStat = didiStat, schaffStat = schaffStat, klingerStat = klingerStat, hawkStat = hawkStat, weisStat = weisStat, knowStat = knowStat, cciStat = cciStat, volumeStat = volumeStat,rsiStat=rsiStat )
        
        catch e
            # @info e
            return nothing
        end

end

function alarms(name::String,period::Int64=60 * 1000 * 60 * 23)
    # rsiAlertDaily(name,period)
    period == 60 * 1000 * 60 * 23 && begin
    
        dailyIndicatorStatus[name] = dailyIndicators(name)
        # if !haskey(dailyIndicatorStatus1,name)
        dailyIndicatorStatus1[name] = dailyIndicators(name,1)

        dailyIndicatorStatus2[name] = dailyIndicators(name,2)
        # end 

    end
end

rsiAlertDailyList = Dict()
rsiAlertOneminList = Dict()
rsiAlertFiveminList = Dict()
function rsiAlertDaily(name::String,period::Int64=60 * 1000 * 60 * 23)
    vv = getRsiRaw(name,period)
    length(vv) < 10 && return
    v = vv[end]
    if  v < 33 
         if period == 60 * 1000 * 60 * 23
            rsiAlertDailyList[Dates.now()] = name
         elseif period == 60 * 1000
            rsiAlertOneminList[Dates.now()] = name
         elseif period == 60 * 1000 * 5
            rsiAlertFiveminList[Dates.now()] = name
         end
    end
end

macALertList = Dict()
function macAlertDaily(name::String,period::Int64=60 * 1000 * 60 * 23)
    mac = getRawMacd(name,period)
    length(mac[1]) <14 && return
    pevDays = 0
    if mac[3][end-1 - pevDays]<=0 && mac[3][end-pevDays] >0
        
        !haskey(macALertList,name) && begin
            macALertList[name] = Dict()
        end 
        
        macALertList[name][period] = Dates.now()

    end
end

 

# priceTable, quTable, infoTable = QuHistory.loadQuHistory("شستا" , "20221122",false)

# emptyBoxMap("شستا")

# dt = parse(Date,"2022-11-22")
# lastvol=0
# for r in eachrow(priceTable[2:end,:])
#     addValueTo("شستا"  , r.last, DateTime(dt,r.time), trunc(Int64,r.volume-lastvol))
#     lastvol = r.volume
# end

# include("Utils.jl")
# using TimeSeries

# ta = TimeArray(map(r->r.time,boxMap["شستا"].oneMin.bars),map(r-> r.close, boxMap["شستا"].oneMin.bars ))

# TimeSeries.rename!(ta,:Close)

# getRsi(ta,14)

# df = StockHistory.loadHistory("شستا")


 
 
# loadDailyData("فسبزوار")

# esi = getRsiRaw("فسبزوار")

# loadDailyData("شستا")
 

# alarms("وبملت")
 

# x = dailyIndicatorStatus["وبملت"]

# boxMap["وبملت"].daily.bars[end]



# map(x-> replace("$(x)","Stat"=>"") ,collect(keys(x)))

 

# loadMinutesData("وبملت")

# loadMinutesData("شستا")


 
 
for n in allNemads()
    isnothing(n) && continue
    loadDailyData(n.shortname)
    loadMinutesData(n.shortname)
end

 
loadTodaysTransaction(0)


  



for n in keys(boxMap)
    alarms(n)
    # res = getHawkRaw(n)
    # if res[2][end] < res[3][end]
    #     @info "$(n)"
    # end
end



 
getIndexByPeriod(boxMap["فاذر"].fiveMin,DateTime(Dates.today(),Time(6,0,0)),DateTime(Dates.today(),Time(13,0,0)))
 


 
 



# two chalkins crossed 
starTime = DateTime(Dates.today()+Dates.Day(-2),Time(8,0,0))
endTime = DateTime(Dates.today()+Dates.Day(-2),Time(13,0,0))
for (n,box) in boxMap
    chk1 = getChalkinRaw(n,60*1000)
    adx1 = getAdxRaw(n,60*1000)
     
    one = box.oneMin
    five = box.fiveMin
 
    chk5 = getChalkinRaw(n,60*1000*5)
    adx5 = getAdxRaw(n,60*1000*5)

    super1 = getSuperTrendRaw(n,60*1000)
    super5 = getSuperTrendRaw(n,60*1000)

    isnothing(super1) && return
    isnothing(super5) && return
    length(super5[1]) < 10 && return
    length(super1[1]) < 10 && return

    indx1 = getIndexByPeriod(one,starTime,endTime) 
    (length(indx1) < 3 || isnothing(chk1) || isnothing(chk5)) && continue
    for i in 2:length(indx1)
        currChk1 = chk1[indx1[i]]
        prevChk1 = chk1[indx1[i-1]] 
        currAdx = adx1[indx1[i]]
        prevAdx = adx1[indx1[i-1]]

        currSuper1 = super1[2][indx1[i]]
        prevSuper1 = super1[2][indx1[i-1]]

        if currChk1 > 0 && prevChk1 < 0 && currSuper1 == 1 && prevSuper1 ==0
            bar = one.bars[indx1[i]]
            indx5 = getIndexByPeriod(five,starTime,bar.time) 
            res = chk5[indx5]

            if length(res) > 1 &&  res[end] > 0 && res[end-1] <0  
                @info "$(n) at $(Time(bar.time))"
                break
            end
        end
    end 
end

# zlema5 for half hour  is above
starTime = DateTime(Dates.today()-Dates.Day(0),Time(8,0,0))
endTime = DateTime(Dates.today()-Dates.Day(0),Time(9,30,0))

for (n,box) in boxMap
    zl = getZlemaRaw(n,60*1000*5)
     
    ( isnothing(zl) || length(zl) < 20 ) && continue
    
    indx1 = getIndexByPeriod(box.fiveMin,starTime,endTime) 
    length(indx1) < 3 && continue
    bl = false
    bars = box.fiveMin.bars
    prices = []
    for i in indx1
        push!(prices,bars[i].close)
        if bars[i].close < zl[i]
            bl = true

            break
        end
    end
    
    
    if !bl
        if length(prices) < 3
            continue
        end
        p1 = prices[1]
        bl = false
        for i in 2:length(prices)
            if p1 != prices[i]
                bl = true
                break
            end 
        end
        if bl
            @info n
        end
    end 
end



# find nemads which its obv crosses zero 

starTime = DateTime(Dates.today()-Dates.Day(2),Time(8,0,0))
endTime = DateTime(Dates.today()-Dates.Day(2),Time(13,30,0))
for (n,box) in boxMap 
    obv = getObvRaw(n,60*1000)
    isnothing(obv) && break
    length(obv) < 20 && break

    indx1 = getIndexByPeriod(box.oneMin,starTime,endTime) 
    length(indx1) < 3 && return
    obv_ = obv[indx1]
    for i in 2:length(obv_)
        if obv_[i-1] <0 && obv_[i] >0
            @info n
            break
        end
    end

end


# View inactive nemads
aadt = Dates.today()
for (n,box) in boxMap
    if Date(box.daily.bars[end].time) != aadt
        @info n
    end
end


 



# investigating intra day trading
startTime = DateTime(Dates.today()+Dates.Day(-3),Time(8,58,50))
endTime = DateTime(Dates.today()+Dates.Day(-3),Time(12,58,50))
num = 0
for (n,box) in boxMap
    nem = returnNemad(n)
     nem.group ∈ [3,4] && continue
    bars1 = box.oneMin.bars
    bars5 = box.fiveMin.bars
    oneTime = 60 * 1000
    fiveTime = oneTime * 5
    zlema1 = getZlemaMedRaw(n,oneTime)
    super1 = getSuperTrendRaw(n,oneTime)
    force1 = getForceRaw(n,oneTime)
    chalkin1 = getChalkinRaw(n,oneTime)
    chandL1 = getChandelierRaw(n,true,oneTime)
    chandS1 = getChandelierRaw(n,false,oneTime)
    # @info "h"
    (isnothing(force1) || length(force1) < 14 ) && continue
    # @info "g"
    (isnothing(chalkin1) || length(chalkin1) < 14 ) && continue
    # @info "f" 
    (isnothing(zlema1) || length(zlema1) < 14 ) && continue
    # @info "e"
    # (isnothing(chandL1) || length(chandL1) < 14 ) && continue
    # @info "d"
    # (isnothing(chandS1) || length(chandS1) < 14 ) && continue
    # @info "c"
    (isnothing(super1) || length(super1) != 2 || length(super1[2]) < 14 ) && continue

    indx1 = getIndexByPeriod(box.oneMin,startTime,endTime)
    # @info "b"
    (isnothing(indx1) || length(indx1) < 3 ) && continue
    # @info "a"
 
    for i in 2:length(indx1)-1
        ci = indx1[i]
        pi = indx1[i-1]
        ni = indx1[i+1]
        Time(bars1[ci].time) >= Time(12,15,0) && break
        mmm = minimum(( map(b-> trunc(Int64, b.low) ,bars1[indx1[1:i]])))
        mxx = maximum(( map(b-> trunc(Int64, b.high) ,bars1[indx1[i:end]])))

        if force1[pi] <=0 && force1[ci] > 0 &&
            # force1[pi] * -2 < force1[ci] &&
            # force1[ni] > force1[ci] &&
            chalkin1[pi] <=0 && chalkin1[ci] > 0 &&
            (super1[2])[ci] == 1 &&
            (bars1[ci].close + bars1[ci].close )/2 > zlema1[ci]  
            # bars1[ci].close > chandL1[ci] &&
            # bars1[ci].close > chandS1[ci] 
                 
                indx5 = getIndexByPeriod(box.fiveMin, startTime ,bars1[ci].time + Dates.Minute(5)  )
                


                isnothing(indx5) && continue
                length(indx5) < 2 && continue

                force5 = getForceRaw(n,fiveTime)[indx5]
                zlema5 = getZlemaRaw(n,fiveTime)[indx5]
                super5 = getSuperTrendRaw(n,fiveTime)
                super5 = super5[2]
                super5 = super5[indx5]

                if super5[end] == 1   && bars5[indx5[end]].low > zlema5[end] && force5[end] >0 && force5[end-1] <=0   
                if givePercentSigned( bars1[ci].close , mmm ) < 2.85
                    @info "$(n) at $(Time(bars1[ci].time)) min-perc: $(givePercentSigned( bars1[ci].close , mmm )) max-perc: $(givePercentSigned(mxx ,bars1[ci].close  )) "
                end
                end
            
            
        end

    end

end

@info num


function isForceCrossed(name,pevDays = 0)
    frc = getForceRaw(name)
    isnothing(frc) && return false
    length(frc) <14 && return false 
    if frc[end-1 - pevDays]<=0 && frc[end-pevDays] >=0
        return true
    end
    return false
end

#Force is below in prevDays
for (n,box) in boxMap
    if isForceCrossed(n)
        @info n
    end
end

 

function isKlingerCrossed(name,pevDays = 0)
    kl = getKlingerRaw(name)
    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]<=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end

#Klinger in prevDays
for (n,box) in boxMap
    if isKlingerCrossed(n)
        @info n
    end
end


function isDiDiCrossed(name,pevDays = 0)
    didi = getDiDIRaw(name)
    isnothing(didi) && return false
    length(didi) != 2 && return false
    length(didi[1]) < 14 && return false
     
    if didi[2][end-1 - pevDays]<=didi[1][end-1 - pevDays]  && didi[2][end - pevDays]>=didi[1][end - pevDays]
        return true
    end
    return false
end

#didi in prevDays
for (n,box) in boxMap
    if isDiDiCrossed(n)
        @info n
    end
end


function isVigorCrossed(name,pevDays = 0)
    rvi = getRVIRaw(name)
    isnothing(rvi) && return false
    length(rvi[1]) < 14 && return false
    
    if rvi[1][end-1 - pevDays] <= rvi[2][end-1 - pevDays]  && rvi[1][end - pevDays] >= rvi[2][end - pevDays]
        return true
    end
    return false
end

#Vigor in prevDays
for (n,box) in boxMap
    if isVigorCrossed(n)
        @info n
    end
end


function isRsiBelow(name,pevDays = 0)
    rsi = getRsiRaw(name)
    isnothing(rsi) && return false
    length(rsi) < 14  &&   return false
    rsi[end-pevDays] < 32 && begin
        return true
    end
    return false
end

# rsi is below 33 in prevDays
for n in allNemads() 
    if isRsiBelow(n.shortname)
        @info n.shortname
    end
end
 

function isMacdCrossed(name,pevDays = 0)
    mac = getRawMacd(name)
    isnothing(mac) && return false
    length(mac[1]) <14 && return false
     
    if mac[3][end-1 - pevDays]<=0 && mac[3][end-pevDays] >=0
        return true
    end
    return false
end

#Macd is below in prevDays
for n in allNemads()
    if isMacdCrossed(n.shortname)
        @info n.shortname
    end
end


function isChalkinCrossed(name,pevDays = 0)
    chk = getForceRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if chk[end-1 - pevDays]<=0 && chk[end-pevDays] >=0
        return true
    end
    return false
end

#Chalkin is crossed in prevDays
for n in allNemads()
    if isChalkinCrossed(n.shortname)
        @info n.shortname
    end
end


function isSuperCrossed(name,pevDays = 0)
    super = getSuperTrendRaw(name)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==0 && (super[2])[end-pevDays] ==1
        return true
    end
    return false
end

function isSuperMedCrossed(name,pevDays = 0)
    super = getSuperTrendRawMed(name)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==0 && (super[2])[end-pevDays] ==1
        return true
    end
    return false
end
function isSuperLongCrossed(name,pevDays = 0)
    super = getSuperTrendRawLong(name)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==0 && (super[2])[end-pevDays] ==1
        return true
    end
    return false
end



#SuperTrend is crossed in prevDays
for n in allNemads()
    if isSuperLongCrossed(n.shortname)
        @info n.shortname
    end
end


function isStochasticBelow(name,pevDays = 0)
    kl = getStochasticRaw(name)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if   kl[1][end - pevDays]<=33
        return true
    end
    return false
end

function isStochasticCrossed(name,pevDays = 0)
    kl = getStochasticRaw(name)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]<=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end

#Stochastic in prevDays
for (n,box) in boxMap
    if isStochasticBelow(n)
        @info n
    end
end


function isKnowSureCrossed(name,pevDays = 0)
    kl = getKSTRaw(name)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]<=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end


#Know in prevDays
for (n,box) in boxMap
    if isKnowSureCrossed(n,0)
        @info n
    end
end


 
function isCCIAbove(name,pevDays = 0)
    chk = getCCIRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] >=90 && chk[end-pevDays-1] <=90
        return true
    end
    return false
end


#CCI is crossed ablove 90 in prevDays
for n in keys(boxMap)
    if isCCIAbove(n)
        @info n 
    end
end

function isZlemaCrossed(name,pevDays = 0)
    zlema = getZlemaRaw(name)
    isnothing(zlema) && return false
    length(zlema) <14 && return false 
    bar = boxMap[name].daily.bars[end-pevDays]
    prevBar = boxMap[name].daily.bars[end-1-pevDays]
    if  zlema[end-pevDays] < bar.close && zlema[end-pevDays-1] > prevBar.close   && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  )
        return true
    end
    return false
end

function isZlemaCrossedMed(name,pevDays = 0)
    zlema = getZlemaMedRaw(name)
    isnothing(zlema) && return false
    length(zlema) <14 && return false 
    bar = boxMap[name].daily.bars[end-pevDays]
    prevBar = boxMap[name].daily.bars[end-1-pevDays]
    if  zlema[end-pevDays] < bar.close && zlema[end-pevDays-1] > prevBar.close   && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  )
        return true
    end
    return false
end

function isZlemaCrossedLong(name,pevDays = 0)
    zlema = getZlemaLongRaw(name)
    isnothing(zlema) && return false
    length(zlema) <14 && return false 
    bar = boxMap[name].daily.bars[end-pevDays]
    prevBar = boxMap[name].daily.bars[end-1-pevDays]
    if  zlema[end-pevDays] < bar.close && zlema[end-pevDays-1] > prevBar.close   && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  )
        return true
    end
    return false
end


#CCI is crossed ablove 90 in prevDays
for n in keys(boxMap)
    if isZlemaCrossedLong(n)
        @info n 
    end
end

 
function isSchaffUp(name,pevDays = 0)
    chk = getSchaffRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] >=50 && chk[end-pevDays-1] <=50 && ( chk[end-pevDays] - chk[end-pevDays-1]) > 13
        return true
    end
    return false
end


function isSchaffBelow(name,pevDays = 0)
    chk = getSchaffRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] <=7  
        return true
    end
    return false
end

function isHawkeye(name,result=[1],pevDays = 0)
    hawk = getHawkRaw(name)
    isnothing(hawk) && return false
    length(hawk[1]) - pevDays < 4 && return false
    if hawk[1][end-pevDays] ∈ result
        return true
    end

    return false
end
function isHawkeyeGreen(name,pevDays = 0)
    return isHawkeye(name,[1],pevDays)
end

function isHawkeyeRed(name,pevDays = 0)
    return isHawkeye(name,[-1],pevDays)
end
function isHawkeyeCrossedGreen(name,pevDays = 0)
    return isHawkeye(name,[0,-1],pevDays+1) && isHawkeye(name,[1],pevDays)
end
function isHawkeyeCrossedRed(name,pevDays = 0)
    return isHawkeye(name,[0,1],pevDays+1) && isHawkeye(name,[-1],pevDays)
end

for n in keys(boxMap)
    if isHawkeyeRed(n)
        @info n 
    end
end

function isWeisWave(name,result=1,pevDays = 0)
    weis = getWeisRaw(name)
    isnothing(weis) && return false
    length(weis[3]) - pevDays < 4 && return false
    if weis[3][end-pevDays] == result
        return true
    end
    return false
end

function isWeisGreen(name,pevDays = 0)
    return isWeisWave(name,1,pevDays)
end
function isWeisRed(name,pevDays = 0)
    return isWeisWave(name,-1,pevDays)
end
function isWeisCrossedGreen(name,pevDays = 0)
    return isWeisWave(name,-1,pevDays+1) && isWeisWave(name,1,pevDays)
end
function isWeisCrossedRed(name,pevDays = 0)
    return isWeisWave(name,1,pevDays+1) && isWeisWave(name,-1,pevDays)
end



for n in keys(boxMap)
    if isWeisGreen(n)
        @info n 
    end
end


function checkIntraDayForFive(name)
# intra filter for five min
startTime = DateTime(Dates.today()+Dates.Day(0),Time(9,20,50))
endTime = DateTime(Dates.today()+Dates.Day(0),Time(12,58,50)) 
series = boxMap[name].fiveMin
bars = boxMap[name].fiveMin.bars
type5 = 60*1000*5
klinger5 = getKlingerRaw(name,type5)
schaff5 = getSchaffRaw(name,type5)
stoch5 = getStochasticRaw(name,type5)
vigor5 = getRVIRaw(name,type5)
know5 = getKSTRaw(name,type5)
didi5 = getDiDIRaw(name,type5)
force5 = getForceRaw(name,type5)
indx5 = getIndexByPeriod(series,startTime,endTime)
length(indx5) < 3 && return
(isnothing(klinger5) || length(klinger5[1])<14) && return
for i in 2:length(indx5)
    cInd = indx5[i]
    pInd = indx5[i-1]
    if schaff5[cInd] >= 50 && schaff5[pInd] <= 50 &&
        force5[cInd] > force5[pInd]
          klinger5[1][cInd] >= klinger5[2][cInd] && klinger5[1][pInd] <= klinger5[2][pInd] &&
          ( (know5[1][cInd] >= know5[2][cInd] && know5[1][pInd] <= know5[2][pInd]) || 
            (know5[1][pInd] >= know5[2][pInd] && know5[1][pInd-1] <= know5[2][pInd-1])
          ) && 
          (
            (stoch5[1][cInd] >= stoch5[2][cInd] && stoch5[1][pInd] <= stoch5[2][pInd])  ||
            (didi5[1][cInd] >= didi5[2][cInd] && didi5[1][pInd] <= didi5[2][pInd]) ||
            (vigor5[1][cInd] >= vigor5[2][cInd] && vigor5[1][pInd] <= vigor5[2][pInd])  

           ) && indx5[end] == length(bars)
        @info "ok: $(name) at $(bars[cInd].time)"
         
    end
end 
end

for name in keys(boxMap)
    checkIntraDayForFive(name)
end





function isRsiBelowPeriod(name,pevDays = 0)
    rsi = getRsiRaw(name)
    isnothing(rsi) && return false
    st = length(rsi) - pevDays
    st < 14  &&   return false
    for i in st:length(rsi)
        rsi[i] > 60 &&   return false 
    end
    return true
end



s4 = Set()
for n in keys(Main.boxMap)
    if isKnowSureCrossed(n,1)
        push!(s4,n)
        # @info n
    end
end


@js_ Main.overallWindow onlyNemads($(collect(s4)))


import CSV
function writeForDailyMt4(name)
    bars = boxMap[name].daily.bars
    data = []
    for b in bars
        push!(data,(replace("$(Date(b.time))", "-"=>".") ,Time(6,0,0), b.open,b.high,b.low,b.close,b.volume ) )
    end
    CSV.write("/Users/ghaemifard/Desktop/mt4Data/bars.csv",DataFrame(data);header = false)
end
function writeForFiveMt4(name)
    bars = boxMap[name].fiveMin.bars
    data = []
    for b in bars
        push!(data,(replace("$(Date(b.time))", "-"=>".") ,Time(bar.time), b.open,b.high,b.low,b.close,b.volume ) )
    end
    CSV.write("/Users/ghaemifard/Desktop/mt4Data/bars5.csv",DataFrame(data);header = false)
end
function writeForOneMt4(name)
    bars = boxMap[name].oneMin.bars
    data = []
    for b in bars
        push!(data,(replace("$(Date(b.time))", "-"=>".") ,Time(bar.time), b.open,b.high,b.low,b.close,b.volume ) )
    end
    CSV.write("/Users/ghaemifard/Desktop/mt4Data/bars1.csv",DataFrame(data);header = false)
end


writeForDailyMt4("وتجارت")



rsiList = Set()
macdList = Set()
num = 0
for n in allNemads()
    
    n.group ∈ [3,4] && continue
    try
        rsi=getRsiRaw(n.shortname)
        
        if ( rsi[end-1-num] <= 50 && rsi[end-num] > 50)
            push!(rsiList,n.shortname) 
            # @info n.shortname
        end 
    
    isma=isMacdCrossed(n.shortname,num)
    
    if ( isma)
       push!(macdList,n.shortname) 
        # @info n.shortname
    end
catch
end
end

for n in intersect(macdList,rsiList)
    @info n
end




@js_ overallWindow onlyNemads($(intersect(macdList,rsiList)))

  


