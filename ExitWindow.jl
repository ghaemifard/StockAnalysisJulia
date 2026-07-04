using Blink
include("Utils.jl")

exit_nem_content = """
<div class="row" style="border: 2px solid lime; border-radius: 5px;width: 60%;">
                <p class="text-center theTitle"> <span> <input name="nemad" value="nnnn" type="radio" /></span>  <span onclick="checkCurrentRadio(this.parentElement)" >nnnn</span> </p>
                rrrr 
</div>
"""

exit_record_content = """
<div class="theItem" onclick="checkCurrentRadio(this)">
                    <p style="float: left;"> <input name="nemad" value="nnnn__iiii" type="radio" /> </p>
                    tttt
                    <p style="clear: both;"></p>
</div>
"""

exit_type_content = """ 
<p style="float: left;padding-left:20px ;"> vvvv </p>
"""

exit_window = nothing

function onExitReload(win,isinList)
    html = ""

    for isin in isinList
        nem = returnNemadByIsin(isin)
        isnothing(nem) && continue
        eRecs = filterExitRecord(isin)
        if length(eRecs) > 0
            res1 = ""
            for (i,val) in eRecs
                ls1 = join(map(z->replace(exit_type_content,"vvvv"=>"$(z)"), val.type ) ," ")
                ls1 *= replace(exit_type_content,"vvvv"=>"$(val.period)")

                x = replace(exit_record_content,"tttt"=>ls1)
                x = replace(x,"nnnn"=>nem.shortname)
                x = replace(x,"iiii"=>"$(i)")
                res1 *= x
            end
            h1 = replace(exit_nem_content,"nnnn"=>nem.shortname )
            h1 = replace(h1,"rrrr"=>res1)
            html *= h1
        else
            h1 = replace(exit_nem_content,"nnnn"=>nem.shortname )
            h1 = replace(h1,"rrrr"=>"")
            html *= h1
        end

    end

    @js_ win onReload($(html))
end

function exitWindowHandlers(win)
    handle(win,"reloadExits") do name
        # @info "reloadExits"
        onExitReload(win,keys(RunningUI.Mofid.portfolio))
    end
    handle(win,"expired") do name
        # @info "reloadExits"
        onExitReload(win, collect( expiredExitList(keys(RunningUI.Mofid.portfolio))) )
    end
    handle(win,"addExitItem") do (name,period,list)
        # @info "addExitItem"
        name = "$(name)"
        period =  ExitPeriod(parse(Int64,"$(period)"))
        ls = map(i-> ExitType(parse(Int64,i)), list )
        ind = findfirst("__",name)
        if !isnothing(ind)
            name = name[1:ind.start-1]
        end
        nem = returnNemad(name)
        isnothing(nem) && return
        addExitRecord(nem.isin,ls,period)
        onExitReload(win,keys(RunningUI.Mofid.portfolio))
    end
    handle(win,"devs") do (name...)
        tools(win)
    end
    handle(win,"removeExitItem") do (name)
        
        name =  "$(name)"  

        ind = findfirst("__",name)
        if !isnothing(ind)
            index = parse( Int64, name[ind.stop+1:end] )
            deleteExitRecord(index)
        else
            removeExitRecords(name)
        end
         

        onExitReload(win,keys(RunningUI.Mofid.portfolio))
    end
end

function loadExitWindowFiles(w)
    loadjs!(w,"https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js")
    loadjs!(w,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/js/bootstrap.min.js")
    loadcss!(w,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/css/bootstrap.min.css") 
    body!(w,read("exit.html",String))
end

function initExitFilter()
    global exit_window
    d= Dict()
    d["fullscreen"] = true
    exit_window = Window(d) 
    
    # html = replace(theHtml,"xxx"=>content)
    loadExitWindowFiles(exit_window)
    exitWindowHandlers(exit_window) 

end

initExitFilter()


 

