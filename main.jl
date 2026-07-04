 
  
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

using Dates
using DataFrames
 
using .QuHistory 
 

 
function saveQuHistory2(diffDate::Int64,dte="")
    loadNemadsFromFile(diffDate)
    
    dt = dte
    if(length(dt)==0)
        dt = replace("$(Dates.today()+Dates.Day(diffDate))","-"=>"")
    end
    nems = allNemads() 

    for i in 529:3:length(nems)
    
         stop = i+2 > length(nems) ? length(nems) : i +2
         @sync for j in i:stop
            n = nems[j]
            @info n.shortname
            try
                @async QuHistory.getQuHistory(n.shortname,n.ticker,dt)
            catch
                @warn "bad nemad $(n.shortname)"
            end
            
         end  
    end
        
end

saveQuHistory2(0)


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

#////

 
nemads = getAllNemads()

gdict = Dict()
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

dayDiff = -1 
mydate = Dates.today()+Dates.Day(dayDiff)
myDateMinesDash = replace("$(mydate)","-"=>"")

for (k,v) in dres
    priceTable, quTable,infoTable = loadQuHistory(k,myDateMinesDash)
    if ismissing(infoTable)
        continue
    end 
    if length(v) > 0
        t = v[1]
        @info "$k => $(givePercentVal(t.cprice ,infoTable.maxPrice[1]))" 
    end
end






include("Analyser.jl")
df = getNemadWithHighestIncrease(-2)


sz = nrow(df)
@info df[sz-50:sz,:]

num = sz

su = initHistoryUI(df[num,1],"20220806")


su = initHistoryUI(df[num,1],"20220730")

include("Analyser.jl")

ls = signal10(-3,allNemads())
@info length(ls)

for (k,v) in ls
    @info k
    len = length(v) > 3 ? 3 : length(v)
    @info v[1:len]
end
 
su = MyUI.initHistoryUI("وثوق","20220924")

 


include("Analyser.jl")

groups = Dict()

# ls = signal4(-2,3.49,filter(n->n.group ∈ [1,2], [returnNemad("ودي")]))
ls = signal4(-1,3.49,filter(n->n.group ∈ [1,2], allNemads()))
@info length(ls)

for (k,v) in ls
    @info k
    @info v
end

using DataFrames

res = lowestNemadsWithPeriod(7, filter(nem->nem.group ∈ [3],allNemads()))

df = DataFrame(res)
sort!(df, :perc) 
df = reverse(df)
@info df[1:60,:]


include("BlinkUI.jl")
import .MyUI

for (k,v) in ls 
    su = MyUI.initHistoryUI(k,"20221206",map(a->a.time,v))

    readline()
end







count = 0
period = 5
step = 2
for (k,v) in ls
    @info "$(k)  == $(v)"
    if(count<step*5)
        count += 1
        continue
    end
    initHistoryUI(k,"20220806",v)
    readline()
    count += 1
    if(count ==(step+1)*5)
        break
    end
end

 

#   "خساپا"  => Any[11:11:29]
#   "قثابت"  => Any[09:05:29, 09:09:44]

res = getNemadWithHighestIncrease(-2)

println(res[end-100:end,:])


res.name[nrow(res)]
using  Dates


include("BlinkUI.jl")
using .MyUI

MyUI.initHistoryUI("وبملت"
,"20230215")

MyUI.initHistoryUI("خزاميا"
,"20230215")


MyUI.initHistoryUI("شستا"
,"20221228")



su = MyUI.initHistoryUI("غكورش","20221121")

  
 

MyUI.initHistoryUI("ساربيل","20221120")



initHistoryUI("ثفارس","20220806")



include("RunningUi.jl")
# include("FakeRunningUi.jl")
import .RunningUI




include("QuDetails.jl")
import .QuDetails


include("MofidTrade.jl")
import .Mofid

 
QuDetails.addAlarm("خساپا", (arr) ->  println(arr[40]) )

QuDetails.monitor("خساپا")

QuDetails.stopMonitor("خساپا")


RunningUI.Mofid.checkPortoEverySec()



RunningUI.Mofid.dailyPortfolio()


RunningUI.Mofid.moneyStatus()


@info length(keys(dataDic))


