
using Blink
include("Utils.jl")
include("HistoryTrans.jl")
import .StockHistory
import StringEncodings
using  Base64
# include("IndicatorFilter.jl")

content = """
<div  id="{shortnameid}" class="mybox">
                <input class="group" type="hidden" value="{group}"/>
                <input class="category" type="hidden" value="{category}"/> 
                <input class="fullName" type="hidden" value="{fullName}"/> 
                <input class="realMin" type="hidden" value="{realMin}"/> 
                <input class="realMax" type="hidden" value="{realMax}"/> 
                <input class="yfinal" type="hidden" value="{yfinal}"/> 
                <input class="first" type="hidden" value="{first}"/> 
                <input class="rlast" type="hidden" value="0"/> 
                <input class="rfinal" type="hidden" value="0"/> 
                <div onclick="showDetail(this)" class="headname">{shortname}<span class="{bgroup}"></span></div>
                <div  onclick="showQ('{shortname}')" class="redpart" ></div>
                <span  onclick="showQ('{shortname}')"  class="greenpart" ></span>
                
                <div class="lastp">v</div>
                <div class="finalp">^</div>
                <div  onclick="showQ('{shortname}')"   class="range" ></div>
                <div  onclick="addToFav('{shortname}')"  class="darsad-last"></div>
                <div  onclick="remFav('{shortname}')"  class="darsad-final"></div>
                <div class="mFirst">|</div>
                <div style="position: relative; top: -95px;font-weight: bold;">
                    <span >RSI-D: <span class="rsi-d-v" ></span></span>
                    <span style="margin-left: 32px;" >RSI-5: <span class="rsi-5-v" ></span></span>
                    <span  style="margin-left: 28px;">RSI-1: <span  class="rsi-1-v" ></span></span>
                    <span  style="margin-left: 20px;">ADX-D: <span  class="atx-d-v" >40</span></span>
                    <span  style="margin-left: 20px;">ADX-5: <span  class="atx-5-v" >40</span></span>
                    <span  style="margin-left: 20px;">STC-D: <span  class="atx-1-v" >40</span></span>
                </div>
                <div style="position: relative; top: -95px;font-weight: bold;margin-left: 115px;">
                    <table class="d-status">
                   </table>
                </div>
                <div style="position: relative; top: -90px;font-weight: bold;">
                    <table class="smallGrid"> 
                    </table>
                     
                </div>
                
                <hr style="margin-top:-50px;"/>
            </div>
            
             
"""
favorites = Vector{String}()
 

