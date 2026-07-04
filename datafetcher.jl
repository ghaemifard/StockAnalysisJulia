module  DataFetch
using HTTP
using TranscodingStreams, CodecZlib, Libz
using EzXML

export  fetchUrl

agents = Vector{String}() 

function fetchUrl(url::String,agent::Bool=false)
    resp = nothing
    if length(agents) == 0
        ags = readlines("$(homedir())/Code/tsetmc/agents.txt")
        for line in ags
            push!(agents,line)
        end
    end 
    try
        if(!agent)
            resp = HTTP.get(url;headers = ["Accept-Encoding" => "gzip, deflate"])
        else 
            resp = HTTP.get(url;headers = ["Accept-Encoding" => "gzip, deflate","User-Agent" => agents[rand(1:length(agents))]])
        end
    catch ex
        @error ex
        @warn "Recalling fetchUrl with $url"
        return fetchUrl(url,agent)
    end
    # resp = HTTP.get(url;headers = ["Accept-Encoding" => "gzip, deflate"])
    if resp.status == 200
         
        d = Dict(resp.headers)
         
        if haskey(d,"Content-Encoding")
            val = d["Content-Encoding"]
            if(length(resp.body)<10)
                println("Bad Url: $url")
                return
            end
            return String(resp.body)
            # if !isnothing(findfirst("gzip",val))
            #     return String(transcode(GzipDecompressor, resp.body))
            # else
            #     return resp.body
            # end
        else
            println("Not Having Content-Encoding in $(url)")
            try
                return String(transcode(GzipDecompressor, resp.body))
            catch e
                println(e)
                return String(resp.body)
            end
        end
    else
        println("Not 200 $(url)")
    end
    nothing
end
 
end





