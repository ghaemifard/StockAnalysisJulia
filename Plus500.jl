using HTTP
using Sockets 
using Dates

clients = Set{TCPSocket}()


function handle_client(client)
    global clients
    @async begin
        try
            while true
                data = readline(client) 
                if data == "1"
                    write(client, "2\n") 
                else
                    close(client) 
                    delete!(clients, client)
                    break 
                end
            end
        catch e
            println("Client disconnected: ", e)
        finally
            close(client) 
            delete!(clients, client) 
        end
    end
end

function alert_clients()
    global clients
        for client in clients
            try 
                write(client, "Alert\n") 
            catch e
                println("Error sending alert: ", e)
                close(client) 
                delete!(clients, client) 
            end
        end
     
end

function start_server(port)
    global clients
    server = listen(IPv4(0),port) 
    while true
        client = accept(server) 
        push!(clients, client) 
        @async handle_client(client) 
    end
end



function fetchG()
    url = "https://www.plus500.com/en-de/instruments/xau"
    try
        response = HTTP.get(url)
    
    html_content = String(response.body)
    
    a1 = findfirst("const instrumentData",html_content)
    a2 = findfirst("function loadInstrumentVueScriptDependencies()",html_content)
    
    script = html_content[a1.stop+1:a2.start-1]
    price = match(r"buyPrice:\s*'(\d+\.\d+)'", script).captures[1]
    
    return "$(price)"
    catch
        return "-1"
    end
     
end

upPrice = -1
downPrice =  -1


# upPrice = parse(Float64,ARGS[1])
# downPrice =  parse(Float64,ARGS[2])

ht = """
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Test</title>
</head>
<body>
  <form action="/" method="post">
    <label for="float1">Up:</label>
    <input type="text" id="float1" name="float1"   value="upp" required>
    <br>
    <label for="float2">down:</label>
    <input type="text" id="float2" name="float2"   value="downp" required>
    <br> 
    <button type="submit">Send Data</button>
  </form>
</body>
</html>
"""

function sendMessage()
    @async alert_clients()
    # run(`/root/noti.sh`)
end

function theOper(req::HTTP.Stream) 
    global  upPrice,downPrice

    payload =  String(readavailable(req))
    pairs = split.(split(payload, "&"), Ref("=")) 
    params = Dict(name => HTTP.URIs.unescapeuri(value) for (name, value) in pairs)
    float1 = parse(Float64, params["float1"])
    float2 = parse(Float64, params["float2"])

    if (upPrice <=0 && downPrice<=0)
        upPrice = float1
        downPrice = float2
        @async startFetching() 
    else
        upPrice = float1
        downPrice = float2 
    end
    
    
    # h1= replace(ht,"upp"=>"$(upPrice)")
    # h1 = replace(h1,"downp"=>"$(downPrice)");
    return "Ok"
end

function theMain(req::HTTP.Request)
    global  upPrice,downPrice
    h1= replace(ht,"upp"=>"$(upPrice)")
    h1 = replace(h1,"downp"=>"$(downPrice)");
    return h1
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
 
 
function startFetching()
    global  upPrice,downPrice  
    while true
        if upPrice<=0 && downPrice <=0 
            break
        end
        price = parse(Float64,fetchG())
        if price <=0
            sleep(2)
            continue
        end
        if upPrice>0 && price >= upPrice
            sendMessage()
            upPrice = -1
            downPrice = -1 
            break
        end
        if downPrice >0 && price <= downPrice
            sendMessage() 
            upPrice = -1
            downPrice = -1
            break
        end
        sleep(10)
    end
end





@async start_server(8080)

const router = HTTP.Router()
 
HTTP.register!(router,   "/", stream_handler)


HTTP.serve(router, "0.0.0.0", 80; stream=true)
 