RunningUI.Mofid.checkOrderEverySec()


rf.dlPorto = false
 
@info RunningUI.Mofid.portfolio

RunningUI.Mofid.dailyPortfolio()


RunningUI.Mofid.portfolio


su = RunningUI.initRunningUI("پترول")


su = RunningUI.initRunningUI("قچار")


su = RunningUI.initRunningUI("دامين")


su = RunningUI.initRunningUI("وبملت")


su = RunningUI.initRunningUI("غگيلا")

 
include("Utils.jl")


RunningUI.devTools(su)


 




include("BlinkUI.jl")
import .MyUI



include("Analyser.jl")
for r in lowestNemads(0)
    @info r.shortname
end




ls = dailySignal1()
@info ls
@info map(z->z.shortname,ls)



su = MyUI.initHistoryUI("فروسيل",
"20230405")
 


for n in ls[10:20]
    @info n.shortname
end

include("Analyser.jl")
for n in findSellQu(-4)

su = MyUI.initHistoryUI(n,"20220918")
readline()
end

nems = getNemadsWithIncrease(0,5,30,allNemads())

for n in nems
    @info n.shortname
end

include("Analyser.jl")
include("Utils.jl")

ls = getNemadWithHighestIncrease(-2,allNemads())

ls = reverse(ls)

@info ls[1:50,:]

shasta = returnNemad("شستا") 

for n in findMacd5Crossed(-1) 
    @info "$(n)"
end 
 
for (n,box) in boxMap
    res = getIndexByPeriod(box.fiveMin,0,Time(9,0,0),Time(9,30,0))
    rsi = getRsiRaw(n,60*1000*5)
    length(res) ==0 && begin 
        continue
    end 
     
    bl = false
    xres = rsi[res]
    # length(xres) < 9 && continue
    for i in xres
        # if  i < 30 || i > 60
        if  i < 66 || i > 95
            bl = true
            break
        end
    end
    if !bl
        @info n
        # @info rsi[res]
    end
end


res = findMacd5Crossed(-8) 
nems = returnNemad.(res)
res = findLastRsi1ByDay(-8,nems,6,20)



from = Time(9,0,0)
to = Time(12,30,0)
dt = Dates.today()

for (n,box) in boxMap
    res = getIndexByPeriod(box.fiveMin,-2,from,to)
    mac = getRawMacd(n,60*1000*5)
    (isnothing(mac) || length(mac) !=3 || length(mac[1]) < 20) && continue
    xres = mac[3][res]
    length(xres) < 3 && continue
    for i in 2:length(xres)
        if xres[i-1]<0 && xres[i] > 0 && (xres[i]-xres[i-1])/abs(xres[i-1]) > 5
            @info n
            break
        end
    end 
end

s = boxMap["شستا"].fiveMin
diff = 1

for (n,box) in boxMap
    indices = getIndexByPeriod(box.fiveMin,-2-0,Time(9,0,0),Time(12,30,0))
    yfinal = StockHistory.loadHistory("$(n)").adj_yfinals[end-0]
    macd = getRawMacd(n,60*5*1000)
     
    for i in indices
        if macd[3][i-1] < 0 && macd[3][i] > 0 
            v1 = (macd[1][i-1] / yfinal) * 100
            v2 = (macd[1][i] / yfinal) * 100
            if (v2-v1) > .3
                @info n
                break
            end
        end
    end
end

for (n,box) in boxMap
    rsi1 = getRsiRaw(n,60*1000)
    rsi5 = getRsiRaw(n,60*1000*5)
    if isnothing(rsi1) || isnothing(rsi5) || length(rsi1) < 10 || length(rsi5) < 10
        continue
    end
    indx1 = getIndexByPeriod(box.oneMin,0,Time(9,0,0),Time(9,55,0))
    length(indx1) < 10 && continue
    totalC=0
    badC=0
    for i in rsi1[indx1]
        if  40 < i < 60
            totalC +=1
        else
            totalC +=1
            badC +=1
        end
    end
    if totalC > 0 && (badC/totalC) < 1/10
        @info n
    end
end