function handlers(win)
    handle(win,"showDetail") do name
        @async begin
            Main.RunningUI.initRunningUI("$(strip(name))")
        end
        
    end
    handle(win,"loadData") do args...
        # addOrUpdateOverall() 
        @async begin
            onlyAddNemads()
        end
    end

    handle(win,"devs") do args...
        @async begin
            tools(win)
        end
    end
    handle(win,"addToFav") do name
        @async begin
            push!(favorites,"$(name)")
        end
    end
    handle(win,"remFav") do name
        @async begin
            name = "$(name)"
        filter!(r -> r != name ,favorites)
        end
    end


    
    handle(win,"showq") do name
        @async begin
            data = Main.dataDic["$(name)"]
            length(data) > 0 && begin
            @js_ win alertQ( $(data[end].volBuy1), $(data[end].volSell1), $(data[end].priceBuy1), $(data[end].priceSell1) )
            end
        end
        
    end
    
    
    handle(win,"showFavs") do name
        @js_ win onlyNemads($(favorites))
    end
    handle(win,"upStats") do name
        @async begin
            basicStats(win) 
        end
    end
    handle(win,"upOverall") do name
        @async begin
            addOrUpdateOverall()
            onlyAddNemads()
        end
    end

    
    handle(win,"showPortfolio") do name
        @async begin
            iss = keys(RunningUI.Mofid.portfolio)
            names = map(n-> n.shortname, filter(n -> n.isin ∈ iss, allNemads()))

            @js_ win onlyNemads($(names))
        end
    end


    handle(win,"sellPortfolioSuprt") do arg...
        @async begin
            iss = keys(RunningUI.Mofid.portfolio)
        names = map(n-> n.shortname, filter(n -> n.isin ∈ iss, allNemads()))
        ls = []
        for n in names
            if haskey(Main.boxMap,n)
                super = Main.getSuperTrendRaw(n)
                if isnothing(super) || length(super) != 2
                    continue
                end
                if super[2][end] == 0
                    push!(ls,n)
                end
            end
        end
        @js_ win onlyNemads($(ls))
        end
    end


    handle(win,"sellPortfolioZlema") do arg...
        @async begin
            iss = keys(RunningUI.Mofid.portfolio)
        names = map(n-> n.shortname, filter(n -> n.isin ∈ iss, allNemads()))
        ls = []
        for n in names
            if haskey(Main.boxMap,n)
                zlema = Main.getZlemaRaw(n)
                if isnothing(zlema) || length(zlema) <20 
                    continue
                end

                if zlema[end] > Main.boxMap[n].daily.bars[end].close
                    push!(ls,n)
                end
            end
        end
        @js_ win onlyNemads($(ls))
        end
    end

    
    
    
    
    
    handle(win,"greaterThan") do num
        num = parse(Float64,"$(num)")
        ls = Vector{String}()
        for (name,data) in Main.dataDic
            if length(data) > 0 && (givePercentSigned(data[end].last,data[end].yfinal)) >= num
                push!(ls,"$(name)")
            end
        end
        @js_ win onlyNemads($(ls))
    end

    handle(win,"vigor-5") do (test)
        ls = Vector{String}()
        
        for (name,box) in Main.boxMap
            
             
            if Main.isVigorCrossed5(name)
                push!(ls,name)
            end
        end

        length(ls) > 0 && begin
            @js_ win onlyNemads($(ls))
        end
    end

    handle(win,"zlema-crossed-5") do (test)
        ls = Vector{String}()
        for (name,box) in Main.boxMap
             
            
            if  Main.isZlemaCrossed5(name)
                push!(ls,name)
            end
        end

        length(ls) > 0 && begin
            @js_ win onlyNemads($(ls))
        end
    end


    handle(win,"stock-5") do (test)
        ls = Vector{String}()
        for (name,box) in Main.boxMap
             
            if Main.isStochasticCrossed5(name)
                push!(ls,name)
            end
        end

        length(ls) > 0 && begin
            @js_ win onlyNemads($(ls))
        end
    end
    
    handle(win,"hawk-weis-5") do (test)
        ls = Vector{String}()

        for (name,box) in Main.boxMap
            

            if Main.isHawkeyeCrossedGreen5(name) && Main.isWeisCrossedGreen5(name)
                push!(ls,name)
            end
            
        end

        length(ls) > 0 && begin
            @js_ win onlyNemads($(ls))
        end
    end

        
    handle(win,"rsi-mg") do (num,type,below)
        num = parse(Float64,"$(num)")
        type = parse(Int64,"$(type)")
        below = parse(Bool,"$(below)")
        ls = Vector{String}()
        rsi = nothing
        !(type ∈ [60 * 1000,60*1000*5,60*1000*60*23]) && begin
            @warn "the type of rsi is wrong"
        end
        for (name,data) in Main.dataDic
            name = "$(name)"
            rsi = getRsiRaw(name,type)
            length(rsi) < 26 && continue
            if below
                if rsi[end] <= num
                    push!(ls,name)
                end
            else
                if rsi[end] >= num
                    push!(ls,name)
                end
            end
        end
        @js_ win onlyNemads($(ls))
    end


        
    handle(win,"macd-mg") do (type,crossSig) 
        type = parse(Int64,"$(type)")
        crossSig = parse(Bool,"$(crossSig)")
        ls = Vector{String}()
        
        !(type ∈ [60 * 1000,60*1000*5,60*1000*60*23]) && begin
            @warn "the type of macd is wrong"
        end
        for (name,data) in Main.dataDic
            name = "$(name)"
            macs = getRawMacd(name,type)
            (isnothing(macs) || length(macs) != 3) && continue
            length(macs[3]) < 26 && continue 
            if crossSig
                if macs[3][end-1]<=0 && macs[3][end] > 0
                    push!(ls,name)
                end
            else
                if macs[1][end-1]<=0 && macs[1][end] > 0
                    push!(ls,name)
                end
            end
        end
        @js_ win onlyNemads($(ls))
    end
     
    handle(win,"lowerThan") do num
        num = parse(Float64,"$(num)")
        ls = Vector{String}()
        for (name,data) in Main.dataDic
            if length(data) > 0 && (givePercentSigned(data[end].last,data[end].yfinal)) <= num
                push!(ls,"$(name)")
            end
        end
        @js_ win onlyNemads($(ls))
    end
    
    handle(win,"indBuyList") do ls
        # @info ls
        ls = map(a -> parse(Int64,a),ls)
        res = []
        for i in ls
            s = Set()
            if i==1
            # filter zlema short
                for n in keys(Main.boxMap)
                    if isZlemaCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==2
            # filter zlema med
            for n in keys(Main.boxMap)
                if isZlemaCrossedMed(n)
                    push!(s,n)
                end
            end
            elseif i==3
            # filter zlema long
            for n in keys(Main.boxMap)
                if isZlemaCrossedLong(n)
                    push!(s,n)
                end
            end
            elseif i==4
            # filter super short
            for n in keys(Main.boxMap)
                if isSuperCrossed(n)
                    push!(s,n)
                end
            end
            elseif i==5
                # filter super med
                for n in keys(Main.boxMap)
                    if isSuperMedCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==6
                # filter super long
                for n in keys(Main.boxMap)
                    if isSuperLongCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==7
                # filter chalkin crossed
                for n in keys(Main.boxMap)
                    if isChalkinCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==8
                # filter MACD crossed
                for n in keys(Main.boxMap)
                    if isMacdCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==9
                # filter Force crossed
                for n in keys(Main.boxMap)
                    if isForceCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==10
                # filter Vigor crossed
                for n in keys(Main.boxMap)
                    if isVigorCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==11
                # filter Schaff below
                for n in keys(Main.boxMap)
                    if isSchaffBelow(n)
                        push!(s,n)
                    end
                end
            elseif i==111
                # filter Schaff Up
                for n in keys(Main.boxMap)
                    if isSchaffUp(n)
                        push!(s,n)
                    end
                end
                
            elseif i==12
                for n in keys(Main.boxMap)
                    if isKnowSureCrossed(n)
                        push!(s,n)
                    end
                end
                # filter Know
            elseif i==13
                # filter DiDi
                for n in keys(Main.boxMap)
                    if isDiDiCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==14
                # filter Klinger
                for n in keys(Main.boxMap)
                    if isKlingerCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==15
                # filter Stoch below
                for n in keys(Main.boxMap)
                    if isStochasticBelow(n)
                        push!(s,n)
                    end
                end
            elseif i==16
                # filter stoch crossed
                for n in keys(Main.boxMap)
                    if isStochasticCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==17
                # filter CCI
                for n in keys(Main.boxMap)
                    if isCCIAbove(n)
                        push!(s,n)
                    end
                end
            elseif i==20 
                #filter Green Hawkeye
                for n in keys(Main.boxMap)
                    if isHawkeyeGreen(n)
                        push!(s,n)
                    end
                end
             
            elseif i==21 
                #filter Red Hawkeye
                for n in keys(Main.boxMap)
                    if isHawkeyeRed(n)
                        push!(s,n)
                    end
                end
             
            elseif i==22 
                #filter Green Crossed Hawkeye
                for n in keys(Main.boxMap)
                    if isHawkeyeCrossedGreen(n)
                        push!(s,n)
                    end
                end
             

            elseif i==23 
                #filter Red Crossed Hawkeye
                for n in keys(Main.boxMap)
                    if isHawkeyeCrossedRed(n)
                        push!(s,n)
                    end
                end
             
            elseif i==24 
                #filter Green Weis
                for n in keys(Main.boxMap)
                    if isWeisGreen(n)
                        push!(s,n)
                    end
                end
             
            elseif i==25 
                #filter Red Weis
                for n in keys(Main.boxMap)
                    if isWeisRed(n)
                        push!(s,n)
                    end
                end
             
            elseif i==26 
                #filter Green Crossed Weis
                for n in keys(Main.boxMap)
                    if isWeisCrossedGreen(n)
                        push!(s,n)
                    end
                end
             
            elseif i==27 
                #filter Red Crossed Weis
                for n in keys(Main.boxMap)
                    if isWeisCrossedRed(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==30 
                #filter Zlema 5 Up
                for n in keys(Main.boxMap)
                    if isZlemaUp5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==31 
                #filter super 5 Up
                for n in keys(Main.boxMap)
                    if isSuperUp5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==32 
                #filter stochastic 5 Up
                for n in keys(Main.boxMap)
                    if isStochasticUp5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==33 
                #filter vigor 5 up
                for n in keys(Main.boxMap)
                    if isVigorUp5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==34 
                #filter klinger 5 up
                for n in keys(Main.boxMap)
                    if isKlingerUp5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==35 
                #filter didi 5 up
                for n in keys(Main.boxMap)
                    if isDiDiUp5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==36 
                #filter schaff 5 up
                for n in keys(Main.boxMap)
                    if isSchaff_Up5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==37 
                #filter macd 5 up
                for n in keys(Main.boxMap)
                    if isMacdUp5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==38 
                #filter force 5 up
                for n in keys(Main.boxMap)
                    if isForceUp5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==39 
                #filter hawk 5 up
                for n in keys(Main.boxMap)
                    if isHawkeyeGreen5(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==40 
                #filter weis 5 up
                for n in keys(Main.boxMap)
                    if isWeisGreen5(n)
                        push!(s,n)
                    end
                end
                
            elseif i==41 
                #filter weis 5 up
                for n in keys(Main.boxMap)
                    if isRsiCrossed5(n)
                        push!(s,n)
                    end
                end
                
             
            elseif i==60 
                #filter weis 5 up
                for n in keys(Main.boxMap)
                    if isZlemaUp(n)
                        push!(s,n)
                    end
                end
             
            elseif i==61 
                #filter weis 5 up
                for n in keys(Main.boxMap)
                    if isStochasticUp(n)
                        push!(s,n)
                    end
                end
             
            elseif i==62 
                #filter weis 5 up
                for n in keys(Main.boxMap)
                    if isVigorUp(n)
                        push!(s,n)
                    end
                end
             
            elseif i==63 
                #filter weis 5 up
                for n in keys(Main.boxMap)
                    if isWeisGreen(n)
                        push!(s,n)
                    end
                end
             
            elseif i==64 
                #filter weis 5 up
                for n in keys(Main.boxMap)
                    if isHawkeyeGreen(n)
                        push!(s,n)
                    end
                end
             
            elseif i==65 
                #filter weis 5 up
                for n in keys(Main.boxMap)
                    if isForceUp(n)
                        push!(s,n)
                    end
                end
            elseif i==66 
                #filter weis 5 up
                for n in keys(Main.boxMap)
                    if isRsiCrossed(n)
                        push!(s,n)
                    end
                end
             
            
            end
            
            push!(res,s)
        end

        @js_ win onlyNemads($(collect(intersect(res...))))
    end
    
    

    handle(win,"uptrend") do num
        num = parse(Int64,"$(num)")
        @async begin
            ls = Vector{String}()
        for nem in allNemads()
            try
                df = StockHistory.loadHistory(nem.shortname)
                nrow(df)>num+10 && begin
                    adding = true
                    for i in 0:num-1
                        df.adj_finals[end-i-4] < df.adj_finals[end-i-1-4] && begin
                            adding = false
                            break
                        end
                    end
                    adding && push!(ls,nem.shortname)
                end
            catch
            end
            
        end
        # @info ls
        @js_ win onlyNemads($(ls))

        end
    end
    
end

function loadFilterFiles(w)
    loadjs!(w,"https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js")
    loadjs!(w,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/js/bootstrap.min.js")
    loadjs!(w,"https://cdn.plot.ly/plotly-2.12.1.min.js")
    
    loadcss!(w,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/css/bootstrap.min.css") 
    body!(w,read("/Users/ghaemifard/Code/julia/test0/overall.html",String))
end

overallWindow = nothing 
visitedNemads = Set()
 
function initFilter()
    global overallWindow
    d= Dict()
    d["fullscreen"] = true
    overallWindow = Window(d) 
    
    # html = replace(theHtml,"xxx"=>content)
    loadFilterFiles(overallWindow)
    handlers(overallWindow)
    addToFavorites()

end

function basicStats(win)
    
        
        num = 0
        numy = 0
        for (name,data) in Main.dataDic
            if length(data) > 0 &&  data[end].last >= data[end].yfinal
                numy += 1
            end
            if length(data) > 0 &&  data[end].last >= data[end].final
                num += 1
            end
        end
        len = length(dataDic)
        @js_ win showBasicStatus($(num),$(numy),$(len-num),$(len-numy))

    
end


function createSmallGridTable(name,type,currentDt,yprice,maxLen = 2000)
    
    el1 = """ <td class="tdElem cccc"></td> """
    mainEl = """
        <tr>
        <td>nnnn</td>
        llll
        </tr>
        """


    el1_0 = """ <td class="tdElem """
    el1_1 = """ "></td>  """


    el1_5 = """ <td title=" """
    el1_6 = """ " class="tdElem """
 

    

    mainEl_0 = """
        <tr>
        <td> 
        """

    mainEl_00 = """
        <tr style="border:2px solid black;">
        <td> 
        """

    mainEl_1 = """
        </td> 
        
        """


    mainEl_2 = """
         
        
        """
        
    mainEl_3 = """ 
    </tr>
    """

        

    sr = Main.boxMap[ name].fiveMin
    indx5 = Main.getIndexByPeriod(sr,DateTime(currentDt-Dates.Day(1),Time(12,20,0)),DateTime(currentDt,Time(13,0,0)))
    # indx5 = Main.getIndexByPeriod(sr,DateTime(currentDt-Dates.Day(4),Time(12,20,0)),DateTime(currentDt-Dates.Day(3),Time(15,0,0)))
    
    theGird = ""
    theGirdIO = IOBuffer()
    if !isnothing(indx5) && length(indx5) > 0
        length(indx5) > maxLen && begin
            indx5 = indx5[1:maxLen]
        end

        bars = Main.boxMap[ name].fiveMin.bars
        if type == 60 * 1000
            bars = Main.boxMap[ name].oneMin.bars
        end


        resElIo = IOBuffer()

        for i in indx5   
            perc = givePercentSigned(bars[i].close,yprice)
            pperc = givePercentSigned(bars[i-1].close,yprice)
            diff = abs(perc-pperc)
            if diff==0
                 
                    # resEl *= replace(el1,"cccc"=>"tdBgG")
                    print(resElIo,el1_5)
                    print(resElIo,perc)
                    print(resElIo,el1_6)
                    print(resElIo,"tdBgN")
                    print(resElIo,el1_1)


            elseif diff <=.5
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_5)
                    print(resElIo,perc)
                    print(resElIo,el1_6)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
            
            elseif diff <=1
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_5)
                    print(resElIo,perc)
                    print(resElIo,el1_6)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
            
                 
            elseif diff <=2
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_5)
                    print(resElIo,perc)
                    print(resElIo,el1_6)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
            
                 
            else
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_5)
                    print(resElIo,perc)
                    print(resElIo,el1_6)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
            
                
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"ZLM")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"PRC")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)






        stch = Main.getZlemaRaw( name,type) 
        resEl = ""
        
        for i in indx5
            diff1 = bars[i-1].close - stch[i-1]
            diff0 = bars[i].close - stch[i]
            perc = givePercentSigned(bars[i].close,yprice)
            if stch[i] < bars[i].close
                #green
                if abs(diff0) >= abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgG")
                    print(resElIo,el1_5)
                    print(resElIo,perc)
                    print(resElIo,el1_6)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)


                else 
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_5)
                    print(resElIo,perc)
                    print(resElIo,el1_6)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
                end
            else
                #red
                if abs(diff0) >= abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgR")
                    print(resElIo,el1_5)
                    print(resElIo,perc)
                    print(resElIo,el1_6)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
                else 
                    # resEl *= replace(el1,"cccc"=>"tdBgLR")
                    print(resElIo,el1_5)
                    print(resElIo,perc)
                    print(resElIo,el1_6)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
                end
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"ZLM")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"ZLM")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)




        stch = Main.getSuperTrendRaw( name,type) 
        resEl = ""
        for i in indx5
            if stch[2][i] == 1
                #green
                # resEl *= replace(el1,"cccc"=>"tdBgG")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
            else
                #red
                # resEl *= replace(el1,"cccc"=>"tdBgR")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"SUP")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"SUP")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)



        stch = Main.getStochasticRaw( name,type) 
        
        resEl = ""
        for i in indx5
            diff1 = stch[1][i-1] - stch[2][i-1] 
            diff0 = stch[1][i] - stch[2][i] 
            if stch[1][i] >= stch[2][i]
                #green
                if abs(diff0) > abs(diff1) 
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
                else 
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1) 
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
                else 
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
                end 
            end
        end  
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"STK")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)
        

        stch = Main.getRVIRaw( name,type) 
        resEl = ""
        for i in indx5
            diff1 = stch[1][i-1] - stch[2][i-1] 
            diff0 = stch[1][i] - stch[2][i] 
            if stch[1][i] >= stch[2][i]
                #green
                if abs(diff0) >= abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"VGR")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"VGR")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)

        
        

        stch = Main.getKlingerRaw( name,type) 
        resEl = ""
        for i in indx5
            diff1 = stch[1][i-1] - stch[2][i-1] 
            diff0 = stch[1][i] - stch[2][i] 
            if stch[1][i] >= stch[2][i]
                #green
                if abs(diff0) > abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"KLG")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"KLG")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)



        stch = Main.getHawkRaw( name,type) 
        resEl = ""
        for i in indx5
            if stch[1][i] == 1
                #green
                # resEl *= replace(el1,"cccc"=>"tdBgG")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
            elseif stch[1][i] == 0 
                #red
                # resEl *= replace(el1,"cccc"=>"tdBgN")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgN")
                    print(resElIo,el1_1)
            else    
                # resEl *= replace(el1,"cccc"=>"tdBgR")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"HWK")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"HWK")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)

        
        


        stch = Main.getWeisRaw( name,type)  
        resEl = ""
        for i in indx5
            if stch[3][i] == 1
                #green
                # resEl *= replace(el1,"cccc"=>"tdBgG")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
            else
                #red
                # resEl *= replace(el1,"cccc"=>"tdBgR")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"WIS")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"WIS")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)



        
        

        stch = Main.getRawMacd( name,type) 
        
        resEl = ""
        for i in indx5
            if stch[1][i] >= stch[2][i]
                #green
                if stch[3][i] >= abs(stch[3][i-1])
                    # resEl *= replace(el1,"cccc"=>"tdBgG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
                end 
                
            else
                #red
                if abs(stch[3][i]) >= abs(stch[3][i-1])
                    # resEl *= replace(el1,"cccc"=>"tdBgR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
                end 
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"MAC")
        # theGird *= m1
        print(theGirdIO,mainEl_00)
        print(theGirdIO,"MAC")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)
        



        stch = Main.getSchaffRaw( name,type) 
        resEl = ""
        for i in indx5
            if stch[i] >= 50
                #green
                if stch[i] > 80
                    # resEl *= replace(el1,"cccc"=>"tdBgG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
                end
                
            else
                #red
                if stch[i] <30 
                    # resEl *= replace(el1,"cccc"=>"tdBgR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"SHF")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"SHF")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)




        stch = Main.getDiDIRaw( name,type) 
        resEl = ""
        for i in indx5
            diff1  = stch[2][i-1] - stch[1][i-1]
            diff0  = stch[2][i] - stch[1][i]
            if stch[1][i] < stch[2][i]
                #green
                if abs(diff0) >= abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"DDi")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"DDi")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)

        

        
        stch = Main.getForceRaw( name,type) 
        resEl = ""
        for i in indx5
            if stch[i] >= 0
                #green
                # resEl *= replace(el1,"cccc"=>"tdBgG")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
            else
                #red
                # resEl *= replace(el1,"cccc"=>"tdBgR")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"FRC")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"FRC")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)




        stch = Main.getChalkinRaw( name,type) 
        resEl = ""
        for i in indx5
            if stch[i] >= 0
                #green
                # resEl *= replace(el1,"cccc"=>"tdBgG")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
            else
                #red
                # resEl *= replace(el1,"cccc"=>"tdBgR")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"CHK")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"CHK")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)



        stch = Main.getRsiRaw( name,type) 
        resEl = ""
        for i in indx5
            if stch[i] >= 50
                #green
                if stch[i] > 60
                    # resEl *= replace(el1,"cccc"=>"tdBgG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
                end
                
            else
                #red
                if stch[i] <40
                    # resEl *= replace(el1,"cccc"=>"tdBgR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
                end
                
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"RSI")
        # theGird *= m1

        # print(theGirdIO,mainEl_0)
        # print(theGirdIO,"RSI")
        # print(theGirdIO, mainEl_1)
        # print(theGirdIO,String(take!(resElIo)))
        # print(theGirdIO,mainEl_3)

        print(theGirdIO,mainEl_00)
        print(theGirdIO,"RSI")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)
        



        stch = Main.getCCIRaw( name,type) 
        resEl = ""
        for i in indx5
            if stch[i] >= 90
                #green
                # resEl *= replace(el1,"cccc"=>"tdBgG")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
            else
                #red
                # resEl *= replace(el1,"cccc"=>"tdBgR")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"CCI")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"CCI")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)


        stch = Main.getObvRaw( name,type) 
        resEl = ""
        for i in indx5
            if stch[i] >= 0
                #green
                # resEl *= replace(el1,"cccc"=>"tdBgG")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
            else
                #red
                # resEl *= replace(el1,"cccc"=>"tdBgR")
                print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"OBV")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"OBV")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)




        stch = Main.getKSTRaw( name,type) 
        resEl = ""
        for i in indx5
            diff1 = stch[1][i-1] - stch[2][i-1] 
            diff0 = stch[1][i] - stch[2][i] 
            if stch[1][i] >= stch[2][i]
                #green
                if abs(diff0) > abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgG")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLG")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLG")
                    print(resElIo,el1_1)
                end
                
            else
                #red
                if abs(diff0) >= abs(diff1)
                    # resEl *= replace(el1,"cccc"=>"tdBgR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgR")
                    print(resElIo,el1_1)
                else
                    # resEl *= replace(el1,"cccc"=>"tdBgLR")
                    print(resElIo,el1_0)
                    print(resElIo,"tdBgLR")
                    print(resElIo,el1_1)
                end
                # resEl *= replace(el1,"cccc"=>"tdBgR")
            end
        end 
        # m1 = replace(mainEl,"llll"=> resEl)
        # m1 = replace(m1,"nnnn"=>"KST")
        # theGird *= m1
        print(theGirdIO,mainEl_0)
        print(theGirdIO,"KST")
        print(theGirdIO, mainEl_1)
        print(theGirdIO,String(take!(resElIo)))
        print(theGirdIO,mainEl_3)

         
    end

    return String(take!(theGirdIO))

