include("Analyser.jl")
using DataFrames,CairoMakie,Dates
include("DetailedTransactions.jl")
import .TransactionFetch
include("Utils.jl")

function normalize(arr,top)
     
    mx = maximum(arr)
    return map(n -> n / mx * top,arr)
end

# ls = getNemadsWithIncrease(-1,5,30,filter(r -> r.group ∈ [1,2] , allNemads()))
# foreach(n-> println(n.shortname),ls)



# for n in allNemads()[1:2]

function detailedPlot(nem,theDate::String,minusDate::String)
    # nem = returnNemad("خگستر")

@info nem.shortname
priceTable, quTable,infoTable = QuHistory.loadQuHistory( nem.shortname, minusDate)
priceTable = filterTableByTime(priceTable; to=Time(12,30,0))

detTable = TransactionFetch.loadNemadtoDataFrame(nem.shortname,theDate)

priceTable.perc = givePercentSigned.(priceTable.last,infoTable.yfinal[1])
priceTable.rVol .= 0
priceTable.rTrans .= 0
priceTable.moveAvg .= 0.0 
for i in 2:nrow(priceTable)
    priceTable.rVol[i] = priceTable.volume[i] - priceTable.volume[i-1] 
    priceTable.rTrans[i] = priceTable.numTrans[i] - priceTable.numTrans[i-1] 
    
end
for i in 11:nrow(priceTable)
    priceTable.moveAvg[i] = sum(priceTable[i-10:i,:perc]) / 10
end
priceTable.avgVol = priceTable.rVol ./ priceTable.rTrans

# @info priceTable[1:50,:]



addInfoToQu(quTable,infoTable.yfinal[1])

# @info quTable[1:100,:]

# t0 = Time(9,1,0)
# filter!(r -> r.time>= t0 ,priceTable)

transList = Vector{Float64}()
volList = Vector{Float64}()
percList = Vector{Float64}()
buyList = Vector{Float64}()
markerBuy = Vector{Float64}()
sellList = Vector{Float64}()
markerSell = Vector{Float64}()


fTime = priceTable.time[4]
fTime2 = priceTable.time[4]-Dates.Minute(1)
temp = fTime + Dates.Second(1)
tEnd = priceTable.time[end]
 

while temp<tEnd
    flt = filterTableByTime(priceTable;from=fTime,to=temp) 
    push!( volList, flt.avgVol[end] )
    push!( percList,   flt.perc[end]   )

    flt = filter( r -> r.number == 1,filterTableByTime(quTable;from=fTime2,to=temp))
    push!( buyList, flt.drsBuy[end] )
    push!( markerBuy,   flt.volBuy[end] / flt.numBuy[end]   )

    push!( sellList, flt.drsSell[end] )
    push!( markerSell,   flt.volSell[end] / flt.numSell[end]   )
    
    temp = temp + Dates.Second(1)
end

# transList = normalize(transList,5)
# percList = percList[1:2000]
# volList = volList[1:2000]

volList = normalize(volList,20)
markerBuy = normalize(markerBuy,20)
markerSell = normalize(markerSell,20)


# transList = transList[1:1000]
x = range(1,length(percList))


 
f = Figure(resolution=(1700,700))
ax = Axis(f[1,1])

# CairoMakie.lines!( ax, x,sellList,color=:red)
# CairoMakie.lines!( ax, x,buyList,color=:green)
CairoMakie.lines!( ax, x,percList,color=:blue)
CairoMakie.scatter!( ax, x,buyList,color=:transparent,markersize=markerBuy,strokewidth=1,strokecolor=:green)
CairoMakie.scatter!( ax, x,sellList,color=:transparent,markersize=markerSell,strokewidth=1,strokecolor=:red)
CairoMakie.scatter!( ax, x,percList,color=:transparent,markersize=volList,strokewidth=1,strokecolor=:blue)

save("/Users/ghaemifard/Code/figs/$(nem.shortname).png",f)
 
end

function drawLine(p1,p2,start,stop)
    y = []
    a = ( (p2.y-p1.y) / (p2.x-p1.x) )
    c = p1.y - p1.x * a
    f(x) = x * a + c
    for i in start:stop
        push!(y,f(i))
    end
    return y
    
end

