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
include("QuHistoryDetails.jl")
using .QuHistory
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
    sim = nothing
end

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

function summerizeTrans(su::OnlineStatUI)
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
    minDiff = 5 
    while currTime < endTime 
         
        nextTime = currTime + Dates.Minute(minDiff)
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
    
    
    if nrow(su.history) > 0
    hs = reverse(su.history)
    
    @js_ su.win plotHistory($(hs.dates),$(hs.adj_firsts),$(hs.adj_lasts),$(hs.adj_highests),$(hs.adj_lowests),$(hs.volumes))
    end
end

function defineHandlers(su::OnlineStatUI)

    handle(su.win,"reNewLoad") do (name,dt)
        @async MyUI.initHistoryUI("$(name)","$(dt)")
    end

    handle(su.win,"loadDiag") do argss...
       @async summerizeTrans(su)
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
        Mofid.buyOnMoifd(price, trunc(Int64,5200000/price) , su.rnemad.isin, yfi,rond )
    end
 
    handle(su.win,"devel") do args...
        devTools(su)
    end
    handle(su.win,"loadDet") do (h,m,s)
         dt = TransactionFetch.loadNemadtoDataFrame(su.name,makeDateDahsed(su.sim.dt))
         dt = filterTableByTime(dt;to=Time(parse(Int64,h),parse(Int64,m),parse(Int64,s)))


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
    @info "creating win 2-1" 
    su = OnlineStatUI(name=shortname, win = w)
    if(isnothing(su.rnemad))
        su.rnemad = returnNemad(su.name)
    end
    @info "creating win 3"
    prepareData(su)
    @info "creating win 4"
    defineHandlers(su) 
    @info "creating win 5" 
    loadFiles(su)
    @info "creating win 6"
    push!(my_windows,su)
    # tools(w)
    return su
    
end

function updateData(su::OnlineStatUI,data...)
    @js_ su.win updateAllData($(collect(data)))
end

function getDataOnline(su::OnlineStatUI)
    su.running = true
    
    su.sim = QuHistory.iniSimulation(su.name,"20220817")
    su.sim.sec = timeToSecs(Time(10,10,0))
    if(isnothing(su.rnemad))
        su.rnemad = returnNemad(su.name)
    end
    @info "before while"
    @async while su.running 
        @async updateData(su,QuHistory.nextData(su.sim))
        sleep(1)
    end
end

function loadFiles(su::OnlineStatUI)
    loadjs!(su.win,"https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js")
    loadjs!(su.win,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/js/bootstrap.min.js")
    loadjs!(su.win,"https://cdn.plot.ly/plotly-2.12.1.min.js")
    
    loadcss!(su.win,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/css/bootstrap.min.css") 
    body!(su.win,read("fakeRunning.html",String))
end

    
end