end
 
function onlyAddNemads()
    for (name,data) in Main.dataDic
        if name ∉ visitedNemads
            if(data[end].first >0)
                nem = returnNemad("$(name)")
                isnothing(nem) && continue
                
                nem.group ∈ [3,4] && continue
                theId = replace(nem.shortname," "=>"")
                item = replace(content,"{shortnameid}"=>theId)
                item = replace(item,"{shortname}"=>nem.shortname)
                item = replace(item,"{fullName}"=>nem.fullname)
                item = replace(item,"{group}"=>nem.group)
                item = replace(item,"{category}"=>nem.category)
                item = replace(item,"{first}"=>"$(data[end].first)") 
                item = replace(item,"{yfinal}"=>"$(data[end].yfinal)") 
                
                coeff = 5
                style = "norm"
                if nem.group ∈ [1,2] && !isnothing(findfirst("اول",nem.fullname))
                    coeff = 7
                    style = "avval"
                elseif nem.group == 3
                    coeff = 3
                    style = "zard"
                elseif nem.group == 4
                    coeff = 2  
                    style = "narenji"
                end
                item = replace(item,"{bgroup}"=>style)

                diff = trunc(Int64, data[end].yfinal * coeff / 100)
                item = replace(item,"{realMin}"=>"$(data[end].yfinal-diff)") 
                item = replace(item,"{realMax}"=>"$(data[end].yfinal+diff)") 

                
                # io = IOBuffer();
                # iob64_encode = Base64EncodePipe(io);
                # write(iob64_encode, item)
                # close(iob64_encode);

                # # @js_ overallWindow  appendToBody($(item))
                # str1 = String(take!(io))
                # @info str1
                @js_ overallWindow  appendToBody($(encodeBase64(item)))
                push!(visitedNemads,name)
            end
        end

    end
