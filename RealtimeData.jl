import Sockets
using Main.DataFrames
using Dates
include("Utils.jl")

monitorFuncs = Vector{Function}()
function addMonitor(func::Function)
    push!(monitorFuncs,func)
    runContinously()
end
dataDic = Dict()
javaGetTime = nothing
jplayTime = nothing

function myParseInt(str,default=0)
     
    try
        return parse(Int64,"$(str)")
    catch
    end
    return default
end
function parseRaw( arr...)
    res = nothing
    try
        tm = Time(Dates.now())
        tEnd = replace("$(arr[end])","NaN" => "0")
        tEnd1 = replace("$(arr[end-1])","NaN" => "0")
        qu3 = split( tEnd,"-")
        qu2 = split( tEnd1,"-")
        
        res = (;last=myParseInt(arr[2]),  
        final = myParseInt(arr[3]),
        yfinal =   myParseInt(arr[4]),
        first = myParseInt(arr[5]),
        numTrans = myParseInt(arr[6]),
        volume = myParseInt(arr[7]),
        value = myParseInt(arr[8]),
        lowest = myParseInt(arr[9]),
        highest = myParseInt(arr[10]),
        numBuy1 = myParseInt(arr[11]),
        volBuy1 = myParseInt(arr[12]),
        priceBuy1 = myParseInt(arr[13]),
        priceSell1 = myParseInt(arr[14]),
        volSell1 = myParseInt(arr[15]),
        numSell1 = myParseInt(arr[16]),

        numSell2 = myParseInt(qu2[1]),
        volSell2 = myParseInt(qu2[2]),
        priceSell2 = myParseInt(qu2[3]),
        priceBuy2 = myParseInt(qu2[4]),
        volBuy2 = myParseInt(qu2[5]),
        numBuy2 = myParseInt(qu2[6]),

        numSell3 = myParseInt(qu3[1]),
        volSell3 = myParseInt(qu3[2]),
        priceSell3 = myParseInt(qu3[3]),
        priceBuy3 = myParseInt(qu3[4]),
        volBuy3 = myParseInt(qu3[5]),
        numBuy3 = myParseInt(qu3[6]),
        
        
        time = tm 
        )
    
    catch
    end
    return res
    
end


function recData()
    @async begin
        server = Sockets.listen(2000)
        sock = Sockets.accept(server)
        @async while isopen(sock)
            str = readline(sock,keep=true)
            # println(str)
            # @info str 
            length(str)<31 && continue
            str = replace(str,","=>"" )
            str = replace(str,"\n"=>"" )
            str = replace(str,"\\n"=>"" )
            # str = replace(str,"Infinity"=>"0")
            # str = replace(str,"-"=>"0")

            arr =   filter(s -> length(s) != 0,split(str,">>")) 
            # @info arr
            length(arr)<11 && continue
            if(!haskey(dataDic,arr[1]))
                
                res = parseRaw(arr...)
                if !isnothing(res)
                    dataDic[arr[1]] = []
                    push!(dataDic[arr[1]],res)
                else
                    @warn "cant parse $(arr[1])"
                    @warn arr
                end
                 
                continue
            end
            # @warn "exist"
            res = parseRaw(arr...)
            if isnothing(res) 
                continue
            end
            # @warn res
            prev = dataDic[arr[1]][end]
            bl = false
            for i in 1:length(res)-1
                if prev[i] != res[i]
                    bl = true
                    break
                end
            end
            
            bl && begin
                push!(dataDic[arr[1]],res)
                # Main.javaGetTime = Dates.now() 
            end
             
        end
    end
end

jTimeCheck = false
jTimeMap=Dict() 

function checkDataTime()
    jTimeCheck = true
    @async begin
        while jTimeCheck
             
            sleep(10)
            @async begin
                if length(jTimeMap) == 0
                     
                    for (name,data) in dataDic
                        jTimeMap[name] = length(data)
                    end
                else
                    internetCheck = true
                     
                    for (name,data) in dataDic 
                        if haskey(jTimeMap,name)
                            if length(data) != jTimeMap[name]
                                 
                                internetCheck = false
                            end
                        else
                             
                            internetCheck = false
                        end 
                        jTimeMap[name] = length(data)
                    end

                    if internetCheck
                         
                        @async playSound()
                        sleep(1)
                        @async playSound()
                    end

                end
            end
        end
    end
end

function runnn(ar::Vector{Bool})
    @async while ar[1]
        @async for (name,data) in dataDic
            @async for f in monitorFuncs
                try
                    f(name,data)
                catch
                end
                
            end
        end
        sleep(1)
    end
end
temp = nothing
function runContinously()
    global temp
    if !isnothing(temp)
        temp[1] = false
    end
    temp = Vector{Bool}()
    push!(temp,true)
    runnn(temp)

    
end




 