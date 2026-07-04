
include("MySeries.jl")
abstract type Indicator end

 
mutable struct EmaIndicator <: Indicator
    name::String 
    series::Seriess
    barCount::Int64 
    multiplier::Float64
    result::Vector{Float64}
end


mutable struct EmaIndicator2 <: Indicator
    name::String  
    input::Indicator
    barCount::Int64 
    multiplier::Float64
    result::Vector{Float64}
end
mutable struct SMAIndicator2 <: Indicator
    name::String
    input::Indicator
    barCount::Int64
    result::Vector{Float64}
end

mutable struct LossIndicator <: Indicator
    name::String 
    series::Seriess 
    result::Vector{Float64}
end
mutable struct LossIndicator2 <: Indicator
    name::String 
    input::Indicator 
    result::Vector{Float64}
end
mutable struct GainIndicator <: Indicator
    name::String 
    series::Seriess 
    result::Vector{Float64}
end
mutable struct GainIndicator2 <: Indicator
    name::String 
    input::Indicator 
    result::Vector{Float64}
end
 
mutable struct RsiIndicator <:Indicator
    name::String 
    
    gainEma::Indicator
    lossEma::Indicator
    series::Seriess
    barCount::Int64
    result::Vector{Float64}
end
mutable struct RsiIndicator2 <:Indicator
    name::String 
    
    gainEma::EmaIndicator2
    lossEma::EmaIndicator2
    input::Indicator
    barCount::Int64
    result::Vector{Float64}
end

mutable struct MACDIndicator <: Indicator
    name::String 
    shortEma::Indicator
    longEma::Indicator
    series::Seriess
    result::Vector{Float64}
end
mutable struct HistogramMacdIndicator <: Indicator
    name::String 
    macd::MACDIndicator
    signal::Indicator
    result::Vector{Float64}
end

mutable struct TrueRangeIndicator <: Indicator
    name::String 
    series::Seriess  
    result::Vector{Float64}
end

mutable struct OnBalanceVolumeIndicator <: Indicator
    name::String 
    series::Seriess  
    result::Vector{Float64}
end

mutable struct CloseLocationValueIndicator <: Indicator
    name::String 
    series::Seriess  
    result::Vector{Float64}
end

mutable struct AccDistIndicator <: Indicator
    name::String
    input::CloseLocationValueIndicator
    result::Vector{Float64}
end

mutable struct ChaikinIndicator <: Indicator
    name::String
    emaShort::EmaIndicator2
    emaLong::EmaIndicator2
    result::Vector{Float64}
end

mutable struct ZLEMAIndicator <: Indicator
    name::String
    barCount::Int64
    multiplier::Float64
    lag::Int64
    input::Indicator
    series::Seriess
    result::Vector{Float64}
end


mutable struct ZLEMAIndicator2 <: Indicator
    name::String
    nInput::Indicator
    barCount::Int64
    multiplier::Float64
    lag::Int64
    input::Indicator
    series::Seriess
    result::Vector{Float64}
end



mutable struct SMAIndicator <: Indicator
    name::String
    series::Seriess
    barCount::Int64
    result::Vector{Float64}
end

mutable struct HighestHighIndicator <: Indicator
    name::String
    series::Seriess
    barCount::Int64
    result::Vector{Float64}
end

mutable struct HighestHighIndicator2 <: Indicator
    name::String
    input::Indicator
    barCount::Int64
    result::Vector{Float64}
end

mutable struct LowestLowIndicator <: Indicator
    name::String
    series::Seriess
    barCount::Int64
    result::Vector{Float64}
end
mutable struct LowestLowIndicator2 <: Indicator
    name::String
    input::Indicator
    barCount::Int64
    result::Vector{Float64}
end


mutable struct ChandelierExitIndicator <: Indicator
    name::String
    series::Seriess
    atr::EmaIndicator2
    highest::HighestHighIndicator
    lowest::LowestLowIndicator
    type::Int64
    multiplier::Int64
    result::Vector{Float64}
    result2::Vector{Bool}
end

mutable struct SuperTFinalUpperBand <: Indicator
    name::String
    series::Seriess
    atr::EmaIndicator2
    multiplier::Int64
    result::Vector{Float64}
end
mutable struct SuperTFinalLowerBand <: Indicator
    name::String
    series::Seriess
    atr::EmaIndicator2
    multiplier::Int64
    result::Vector{Float64}
end

mutable struct SuperTrend <: Indicator
    name::String
    series::Seriess
    finalLower::SuperTFinalLowerBand
    finalUpper::SuperTFinalUpperBand
    result::Vector{Float64}
    result2::Vector{Bool}
end

mutable struct MinusDMIIndicator <: Indicator
    name::String
    series::Seriess
    result::Vector{Float64}
end
mutable struct PlusDMIIndicator <: Indicator
    name::String
    series::Seriess
    result::Vector{Float64}
end


mutable struct DIIndicator <: Indicator
    name::String
    series::Seriess
    barCount::Int64
    atr::EmaIndicator2
    dmi::Indicator
    result::Vector{Float64}
end

mutable struct DXIndicator <: Indicator
    name::String
    series::Seriess
    barCount::Int64
    plusDI::DIIndicator
    minusDI::DIIndicator
    result::Vector{Float64}
end
mutable struct ForceIndex <: Indicator
    name::String
    series::Seriess
    result::Vector{Float64}
end

mutable struct NumeratorRVI <: Indicator
    name::String
    series::Seriess
    result::Vector{Float64}
end
mutable struct DenominatorRVI <: Indicator
    name::String
    series::Seriess
    result::Vector{Float64}
end
mutable struct RelativeVigor <: Indicator
    name::String
    nomi::Indicator
    denomi::Indicator
    result::Vector{Float64}
    result2::Vector{Float64}
end

mutable struct StochasticIndicator <: Indicator
    name::String
    hHigh::HighestHighIndicator
    lLow::LowestLowIndicator
    series::Seriess
    result::Vector{Float64}
end

mutable struct StochasticIndicator2 <: Indicator
    name::String
    input::Indicator
    hHigh::HighestHighIndicator2
    lLow::LowestLowIndicator2
    result::Vector{Float64}
end
mutable struct SchaffIndicator <: Indicator
    name::String
    
    macd::MACDIndicator
    kMacd::StochasticIndicator2
    dMacd::Indicator

    result::Vector{Float64}
end

mutable struct IIIIndicator <: Indicator
    name::String
    series::Seriess
    result::Vector{Float64}
end

mutable struct RoCVIndicator <: Indicator
    name::String
    series::Seriess
    barCount::Int64
    result::Vector{Float64}
end

mutable struct DiDiIndicator <: Indicator
    name::String
    short::Indicator
    med::Indicator
    long::Indicator
    result::Vector{Float64}
    result2::Vector{Float64}
end

mutable struct KlingerTrend <: Indicator
    name::String
    series::Seriess 
    result::Vector{Float64}
end

mutable struct KlingerCM <: Indicator
    name::String
    series::Seriess 
    trend::KlingerTrend
    result::Vector{Float64}
end
mutable struct KlingerVolumeForce <: Indicator
    name::String
    series::Seriess 
    cm::KlingerCM
    result::Vector{Float64}
end
mutable struct KnowSureThing <: Indicator
    name::String
    series::Seriess
    roc1::Indicator
    roc2::Indicator
    roc3::Indicator
    roc4::Indicator  
    mult1::Int64
    mult2::Int64
    mult3::Int64
    mult4::Int64
    result::Vector{Float64}
end
mutable struct TypicalPrice <: Indicator
    name::String
    series::Seriess  
    result::Vector{Float64}
end
mutable struct MeanDeviation <: Indicator
    name::String
    series::Seriess
    barCount::Int64  
    avg::Indicator 
    result::Vector{Float64}
end

mutable struct MeanDeviation2 <: Indicator
    name::String
    input::Indicator
    barCount::Int64  
    avg::Indicator 
    result::Vector{Float64}
end

mutable struct CCIIndicator <: Indicator
    name::String
    input::MeanDeviation2 
    result::Vector{Float64}
end

mutable struct RangeIndicator <: Indicator
    name::String
    series::Seriess 
    result::Vector{Float64}
end
mutable struct VolumeIndicator <: Indicator
    name::String
    series::Seriess 
    result::Vector{Float64}
end
mutable struct HawkeyeVolume <: Indicator
    name::String
    avgVolume::Indicator
    avgRange::Indicator 
    series::Seriess 
    result::Vector{Float64}
end

mutable struct WaveDirection <: Indicator
    name::String
    series::Seriess 
    result::Vector{Float64}
end
mutable struct WeisWave <: Indicator
    name::String
    input::WaveDirection
    series::Seriess 
    result::Vector{Float64}
    result2::Vector{Float64}