for (n,box) in boxMap
    rsi1 = getRsiRaw(n,60*1000)
    rsi5 = getRsiRaw(n,60*1000*5)
    if isnothing(rsi1) || isnothing(rsi5) || length(rsi1) < 10 || length(rsi5) < 10
        continue
    end
    indx1 = getIndexByPeriod(box.oneMin,-2,Time(9,0,0),Time(12,30,0))
    length(indx1) == 0 && continue
    for i in indx1
        if rsi1[i] < 20
            bar = box.oneMin.bars[i]
            indx2 = getIndexByPeriod(box.fiveMin,-2,Time(9,0,0),Time(bar.time))
            
            if length(indx2) > 0 && rsi5[indx2[end]] < 40
                @info "$(n) at $(bar.time) is good"
                break 
            end
        end
    end
end


 

 

rmacd = getRawMacd("شستا",60*1000*5)
macd2 = []

for i in rmacd[1][indices]
    push!(macd2,(i/yfinal)*100)
end

 














dataDic["وهنر"]
 
 

num = 0
 for (name,data) in dataDic
    if length(data) > 0 &&  data[end].last >= data[end].yfinal
        num += 1
    end
 end

 @info num
 @info length(dataDic) - num
 


 @info RunningUI.Mofid.portfolio

 n0 = returnNemad("تپسي")


 buyPerp = true


@async begin
    n0 = returnNemad("تپسي")
    price = 5656
    amount = 27000
    while buyPerp
        sleep(.031415)
        @async RunningUI.Mofid.buyOnMoifd( price , amount , n0.isin)
        # @async RunningUI.Mofid.sellOnMoifd( price , amount , n0.isin,false,0)
    end
end

 
buyPerp = false



using HTTP


@async begin
    
while buyPerp
    sleep(.17)
    url = "https://boursebimeh.exirbroker.com/api/v1/order"
    # sellJson = """{"IsSymbolCautionAgreement":false,"CautionAgreementSelected":false,"IsSymbolSepahAgreement":false,"SepahAgreementSelected":false,"orderCount":ccc,"orderPrice":ppp,"FinancialProviderId":1,"minimumQuantity":0,"maxShow":0,"orderId":0,"isin":"iii","orderSide":"65","orderValidity":74,"orderValiditydate":null,"shortSellIsEnabled":false,"shortSellIncentivePercent":0}"""



    # sellJson = replace(sellJson, "ppp" => "$(price)")
    # sellJson = replace(sellJson, "iii" => "$(isin)")
    # sellJson = replace(sellJson, "ccc" => "$(count)")

    buyJson = """{"id":"","version":1,"hon":"","bankAccountId":-1,"insMaxLcode":"IRO7SREP0001","abbreviation":"","latinAbbreviation":"","side":"SIDE_BUY","quantity":1280,"quantityStr":"","remainingQuantity":0,"price":3967,"priceStr":"","tradedQuantity":0,"averageTradedPrice":0,"disclosedQuantity":0,"orderType":"ORDER_TYPE_LIMIT","validityType":"VALIDITY_TYPE_DAY","validityDate":"","validityDateHidden":"hidden","orderStatusId":0,"queueIndex":-1,"searchedWord":"","coreType":"c","marketType":"","hasUnderCautionAgreement":false,"dividedOrder":false,"clientUUID":"8cb579da-1049-45de-af1f-395c72463ca3"}"""
    
    hdrs = ["Cookie" => "JWT-TOKEN=eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJhdDA2MTE5IiwiYSI6IlJPTEVfQ1VTVE9NRVIiLCJ1IjoiYyIsIm8iOiI3IiwiZXhwIjoxNjYzNzYyMjU2fQ.px2sq8ICge4QJYhI6dtrScETA94L88z0yYFgnDIU5iI; cookiesession1=678B288BV01234567898901234ABCE4C",
        "Origin" => "https://boursebimeh.exirbroker.com",
        "Accept-Encoding" => "gzip, deflate, br",
        "Referer" => "https://boursebimeh.exirbroker.com/exir/mainNew", 
        "Content-Length" => "$(length(buyJson))",
        "Content-Type" => "application/json"]

    # @info "$(price) $(count) $(price * count) $(isin)"
    HTTP.post(url, headers=hdrs, body=buyJson)

 
end
end




