
module QuDetails
include("datafetcher.jl")
using .DataFetch
using Dates

include("Utils.jl")

export fetchQuDetails,addAlarm,monitor

const alarmDict = Dict{String,Vector{Function}}() 
const monDict = Dict{String,Bool}() 

function addAlarm(name::String,func::Function)
    
    if(!haskey(alarmDict,name))
        alarmDict[name] = Vector{Function}()
    end
    push!(alarmDict[name],func)
end

function stopMonitor(name::String)
    if haskey(monDict,name) && monDict[name] == true
        monDict[name] = false
    end 
end

function monitor(name::String)
    
    if haskey(monDict,name) && monDict[name] == true
        return
    end 
    monDict[name] = true
    @async while monDict[name]
        
        @async begin
            res = fetchQuDetails(name)
            if haskey(alarmDict,name)
                for f in alarmDict[name]
                    f(res)
                end
            end
        end 
        sleep(1)
    end
end


const nemsDic = Dict()
function fetchQuDetails(name::String)
    if !haskey(nemsDic,name)
         
        nems = returnNemad(name)
        if(isnothing(nems))
            @error "cant located the nemad $(name)"
            return nothing
        end
        nemsDic[name] = nems
    end
    str = fetchUrl("http://old.tsetmc.com/tsev2/data/instinfodata.aspx?i=$(nemsDic[name].ticker)&c=66")
    return parseQuDetails(str)
end

function parseQuDetails(str::String)
    array = split(str, ";")
    resArray = []

    farray = split(array[1], ",")
    times = farray[1]
    push!(resArray, times)
    finals = farray[4]
    push!(resArray, finals)
    firsts = farray[5]
    push!(resArray, firsts)
    yfinals = farray[6]
    push!(resArray, yfinals)
    highests = farray[7]
    push!(resArray, highests)
    lowests = farray[8]
    push!(resArray, lowests)
    numTrans = farray[9]
    push!(resArray, numTrans)
    volTrans = farray[10]
    push!(resArray, volTrans)
    priceTrans = farray[11]
    push!(resArray, priceTrans)


    date = farray[13]
    rtime = farray[14]

    # @show times

    # @show finals
    # @show firsts
    # @show yfinals
    # @show highests
    # @show lowests
    # @show numTrans
    # @show volTrans
    # @show priceTrans
    # @show date
    # @show rtime


    sarray = split(array[3], ",")
    q1 = split(sarray[1], "@")
    q2 = split(sarray[2], "@")
    q3 = split(sarray[3], "@")
    q4 = split(sarray[4], "@")
    q5 = split(sarray[5], "@")

    noBuy1 = q1[1]
    push!(resArray, noBuy1)
    volBuy1 = q1[2]
    push!(resArray, volBuy1)
    priceBuy1 = q1[3]
    push!(resArray, priceBuy1)
    priceSell1 = q1[4]
    push!(resArray, priceSell1)
    volSell1 = q1[5]
    push!(resArray, volSell1)
    noSell1 = q1[6]
    push!(resArray, noSell1)

    # @show noBuy1
    # @show volBuy1
    # @show priceBuy1
    # @show priceSell1
    # @show volSell1
    # @show noSell1


    noBuy2 = q2[1]
    push!(resArray, noBuy2)
    volBuy2 = q2[2]
    push!(resArray, volBuy2)
    priceBuy2 = q2[3]
    push!(resArray, priceBuy2)
    priceSell2 = q2[4]
    push!(resArray, priceSell2)
    volSell2 = q2[5]
    push!(resArray, volSell2)
    noSell2 = q2[6]
    push!(resArray, noSell2)

    # @show noBuy2
    # @show volBuy2
    # @show priceBuy2
    # @show priceSell2
    # @show volSell2
    # @show noSell2


    noBuy3 = q3[1]
    push!(resArray, noBuy3)
    volBuy3 = q3[2]
    push!(resArray, volBuy3)
    priceBuy3 = q3[3]
    push!(resArray, priceBuy3)
    priceSell3 = q3[4]
    push!(resArray, priceSell3)
    volSell3 = q3[5]
    push!(resArray, volSell3)
    noSell3 = q3[6]
    push!(resArray, noSell3)

    # @show noBuy3
    # @show volBuy3
    # @show priceBuy3
    # @show priceSell3
    # @show volSell3
    # @show noSell3



    noBuy4 = q4[1]
    push!(resArray, noBuy4)
    volBuy4 = q4[2]
    push!(resArray, volBuy4)
    priceBuy4 = q4[3]
    push!(resArray, priceBuy4)
    priceSell4 = q4[4]
    push!(resArray, priceSell4)
    volSell4 = q4[5]
    push!(resArray, volSell4)
    noSell4 = q4[6]
    push!(resArray, noSell4)

    # @show noBuy4
    # @show volBuy4
    # @show priceBuy4
    # @show priceSell4
    # @show volSell4
    # @show noSell4


    noBuy5 = q5[1]
    push!(resArray, noBuy5)
    volBuy5 = q5[2]
    push!(resArray, volBuy5)
    priceBuy5 = q5[3]
    push!(resArray, priceBuy5)
    priceSell5 = q5[4]
    push!(resArray, priceSell5)
    volSell5 = q5[5]
    push!(resArray, volSell5)
    noSell5 = q5[6]
    push!(resArray, noSell5)

    # @show noBuy5
    # @show volBuy5
    # @show priceBuy5
    # @show priceSell5
    # @show volSell5
    # @show noSell5


    # println(array[5])

    tarray = split(array[5], ",")
    push!(resArray, farray[3])
    if (length(tarray) > 1)
        volPersonBuy = tarray[1]
        push!(resArray, volPersonBuy)
        volOrgBuy = tarray[2]
        push!(resArray, volOrgBuy)
        volPersonSell = tarray[4]
        push!(resArray, volPersonSell)
        volOrgSell = tarray[5]
        push!(resArray, volOrgSell)
        noPersonBuy = tarray[6]
        push!(resArray, noPersonBuy)
        noOrgBuy = tarray[7]
        push!(resArray, noOrgBuy)
        noPersonSell = tarray[9]
        push!(resArray, noPersonSell)
        noOrgSell = tarray[10]
        push!(resArray, noOrgSell)

        # @show volPersonBuy
        # @show volOrgBuy
        # @show volPersonSell
        # @show volOrgSell
        # @show noPersonBuy
        # @show noOrgBuy
        # @show noPersonSell
        # @show noOrgSell

    end
    return resArray
end

end




