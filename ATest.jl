using HTTP
using URIs
using Sockets  

mainhyml = """
<html>
    <body style="background-color: rgb(216, 210, 210);">
        <form method="post" action="/" style="width: 300px;margin-left: auto;margin-right: auto;margin-top: 30px;">
            <h3>
                <span>a111</span> <span>o111</span> <span>a222</span> <span>=</span>
                <span> <input style="border: 1px solid blue;border-radius: 4px;height: 30px;;" type="number" name="result" /> </span>
                <input type="hidden" name="test" value="r111" />
            </h3>
            <div style="text-align: center;">
                <button style="    background-color: green;
                color: white; 
                font-family: cursive;
                font-size: x-large;
                padding: 3px;
                cursor: pointer;
                width: 87px;
                border-radius: 18px;" type="submit"   >Send</button>
            </div>
        </form>
    </body>
</html>
"""
dataList = Set()





function theMain(req::HTTP.Request)
    a1 = rand(20:30)
    a2 = rand(4:18)
    a3 = rand(1:10)
    h1 = 0
    op = "+"
    if a3 % 2 ==0
        h1 = (a1+a2)*-33
        op = "+"
    else
        h1 = (a1-a2)*-33
        op = "-"
    end
    body = replace(mainhyml,"a111"=>"$(a1)")
    body = replace(body,"a222"=>"$(a2)")
    body = replace(body,"o111"=>op)
    body = replace(body,"r111"=>"$(h1)")
    

    return body
end
function theOper(req::HTTP.Stream) 
    payload =  String(readavailable(req))
    pairs = split.(split(payload, "&"), Ref("=")) 
    params = Dict(name => HTTP.URIs.unescapeuri(value) for (name, value) in pairs)
    res = parse(Int64, params["result"])
    test = parse(Int64, params["test"])
    # @info "test is $(test)"
    if res * -33 == test

        ip = HTTP.header(req.message,"X-FORWARDED-FOR")
        if isnothing(ip) || isempty(ip)
            host, port = Sockets.getpeername(req)
            ip = "$(host)"
        end
         if !isnothing(ip) && !isempty(ip) 
            runCommand(ip)
            return "Successful"

         else
            return "Invalid Address"
         end
    else
        return "Wrong"
    end
    
end
 
function stream_handler(http::HTTP.Stream)
    host, port = Sockets.getpeername(http)
    # println("Request from $host:$port")
    # @info http.message
    HTTP.setheader(http, "Content-Type" => "text/html")
    HTTP.setheader(http, "Cache-Control" => "no-cache")
    HTTP.setstatus(http,200)
    HTTP.startwrite(http)
    if HTTP.method(http.message) == "GET"
        
        write(http,theMain(http.message))
    else 
        write(http, theOper(http)) 
    end
    HTTP.closeread(http)
    HTTP.closewrite(http)
    return nothing
 
end
function runCommand(cm)
    cm = "$(cm)"
    if cm ∉ dataList
        push!(dataList,cm)
        # run(`iptables -t nat -I PREROUTING -p tcp -s $cm --dport 8080 -j DNAT --to-destination 148.251.157.99:443`)
	    # run(`iptables -t nat -I PREROUTING -p udp -s $cm --dport 8080 -j DNAT --to-destination 148.251.157.99:443`)
        comm = "nft 'insert rule nat prerouting ip saddr $(cm) ip daddr 193.151.139.166 tcp dport { 3306 } dnat 148.251.157.99:3306'"
        run(`bash -c $comm`)
         
    end

end

const router = HTTP.Router()
 
HTTP.register!(router,   "/", stream_handler)


HTTP.serve(router, "0.0.0.0", 8070; stream=true)
 
