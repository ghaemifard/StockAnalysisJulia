using Dates
using TimeSeries
include("MyBar.jl")
mutable struct Seriess
    bars::Vector{TheBar}  
    diffMils::Int64
end




function createSeries(diff::Int64)
    return Seriess(Vector{TheBar}(),diff)
end

function getLastBar(s::Seriess)
    if length(s.bars) > 0
        return s.bars[end]
    end
    return nothing
end

function getFirstIndexByDay(s::Seriess,date::Date)
    for (i,b) in enumerate(s.bars)
        if Date(b.time) == date
            return i
        end
    end
    return 0
end

function getIndexByPeriod(s::Seriess,from::DateTime,to::DateTime)
    res=[]
    if isnothing(to)
        to = Dates.now()
    end
    for (i,b) in enumerate(s.bars)
        if from <= b.time <to
            push!(res,i) 
        end
    end
    return res
end

function getIndexByPeriod(s::Seriess,from::Time,to::Time)
    getIndexByPeriod(s,Dates.today(),from,to)
end
function getIndexByPeriod(s::Seriess,dayDiff::Int64,from::Time,to::Time)
    getIndexByPeriod(s,Dates.today()+Dates.Day(dayDiff),from,to)
end


function getIndexByPeriod(s::Seriess,date::Date,from::Time,to::Time)
    if isnothing(to)
        getIndexByPeriod(s,DateTime(date,from),nothing)
    else
        getIndexByPeriod(s,DateTime(date,from),DateTime(date,to))
    end
    
end


function addToSeries(ser::Seriess,time,value,vol)
    bar = getLastBar(ser)
    isnothing(bar) && begin
        bar = createBar(time,value,vol)
        push!(ser.bars,bar)
        return
    end
    df = Dates.value(time-bar.time)

    if(df>ser.diffMils)
        bar = createBar(time,value,vol)
        push!(ser.bars,bar)
        return
    elseif df<0
        # @error "current time is sooner than the previus bar"
        return
    end  
    # bar.time = time
    updateBar(bar,value,vol)
end
