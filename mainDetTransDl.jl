using HTTP
using TranscodingStreams, CodecZlib, Libz
using EzXML
include("datafetcher.jl")
include("DetailedTransactions.jl")
include("NemadLocator.jl")
include("HistoryTrans.jl") 
include("QuHistoryDetails.jl")
include("Utils.jl")
using .TransactionFetch
using .DataFetch
using .NemadLocator
using .StockHistory 
using Dates
using .QuHistory 
 
function loadNemadsFromFile(num=0)
    loadBourse("$(Dates.today()+Dates.Day(num))")
    loadFaraBourse("$(Dates.today()+Dates.Day(num))")
    loadZardBourse("$(Dates.today()+Dates.Day(num))")
    loadNarenjiBourse("$(Dates.today()+Dates.Day(num))")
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
     
    for n in allNemads()[2:end]
            @info n.shortname
            saveDetailedTrans(n.shortname,n.ticker)
        
    end 
    # foreach(f->wait(f),list)
end

function saveHistory()
    tasks = []
    loadNemadsFromFile()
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

function saveQuHistory2(diffDate::Int64,dte="")
    loadNemadsFromFile(diffDate)
    
    dt = dte
    if(length(dt)==0)
        dt = replace("$(Dates.today()+Dates.Day(diffDate))","-"=>"")
    end
    nems = allNemads() 

    for i in 1:3:length(nems)
    # for i in 105:3:133
    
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

# saveQuHistory2(0)



# loadNemadsFromFile(0)
# foreach(n-> fetchAndSaveHistoryOfNemads(n.ticker,n.shortname),getAllNemads())



# fetchNemads()
# saveNemads() 
# saveTransOfNemads()


# saveQuHistory2(0) 
 
# loadNemadsFromFile(0)

# foreach(n-> fetchAndSaveHistoryOfNemads(n.ticker,n.shortname),getAllNemads())



 
 