using Plots
using HTTP
using TranscodingStreams, CodecZlib, Libz
using EzXML
using CairoMakie
include("datafetcher.jl")
include("DetailedTransactions.jl")
include("NemadLocator.jl")
include("HistoryTrans.jl")
include("Analyser.jl")
include("QuHistoryDetails.jl")
include("Utils.jl")
using .TransactionFetch
using .DataFetch
using .NemadLocator
using .StockHistory
using .Analyser
using Dates
using DataFrames
using CSV
using .QuHistory
function loadNemadsFromFile(dayDiff::Int64)
    loadBourse("$(Dates.today()+Dates.Day(dayDiff) )")
    loadFaraBourse("$(Dates.today()+Dates.Day(dayDiff))")
    loadZardBourse("$(Dates.today()+Dates.Day(dayDiff))")
    loadNarenjiBourse("$(Dates.today()+Dates.Day(dayDiff))")
end

function saveNemads()
    saveBourse()
    saveFaraBourse()
    saveNarenji()
    saveZard()
end

function fetchNemads()
    getBourseList()
    getFaraBourseList()
    getZardList()
    getNarenjiList()
end

function saveTransOfNemads()
    list = []
    for n in getAllNemads()
        task = Task(()->saveDetailedTrans(n.shortname,n.ticker))
        schedule(task)
        push!(list,task)
    end 
    foreach(f->wait(f),list)
end

function saveHistory()
    tasks = []
    loadNemadsFromFile(-1)
    for nemad in getAllNemads()
        fetchAndSaveHistoryOfNemads(nemad.ticker,nemad.shortname)
        # task = Task(()-> fetchAndSaveHistoryOfNemads(nemad.ticker,nemad.shortname))
        # push!(tasks,task)
        # schedule(task)
    end 
    # for t in tasks
    #     wait(t)
    # end
end

function getDetailedHistoryOfTrans(nemads)
    for n in nemads
        path = "$(homedir())/Code/tsetmc/$(n.shortname).csv"
        if isfile(path)
            df = CSV.read(path,DataFrame)
            dates = nothing
            if(length(df.dates)>356)
                dates = df.dates[1:365]
            else
                dates = df.dates
            end
            saveTransByDates(n.shortname,n.ticker,dates)
        end
    end
end

function downloadDetailTransOfAllNemads(fn,nth)
    
    loadNemadsFromFile(0)
    # nemads = getAllNemads()
    nemads = filter(fn,getAllNemads())
    # files = readdir("$(homedir())/Code/tsetmc")
    # files = filter(s->endswith(s,"csv"),files)
    nthreads = nth
    l1 = length(nemads)
    ll = l1 / nthreads
    ll = trunc(Int16,ll)
    rngs = []
    foreach(i-> push!(rngs,(i-1)*nthreads+1:i*nthreads),1:ll)

    if(l1>ll*nthreads)
        push!(rngs,ll*nthreads+1:l1)
    end
    tasks = []
    for r in rngs
        task = Task(()->getDetailedHistoryOfTrans(nemads[r]))
        schedule(task)
        push!(tasks,task)
    end

    for t in tasks
        wait(t)
    end
end

function testSpeed(ticker,shortname)
    for i in 1:10000
        # fetchUrl("http://tsetmc.com/tsev2/data/instinfofast.aspx?i=$(ticker)&c=27%20")
        fetchUrl("http://tsetmc.com/tsev2/data/TradeDetail.aspx?i=$(ticker)")
        @info "fetch number $i for  $shortname"
        # sleep(1)
    end
end