end




indMap=Dict()
 


function getIndicatorResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name &&
                return i.result
        end 
    end
    return nothing
end

function returnHistoMacdIndicator(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name && begin
                h::HistogramMacdIndicator = i
                return h
            end
        end 
    end
    return nothing
end

function getMacdResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name && begin
                h::HistogramMacdIndicator = i
                return [h.macd.result,h.signal.result,h.result]
            end
                 
        end 
    end
    return nothing
end
function getRelativeVigorResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name && begin
                h::RelativeVigor = i
                return [h.result, h.result2]
            end 
        end 
    end
    return nothing
end
function getKlingerResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name && begin
                h::EmaIndicator2 = i
                return [h.input.result, h.result]
            end 
        end 
    end
    return nothing
end
function getStochasticResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name && begin
                h::EmaIndicator2 = i
                return [h.input.result, h.result]
            end 
        end 
    end
    return nothing
end

function getKSTResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name && begin
                h::SMAIndicator2 = i
                return [h.input.result, h.result]
            end 
        end 
    end
    return nothing
end

function getHawkeyeResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name && begin
                h::HawkeyeVolume = i
                return [h.result, h.avgVolume.input.result, h.avgVolume.result]
            end 
        end 
    end
    return nothing
end
function getWeisWaveResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name && begin
                h::WeisWave = i
                return [h.result, h.result2, h.input.result ]
            end 
        end 
    end
    return nothing
end


function getATRResult(series::Seriess,name::String)
    return getIndicatorResult(series,name)
end
function getChalkinResult(series::Seriess,name::String)
    return getIndicatorResult(series,name)
end
function getOBVResult(series::Seriess,name::String)
    return getIndicatorResult(series,name)
end
function getAccDistResult(series::Seriess,name::String)
    return getIndicatorResult(series,name)
end
function getChandelierResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name &&
                return [i.result,i.result2]
        end 
    end
    return nothing
end
function getZlemaResult(series::Seriess,name::String)
    return getIndicatorResult(series,name)
end
function getSuperTrendResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name &&
                return [i.result,i.result2]
        end 
    end
    return nothing
end

function getDidiResult(series::Seriess,name::String)
    haskey(indMap,series) && begin
        for i in indMap[series] 
            i.name == name &&
                return [i.result,i.result2]
        end 
    end
    return nothing
end
 






function deleteIndicators(series::Seriess)
    haskey(indMap,series) && begin
        empty!(indMap[series])
        pop!(indMap,series)
    end
end

function  addIndicator(series::Seriess,ind::Indicator)
    if !haskey(indMap,series)
        indMap[series] = Vector{Indicator}()
    end
    push!(indMap[series],ind)
end

function evalIndList(series::Seriess)
    haskey(indMap,series) && begin
        foreach( ind -> updateIndicator(ind),indMap[series])
    end
end

function createRsi(name::String,series::Seriess,barCount::Int64)
    loss = LossIndicator("",series, Vector{Float64}())
    gain = GainIndicator("",series, Vector{Float64}())
    # gainEma = EmaIndicator2("",gain,barCount,2.0 / (barCount+1.0),Vector{Float64}())
    # lossEma = EmaIndicator2("",loss,barCount,2.0 / (barCount+1.0),Vector{Float64}())

    # gainEma = SMAIndicator2("",gain,barCount ,Vector{Float64}())
    # lossEma = SMAIndicator2("",loss,barCount ,Vector{Float64}())



    gainEma = ZLEMAIndicator2("",gain,barCount,2.0/(barCount+1), trunc( Int64 , ((barCount-1)/2.0)-.5 ),SMAIndicator2("",gain,barCount ,Vector{Float64}()),series,Vector{Float64}())
    lossEma = ZLEMAIndicator2("",loss,barCount,2.0/(barCount+1), trunc( Int64 , ((barCount-1)/2.0)-.5 ),SMAIndicator2("",loss,barCount ,Vector{Float64}()),series,Vector{Float64}())

    
    
    rsi = RsiIndicator(name,gainEma,lossEma,series,barCount,Vector{Float64}())
    return rsi
end

function createChalkinIndicator(name::String,series::Seriess,shortBarCount=3,longBarCount=10)
    adi = createAccDistIndicator("",series)
    shEma = EmaIndicator2("",adi,shortBarCount,2.0 / (shortBarCount+1.0),Vector{Float64}())
    lngEma = EmaIndicator2("",adi,longBarCount,2.0 / (longBarCount+1.0),Vector{Float64}())
    chi = ChaikinIndicator(name,shEma,lngEma,Vector{Float64}())
    return chi
end
function createChalkinIndicator2(name::String,series::Seriess,shortBarCount=3,longBarCount=10)
    adi = createAccDistIndicator("",series)
    shEma = EmaIndicator2("",adi,shortBarCount,2.0 / (shortBarCount+1.0),Vector{Float64}())
    lngEma = EmaIndicator2("",adi,longBarCount,2.0 / (longBarCount+1.0),Vector{Float64}())
    # chi = ChaikinIndicator(name,shEma,lngEma,Vector{Float64}())
    macd = MACDIndicator("",shEma,lngEma,series,Vector{Float64}())
    sig = EmaIndicator2("", macd, 9, 2.0 / (9+1.0), Vector{Float64}())
    hMacd = HistogramMacdIndicator(name,macd,sig,Vector{Float64}())
    return hMacd
end


function createAccDistIndicator(name::String,series::Seriess)
    cl = CloseLocationValueIndicator("",series,Vector{Float64}())
    accdist = AccDistIndicator(name,cl,Vector{Float64}())
    return accdist 
end
 

function createOBVIndicator(name::String,series::Seriess)
    obvi = OnBalanceVolumeIndicator(name,series,Vector{Float64}())
    return obvi
end

function createAverageTrueIndicator(name::String,series::Seriess,barCount::Int64)
    tr = TrueRangeIndicator("",series,Vector{Float64}())
    atr = EmaIndicator2(name,tr,barCount,2.0 / (barCount+1.0),Vector{Float64}())
    return atr
end
function createRoCVIndicator(name::String,series::Seriess,barCount::Int64)

    return RoCVIndicator(name,series,barCount,Vector{Float64}())
end


function createMacd(series::Seriess,shortBarCount,longBarCount)
    # short = EmaIndicator("",series,shortBarCount,2.0 / ( shortBarCount+1.0),Vector{Float64}())
    # long = EmaIndicator("",series,longBarCount, 2.0 / ( longBarCount+1.0),Vector{Float64}())
    
    short = createZLEMA("",series,shortBarCount)
    long = createZLEMA("",series,longBarCount)
    
    
    macd = MACDIndicator("",short,long,series,Vector{Float64}())
    return macd
end

function createHistogramMacd(name::String,macd::MACDIndicator,signalBarCount)
   
    # sig = EmaIndicator2("",macd,signalBarCount,2.0 / (signalBarCount+1.0),Vector{Float64}())
    
    sig = createZLEMA2("",macd.series,signalBarCount,macd)
    
    hMacd = HistogramMacdIndicator(name,macd,sig,Vector{Float64}())
    return hMacd
end

function createSMA(name::String,series::Seriess,barCount::Int64)
    sma = SMAIndicator(name,series,barCount,Vector{Float64}())
    return sma
end

function createZLEMA(name::String,series::Seriess,barCount::Int64)
    zlema = ZLEMAIndicator(name,barCount,2.0/(barCount+1), trunc( Int64 , ((barCount-1)/2.0)-.5 ),createSMA("",series,barCount),series,Vector{Float64}())
    return zlema
end
function createZLEMA2(name::String,series::Seriess,barCount::Int64,ind::Indicator)
    zlema = ZLEMAIndicator2(name,ind,barCount,2.0/(barCount+1), trunc( Int64 , ((barCount-1)/2.0)-.5 ),SMAIndicator2("",ind,barCount ,Vector{Float64}()),series,Vector{Float64}())
    return zlema
end


function createChandelierExit(name::String,series::Seriess,barCount=22,multiplier=3,type=1)
    atr = createAverageTrueIndicator("",series,barCount)
     
    hi = HighestHighIndicator("",series,barCount,Vector{Float64}())
    lo = LowestLowIndicator("",series,barCount,Vector{Float64}())
    cei = ChandelierExitIndicator(name,series,atr,hi,lo,type,multiplier,Vector{Float64}(),Vector{Bool}() )
   
     
    return cei
    
end

function createSuperTrend(name::String,series::Seriess,barCount=10,multiplier=3)
    atr = createAverageTrueIndicator("",series,barCount)
    upper = SuperTFinalUpperBand("",series,atr,multiplier,Vector{Float64}())
    lower = SuperTFinalLowerBand("",series,atr,multiplier,Vector{Float64}())

    super = SuperTrend(name,series,lower,upper,Vector{Float64}(),Vector{Bool}())
    return super
end

function createADXIndicator(name::String,series::Seriess,diBarCount,adxBarCount)
    plusDMI = PlusDMIIndicator("",series,Vector{Float64}())
    minusDMI = MinusDMIIndicator("",series,Vector{Float64}())
    atr = createAverageTrueIndicator("",series,diBarCount)
    emaPlusDmi = EmaIndicator2("",plusDMI,diBarCount, 2.0 / (diBarCount+1.0) ,Vector{Float64}())
    plusDI = DIIndicator("",series,diBarCount,atr,emaPlusDmi,Vector{Float64}())
    
    emaMinusDmi = EmaIndicator2("",minusDMI,diBarCount, 2.0 / (diBarCount+1.0) ,Vector{Float64}())
    minusDI = DIIndicator("",series,diBarCount,atr,emaMinusDmi,Vector{Float64}())
    
    dx = DXIndicator("",series,diBarCount,plusDI,minusDI,Vector{Float64}())
    adx = EmaIndicator2(name,dx,adxBarCount,2.0 / (adxBarCount+1.0),Vector{Float64}())
    return adx
end

function createForceIndex(name::String,series::Seriess,barCount::Int64)
    fi = ForceIndex("",series,Vector{Float64}())
    ema = EmaIndicator2(name,fi,barCount,2.0 / (barCount+1.0),Vector{Float64}())
    return ema
end
function createIntraIntenseIndex(name::String,series::Seriess)
     
    return IIIIndicator(name,series,Vector{Float64}())
end


function createRealtiveVigor(name::String,series::Seriess,barCount::Int64)
    nomi = NumeratorRVI("",series,Vector{Float64}())
    denomi = DenominatorRVI("",series,Vector{Float64}())
    smaNumi = EmaIndicator2("",nomi,barCount,2.0 / (barCount+1.0),Vector{Float64}())
    smaDenomi = EmaIndicator2("",denomi,barCount,2.0 / (barCount+1.0),Vector{Float64}())

    # smaNumi = SMAIndicator2("",nomi,barCount,Vector{Float64}())
    # smaDenomi = SMAIndicator2("",denomi,barCount,Vector{Float64}())
    
    rvi = RelativeVigor(name,smaNumi,smaDenomi,Vector{Float64}(),Vector{Float64}())
    return rvi
end

function createStochasticsIndicator(name::String,series::Seriess,barCount::Int64, dCount::Int64)
    hh = HighestHighIndicator("",series,barCount,Vector{Float64}())
    ll = LowestLowIndicator("",series,barCount,Vector{Float64}())
    st = StochasticIndicator("",hh,ll,series,Vector{Float64}())
    ema = EmaIndicator2(name,st,dCount,2.0/(dCount+1.0),Vector{Float64}())
    return ema
end

function createSchaffIndicator(name::String,series::Seriess,shortBarCount::Int64=15,longBarCount::Int64=80,barCount::Int64=10, dCount::Int64=3)
    macd = createMacd(series,shortBarCount,longBarCount)

    hh = HighestHighIndicator2("",macd,barCount,Vector{Float64}())
    ll = LowestLowIndicator2("",macd,barCount,Vector{Float64}())
    st = StochasticIndicator2("",macd,hh,ll,Vector{Float64}())
    ema = EmaIndicator2("",st,dCount,2.0/(dCount+1.0),Vector{Float64}())

    
    hh = HighestHighIndicator2("",ema,barCount,  Vector{Float64}())
    ll = LowestLowIndicator2("",ema,barCount,  Vector{Float64}())
    st = StochasticIndicator2("",ema,hh,ll,  Vector{Float64}())
    ema2 = EmaIndicator2(name,st,dCount,2.0/(dCount+1.0),  Vector{Float64}())

    return ema2


    # macd = createMacd(series,shortBarCount,longBarCount)

    # hh = HighestHighIndicator2("",macd,barCount,Vector{Float64}())
    # ll = LowestLowIndicator2("",macd,barCount,Vector{Float64}())
    # st1 = StochasticIndicator2("",macd,hh,ll,Vector{Float64}())
    # ema = SMAIndicator2("",st1,dCount,Vector{Float64}())

    
    # hh = HighestHighIndicator2("",ema,barCount,  Vector{Float64}())
    # ll = LowestLowIndicator2("",ema,barCount,  Vector{Float64}())
    # st = StochasticIndicator2("",ema,hh,ll,  Vector{Float64}())
    # ema2 = SMAIndicator2(name,st,dCount,  Vector{Float64}())
 

    # return ema2

end

function createDiDiIndicator(name::String,series::Seriess,shortBarCount::Int64=3,mediumBarCount::Int64=8,longBarCount::Int64=20)
    short = EmaIndicator("",series,shortBarCount,2.0/(shortBarCount+1.0),  Vector{Float64}())
    med = EmaIndicator("",series,mediumBarCount,2.0/(mediumBarCount+1.0),  Vector{Float64}())
    lon = EmaIndicator("",series,longBarCount,2.0/(longBarCount+1.0),  Vector{Float64}())

    didi = DiDiIndicator(name,short,med,lon,   Vector{Float64}() ,  Vector{Float64}())
    return didi
end

function createKlinger(name::String,series::Seriess,shortBarCount::Int64=34,longBarCount::Int64=55,signalBarCount::Int64=13)
    trend = KlingerTrend("", series, Vector{Float64}() )
    cm = KlingerCM("",series,trend,Vector{Float64}())
    vf = KlingerVolumeForce("",series,cm,Vector{Float64}())
     
    shEma = EmaIndicator2("",vf,shortBarCount,2.0 / (shortBarCount+1.0),Vector{Float64}())
    lngEma = EmaIndicator2("",vf,longBarCount,2.0 / (longBarCount+1.0),Vector{Float64}())
    
    macd = MACDIndicator("",shEma,lngEma,series,Vector{Float64}())
    klinger = EmaIndicator2(name, macd, signalBarCount, 2.0 / (signalBarCount+1.0), Vector{Float64}())
    return klinger
end

function createKnowSureThing(name::String,series::Seriess,rocBarCount1=2,rocBarCount2=3,rocBarCount3=4,rocBarCount4=5,smaBarCoun1=10,smabarCoun2=10,smaBarcount3=10,smaBarCount4=10,signal=7,mul1=1,mul2=2,mul3=3,mul4=4)
    roc1 = RoCVIndicator("",series,rocBarCount1,Vector{Float64}())
    roc2 = RoCVIndicator("",series,rocBarCount2,Vector{Float64}())
    roc3 = RoCVIndicator("",series,rocBarCount3,Vector{Float64}())
    roc4 = RoCVIndicator("",series,rocBarCount4,Vector{Float64}())

    # sma1 = SMAIndicator2("",roc1,smaBarCoun1,Vector{Float64}())
    # sma2 = SMAIndicator2("",roc2,smabarCoun2,Vector{Float64}())
    # sma3 = SMAIndicator2("",roc3,smaBarcount3,Vector{Float64}())
    # sma4 = SMAIndicator2("",roc4,smaBarCount4,Vector{Float64}())
 
    sma1 = EmaIndicator2("",roc1,smaBarCoun1, 2.0 / (smaBarCoun1+1.0),Vector{Float64}())
    sma2 = EmaIndicator2("",roc2,smabarCoun2, 2.0 / (smabarCoun2+1.0),Vector{Float64}())
    sma3 = EmaIndicator2("",roc3,smaBarcount3, 2.0 / (smaBarcount3+1.0),Vector{Float64}())
    sma4 = EmaIndicator2("",roc4,smaBarCount4, 2.0 / (smaBarCount4+1.0),Vector{Float64}())

    

    kst = KnowSureThing("",series,sma1,sma2,sma3,sma4,mul1,mul2,mul3,mul4,Vector{Float64}())

    return SMAIndicator2(name,kst,signal,Vector{Float64}())
end
function createCCI(name::String,series::Seriess,barCount=20)
    tp = TypicalPrice("",series,Vector{Float64}())
    sma = EmaIndicator2("",tp,barCount,2.0 / (barCount+1.0),Vector{Float64}())
    # sma = SMAIndicator2("",tp,barCount,Vector{Float64}())
    mean = MeanDeviation2("",tp,barCount,sma,Vector{Float64}())
    cci = CCIIndicator(name,mean,Vector{Float64}())
    return cci
end
function createHawkeye(name::String,series::Seriess,barCount=100)
    volInd = VolumeIndicator("",series,Vector{Float64}())
    rngInd = RangeIndicator("",series, Vector{Float64}() )
    avgVol = SMAIndicator2("",volInd,barCount, Vector{Float64}())
    avgRng = EmaIndicator2("",rngInd,barCount,2.0 / (barCount+1.0),Vector{Float64}() )
    hawk = HawkeyeVolume(name,avgVol,avgRng,series,Vector{Float64}())
    return hawk

end
function createWeiseWave(name::String,series::Seriess)
    wd =  WaveDirection("",series,Vector{Float64}())
    return WeisWave(name,wd,series,Vector{Float64}(),Vector{Float64}())
end



# function ema(series::Seriess, count ,index)
#     ema = []
#     size = length(series.bars)
#     size == 0 && return ema
#     push!(ema,series.bars[1].close)
#     size == 1 && return ema
#     multiplier = 2.0 / (count+1.0)
     
#     for i in 2:size
#         close = series.bars[i].close
#         val = ( (close - ema[i-1]) * multiplier) + ema[i-1]
        
#         push!(ema,val)
#     end

#     return ema
# end

# function updateEma(ema,series::Seriess, count)
#     szSeries = length(series.bars)
#     szEma = length(ema)
#     szSeries == 0 && return
#     szSeries == 1 && begin
#         push!(ema,series.bars[end].close)
#         return
#     end
#     multiplier = 2.0 / (count+1.0)
#     close = series.bars[end].close
    
#     if(szEma == szSeries)
#         val = ( (close - ema[end-1]) * multiplier) + ema[end-1]
#         ema[end] = val
#     elseif szEma == szSeries-1
#         val = ( (close - ema[end]) * multiplier) + ema[end]
#         push!(ema,val)
#     end

# end


function updateIndicator(ind::WeisWave)
   
    updateIndicator(ind.input)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    szSeries == 1 && szRes == 0 && begin
        push!(ind.result,0)
        push!(ind.result2,0)
        return
    end  
    szSeries == 1 && szRes == 1 && return

    theRes = 0
    theRes2 = 0

    w = ind.input.result[end]
    prevW =  ind.input.result[end-1]
    bar = getLastBar(ind.series)

    
    if(szRes == szSeries) 
        prevVol = ind.result[end-1]
        prevVol2 = ind.result2[end-1]

        if prevW==1
            if w ==-1
                theRes = 0
                theRes2 = bar.volume
            elseif w == 1
                 theRes = bar.volume + prevVol
                 theRes2 = 0
            end
        elseif prevW == -1
            if w ==-1
                theRes = 0
                theRes2 = bar.volume + prevVol2
            elseif w == 1
                theRes = bar.volume
                theRes2 = 0
            end 
        end
        

        ind.result[end] = theRes 
        ind.result2[end] = theRes2 
    elseif szRes == szSeries-1 
        prevVol = ind.result[end]
        prevVol2 = ind.result2[end]

        if prevW==1
            if w ==-1
                theRes = 0
                theRes2 = bar.volume
            elseif w == 1
                 theRes = bar.volume + prevVol
                 theRes2 = 0
            end
        elseif prevW == -1
            if w ==-1
                theRes = 0
                theRes2 = bar.volume + prevVol2
            elseif w == 1
                theRes = bar.volume
                theRes2 = 0
            end 
        end
        
        push!(ind.result,theRes) 
        push!(ind.result2,theRes2) 
    end
    
end

function updateIndicator(ind::WaveDirection)
   
    
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    szSeries == 1 && szRes == 0 && begin
        push!(ind.result,1)
        return
    end  
    szSeries == 1 && szRes == 1 && return

    bar = ind.series.bars[end]
    prevBar = ind.series.bars[end-1]
     
    theRes = 0

    if bar.close > prevBar.close
        theRes = 1
    elseif bar.close < prevBar.close
        theRes = -1
    else 
        if(szRes == szSeries) 
            theRes =  ind.result[end-1]
        elseif szRes == szSeries-1 
            theRes =  ind.result[end] 
        end
    end
    

    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1 
        push!(ind.result,theRes) 
    end
end

function updateIndicator(ind::HawkeyeVolume)
    
    updateIndicator(ind.avgRange)
    updateIndicator(ind.avgVolume)

    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries == 1 && szRes == 0 && begin
        push!(ind.result,0)
        return
    end 

    szSeries == 1 && szRes == 1 && return

    theRes = -2

    bar = ind.series.bars[end]
    prevBar = ind.series.bars[end-1]

    r = bar.high - bar.low
    avgR = ind.avgRange.result[end]
    v = bar.volume
    avgV = ind.avgVolume.result[end]

    pr = prevBar.high + prevBar.low
    m1 = pr / 2.0

    u1 = m1 + (prevBar.high - prevBar.low) / 3.6
    d1 = m1 - (prevBar.high - prevBar.low) / 3.6

    

    if (bar.close > m1) ||
        ( r > avgR && v > avgV && bar.close > u1 ) ||
        ( bar.high > prevBar.high && r < (avgR/1.5) && v < avgV ) ||
        ( bar.low < prevBar.low && r < (avgR/1.5) && v > avgV )
        
        theRes = 1
    end

    if (r > avgR && v > avgV && bar.close < d1) ||
        ( bar.close < m1 )

        theRes = -1
    end

    if (r > avgR && d1 < bar.close < u1 && avgV < v < avgV*1.5 && v > prevBar.volume) ||
        ( r < avgR / 1.5 && v < avgV / 1.5 ) ||
        ( d1 < bar.close < u1 )
        theRes  = 0
    end

   

    

     

    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1 
        push!(ind.result,theRes) 
    end
end

function updateIndicator(ind::VolumeIndicator)
   
    
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    bar = ind.series.bars[end]
     
    

    if(szRes == szSeries) 
        ind.result[end] = bar.volume  
    elseif szRes == szSeries-1 
        push!(ind.result,bar.volume) 
    end
end


function updateIndicator(ind::RangeIndicator)
   
    
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    bar = ind.series.bars[end]
    theRes = bar.high - bar.low
    

    if(szRes == szSeries) 
        ind.result[end] = theRes  
    elseif szRes == szSeries-1 
        push!(ind.result,theRes) 
    end
end


function updateIndicator(ind::CCIIndicator)
   
    updateIndicator(ind.input) 
    szSeries = length(ind.input.result)
    szRes = length(ind.result)

    szSeries == 0 && return

     
    theRes = 0
    typicPrice = ind.input.input.result[end]
    avgPrice = ind.input.avg.result[end]
    mean = ind.input.result[end]
    if mean != 0
        theRes = (typicPrice - avgPrice) / (mean * 0.015)
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes  
    elseif szRes == szSeries-1 
        push!(ind.result,theRes) 
    end
end



function updateIndicator(ind::MeanDeviation2)
   
    updateIndicator(ind.avg)
    updateIndicator(ind.input)
    szSeries = length(ind.input.result)
    szRes = length(ind.result)

    szSeries == 0 && return

    
    start = szSeries - ind.barCount + 1
    start = start < 1 ? 1 : start
    sm = 0 
    for i in start:szSeries
        sm += abs(ind.input.result[i] - ind.avg.result[i])
    end

    theRes = sm / (szSeries - start+1)

    if(szRes == szSeries) 
        ind.result[end] = theRes  
    elseif szRes == szSeries-1 
        push!(ind.result,theRes) 
    end

end

function updateIndicator(ind::MeanDeviation)
   
    updateIndicator(ind.avg)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    
    start = szSeries - ind.barCount + 1
    start = start < 1 ? 1 : start
    sm = 0 
    for i in start:szSeries
        sm += abs(ind.series.bars[i].close - ind.avg.result[i])
    end

    theRes = sm / (szSeries - start+1)

    if(szRes == szSeries) 
        ind.result[end] = theRes  
    elseif szRes == szSeries-1 
        push!(ind.result,theRes) 
    end

end

function updateIndicator(ind::TypicalPrice)
   
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    bar = getLastBar(ind.series)

    theRes = (bar.high + bar.low + bar.close) / 3.0

    if(szRes == szSeries) 
        ind.result[end] = theRes  
    elseif szRes == szSeries-1 
        push!(ind.result,theRes) 
    end

end


function updateIndicator(ind::KlingerVolumeForce)
    updateIndicator(ind.cm)

    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries==1 && szRes==0 && begin
        push!(ind.result, 0)
        return
    end
    szSeries==1 && szRes==1 && return

    cBar = ind.series.bars[end]
    pBar = ind.series.bars[end-1]
    dm = cBar.high - cBar.low
    theRes = 0
    

    if(szRes == szSeries) 
        if dm != ind.cm.result[end] 
            if dm == 0
                theRes = cBar.volume * 2 * ind.cm.trend.result[end] * 100
            else
                if ind.cm.result[end] != 0
                    theRes = cBar.volume * abs( 2 * ( ( dm/ind.cm.result[end] ) -1 )) * ind.cm.trend.result[end] * 100
                else
                    theRes = ind.result[end-1]
                end
            end
        end
        ind.result[end] = theRes  
    elseif szRes == szSeries-1 
        if dm != ind.cm.result[end] 
            if dm == 0
                theRes = cBar.volume * 2 * ind.cm.trend.result[end] * 100
            else
                if ind.cm.result[end] != 0
                    theRes = cBar.volume * abs( 2 * ( ( dm/ind.cm.result[end] ) -1 )) * ind.cm.trend.result[end] * 100
                else
                    theRes = ind.result[end]
                end
            end
        end
        push!(ind.result,theRes) 
    end 
end


function updateIndicator(ind::KnowSureThing)
   
    updateIndicator(ind.roc1)
    updateIndicator(ind.roc2)
    updateIndicator(ind.roc3)
    updateIndicator(ind.roc4)

    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries<=4 && szRes == szSeries-1 && begin
        push!(ind.result, 0)
        return
    end
    szSeries<=4 && szRes==szSeries  && return

    theRes = (ind.roc1.result[end] * ind.mult1) +
             (ind.roc2.result[end] * ind.mult2) +
             (ind.roc3.result[end] * ind.mult3) +
             (ind.roc4.result[end] * ind.mult4)




    if(szRes == szSeries) 
        ind.result[end] = theRes  
    elseif szRes == szSeries-1 
        push!(ind.result,theRes) 
    end


end
function updateIndicator(ind::KlingerCM)
   
    updateIndicator(ind.trend)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries==1 && szRes==0 && begin
        push!(ind.result, 0)
        return
    end
    szSeries==1 && szRes==1 && return
 
    dm = ind.series.bars[end].high - ind.series.bars[end].low
    dm_ = ind.series.bars[end-1].high - ind.series.bars[end-1].low

    
    theRes = 0
    if(szRes == szSeries) 
        cm_ = ind.result[end-1]
        if ind.trend.result[end] == ind.trend.result[end-1] 
            theRes = cm_ + dm
        else
            theRes = dm_ + dm
        end
        ind.result[end] = theRes  
    elseif szRes == szSeries-1 
        cm_ = ind.result[end]
        if ind.trend.result[end] == ind.trend.result[end-1] 
            theRes = cm_ + dm
        else
            theRes = dm_ + dm
        end
        push!(ind.result,theRes) 
    end

     
end

function updateIndicator(ind::KlingerTrend)
   
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries==1 && szRes==0 && begin
        push!(ind.result, -1)
        return
    end
    szSeries==1 && szRes==1 && return

    cBar = ind.series.bars[end]
    pBar = ind.series.bars[end-1]
    theRes = -1

    if cBar.close + cBar.high + cBar.low > pBar.close + pBar.high + pBar.low
        theRes = 1
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes  
    elseif szRes == szSeries-1 
        push!(ind.result,theRes) 
    end 
end



function updateIndicator(ind::DiDiIndicator)
    updateIndicator(ind.short)
    updateIndicator(ind.med)
    updateIndicator(ind.long)

    szSeries = length(ind.short.result)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries==1 && szRes==0 && begin
        push!(ind.result, 0)
        push!(ind.result2, 0)
        return
    end
    szSeries==1 && szRes==1 && return

    theRes = 0
    theRes2 = 0

    if ind.med.result[end] != 1
        theRes = ind.long.result[end] / (ind.med.result[end] -1) * 100
        theRes2 = ind.short.result[end] / (ind.med.result[end] -1) * 100
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes
        ind.result2[end] = theRes2

    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
        push!(ind.result2,theRes2)
    end 


end


function updateIndicator(ind::RoCVIndicator)
   
        szSeries = length(ind.series.bars)
        szRes = length(ind.result)
    
        szSeries == 0 && return
        szSeries==1 && szRes==0 && begin
            push!(ind.result, 0)
            return
        end
        szSeries==1 && szRes==1 && return
    

    
    bar = getLastBar(ind.series)

     
    theRes = 0

     
    startIndex = szSeries-ind.barCount +1
    startIndex = startIndex < 1 ? 1 : startIndex
    prevVol = ind.series.bars[startIndex].volume
    currVol = ind.series.bars[end].volume

    theRes = (currVol-prevVol) / prevVol * 100

    if(szRes == szSeries) 
        ind.result[end] = theRes

    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
    end 

end

function updateIndicator(ind::IIIIndicator)
   
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries==1 && szRes==0 && begin
        push!(ind.result,0)
        return
    end
    szSeries==1 && szRes==1 && return


    
    bar = getLastBar(ind.series)

    doubleClosed = 2 * bar.close
    highMinusLow = bar.high - bar.low
    highPlusLow = bar.high + bar.low
    theRes = 0
    highMinusLow != 0 && begin
        theRes = (doubleClosed - highPlusLow) / (highMinusLow * bar.volume)
    end
    

    if(szRes == szSeries) 
        ind.result[end] = theRes

    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
    end 

end


function updateIndicator(ind::SchaffIndicator)
    updateIndicator(ind.dMacd)
    updateIndicator(ind.kMacd)

    szSeries = length(ind.kMacd.result)
    szRes = length(ind.result)
    szSeries == 0 && return

    theRes = 0

    if ind.dMacd.result[end] != ind.kMacd.result[end]
    theRes = ((ind.macd.result[end] - ind.kMacd.result[end]) / 
                (ind.dMacd.result[end] - ind.kMacd.result[end])) * 100

    end
    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1  
        push!(ind.result,theRes)
    end 

end

function updateIndicator(ind::StochasticIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)
    szSeries == 0 && return

    updateIndicator(ind.lLow)
    updateIndicator(ind.hHigh)

    theRes = 0
    if ind.hHigh.result[end] != ind.lLow.result[end]
        theRes = ( ( ind.series.bars[end].close - ind.lLow.result[end] )  / 
                ( ind.hHigh.result[end] - ind.lLow.result[end] ) ) * 100
    elseif szRes >= 1 && szRes == szSeries -1
        theRes = ind.result[end] 
    elseif szRes > 1 && szRes == szSeries
        theRes = ind.result[end-1]

    end

    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1  
        push!(ind.result,theRes)
    end 

end


function updateIndicator(ind::StochasticIndicator2)
    updateIndicator(ind.input)
    updateIndicator(ind.lLow)
    updateIndicator(ind.hHigh)

    szSeries = length(ind.input.result)
    szRes = length(ind.result)
    szSeries == 0 && return

    
    theRes = 0
    if ind.hHigh.result[end] != ind.lLow.result[end]
        theRes = ( ( ind.input.result[end] - ind.lLow.result[end] )  / 
                ( ind.hHigh.result[end] - ind.lLow.result[end] ) ) * 100
    elseif szRes >= 1 && szRes == szSeries -1
                theRes = ind.result[end] 
    elseif szRes > 1 && szRes == szSeries
        theRes = ind.result[end-1]
    end
    if(szRes == szSeries) 
        # szRes > 1 && begin
        #     theRes = .5 * (theRes - ind.result[end-1]) + ind.result[end-1]
        # end
        ind.result[end] = theRes 
    elseif szRes == szSeries-1   
        # szRes >= 1 && begin
        #     theRes = .5 * (theRes - ind.result[end]) + ind.result[end]
        # end
        push!(ind.result,theRes)
    end 

end



function updateIndicator(ind::RelativeVigor)
    
    updateIndicator(ind.nomi)
    updateIndicator(ind.denomi)
 
    szSeries = length(ind.nomi.result)
    szRes = length(ind.result)
    szSeries == 0 && return
    
    theRes = ind.nomi.result[end] / ind.denomi.result[end]
    
    theSig = theRes

    
    
    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1  
        push!(ind.result,theRes)
    end 

    szSeries = length(ind.result)
    szRes = length(ind.result2)

    if szSeries >=4
        theSig = ((theRes) + 2*(ind.result[end-1]) + 2*(ind.result[end-2]) + (ind.result[end-3]) ) / 6
    elseif szSeries == 1 
        theSig = theRes
    elseif szSeries == 2
        theSig = ((theRes) + (ind.result[end-1]) ) / 2
    elseif szSeries == 3
        theSig = ((theRes) + 2*(ind.result[end-1]) + (ind.result[end-2]) ) / 4
    end

    if(szRes == szSeries) 
        ind.result2[end] = theSig 
    elseif szRes == szSeries-1  
        push!(ind.result2,theSig)
    end 


end
function updateIndicator(ind::DenominatorRVI)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)
    szSeries == 0 && return

    theRes = 0
    bar = ind.series.bars[end]
    if szSeries >=4
        theRes = ((bar.high - bar.low) + 2*(bar.high - ind.series.bars[end-1].low) + 2*(bar.high - ind.series.bars[end-2].low) + (bar.high - ind.series.bars[end-3].low) )/6
    elseif szSeries == 1 
        theRes = bar.high - bar.low
    elseif szSeries == 2
        theRes = ((bar.high - bar.low) + (bar.high - ind.series.bars[end-1].low) )/2
    elseif szSeries == 3
        theRes = ((bar.high - bar.low) + 2*(bar.high - ind.series.bars[end-1].low) + (bar.high - ind.series.bars[end-2].low) )/4
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1  
        push!(ind.result,theRes)
    end 