function findMinMax(arr)
    min = 100_000_000_000
    max = 0
    indexMax = 0
    indexMin = 0 
    for (i,r) in enumerate( arr )
        r  < min && begin
            min= r
            indexMin = i
        end 
        max < r && begin
            max = r
            indexMax = i
        end
    end
    return (;indexMin=indexMin,min=min,indexMax=indexMax,max=max)
end

function fillY(res,priceTable,y)
    if res.indexMin< res.indexMax
          
        p1 = (;x=1,y=priceTable.last[1])
        p2 = (;x=res.indexMin,y= res.min)
        append!(y,drawLine(p1,p2,1,res.indexMin-1))
        p1 = (;x=res.indexMin,y=res.min)
        p2 = (;x=res.indexMax,y= res.max)
        append!(y,drawLine(p1,p2,res.indexMin,res.indexMax-1))
        p1 = (;x=res.indexMax,y=res.max)
        p2 = (;x=length(priceTable.last),y= priceTable.last[end])
        append!(y,drawLine(p1,p2,res.indexMax,length(priceTable.last)))
        
    else
        
        p1 = (;x=1,y=priceTable.last[1])
        p2 = (;x=res.indexMax,y= res.max)
        append!(y,drawLine(p1,p2,1,res.indexMax-1))
        p1 = (;x=res.indexMax,y=res.max)
        p2 = (;x=res.indexMin,y= res.min)
        append!(y,drawLine(p1,p2,res.indexMax,res.indexMin-1))
        p1 = (;x=res.indexMin,y=res.min)
        p2 = (;x=length(priceTable.last),y= priceTable.last[end])
        append!(y,drawLine(p1,p2,res.indexMin,length(priceTable.last)))
       
    end

    
end

function drawMinMaxStartEnd(nem,minusDate::String)
    priceTable, quTable,infoTable = QuHistory.loadQuHistory( nem.shortname, minusDate)
    priceTable = filterTableByTime(priceTable; from=Time(9,0,0), to=Time(12,30,0))
    
    @info nem.shortname
    res = findMinMax(priceTable.last[2:end-1])
    y=[]
    
    fillY(res,priceTable,y)

    x = range(1,length(priceTable.last))

    # @info length(priceTable.last) 
    # @info length(y)
    y2 = Vector{Float64}()
    for i in y
        push!(y2, givePercentSigned( i , infoTable.yfinal[1] ))
        # push!(y2, i)
    end

    
    f = Figure(resolution=(1700,700))
    ax = Axis(f[1,1]) 

    CairoMakie.lines!( ax, x, y2 ,color=:blue)
    div = trunc(Int64, (nrow(priceTable)/50) )
    ls = Vector{String}()
    for i in 1:div:nrow(priceTable)
        push!(ls,"$(priceTable.time[i])")
    end
    ax.xticks = (1:div:nrow(priceTable), ls)
    ax.xticklabelrotation = π/8
    save("/Users/ghaemifard/Code/figs6/$(nem.shortname)-$(minusDate).png",f)
end


staDic = Dict()
function summerizePlot(arr)
    res = []
    for i in 2:length(arr)
        arr[i] > arr[i-1] && begin
            push!(res,"up") 
            continue
        end
        arr[i] < arr[i-1] && begin
            push!(res,"down") 
            continue
        end

        push!(res,"eq")            
    end
    res
end

function midCandle(nem,minusDate)
    @info nem.shortname
    priceTable, quTable,infoTable = QuHistory.loadQuHistory( nem.shortname, minusDate)
    priceTable = filterTableByTime(priceTable; from=Time(9,0,0), to=Time(12,30,0))

    startTime = Time(9,0,0)
    tempTime = Time(9,0,0)
    endTime = Time(12,30,0)

    midList = Vector{Float64}()
    maxList = Vector{Float64}()
    minList = Vector{Float64}()
    while tempTime < endTime
        nextTime = tempTime + Dates.Minute(30)
        flt = filterTableByTime(priceTable;from = tempTime,to = nextTime)
        if nrow(flt) > 0
            push!(midList,sum(flt.last)/nrow(flt))
            push!(maxList,maximum(flt.last))
            push!(minList,minimum(flt.last))
        else
            if length(midList)>0
                push!(midList,midList[end])
            end
            
            if length(maxList)>0
                push!(maxList,maxList[end])
            end
            
            if length(minList)>0
                push!(minList,minList[end])
            end
            
        end

        tempTime = nextTime
    end
    x = range(1,length(midList))
    f = Figure(resolution=(1700,700))
    ax = Axis(f[1,1])
    
    staDic[nem.shortname] = (summerizePlot(minList),summerizePlot(midList),summerizePlot(maxList))

    CairoMakie.lines!( ax, x, map( r -> givePercentSigned(r,infoTable.yfinal[1]) ,midList) ,color=:blue)
    CairoMakie.lines!( ax, range(1,length(maxList)), map( r -> givePercentSigned(r,infoTable.yfinal[1]) ,maxList) ,color=:green)
    CairoMakie.lines!( ax, range(1,length(minList)), map( r -> givePercentSigned(r,infoTable.yfinal[1]) ,minList) ,color=:red)
    save("/Users/ghaemifard/Code/cfig/$(nem.shortname).png",f)