function findNemadsWithIncreseInFirsTrans( diffDay::Int64)
    goodDict = Dict()
    qdict = Dict()
    detdict = Dict() 

    loadNemadsFromFile(diffDay)
    today = "$(Dates.today()+Dates.Day(diffDay))"
    for n in getAllNemads()
        # priceTable, quTable,infoTable = loadQuHistory(n.shortname,"20220727")
        qdict[n.shortname] = loadQuHistory(n.shortname,replace(today,"-"=>""))
        detdict[n.shortname] = loadNemadtoDataFrame(n.shortname,today)
    end

    for (i,n) in enumerate( getAllNemads() )
        # n = nemads[401]
        # println(n.shortname)
        # yesterday = qdict[n.shortname].infoTable.yfinal[1]

        dt = detdict[n.shortname]
        priceTable, quTable,infoTable = qdict[n.shortname]
        prev = nothing
        ls = []
        for r in eachrow(dt)
            if(isnothing(prev))
                prev = r 
                continue
            end
            dff = r.price - prev.price
            push!(ls,dff) 
            prev = r
        end
        ls2=[]
        push!(ls2,1)
        for i in 2:length(ls)
            pr = ls[i-1]
            cr = ls[i]
            if (pr > 0 && cr<0) || (cr>0 && pr<0)
                # @info "$pr , $cr, $i"
                push!(ls2,i)

            end
        end
        push!(ls2,length(ls)+1)
        resList = []
        for i in 1:length(ls2)-1
            cv = ls2[i]
            fv =  ls2[i+1]
            try
                r0 = givePercentSigned(dt.price[cv],infoTable.yfinal[1])
                r1 = givePercentSigned(dt.price[fv],infoTable.yfinal[1])
                
                r  = r1 - r0
                if(r > 3 && isempty(resList))
                    # @info "$(n.shortname), $(r)"
                    goodDict[n.shortname] = resList
                end
                push!(resList,r)
            catch
            end 
        end  
        
    end
    return goodDict
end

function viewTheFirstQus(diffDay,lsNemads)
    qdict = Dict() 

    loadNemadsFromFile(diffDay)
    today = "$(Dates.today()+Dates.Day(diffDay))"
    for n in filter(x->x.shortname ∈ lsNemads ,getAllNemads())
        # priceTable, quTable,infoTable = loadQuHistory(n.shortname,"20220727")
        qdict[n.shortname] = loadQuHistory(n.shortname,replace(today,"-"=>"")) 
    end

    t0 = Time(8,45,0) 
    for (k,v) in qdict
        if isnothing(v.infoTable)
            continue
        end

        quTable = v.quTable
        priceTable = v.priceTable
        
        nt = filter(r -> r.number == 1 && priceTable.time[2] > r.time > t0 ,quTable)
        if(nrow(nt) == 0)
            continue
        end
        nt = select(nt,:time,:volBuy,:priceBuy,:priceSell,:volSell)

        # nt = transform(nt, [:priceBuy,:priceSell]=>givePercent=>:diff)

        nt.drsBuy = givePercentSigned.(nt.priceBuy,v.infoTable.yfinal[1])
        nt.drsSell = givePercentSigned.(nt.priceSell,v.infoTable.yfinal[1])
        nt.diff = nt.drsSell .- nt.drsBuy
        for d in eachrow(nt)
            println(d)
        end
        
        # f0 = nt.priceSell[1]
        # f1 = nt.priceBuy[1]
        # p0 = givePercent(v.infoTable.yfinal[1],v.infoTable.first[1])
        # res = givePercent(f1,f0)
        # if(res.val > 6 && res.val != 100 && -1 <p0.val<1) 
        #     @info "Diff % for $(k) is $(res.str) and first trans is $(p0.str)"
        # end 
    end
end


function saveQuHistory(diffDate::Int64,dte="")
    loadNemadsFromFile(diffDate)
    tasks = []
    dt = dte
    if(length(dt)==0)
        dt = replace("$(Dates.today()+Dates.Day(diffDate))","-"=>"")
    end
    for n in getAllNemads()
        tk = Task(()->getQuHistory(n.shortname,n.ticker,dt))
        push!(tasks,tk)
        if(length(tasks)==10)
            for t in tasks
                schedule(t)
            end
            for t in tasks
                wait(t)
            end
            empty!(tasks)
        end
    end
    for t in tasks
        schedule(t)
    end
    for t in tasks
        wait(t)
    end 
end

# g0 = findNemadsWithIncreseInFirsTrans(0)
g1 = findNemadsWithIncreseInFirsTrans(-1)


for (k,v) in g1
    len = length(v)
    len = len<20 ? len : 20
    @info "$k , " * "$([round(f,digits=2) for f in v[1:len]])"
end



for (k,v) in g1
    viewTheFirstQus(-1,k)
end


loadNemadsFromFile(-1)
qdict = Dict()
detdict = Dict()
 

dt = replace("$(Dates.today()+Dates.Day(-2))","-"=>"")
@info dt
priceTable, quTable,infoTable = loadQuHistory("وبوعلي",dt)
filter!(a -> a.volume > 0 , priceTable)

newPriceTable = DataFrame()
t0 = priceTable.time[2]
tend = Time(10,20,40)
prev = nothing
while t0 < tend
    res = filter(r->r.time == t0 ,priceTable)
    if(nrow(res)==0) 
        res = prev
        res.time[1] = t0
    end
    append!(newPriceTable,res)
    prev = copy(res)
    t0 += Dates.Second(1)
    @info (t0)
