

include("Utils.jl")
using DataFrames
using Genie, Genie.Router

route("/goto") do
    symb = params(:sym,"")
    isin = params(:isin,"")
    @async RunningUI.initRunningUI(symb)
    @info "$(symb)"
    "<script>window.close(); </script>"
end

route("/sellQBuy") do
    symb = params(:sym,"")
    limit = params(:limit,"")
    price = params(:price,"")
    amount = params(:amount,"")

    quDict[symb] = (;type="Buy",limit =  parse(Int64,limit),amount = parse(Int64,amount),price=parse(Int64,price))
    @info quDict[symb]
    "<script>window.close(); </script>"
end

boughtList = Dict()
lk = ReentrantLock()
nDict = Dict()

myDateMinesDash = "20230104"

include("QuHistoryDetails.jl")
import  .QuHistory
include("HistoryTrans.jl")
import  .StockHistory
for n in allNemads()
    # priceTable, quTable,infoTable = QuHistory.loadQuHistory(n.shortname , myDateMinesDash)
    try
        hist = StockHistory.loadHistory(n.shortname)
        # last = priceTable.last[end]
        last = hist.lasts[end]
        # final = infoTable.final[end]
        final = hist.finals[end]
        # volume = priceTable.volume[end]
        volume = hist.volumes[end]
        # yfinal = infoTable.yfinal[end]
        yfinal = hist.yfinals[end]
        
        highest = hist.highests[end]
        lowest = hist.lowests[end]
        nDict[n.shortname] = (;last=last,final=final,yfinal=yfinal,volume=volume, lowest=lowest, highest=highest )
    catch
    end
   
end

route("/buy") do
    symb = params(:sym,"")
    price = params(:price,"")
    amount = params(:amount,"")
    rond = params(:rond,"")
    diff = parse(Float64,params(:diff,""))
    yfi = params(:yfi,"")
    return buyAs1(symb,price,amount,rond,yfi,diff)

end
buyBannedList =  ["غگز","تكالا","باران" , "غشان" , "دجابر" ,"بساما","غپونه","شجم","دهدشت","كازرو","ممسني","سرچشمه","بنو","ثاباد","آباد","دكيمي","بميلا","","بميلا","سجام","سكارون","ومعادن","ولتجار","","aa","aa","aa","aa","aa","aa","aa","aa"] 
 

function buyAs1(symb::String,price::String,amount::String,rond::String,yfi::String,diff::Float64)
    lock(lk)
    sleep(.1)
    cTime = Time(Dates.now())
    # symb = params(:sym,"")
    if symb ∈ buyBannedList
        unlock(lk)
          return "<script>window.close(); </script>"
    end
    if  haskey(boughtList,symb) && ( timeToSecs(cTime) - timeToSecs(boughtList[symb])) <60
        @warn "$(symb) is already exists"
        boughtList[symb] = cTime
        unlock(lk)
        return "<script>window.close(); </script>" 
    else
        boughtList[symb] = cTime
    end
    res = returnNemad(symb)
    if isnothing(res)
        unlock(lk)
        @warn "cant locate the symbol: $(symb)"
        return "Bad"
    end
    if haskey(nDict,symb)
        if  nDict[symb].highest == nDict[symb].lowest
            unlock(lk)
            @warn "bad history: $(symb)"
            return "<script>window.close(); </script>"  
        end
        dLast = givePercentSigned( nDict[symb].last, nDict[symb].yfinal)
        dFinal = givePercentSigned( nDict[symb].final, nDict[symb].yfinal)
        if  res.group ∈ [1,2] && ( dLast <= -4  || ( (dFinal-dLast)>4) )
            unlock(lk)
            @warn "bad history: $(symb)"
            return "<script>window.close(); </script>"  
        end

        if  res.group == 3 && ( dLast <= -2  || ( (dFinal-dLast)>1.5))
            unlock(lk)
            @warn "bad history: $(symb)"
            return "<script>window.close(); </script>"  
        end 
    end

    if  res.group == 4  
        unlock(lk)
        @warn "bad symbol in nareji: $(symb)"
        return "<script>window.close(); </script>"  
    end
    unlock(lk)

    # price = params(:price,"")
    # amount = params(:amount,"")
    # rond = params(:rond,"")
    # diff = parse(Float64,params(:diff,""))
    # yfi = params(:yfi,"")
    yfi = parse(Int64,yfi)
    price = parse(Int64,price)
    percChng = givePercentSigned(price,yfi)
    # if diff < 4.0 && percChng > -4.0
    #     @warn "risky symbol: $(symb)"
    #     return "<script>window.close(); </script>"
   
    # end
    
    
    mVal = parse(Int64,amount) * price
    myMoney = 20_200_000
    quant = trunc(Int64,myMoney/price)
    if mVal <= myMoney
        quant = parse(Int64,amount)
    end
    if(mVal>100_000_000 && diff > 5)
        if mVal>200_000_000
            quant = trunc(Int64,myMoney*1/price)
        else
            quant = trunc(Int64,myMoney*1/price)
        end
        
    end
    @async RunningUI.Mofid.buyOnMoifd(price,quant , res.isin, yfi, parse(Int64,rond) )
    @info "$(symb)"
    addAbove2_ExitToNemad(res.isin)
    addBelow5_ExitToNemad(res.isin)
    return "<script>window.close(); </script>"
end


up(8002,async=true)

down()


RunningUI.Mofid.setRunning(false)

RunningUI.Mofid.setEasy(true)

 RunningUI.Mofid.setAuthentication("ff14720a-589b-4bd3-802f-11872c2ca69e")
 
 