end


theDate = "$(Dates.today()-Dates.Day(3))"
minusDate = makeDate_UnDashed(theDate)
# detailedPlot(returnNemad("شستا"), theDate, minusDate)

# for n in allNemads()
#     try
#         drawMinMaxStartEnd( n , minusDate )
#     catch
#     end
    
# end

# n = returnNemad("كالا")
# for i in 2:6
#     theDate = "$(Dates.today()-Dates.Day(i))"
#     minusDate = makeDate_UnDashed(theDate)
#     drawMinMaxStartEnd( n , minusDate )
# end
# for i in 9:13
#     theDate = "$(Dates.today()-Dates.Day(i))"
#     minusDate = makeDate_UnDashed(theDate)
#     drawMinMaxStartEnd( n , minusDate )
# end

for n in allNemads()
    try
        midCandle( n ,minusDate)
    catch
    end
end

# dt = staDic["ثفارس"][2]

dt = staDic["خساپا"][2]



for (k,v) in staDic
    v[2] == dt && begin
        @warn k

    end
end


function plotDeriv(nem)

# nem = returnNemad("ثرود")

minusDate = "20220829"
priceTable, quTable,infoTable = QuHistory.loadQuHistory( nem.shortname, minusDate)
isnothing(priceTable) && return
priceTable = filterTableByTime(priceTable; from=Time(9,0,0), to=Time(10,0,0))
nrow(priceTable) ==0 && return
 

prList = Vector{Float64}()

prList = map(r -> givePercentSigned(r,infoTable.yfinal[1]),priceTable.last)  

 


derivLs = []
pList  = Vector{Float64}()

if( nrow(priceTable) > 2)
    for i in 2:length(prList)
        val = ( prList[i]-prList[i-1] ) / (timeToSecs(priceTable.time[i]) - timeToSecs(priceTable.time[i-1]) ) 
        push!(derivLs,val)
        push!(pList,priceTable.last[i])
    end
end


derivs = Vector{Float64}()
foreach(derivLs) do x
    push!(derivs,x)
end

# for i in derivs
#     println(i)
# end



x = range(1,length(derivLs))
f = Figure(resolution=(1700,700))
ax = Axis(f[2,1])
ax2 = Axis(f[1,1])
   
CairoMakie.lines!( ax, x, derivs ,color=:blue)
CairoMakie.lines!( ax2, range(1,length(prList)) , prList ,color=:green)
    
save("/Users/ghaemifard/Code/deriv/$(nem.shortname).png",f)

sumPos = 0.0
sumNeg = 0.0
prev = derivs[1]
ind = 0
for f1 in derivs[2:end]
    prev > 0 && begin
        f1 >= 0 && begin
            ind += 1
            sumPos += 2*ind 
        end
        f1 < 0 && begin
            ind = 1
            sumNeg += 2*ind 
        end
    end
    prev < 0 && begin
            f1 <= 0 && begin
            ind += 1
            sumNeg += 2*ind 
        end
        f1 > 0 && begin
            ind = 1
            sumPos += 2*ind 
        end
    end

    (f1 != 0 || prev == 0) && begin
        prev = f1
    end 
    
end

end
 
# if  (sumPos > 14 * (abs(sumNeg)))
    # @warn nem.shortname
    # @info sumPos
    # @info sumNeg
# end

# end


for n in allNemads()
    try
        plotDeriv(n)
    catch
    end
end