end


function updateIndicator(ind::NumeratorRVI)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)
    szSeries == 0 && return

    theRes = 0
    bar = ind.series.bars[end]
    if szSeries >=4
        theRes = ((bar.close - bar.open) + 2*(bar.close - ind.series.bars[end-1].open) + 2*(bar.close - ind.series.bars[end-2].open) + (bar.close - ind.series.bars[end-3].open) )/6
    elseif szSeries == 1 
        theRes = bar.close - bar.open
    elseif szSeries == 2
        theRes = ((bar.close - bar.open) + (bar.close - ind.series.bars[end-1].open) )/2
    elseif szSeries == 3
        theRes = ((bar.close - bar.open) + 2*(bar.close - ind.series.bars[end-1].open) + (bar.close - ind.series.bars[end-2].open) )/4
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes

    elseif szRes == szSeries-1  
        push!(ind.result,theRes)
    end 

end



function updateIndicator(ind::ForceIndex)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)
    szSeries == 0 && return
    szSeries==1 && szRes==1 && return
    
    szSeries==1 && szRes==0 && begin
        push!(ind.result,0)
        return
    end

    


    cBar = ind.series.bars[end]
    pBar = ind.series.bars[end-1]
    theRes = (cBar.close-pBar.close) * cBar.volume
    if(szRes == szSeries) 
        ind.result[end] = theRes

    elseif szRes == szSeries-1  
        push!(ind.result,theRes)
    end 

