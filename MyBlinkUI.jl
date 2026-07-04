module MyUI

using Blink
using DataFrames
include("QuHistoryDetails.jl")
include("Utils.jl")
using .QuHistory


export  generateSimplePlot,initHistoryUI
win = nothing
priceTable=nothing
quTable = nothing
infoTable = nothing

completedQu = nothing
name = nothing
dahsedDate= nothing
 
function prepareData(shortname::String, dtMinusDash::String)
    global  priceTable, quTable, infoTable,completedQu

    priceTable, quTable,infoTable = loadQuHistory(shortname , dtMinusDash)
    if(isnothing(priceTable))
        @error "Table dosnt exists"
        return
    end
    t0 = Time(9,0,0) 

    filter!(r -> r.time >= t0,priceTable)

    completedQu = completeRowsOfQu(quTable)


end

function generateSimplePlot(period::Int64)
    
    tempt = Time(9,0,0)
    tend = Time(12,20,0) 

    startList = []
    closeList = []
    highList = []
    lowList = []
    timeList = []
    volList = []
    while tempt<=tend
        tempt2 = tempt + Dates.Minute(period)
        flt = filter(r->  tempt  <=  r.time < tempt2 ,priceTable)
        sz = nrow(flt)
        if sz >0
            push!(startList,flt.last[1])
            push!(closeList,flt.last[sz])
            push!(highList,maximum(flt.last))
            push!(lowList,minimum( flt.last))
            push!(volList,flt.volume[sz]-flt.volume[1])
        else
            flt2 = filter(r-> r.time < tempt2 ,priceTable)
            
            price = infoTable.yfinal[1]
            if nrow(flt2) > 0 
                price = flt2.last[nrow(flt2)]
            end
            push!(startList,price)
            push!(closeList,price)
            push!(highList,price)
            push!(lowList,price) 
            push!(volList,0)
        end
        push!(timeList,"$(tempt)")
        tempt = tempt2
    end

    @js_ win plotMe($timeList, $startList, $closeList, $highList, $lowList,$volList)

end

function defineHandlers()

    handle(win,"loaded") do args...
        @js_ win updateFirstData($(infoTable.yfinal[1]), $(infoTable.first[1]), $(infoTable.minPrice[1]), $(infoTable.maxPrice[1]))
        @js_ win fillTitle($name, $dahsedDate)
        generateSimplePlot(5)
    end
    handle(win,"timeChanged") do (h,m,s) 
        y = h * 3600+m*60+s
        while !haskey(completedQu,y)
            y -= 1
        end
        df = completedQu[y] 
        for (i,d) in enumerate( eachrow(df))
            number = d.number
            nomBuy = d.numBuy
            volBuy = d.volBuy
            pBuy = d.priceBuy

            nomSell = d.numSell
            volSell = d.volSell
            pSell = d.priceSell
            
            @js_ win updateQu($number,$nomBuy,$volBuy,$pBuy, $nomSell, $volSell, $pSell)
        end 

        tm = Time(h,m,s)
        pll = filter(r->r.time<=tm,priceTable)
        spll = nrow(pll)
        if(spll>0)
            final = pll.final[spll]
            last = pll.last[spll]
            time = pll.time[spll]
            total = pll.numTrans[spll]
            volu = pll.volume[spll]
            low = minimum(pll.last)
            high = maximum(pll.last)
            @js_ win updatePrice($time,$final,$last,$total,$volu,$low,$high)
        end
    end
 
end

function devTools()
    tools(win)
end

function initHistoryUI(shortname::String, dtMinusDash::String)
    global win,name,dahsedDate
    prepareData(shortname,dtMinusDash)
    d= Dict()
    d["fullscreen"] = true
    win = Window(d)  
    defineHandlers() 
    dahsedDate = "$(dtMinusDash[1])$(dtMinusDash[2])$(dtMinusDash[3])$(dtMinusDash[4])-$(dtMinusDash[5])$(dtMinusDash[6])-$(dtMinusDash[7])$(dtMinusDash[8])"
    name = shortname
    
    loadFiles()

    # tools(win)
end

function loadFiles()
    loadjs!(win,"https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js")
    loadjs!(win,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/js/bootstrap.min.js")
    loadjs!(win,"https://cdn.plot.ly/plotly-2.12.1.min.js")
    
    loadcss!(win,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/css/bootstrap.min.css") 
    body!(win,read("test.html",String))
end
    
end