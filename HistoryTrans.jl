module StockHistory
    

using DataFrames
using CategoricalArrays
using  Statistics
using CSV
using ShiftedArrays
include("datafetcher.jl")
using .DataFetch

const savePath = "$(homedir())/Code/tsetmc"
export fetchAndSaveHistoryOfNemads, loadHistory

function cum_prod(array)
    array2 = []
    foreach(i->!ismissing(i) ? push!(array2,i) : push!(array2,1),array)
    return cumprod(array2)
end

function fetchAndSaveHistoryOfNemads(ticker::String,nemad::String)
        
    # str = fetchUrl("http://members.tsetmc.com/tsev2/data/InstTradeHistory.aspx?i=$(ticker)&Top=999999&A=0")
    str = fetchUrl("http://old.tsetmc.com/tsev2/data/InstTradeHistory.aspx?i=$(ticker)&Top=999999&A=0")
    if isnothing(str)
        return
    end
    str = split(str,";")
    dates = []
    highests = []
    lowests = []
    finals = []
    lasts = []
    firsts = []
    yfinals = []
    volumes = []

    for line in str 
        data = split(line,"@") 
        if(length(data))<10
            continue
        end 
        push!(dates,data[1])
        push!(highests,data[2])
        push!(lowests,data[3])
        push!(finals,data[4])
        push!(lasts,data[5])
        push!(firsts,data[6])
        push!(yfinals,data[7])
        push!(volumes,data[9])
    end

    df = DataFrame(; dates,lowests,highests,firsts,lasts,finals,yfinals,volumes)
    CSV.write("$(savePath)/$(nemad).csv",df)
end
function loadHistory(nemad::String)
    path = "$(savePath)/$(nemad).csv"
    
    df = CSV.read(path,DataFrame)

    return reverse(adjustPrice(df))
end

function adjustPrice(df::DataFrame)
    df2 = transform(df, :finals => ShiftedArrays.lead => :prev_x)

    df2[!, :coeff ] = df2[!, :yfinals ] ./ df2[!, :prev_x ]
    transform!(df2, :coeff => ShiftedArrays.lag => :coeff)
    df3 = transform(df2, :coeff => cum_prod => :r_coeff)
    df3[!,:adj_firsts] = df3[!,:r_coeff] .* df3[!,:firsts]
    df3[!,:adj_lasts] = df3[!,:r_coeff] .* df3[!,:lasts]
    df3[!,:adj_finals] = df3[!,:r_coeff] .* df3[!,:finals]
    df3[!,:adj_yfinals] = df3[!,:r_coeff] .* df3[!,:yfinals]
    df3[!,:adj_lowests] = df3[!,:r_coeff] .* df3[!,:lowests]
    df3[!,:adj_highests] = df3[!,:r_coeff] .* df3[!,:highests]
    df3[!,:adj_volumes] = (1.0 ./ df3[!,:r_coeff]) .* df3[!,:volumes]
    return df3
    
end


end

