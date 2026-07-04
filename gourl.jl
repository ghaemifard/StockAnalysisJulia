using MD5
using Base64
using HTTP
using TranscodingStreams, CodecZlib, Libz
function md5Me(str)
    bytes2hex(md5(str))
end

function base64enc(str)
    io = IOBuffer()
    bs=Base64EncodePipe(io)
    write(bs,str)
    close(bs)
    String(take!(io))
end

boxId="67082"
pubk = "67082AADQBpWDogecoin77DOGEPUBueiL2rJR3cN3BOaQ2iv0Z"
privk = "67082AADQBpWDogecoin77DOGEPRV21EAAT1AM7MupcTv8kNYm" 
coinName="Dogecoin"
lang = "en" 
amount = 0
amountUsd = 1.2
width = 500
height = 250
iframe = "iFrameId"
# period = "NOEXPIRY"
period = "1 HOUR"
userFormat = "MANUAL" 
# myip = "82.11.94.121"
myip = "0.0.0.0"
theJson = 1
userId = "demo" 
orderId = "product125" 
ver= ""
webDev = ""
function generateHash(js,withbar=true)
    hashStr = ""
    if js
        hashStr *= "$(boxId)|"
        hashStr *= "$(coinName)|"
        hashStr *= "$(pubk)|"
        hashStr *= "$(privk)|"
        hashStr *= "$(webDev)|"
        hashStr *= "$(amount)|"
        hashStr *= "$(amountUsd)|"
        hashStr *= "$(period)|"
        hashStr *= "$(lang)|"
        hashStr *= "$(orderId)|"
        hashStr *= "$(userId)|"
        hashStr *= "$(userFormat)|"
        hashStr *= "$(ver)|"
        hashStr *= "$(myip)"
    else
        hashStr *= "$(boxId)|"
        hashStr *= "$(coinName)|"
        hashStr *= "$(pubk)|"
        hashStr *= "$(privk)|"
        hashStr *= "$(webDev)|"
        hashStr *= "$(amount)|"
        hashStr *= "$(amountUsd)|"
        hashStr *= "$(period)|"
        hashStr *= "$(lang)|"
        hashStr *= "$(orderId)|"
        hashStr *= "$(userId)|"
        hashStr *= "$(userFormat)|"
        hashStr *= "$(ver)|"
        hashStr *= "$(iframe)|"
        hashStr *= "$(width)|"
        hashStr *= "$(height)"
    end
    if !withbar
        hashStr = replace(hashStr,"|"=>"")
    end
    @info hashStr
    return md5Me(hashStr)
    
end

function generateUrl(;json=true,withbar=true,baseUrl="https://coins.gourl.io")
    hsh = generateHash(json,withbar)
    data = (;
    b=boxId,
    c = coinName,
    p = pubk,
    a = amount,
    au = amountUsd,
    pe = replace(period," "=>"_"),
    l = lang,
    o = orderId,
    u = userId,
    us = userFormat,
    j = 1,
    d = base64enc(myip),
    t = base64enc(ver),
    h = hsh,
    z = rand(1:1000000)
    )
    url  = baseUrl
    for (k,v) in pairs(data)
     url *= "/$(k)/$(v)"
    end
    @info url
     
    url
end

# function fetchUrl(url::String)
#     resp = nothing
    
#     try 
#         # resp = HTTP.get(url;headers = ["Accept-Encoding" => "gzip, deflate"])
#         resp = HTTP.get(url)
         
#     catch ex
#         @error ex
#         @warn "Recalling fetchUrl with $url" 
#     end
#     # resp = HTTP.get(url;headers = ["Accept-Encoding" => "gzip, deflate"])
#     if resp.status == 200
         
#          return resp.body
#     else
#         println("Not 200 $(url)")
#     end
#     nothing
# end

 
generateUrl(;withbar=true,json=true)
# @info join( map( a->Char(a), fetchUrl( ) ) )

 
 
join(map(a-> Char(a), fetchUrl("http://cdn.tsetmc.com/api/BestLimits/35331248532537562/20230214")))