end

println(newPriceTable)


priceSpeed = DataFrame()
volumeSpeed = DataFrame()
numTransSpeed = DataFrame()

for r in 2:nrow(priceTable)
    diffTime = timeToSecs(priceTable.time[r]) - timeToSecs(priceTable.time[r-1])
    diffPrice =  priceTable.last[r] - priceTable.last[r-1]

    diffVolume = priceTable.volume[r] - priceTable.volume[r-1]
    diffNumTrans = priceTable.numTrans[r] - priceTable.numTrans[r-1]
    res = diffPrice / diffTime
    resv = diffVolume / diffTime
    resn = diffNumTrans / diffTime
    push!(priceSpeed,(x=r-1 , y= res, t = priceTable.time[r]))
    push!(volumeSpeed,(x=r-1 , y = resv, t = priceTable.time[r]))
    push!(numTransSpeed,(x=r-1 , y = resn, t = priceTable.time[r]))
end

println(numTransSpeed)



t0 = Time(9,0,0)
t1 = Time(12,29,20)
dres = Dict()
dayDiff = -1
loadNemadsFromFile(dayDiff)
mydate = Dates.today()+Dates.Day(dayDiff)
myDateMinesDash = replace("$(mydate)","-"=>"")

for nem in getAllNemads()
    # priceTable, quTable,infoTable = loadQuHistory(nem.shortname , "20220802")
    priceTable, quTable,infoTable = loadQuHistory(nem.shortname , myDateMinesDash)
    
    if isnothing(priceTable)
        continue
    end
    ftable = filter(a-> 1 == a.number && t1 > a.time > t0, quTable)
    ftable
    times = []
    for i in 2:nrow(ftable)
        prev = i-1
        valSellPrev = ftable.priceSell[prev] * ftable.volSell[prev] 
        valBuyPrev = ftable.priceBuy[prev] *  ftable.volBuy[prev]

        if ftable.volSell[prev] > ftable.volBuy[prev] &&
            ftable.priceSell[prev] > ftable.priceBuy[prev] &&
            ftable.priceSell[prev] < ftable.priceSell[i] &&
            valSellPrev / valBuyPrev > 3 &&
            ftable.priceBuy[prev] < ftable.priceBuy[i] &&
            givePercentSigned(ftable.priceSell[prev],infoTable.yfinal[1]) < 0 &&
            valBuyPrev > 20_000_000
 
            newTime = ftable.time[i] + Dates.Second(25)
            # pt = filter(a ->  newTime > a.time > ftable.time[i], ftable)
            fl = filter(p -> p.time > ftable.time[i] , priceTable )
            num1 = ftable.priceSell[i]
            if nrow(fl) > 0
                num1 = maximum(fl.last)
            else
                @warn nem.shortname
            end
            push!(times,(t=ftable.time[i], start=givePercentSigned(ftable.priceSell[i] , infoTable.yfinal[1] )  ,   stop=givePercentSigned(num1 , infoTable.yfinal[1] )  ))
             
            # if(nrow(pt)>5)
            #     ok = true
            #     prev = pt.priceSell[1]
                
            #     for i in 2:length(pt.priceSell)
            #         if(pt.priceSell[i]< prev)
            #             ok = false
            #             break
            #         end
            #         prev =pt.priceSell[i]
            #     end

            #     perc1 = givePercentSigned(pt.priceSell[1] ,infoTable.yfinal[1])
            #     perc2 = givePercentSigned(pt.priceSell[nrow(pt)] ,infoTable.yfinal[1])
                 
            #     if ok && (perc2 - perc1) > .2
            #         pt.percSell = givePercentSigned.(pt.priceSell,infoTable.yfinal[1])
            #         @info nem.shortname
            #         println(pt)

            #         push!(times,ftable.time[i])
            #     end
            # end


            # @info " $(nem.shortname) - $(ftable.time[i])"

        end
        if(length(times) > 0)
            dres[nem.shortname] = times
        end
    end
end


 
nemads = getAllNemads()
 
for (k,v) in dres 
    nn = filter(x-> x.shortname == k , nemads)
    @info "$(nn[1].shortname) - $(nn[1].group)"
    for m in v
        val = m.stop  - m.start
        if val > 2.3
            @info "\t$(m)"
        else
            @error "\t$(m)"
        end
    end
end

