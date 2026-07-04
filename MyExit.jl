# include("MyBar.jl")

# include("IndicatorFilter.jl")
# include("Utils.jl")

import CSV
using DataFrames
using Dates

@enum ExitType begin
    Below_NegFive = 1
    Above_PosTwo = 2
    Zlema_Short = 3
    Zlema_Med = 4
    Zlema_Long = 5
    SuperTrend_Short = 6
    SuperTrend_Med = 7
    SuperTrend_Long = 8
    Schaff_Down = 9
    Vigor_Down = 10
    Stochastic_Down = 11
    Didi_Down = 13
    Klinger_Down = 14
    Hawk_CrossedDown = 15
    Weis_CrossedDown = 16 
 
    Zlema_Short5 = 53
    Zlema_Med5 = 54
    Zlema_Long5 = 55
    SuperTrend_Short5 = 56
    SuperTrend_Med5 = 57
    SuperTrend_Long5 = 58
    Schaff_Down5 = 59
    Vigor_Down5 = 510
    Stochastic_Down5 = 511
    Didi_Down5 = 513
    Klinger_Down5 = 514
    Hawk_CrossedDown5 = 515
    Weis_CrossedDown5 = 516  
end

@enum ExitPeriod begin
    daily_exit = 1
    intraday_exit = 2
end

mutable struct ExitRecord
    isin::String
    type::Vector{ExitType}
    period::ExitPeriod
end

daily_period = (;start = Time(12,15,0),stop= Time(12,29,30))

function mapExitTypeToFunction(type::ExitType)
    if Below_NegFive == type
        return isPriceBelow
    elseif Above_PosTwo == type
        return isPriceAbove
    elseif Zlema_Short == type
        return isZlemaCrossedDown
    elseif Zlema_Med == type
        return isZlemaCrossedMedDown
    elseif Zlema_Long == type
        return isZlemaCrossedLongDown
    elseif SuperTrend_Short == type
        return isSuperCrossedDown
    elseif SuperTrend_Med == type
        return isSuperMedCrossedDown
    elseif SuperTrend_Long == type
        return isSuperLongCrossedDown
    elseif Schaff_Down == type
        return isSchaffDown
    elseif Vigor_Down == type
        return isVigorCrossedDown
    elseif Stochastic_Down == type
        return isStochasticCrossedDown
    elseif Didi_Down == type
        return isDiDiCrossedDown
    elseif Klinger_Down == type
        return isKlingerCrossedDown
    elseif Hawk_CrossedDown == type
        return isHawkeyeCrossedRed
    elseif Weis_CrossedDown == type
        return isWeisCrossedRed
    elseif Zlema_Short5 == type
        return isZlemaCrossedDown5
    elseif Zlema_Med5 == type
        return isZlemaCrossedMedDown5
    elseif Zlema_Long5 == type
        return isZlemaCrossedLongDown5
    elseif SuperTrend_Short5 == type
        return isSuperCrossedDown5
    elseif SuperTrend_Med5 == type
        return isSuperMedCrossedDown5
    elseif SuperTrend_Long5 == type
        return isSuperLongCrossedDown5
    elseif Schaff_Down5 == type
        return isSchaffDown5
    elseif Vigor_Down5 == type
        return isVigorCrossedDown5
    elseif Stochastic_Down5 == type
        return isStochasticCrossedDown5
    elseif Didi_Down5 == type
        return isDiDiCrossedDown5
    elseif Klinger_Down5 == type
        return isKlingerCrossedDown5
    elseif Hawk_CrossedDown5 == type
        return isHawkeyeCrossedRed5
    elseif Weis_CrossedDown5 == type
        return isWeisCrossedRed5
    end
end
function toString(rec::ExitRecord)
    return "$(rec.isin),$(join( map(a->Int(a),rec.type) , ";")),$(Int(rec.period))"
end

eRecords = Vector{ExitRecord}()



function saveExitRecords()
    open("/Users/ghaemifard/Code/exits.csv","w") do fout
        str = join(map(e->toString(e),eRecords),"\n")
        write(fout,str)
    end
end


function loadExitRecords()
    open("/Users/ghaemifard/Code/exits.csv","r") do fin
        lines = readlines(fin)
        empty!(eRecords) 
        for l in lines
            try
                fs = split(l,",")
                isin = "$(fs[1])"
                tps = "$(fs[2])"
                p = "$(fs[3])" 
                types = map(a-> ExitType(parse(Int64,"$(a)")), split(tps,";") ) 
                push!(eRecords,ExitRecord(isin, types, ExitPeriod(parse(Int64,p))) )
            catch
                @error "Parsing exit records"
            end 
        end 
    end
end


function addExitRecord(isin::String,types::Vector{ExitType},peri::ExitPeriod)
    rec = ExitRecord(isin,types,peri)
    push!(eRecords,rec)
    saveExitRecords()
end

function removeExitRecords(name)
    nem = returnNemad(name)
    isnothing(nem) && return
    recs = filter(e-> e.isin != nem.isin, eRecords)
    empty!(eRecords)
    append!(eRecords,recs)
    saveExitRecords()
end

function addAbove2_ExitToNemad(isin)
    addExitRecord(isin,[Above_PosTwo],intraday_exit)
end
function addBelow5_ExitToNemad(isin)
    addExitRecord(isin,[Below_NegFive],intraday_exit)
end
function addStochastic5_ExitToNemad(isin)
    addExitRecord(isin,[Stochastic_Down5],intraday_exit)
end
function addStochastic_ExitToNemad(isin)
    addExitRecord(isin,[Stochastic_Down],daily_exit)
end
function addVigor_ExitToNemad(isin)
    addExitRecord(isin,[Vigor_Down],daily_exit)
end
function addHawkWeis_ExitToNemad(isin)
    addExitRecord(isin,[Hawk_CrossedDown,Weis_CrossedDown],daily_exit)
end

function deleteExitRecord(index)
    sz = length(eRecords)
     1 <= index <= sz && begin
        deleteat!(eRecords,index)
        saveExitRecords()  
     end
end

function expiredExitList(expectIsin)
    res = Set()
    for e in eRecords
        e.isin ∉ expectIsin && begin
            push!(res,e.isin)
        end
    end
    return res
end


function shouldSell(isin::String,name::String,data)
    
    for e in eRecords
        tm =  data[end].time 
        if e.period == daily_exit && (tm < daily_period.start || tm > daily_period.stop)
            continue
        end
        if e.isin == isin
            funcs = map(t -> mapExitTypeToFunction(t),e.type)
            length(funcs) != 0 && begin
                reses = []
                for f in funcs
                    res = false
                    try
                        res = f(name)
                    catch
                        res = false
                        @error "calling $(f) for $(name) is bad"
                    end
                    push!(reses,res) 
                    # res == false && break
                end
                if reduce((a,b) -> a && b,reses)
                    return true
                end
            end
        end
    end
    return false
end

 
function filterExitRecord(isin)
    res = Dict()
    for i in 1:length(eRecords)
        if eRecords[i].isin == isin
            res[i] = eRecords[i]
        end
    end
    return res
end


loadExitRecords()






   
# name = "شستا" 
# nem = returnNemad(name)
# RunningUI.Mofid.portfolio[nem.isin] = (; symbol=name, isin=nem.isin, state="1", amount="100", onBoardSell="0", onBoardBuy="0", averagePrice="3302", time= "" )

# addExitRecord(nem.isin,[Above_PosTwo],daily_exit)
 


 