end


function updateIndicator(ind::DXIndicator)
     

    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return 

    updateIndicator(ind.minusDI)
    updateIndicator(ind.plusDI)

    pdi = ind.plusDI.result[end]
    mdi = ind.minusDI.result[end]
    theRes = 0
    if pdi + mdi != 0
        theRes = (abs(pdi-mdi) / (pdi + mdi)) * 100
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1  
        push!(ind.result,theRes)
    end 
 

end

function updateIndicator(ind::DIIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return 

    updateIndicator(ind.dmi)
    updateIndicator(ind.atr)

    szSeries == 1 && szRes == 1 && return
    szRes==0 && szSeries == 1 && begin
        push!(ind.result,0.0)
        return
    end
 

    theRes = (ind.dmi.result[end] / ind.atr.result[end]) * 100
    isnan(theRes) && begin
        theRes = 0
    end
    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1  
        push!(ind.result,theRes)
    end 


end

function updateIndicator(ind::MinusDMIIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    szSeries == 1 && szRes == 1 && return
    szRes==0 && szSeries == 1 && begin
        push!(ind.result,0.0)
        return
    end

    prevBar = ind.series.bars[end-1]
    bar = ind.series.bars[end]
    upMove = bar.high - prevBar.high
    downMove = prevBar.low - bar.low

    theRes = 0
    if downMove > upMove && downMove > 0
        theRes = downMove
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
    end 

end


function updateIndicator(ind::PlusDMIIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    szSeries == 1 && szRes == 1 && return
    szRes==0 && szSeries == 1 && begin
        push!(ind.result,0.0)
        return
    end

    prevBar = ind.series.bars[end-1]
    bar = ind.series.bars[end]
    upMove = bar.high - prevBar.high
    downMove = prevBar.low - bar.low

    theRes = 0
    if upMove > downMove && upMove > 0
        theRes = upMove
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes 
    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
    end 

end


function updateIndicator(ind::SuperTrend)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    
    bar = getLastBar(ind.series)
    updateIndicator(ind.finalLower)
    updateIndicator(ind.finalUpper)

    szSeries == 1 && begin
         
        # upper = ind.finalUpper.result[end] 
        # lower = ind.finalLower.result[end]
         
        theRes = 0
        theRes2 = false
        # if   bar.close < upper
        #     theRes = upper
        # elseif   bar.close > upper
        #     theRes = lower
        # elseif  bar.close > lower
        #     theRes = lower
        # elseif  bar.close < lower
        #     theRes = upper
        # end

        if szRes == 0
            push!(ind.result,theRes)
            push!(ind.result2,theRes2)
        else
            ind.result2[end] = theRes2
        end
        
        return
    end

    if szRes == szSeries 
        prev = ind.result[end-1]
        prevUpper = ind.finalUpper.result[end-1]
        upper = ind.finalUpper.result[end]
        prevLower = ind.finalLower.result[end-1]
        lower = ind.finalLower.result[end]
        
         
        theRes = 0
        theRes2 = false

        if prev == prevUpper && bar.close < upper
            theRes = upper
        elseif prev == prevUpper && bar.close >= upper
            theRes = lower
            theRes2 = true
        elseif prev == prevLower && bar.close >= lower
            theRes = lower
            theRes2 = true
        elseif prev == prevLower && bar.close < lower
            theRes = upper
        end
 
        ind.result[end] = theRes
        ind.result2[end] = theRes2 
        
        
    elseif szRes == szSeries-1 
         

        prev = ind.result[end]
        prevUpper = ind.finalUpper.result[end-1]
        upper = ind.finalUpper.result[end]
        prevLower = ind.finalLower.result[end-1]
        lower = ind.finalLower.result[end]

        theRes = 0
        theRes2 = false
         
        
        if prev == prevUpper && bar.close < upper
            theRes = upper
        elseif prev == prevUpper && bar.close >= upper
            theRes = lower
            theRes2 = true
        elseif prev == prevLower && bar.close >= lower
            theRes = lower
            theRes2 = true
        elseif prev == prevLower && bar.close < lower
            theRes = upper
        end
         

        push!(ind.result,theRes)
        push!(ind.result2,theRes2)
    end 

end

function updateIndicator(ind::SuperTFinalLowerBand)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    updateIndicator(ind.atr)
    bar = getLastBar(ind.series)
    hl2 = (bar.high+bar.low) /2.0
    basic = hl2 - ind.multiplier*ind.atr.result[end]

    szRes == 0 && szSeries==1 && begin
        push!(ind.result,0)
        return
    end

    szRes == 1 && szSeries==1 && begin 
        return
    end
    

    if szRes == szSeries 
        prev = ind.result[end-1]
        prevBar = ind.series.bars[end-1]
        if prevBar.close < prev || basic > prev
             ind.result[end] = basic
        else
            ind.result[end] = prev
            # push!(ind.result,prev)
        end
    elseif szRes == szSeries-1 
        prev = ind.result[end]
        prevBar = ind.series.bars[end-1]
        if prevBar.close < prev || basic > prev
            push!(ind.result,basic)
        else
            push!(ind.result,prev)
        end

    end 

end

function updateIndicator(ind::SuperTFinalUpperBand)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    updateIndicator(ind.atr)
    bar = getLastBar(ind.series)
    hl2 = (bar.high+bar.low) /2.0
    basic = hl2 + ind.multiplier*ind.atr.result[end]

    szRes == 0 && szSeries==1 && begin
        push!(ind.result,0)
        return
    end

    szRes == 1 && szSeries==1 && begin 
        return
    end
    

    if(szRes == szSeries) 
        prev = ind.result[end-1]
        prevBar = ind.series.bars[end-1]
        if prevBar.close > prev || basic < prev
            ind.result[end] = basic
            # push!(ind.result,basic)
        else
            ind.result[end] = prev
            # push!(ind.result,prev)
        end
    elseif szRes == szSeries-1 
        prev = ind.result[end]
        prevBar = ind.series.bars[end-1]
        if prevBar.close > prev || basic < prev
            push!(ind.result,basic)
        else
            push!(ind.result,prev)
        end

    end 

end

function updateIndicator(ind::HighestHighIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    if szRes == szSeries-1
        start = szSeries > ind.barCount ? szSeries - ind.barCount + 1 : 1
        mx = 0
        for i in start:szSeries
            if mx < ind.series.bars[i].high
                mx = ind.series.bars[i].high
            end
        end
        push!(ind.result,mx)

    elseif szRes == szSeries
        bar = getLastBar(ind.series)
        if bar.high > ind.result[end]
            ind.result[end] = bar.high
        end
    end
end

function updateIndicator(ind::HighestHighIndicator2)
    updateIndicator(ind.input)

    szSeries = length(ind.input.result)
    szRes = length(ind.result)

    szSeries == 0 && return

    if szRes == szSeries-1
        start = szSeries > ind.barCount ? szSeries - ind.barCount + 1 : 1
        mx = 0
        for i in start:szSeries
            if mx < ind.input.result[i]
                mx = ind.input.result[i]
            end
        end
        push!(ind.result,mx)

    elseif szRes == szSeries
         
        if ind.input.result[end] > ind.result[end]
            ind.result[end] = ind.input.result[end]
        end
    end
end


function updateIndicator(ind::LowestLowIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    if szRes == szSeries-1
        start = szSeries > ind.barCount ? szSeries - ind.barCount + 1 : 1
        mn = 99_000_000_000
        for i in start:szSeries
            if mn > ind.series.bars[i].low
                mn = ind.series.bars[i].low
            end
        end
        push!(ind.result,mn)

    elseif szRes == szSeries
        bar = getLastBar(ind.series)
        if bar.low < ind.result[end]
            ind.result[end] = bar.low
        end
    end
end

function updateIndicator(ind::LowestLowIndicator2)
    updateIndicator(ind.input)

    szSeries = length(ind.input.result)
    szRes = length(ind.result)

    szSeries == 0 && return

    if szRes == szSeries-1
        start = szSeries > ind.barCount ? szSeries - ind.barCount + 1 : 1
        mn = 99_000_000_000
        for i in start:szSeries
            if mn > ind.input.result[i]
                mn = ind.input.result[i]
            end
        end
        push!(ind.result,mn)

    elseif szRes == szSeries
         
        if ind.input.result[end] < ind.result[end]
            ind.result[end] = ind.input.result[end]
        end
    end
end




function updateIndicator(ind::ChandelierExitIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    updateIndicator(ind.atr)
    theRes = 0
    theRes2 = false 
    if ind.type == -1
        updateIndicator(ind.lowest)
        theRes = ind.lowest.result[end] + (ind.atr.result[end] * ind.multiplier)
        if ind.series.bars[end].close > theRes
            theRes2 = true
        end
    elseif ind.type == 1
        updateIndicator(ind.highest)
        theRes = ind.highest.result[end] - (ind.atr.result[end] * ind.multiplier)
        if ind.series.bars[end].close < theRes
            theRes2 = true
        end
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes
        ind.result2[end] = theRes2
        # if szRes > 1
        #      if theRes2 && !ind.result2[end-1]
        #         ind.result2[end] = theRes2
        #      else
        #         ind.result2[end] = false
        #      end
        # else
        #     ind.result2[end] = theRes2
        # end
        
    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
        push!(ind.result2,theRes2)
        # if szRes > 1
        #     if theRes2 && !ind.result2[end-1]
        #         push!(ind.result2,theRes2)
        #      else
        #         push!(ind.result2,false)
        #      end
        # else
        #     push!(ind.result2,theRes2)
        # end
    end 

end


function updateIndicator(ind::SMAIndicator2)
    updateIndicator(ind.input)

    szSeries = length(ind.input.result)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries==1 && szRes==0 && begin
        push!(ind.result,ind.input.result[end])
        return
    end
    szSeries==1 && szRes==1 && begin
        ind.result[end] = ind.input.result[end]
        return
    end


    sum = 0.0
    start = szSeries - ind.barCount + 1
    start = start < 1 ? 1 : start
    for i in start:szSeries
        sum += ind.input.result[i]
    end

    theRes = sum / (szSeries-start+1)

    if(szRes == szSeries) 
        ind.result[end] = theRes

    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
    end 

end


function updateIndicator(ind::SMAIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries==1 && szRes==0 && begin
        push!(ind.result,ind.series.bars[end].close)
        return
    end
    szSeries==1 && szRes==1 && begin
        ind.result[end] = ind.series.bars[end].close
        return
    end


    sum = 0.0
    start = szSeries - ind.barCount + 1
    start = start < 1 ? 1 : start
    for i in start:szSeries
        sum += ind.series.bars[i].close
    end

    theRes = sum / (szSeries-start+1)

    if(szRes == szSeries) 
        ind.result[end] = theRes

    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
    end 

end



function updateIndicator(ind::ZLEMAIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return

    szSeries < ind.barCount && begin
        updateIndicator(ind.input)
        if szSeries == szRes
            ind.result[end] = ind.input.result[end]
        elseif szSeries - 1 == szRes
            push!(ind.result, ind.input.result[end] )
        end
        return
    end

    if szSeries == 1
        updateIndicator(ind.input)
        if szSeries == szRes
            ind.result[end] = ind.input.result[end]
        elseif szRes == szSeries - 1
            push!(ind.result, ind.input.result[end] )
        end
        return
    end

    if szSeries -1 == szRes
        prevZelma = ind.result[end]
        theRes =  ( ind.multiplier * ( 2 * ind.series.bars[end].close - ind.series.bars[end-ind.lag].close ) ) + ( 1 - ind.multiplier ) * prevZelma   
        push!( ind.result,  theRes  )
    elseif szRes == szSeries
        prevZelma = ind.result[end-1]
        theRes = ( ( ind.multiplier * ( 2 * ind.series.bars[end].close - ind.series.bars[end-ind.lag].close ) ) + (1 - ind.multiplier) * prevZelma ) 
        ind.result[end] = theRes
    end
 
end
             

function updateIndicator(ind::ZLEMAIndicator2)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)
    updateIndicator(ind.nInput)

    szSeries == 0 && return

    szSeries < ind.barCount && begin
        updateIndicator(ind.input)
        if szSeries == szRes
            ind.result[end] = ind.input.result[end]
        elseif szSeries - 1 == szRes
            push!(ind.result, ind.input.result[end] )
        end
        return
    end

    if szSeries == 1
        updateIndicator(ind.input)
        if szSeries == szRes
            ind.result[end] = ind.input.result[end]
        elseif szRes == szSeries - 1
            push!(ind.result, ind.input.result[end] )
        end
        return
    end

    if szSeries -1 == szRes
        prevZelma = ind.result[end]
        theRes =  ( ind.multiplier * ( 2 * ind.nInput.result[end] - ind.nInput.result[end-ind.lag] ) ) + ( 1 - ind.multiplier ) * prevZelma   
        push!( ind.result,  theRes  )
    elseif szRes == szSeries
        prevZelma = ind.result[end-1]
        theRes = ( ( ind.multiplier * ( 2 * ind.nInput.result[end] - ind.nInput.result[end-ind.lag] ) ) + (1 - ind.multiplier) * prevZelma ) 
        ind.result[end] = theRes
    end
 
end



function updateIndicator(ind::ChaikinIndicator)
    updateIndicator(ind.emaShort)
    updateIndicator(ind.emaLong)

    szSeries = length(ind.emaShort.result)
    szRes = length(ind.result)
    
    szSeries == 0 && return

    theRes = ind.emaShort.result[end] - ind.emaLong.result[end]

    if(szRes == szSeries) 
        ind.result[end] = theRes
    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
    end 

end

function updateIndicator(ind::AccDistIndicator)
    
    updateIndicator(ind.input)

    szSeries = length(ind.input.result)
    szRes = length(ind.result)
    
    szSeries == 0 && return
    szSeries==1 && szRes==0 && begin
        push!(ind.result,0)
        return
    end
    szSeries==1 && szRes==1 && return

    


    if(szRes == szSeries) 
        cvl = ind.input.result[end]
        moneyFlow = cvl * getLastBar(ind.input.series).volume
        theRes = moneyFlow + ind.result[end-1]

        ind.result[end] = theRes
    elseif szRes == szSeries-1 
        cvl = ind.input.result[end]
        moneyFlow = cvl * getLastBar(ind.input.series).volume
        theRes = moneyFlow + ind.result[end]

        push!(ind.result,theRes)
    end 
end

function updateIndicator(ind::CloseLocationValueIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    
    bar = getLastBar(ind.series)
    diff = bar.high - bar.low
    theRes = 0
    diff > 0 && begin
        theRes = ((bar.close - bar.low) - (bar.high-bar.close)) / diff
    end

    if(szRes == szSeries) 
        ind.result[end] = theRes
    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
    end 

end

function updateIndicator(ind::OnBalanceVolumeIndicator)
    
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    szSeries==1 && szRes==0 && begin
        push!(ind.result,0)
        return
    end
    szSeries==1 && szRes==1 && return
     
    
    
    if(szRes == szSeries) 
        prev = ind.result[end-1]
     
        prevClose = ind.series.bars[end-1].close
        
        currClose = ind.series.bars[end].close
        
        theRes = prev
        if prevClose > currClose
            theRes -= ind.series.bars[end].volume
        elseif prevClose < currClose
            theRes += ind.series.bars[end].volume
        end

        ind.result[end] = theRes
    elseif szRes == szSeries-1 
        prev = ind.result[end]
     
        prevClose = ind.series.bars[end-1].close
        
        currClose = ind.series.bars[end].close
        
        theRes = prev
        if prevClose > currClose
            theRes -= ind.series.bars[end].volume
        elseif prevClose < currClose
            theRes += ind.series.bars[end].volume
        end

        push!(ind.result,theRes)
    end 
     

end

function updateIndicator(ind::TrueRangeIndicator)
    szSeries = length(ind.series.bars)
    szRes = length(ind.result)

    szSeries == 0 && return
    lastBar = getLastBar(ind.series)
    
    ts = lastBar.high - lastBar.low

    szSeries==1 && szRes==0 && begin
        push!(ind.result,abs(ts))
        return
    end
    szSeries == 1 && szRes == 1 && begin
        ind.result[1] = abs(ts)
        return
    end

    prevBar = ind.series.bars[end-1]
    ys = lastBar.high - prevBar.close
    yts = prevBar.close - lastBar.low
    theRes = max(abs(ys),abs(yts),abs(ts))

    if(szRes == szSeries) 
        ind.result[end] = theRes
    elseif szRes == szSeries-1 
        push!(ind.result,theRes)
    end 
end


 



function updateIndicator(ind::EmaIndicator)
    szSeries = length(ind.series.bars)
    szEma = length(ind.result)
    szSeries == 0 && return
    szSeries == 1 && szEma == 0 &&  begin
        push!(ind.result ,ind.series.bars[end].close)
        return
    end
    szSeries == 1 && szEma == 1 &&  begin
         
        ind.result[end] = ind.series.bars[end].close
        return
    end
     
    close = ind.series.bars[end].close
    
    if(szEma == szSeries)
        val = ( (close - ind.result[end-1]) * ind.multiplier) + ind.result[end-1]
        ind.result[end] = val
    elseif szEma == szSeries-1
        val = ( (close - ind.result[end]) * ind.multiplier) + ind.result[end]
        push!(ind.result,val)
    end
  
end


function updateIndicator(ind::EmaIndicator2)
    
    updateIndicator(ind.input)

    szSeries = length(ind.input.result)
    szEma = length(ind.result)
    szSeries == 0 && return

     
    szSeries == 1 && szEma == 0 &&  begin
        push!(ind.result ,ind.input.result[end])
        return
    end
    szSeries == 1 && szEma == 1 &&  begin
         
        ind.result[end] = ind.input.result[end]
        return
    end
     
    close = ind.input.result[end]
    
    if (szEma == szSeries)
        val = ( (close - ind.result[end-1]) * ind.multiplier) + ind.result[end-1]
        ind.result[end] = val
        # @info " $(typeof(ind.input)) => val: $(val)"
        # @info getLastBar(ind.input.series)  
    elseif szEma == szSeries-1
        val = ( (close - ind.result[end]) * ind.multiplier) + ind.result[end]
        push!(ind.result,val)
        # @info "nn $(typeof(ind.input)) => val: $(val)" 
          
    end
    
end

function updateIndicator(ind::GainIndicator)
    szSeries = length(ind.series.bars)
    szResult = length(ind.result)

    szSeries == 0 && return
    szSeries == 1 && szResult == 0 &&  begin
        push!(ind.result, 0 )
        return
    end
    szSeries == 1 && szResult == 1 &&  begin
        ind.result[end] = 0
        return
    end
    val = ind.series.bars[end].close - ind.series.bars[end-1].close
    if szSeries == szResult
        if val>0
            ind.result[end] = val
        else
            ind.result[end] = 0.0
        end
    elseif szSeries == szResult + 1
        if val>0
            push!(ind.result,val)
        else
            push!(ind.result,0.0)
        end
    end
end


function updateIndicator(ind::GainIndicator)
    szSeries = length(ind.series.bars)
    szResult = length(ind.result)

    szSeries == 0 && return
    szSeries == 1 && szResult == 0 &&  begin
        push!(ind.result, 0 )
        return
    end
    szSeries == 1 && szResult == 1 &&  begin
        ind.result[end] = 0
        return
    end
    val = ind.series.bars[end].close - ind.series.bars[end-1].close
    if szSeries == szResult
        if val>0
            ind.result[end] = val
        else
            ind.result[end] = 0.0
        end
    elseif szSeries == szResult + 1
        if val>0
            push!(ind.result,val)
        else
            push!(ind.result,0.0)
        end
    end
end



function updateIndicator(ind::LossIndicator)
    szSeries = length(ind.series.bars)
    szResult = length(ind.result)

    szSeries == 0 && return
    szSeries == 1 && szResult == 0 && begin
        push!(ind.result, 0 )
        return
    end
    szSeries == 1 && szResult == 1 && begin
        ind.result[end] = 0
        return
    end

    val = ind.series.bars[end].close - ind.series.bars[end-1].close
    
    if szSeries == szResult
        if val>0
            ind.result[end] = 0.0
        else
            ind.result[end] = abs(val)
        end
    elseif szSeries == szResult + 1
        if val>0
            push!(ind.result,0.0)
        else
            push!(ind.result,abs(val))
        end
    end
end
function updateIndicator(ind::LossIndicator2)
    szSeries = length(ind.input.result)
    szResult = length(ind.result)

    szSeries == 0 && return
    szSeries == 1 && szResult == 0 && begin
        push!(ind.result, 0 )
        return
    end
    szSeries == 1 && szResult == 1 && begin
        ind.result[end] = 0
        return
    end
    val = ind.input.result[end]  - ind.input.result[end-1]
    if szSeries == szResult
        if val>0
            ind.result[end] = 0.0
        else
            ind.result[end] = abs(val)
        end
    elseif szSeries == szResult + 1
        if val>0
            push!(ind.result,0.0)
        else
            push!(ind.result,abs(val))
        end
    end
end


function updateIndicator(rsi::RsiIndicator)

    updateIndicator(rsi.gainEma)
    updateIndicator(rsi.lossEma)

    szSeries = length(rsi.series.bars)
    szResult = length(rsi.result)

    szSeries == 0 && return
    

    gVal = rsi.gainEma.result[end]
    lVal = rsi.lossEma.result[end]

    res = -1
    if lVal == 0
        if gVal == 0
            res = 0
        else
            res = 100
        end
    else
        
        # res = 100 - (100/(1+ ( gVal/lVal ) ))
        res = 100 - (100/(1+ ( abs(gVal)/ abs(lVal) ) ))
        # @info "gval= $(gVal) lVal=$(lVal) div=$(gVal/lVal)\n res= $(res) res2=$(resa) "
    end

    
    if szResult == szSeries
        rsi.result[end] = res
        # @info "$(length(rsi.result))  =  $(res), => loss: $(rsi.lossEma.result[end]) => gain: $(rsi.gainEma.result[end])"
        # @info getLastBar(rsi.series) 
        # @info ""
    elseif szResult +1 == szSeries
        push!(rsi.result,res)
        # @info "nn $(length(rsi.result))  =  $(res), => loss: $(rsi.lossEma.result[end]) => gain: $(rsi.gainEma.result[end])"
        # @info getLastBar(rsi.series) 
        # @info ""
    end

    
    
end


function updateIndicator(rsi::RsiIndicator2)

    updateIndicator(rsi.gainEma)
    updateIndicator(rsi.lossEma)

    szSeries = length(rsi.input.result)
    szResult = length(rsi.result)

    szSeries == 0 && return
    

    gVal = rsi.gainEma.result[end]
    lVal = rsi.lossEma.result[end]

    res = -1
    if lVal == 0
        if gVal == 0
            res = 0
        else
            res = 100
        end
    else
        # res = 100 - (100/(1+ ( gVal/lVal ) ))
        res = 100 - (100/(1+ ( abs(gVal)/ abs(lVal) ) ))
    end

    if szResult == szSeries
        rsi.result[end] = res
    elseif szResult +1 == szSeries
        push!(rsi.result,res)
    end
end
function updateIndicator(mac::MACDIndicator)
    szSeries = length(mac.series.bars)
    szResult = length(mac.result)
    szSeries == 0 && return

    updateIndicator(mac.shortEma)
    updateIndicator(mac.longEma)

    val = mac.shortEma.result[end] - mac.longEma.result[end]

    if szSeries == szResult
        mac.result[end] = val
    elseif szSeries == szResult + 1
        push!(mac.result,val)
    end

end

function updateIndicator(hMac::HistogramMacdIndicator)
    szSeries = length(hMac.macd.series.bars)
    szResult = length(hMac.result)
    szSeries == 0 && return

    updateIndicator(hMac.signal)

    val = hMac.macd.result[end] - hMac.signal.result[end]
    if szSeries == szResult
        hMac.result[end] = val
    elseif szSeries == szResult + 1
        push!( hMac.result, val )
    end
end