end

function addOrUpdateOverall()
    for (name,data) in Main.dataDic
        if name ∈ visitedNemads
            try
                
            
            lowest = data[end].lowest < data[end].last ? data[end].lowest : data[end].last
            highest = data[end].highest < data[end].last ? data[end].last : data[end].highest
            name = "$(name)"
            rn = returnNemad(name)
            isnothing(rn) && continue
            rn.group ∈ [3,4] && continue
            
            rsi1 = getRsiRaw(name,60*1000)
            rsi5 = getRsiRaw(name,60*1000*5)
            rsid = getRsiRaw(name)

           

            adxd = getAdxRaw(name) 
            stc = getStochasticRaw(name) 
            adx5 = getAdxRaw(name,60 * 1000 * 5)
             

             

             
            tbl = createSmallGridTable(name,60*1000*5,Dates.today()-Dates.Day(0),data[end].yfinal)
            tdy = collect(Main.dailyIndicatorStatus[name])
            ysy = collect(Main.dailyIndicatorStatus1[name])
            ysy2 = collect(Main.dailyIndicatorStatus2[name])
                
            name = replace(name," "=>"")
            
            bName = encodeBase64(name)
            try
                @js_ overallWindow alignData3($(bName), $(bName), $(data[end].last), $(data[end].final), $(lowest) ,$(highest),$(rsid[end]),$(rsi5[end]),$(rsi1[end]) , 
                                         $(adxd[end]), $(adx5[end]), $(stc[1][end])  
                                            )
            
            catch ex
                @error ex
            end
            
            # @js_ overallWindow alignData2($(name), $(name), $(data[end].last), $(data[end].final), $(lowest) ,$(highest),$(rsid[end]),$(rsi5[end]),$(rsi1[end]),$(mac[1][end]) ,$(mac5[1][end]) ,$(mac1[1][end]) , 
            #                             $(macdcr),$(mac5cr),$(mac1cr), $(macdab),$(mac5ab), $(mac1ab),
            #                             $(atrd[end]), $(atr5[end]), $(atr1[end]), $(adxd[end]), $(adx5[end]), $(adx1[end])  
            #                                 )

            # @js_ overallWindow alignData($(name), $(name), $(data[end].last), $(data[end].final), $(lowest) ,$(highest) )
            
            @js_ overallWindow inGrid($(bName), $(encodeBase64(tbl)) )
            @js_ overallWindow drawDailyStatus($(bName),$(tdy),$(ysy),$(ysy2) )
 
            catch e
                # @info name
                # @error "$(e)" exception=(e, catch_backtrace())
            end
        else
            # if  data[end].first <=0 
            #     @info "Bad UTF-8"
            # end
            # if(data[end].first >0)
            #     nem = returnNemad("$(name)")
            #     isnothing(nem) && continue
                
            #     nem.group ∈ [3,4] && continue
            #     theId = replace(nem.shortname," "=>"")
            #     item = replace(content,"{shortnameid}"=>theId)
            #     item = replace(item,"{shortname}"=>nem.shortname)
            #     item = replace(item,"{fullName}"=>nem.fullname)
            #     item = replace(item,"{group}"=>nem.group)
            #     item = replace(item,"{category}"=>nem.category)
            #     item = replace(item,"{first}"=>"$(data[end].first)") 
            #     item = replace(item,"{yfinal}"=>"$(data[end].yfinal)") 
                
            #     coeff = 5
            #     style = "norm"
            #     if nem.group ∈ [1,2] && !isnothing(findfirst("اول",nem.fullname))
            #         coeff = 7
            #         style = "avval"
            #     elseif nem.group == 3
            #         coeff = 3
            #         style = "zard"
            #     elseif nem.group == 4
            #         coeff = 2  
            #         style = "narenji"
            #     end
            #     item = replace(item,"{bgroup}"=>style)

            #     diff = trunc(Int64, data[end].yfinal * coeff / 100)
            #     item = replace(item,"{realMin}"=>"$(data[end].yfinal-diff)") 
            #     item = replace(item,"{realMax}"=>"$(data[end].yfinal+diff)") 

                 

            #     @js_ overallWindow  appendToBody($(item))
            #     # @js_ overallWindow  appendToBody($(read(s, String)))
            #     push!(visitedNemads,name)
            # end
        end
    end
