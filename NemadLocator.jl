module NemadLocator
include("datafetcher.jl")
using .DataFetch
using EzXML
using Dates
export loadBourse,loadFaraBourse,loadZardBourse,loadNarenjiBourse
export saveBourse,saveFaraBourse,saveNarenji,saveZard
export getBourseList , getFaraBourseList, getZardList, getNarenjiList, Nemad, getAllNemads
const bourseUrl = "http://old.tsetmc.com/Loader.aspx?Partree=151317&Type=MostVisited&Flow=1"
const faraBourseUrl = "http://old.tsetmc.com/Loader.aspx?Partree=151317&Type=MostVisited&Flow=2"
const zardUrl = "http://old.tsetmc.com/Loader.aspx?Partree=151317&Type=MostVisited&Flow=27"
const narenjiUrl = "http://old.tsetmc.com/Loader.aspx?Partree=151317&Type=MostVisited&Flow=28"
const savePath = "$(homedir())/Code/tsetmc"
mutable struct Nemad
    ticker::String
    shortname::String
    fullname::String
    isin::String
    category::String
    group::Int64
    Nemad(t,shn,full,isn,cat) = new(t,shn,full,isn,cat,1)
end

const BourseNemad = Vector{Nemad}()
const FaraBourseNemad = Vector{Nemad}()
const ZardNemad = Vector{Nemad}()
const NarenjiNemad = Vector{Nemad}()

function retriveNemads(url::String,list::Vector{Nemad})
    body = fetchUrl(url)
    html = parsehtml(body) 
    as = findall("//*[@id=\"PureData\"]/div/div[2]/table/tbody/tr/td[1]/a",html)
    empty!(list)
    tasks = Vector{Task}()
    for a in as
        href = a["href"]
        range = findlast("=",href) 
        # isnothing(range) && continue
        ticker = href[range.start+1:end]
        sname = nodecontent(a)
        nem = Nemad(ticker,sname,"","","")
        push!(list,nem)
        completeOfNemad(nem)
        # task = Task(()->completeOfNemad(nem))
        # push!(tasks,task)
        # schedule(task)
    end 
    # for t in tasks
    #     wait(t)
    # end
    printNemad(list)
end

function getBourseList()
    retriveNemads(bourseUrl,BourseNemad)
end

function getFaraBourseList()
    retriveNemads(faraBourseUrl,FaraBourseNemad)
    
end

function getZardList()
    retriveNemads(zardUrl,ZardNemad)
end
function getNarenjiList()
    retriveNemads(narenjiUrl,NarenjiNemad)
end

function getValue(key::String,data::String)
    realKey = "$(key)='"
    range = findfirst("$(key)='",data) 
    start = range.start+length(realKey)  
    range = findfirst("'",data[start:end]) 
    stop = range.stop + start - 1
    return replace(data[start:stop],"'"=>"")

end
function completeOfNemad(nemad::Nemad)
    body = fetchUrl("http://old.tsetmc.com/Loader.aspx?ParTree=151311&i=$(nemad.ticker)")
    try
        nemad.isin = getValue("InstrumentID",body)
        nemad.fullname = getValue("Title",body)
        nemad.category = getValue("LSecVal",body)  
    catch
        @warn "cant complete nemad: $(nemad)"
    end
     
end

function printNemad(list::Vector{Nemad})
    for n in list
        # println("$(n.shortname) , $(n.ticker) , $(n.fullname) , $(n.isin) , $(n.category)")
        println(toString(n))
    end
end

function getAllNemads()
    list = Vector{Nemad}()
    foreach(a->push!(list,a),BourseNemad)
    foreach(a->push!(list,a),FaraBourseNemad)
    foreach(a->push!(list,a),ZardNemad)
    foreach(a->push!(list,a),NarenjiNemad)
    return list
end

function toString(n::Nemad)
    return "$(n.shortname),$(n.fullname),$(n.ticker),$(n.isin),$(n.category)"
end


function saveBourse()
    
    saveNemads("$(savePath)/$(Dates.today())/bourse.csv",BourseNemad)
end
function saveFaraBourse()
    saveNemads("$(savePath)/$(Dates.today())/farabourse.csv",FaraBourseNemad)
end
function saveZard()
    saveNemads("$(savePath)/$(Dates.today())/zardbourse.csv",ZardNemad)
end
function saveNarenji()
    saveNemads("$(savePath)/$(Dates.today())/narenjibourse.csv",NarenjiNemad)
end

function saveNemads(path::String,list::Vector{Nemad}) 
    mkpath(dirname(path))
    open(path,"w") do fout
        write(fout,"shortname,fullname,ticker,isin,category\n")
        for n in list
            write(fout,"$(toString(n))\n")
        end
    end
end

function parseNemad(str::String,grp::Int64)
    vec = split(str,",")
    n = Nemad(vec[3],vec[1],vec[2],vec[4],vec[5])
    n.group = grp
    return n
end

function loadBourse(date::String)
    path = "$(savePath)/$(date)/bourse.csv"
    loadCsv(path,BourseNemad,1)
end
function loadFaraBourse(date::String)
    path = "$(savePath)/$(date)/farabourse.csv"
    loadCsv(path,FaraBourseNemad,2)
end
function loadZardBourse(date::String)
    path = "$(savePath)/$(date)/zardbourse.csv"
    loadCsv(path,ZardNemad,3)
end
function loadNarenjiBourse(date::String)
    path = "$(savePath)/$(date)/narenjibourse.csv"
    loadCsv(path,NarenjiNemad,4)
end

function loadCsv(path::String,list::Vector{Nemad}, grp::Int64)
    
    empty!(list)

    lines = readlines(path)
    if(length(lines)>1)
        for line in lines[2:end]
            push!(list,parseNemad(line,grp))
        end
    end

    # printNemad(BourseNemad)

end


end