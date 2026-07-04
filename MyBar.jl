using Dates

mutable struct TheBar
    time::DateTime
    open::Float64
    high::Float64
    low::Float64
    close::Float64
    volume::Int64
end
oneMinPeroid = Dates.Minute(1)
function createBar(time::DateTime,value::Float64,vol::Int64)
    
    bar = TheBar(floor(time,oneMinPeroid),value,value,value,value,vol)
    return bar
end
function createBar(time::DateTime,value::Float64,vol::Float64)
    
    bar = TheBar(floor(time,oneMinPeroid),value,value,value,value,vol)
    return bar
end


function updateBar(bar::TheBar,value,vol)
    bar.close = value
    
    (value< bar.low) && begin
        bar.low = value
    end
    value > bar.high && begin
        bar.high = value
    end
    bar.volume += vol

end