end

function addToFavorites()
    # push!(favorites,"")
end

filterIncrease  = true
function showIncreases()
    if filterIncrease &&  !isnothing(buyIncrease)
        @js_ overallWindow onlyNemads($(buyIncrease))
    end
end


initFilter()




updateDisplay = true

@async begin
    while updateDisplay 
        @async basicStats(overallWindow)
        
        # @js_ overallWindow updateNewThings()
        addOrUpdateOverall()
        onlyAddNemads()
        sleep(5)
    end
end

myBl = true
@async for i in 1:4200
    if myBl == false
        break
    end
    basicStats(overallWindow)
    onlyAddNemads()
    addOrUpdateOverall()
    sleep(3)
end


myBl=false


basicStats(overallWindow)


@async begin
     addOrUpdateOverall()        
    #  @sync onlyAddNemads() 
end

sleep(5)

 
onlyAddNemads()

addOrUpdateOverall()


updateDisplay = false



filterIncrease  = false


testt(overallWindow,16,[30,31,32,33,38,39,40])


tools(overallWindow)

function testt(win,diff,ls)
    # ls = map(a -> parse(Int64,a),ls)
        res = []
        for i in ls
            s = Set()
            if i==1
            # filter zlema short
                for n in keys(Main.boxMap)
                    if isZlemaCrossed(n,diff)
                        push!(s,n)
                    end
                end
            elseif i==2
            # filter zlema med
            for n in keys(Main.boxMap)
                if isZlemaCrossedMed(n,diff)
                    push!(s,n)
                end
            end
            elseif i==3
            # filter zlema long
            for n in keys(Main.boxMap)
                if isZlemaCrossedLong(n)
                    push!(s,n)
                end
            end
            elseif i==4
            # filter super short
            for n in keys(Main.boxMap)
                if isSuperCrossed(n)
                    push!(s,n)
                end
            end
            elseif i==5
                # filter super med
                for n in keys(Main.boxMap)
                    if isSuperMedCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==6
                # filter super long
                for n in keys(Main.boxMap)
                    if isSuperLongCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==7
                # filter chalkin crossed
                for n in keys(Main.boxMap)
                    if isChalkinCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==8
                # filter MACD crossed
                for n in keys(Main.boxMap)
                    if isMacdCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==9
                # filter Force crossed
                for n in keys(Main.boxMap)
                    if isForceCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==10
                # filter Vigor crossed
                for n in keys(Main.boxMap)
                    if isVigorCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==11
                # filter Schaff below
                for n in keys(Main.boxMap)
                    if isSchaffBelow(n)
                        push!(s,n)
                    end
                end
            elseif i==111
                # filter Schaff Up
                for n in keys(Main.boxMap)
                    if isSchaffUp(n)
                        push!(s,n)
                    end
                end
                
            elseif i==12
                for n in keys(Main.boxMap)
                    if isKnowSureCrossed(n)
                        push!(s,n)
                    end
                end
                # filter Know
            elseif i==13
                # filter DiDi
                for n in keys(Main.boxMap)
                    if isDiDiCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==14
                # filter Klinger
                for n in keys(Main.boxMap)
                    if isKlingerCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==15
                # filter Stoch below
                for n in keys(Main.boxMap)
                    if isStochasticBelow(n)
                        push!(s,n)
                    end
                end
            elseif i==16
                # filter stoch crossed
                for n in keys(Main.boxMap)
                    if isStochasticCrossed(n)
                        push!(s,n)
                    end
                end
            elseif i==17
                # filter CCI
                for n in keys(Main.boxMap)
                    if isCCIAbove(n)
                        push!(s,n)
                    end
                end
            elseif i==20 
                #filter Green Hawkeye
                for n in keys(Main.boxMap)
                    if isHawkeyeGreen(n)
                        push!(s,n)
                    end
                end
             
            elseif i==21 
                #filter Red Hawkeye
                for n in keys(Main.boxMap)
                    if isHawkeyeRed(n)
                        push!(s,n)
                    end
                end
             
            elseif i==22 
                #filter Green Crossed Hawkeye
                for n in keys(Main.boxMap)
                    if isHawkeyeCrossedGreen(n)
                        push!(s,n)
                    end
                end
             

            elseif i==23 
                #filter Red Crossed Hawkeye
                for n in keys(Main.boxMap)
                    if isHawkeyeCrossedRed(n)
                        push!(s,n)
                    end
                end
             
            elseif i==24 
                #filter Green Weis
                for n in keys(Main.boxMap)
                    if isWeisGreen(n)
                        push!(s,n)
                    end
                end
             
            elseif i==25 
                #filter Red Weis
                for n in keys(Main.boxMap)
                    if isWeisRed(n)
                        push!(s,n)
                    end
                end
             
            elseif i==26 
                #filter Green Crossed Weis
                for n in keys(Main.boxMap)
                    if isWeisCrossedGreen(n)
                        push!(s,n)
                    end
                end
             
            elseif i==27 
                #filter Red Crossed Weis
                for n in keys(Main.boxMap)
                    if isWeisCrossedRed(n)
                        push!(s,n)
                    end
                end
             
            
            elseif i==30 
                #filter Zlema 5 Up
                for n in keys(Main.boxMap)
                    if isZlemaUp5(n,diff)
                        push!(s,n)
                    end
                end
             
            
            elseif i==31 
                #filter super 5 Up
                try
                    for n in keys(Main.boxMap)
                        if isSuperUp5(n,diff)
                            push!(s,n)
                        end
                    end
                catch
                end
                
             
            
            elseif i==32 
                #filter stochastic 5 Up
                try
                    for n in keys(Main.boxMap)
                        if isStochasticUp5(n,diff)
                            push!(s,n)
                        end
                    end
                catch
                end
             
            
            elseif i==33 
                #filter vigor 5 up
                try
                    for n in keys(Main.boxMap)
                        if isVigorUp5(n,diff)
                            push!(s,n)
                        end
                    end
                catch
                end
             
            
            elseif i==34 
                #filter klinger 5 up
                try
                    for n in keys(Main.boxMap)
                        if isKlingerUp5(n,diff)
                            push!(s,n)
                        end
                    end
                catch
                end
             
            
            elseif i==35 
                #filter didi 5 up
                for n in keys(Main.boxMap)
                    if isDiDiUp5(n,diff)
                        push!(s,n)
                    end
                end
             
            
            elseif i==36 
                #filter schaff 5 up
                for n in keys(Main.boxMap)
                    if isSchaff_Up5(n,diff)
                        push!(s,n)
                    end
                end
             
            
            elseif i==37 
                #filter macd 5 up
                for n in keys(Main.boxMap)
                    if isMacdUp5(n,diff)
                        push!(s,n)
                    end
                end
             
            
            elseif i==38 
                #filter force 5 up
                try
                    for n in keys(Main.boxMap)
                        if isForceUp5(n,diff)
                            push!(s,n)
                        end
                    end
                catch
                end
             
            
            elseif i==39 
                #filter hawk 5 up
                try
                    for n in keys(Main.boxMap)
                        if isHawkeyeGreen5(n,diff)
                            push!(s,n)
                        end
                    end
                catch
                end
             
            
            elseif i==40 
                #filter weis 5 up
                try
                    for n in keys(Main.boxMap)
                        if isWeisGreen5(n,diff)
                            push!(s,n)
                        end
                    end
                catch
                end
             
            
            end
            push!(res,s)
        end

        @js_ win onlyNemads($(collect(intersect(res...))))
end