using  Sockets

#myip = ip"192.168.1.168"
function parseIncoming(str::String)
    println("reading data: $(str)")
    if str == ":c:"
        run(`osascript /Users/ghaemifard/Documents/closeTrades.scpt`)
    elseif str == ":b:"
        run(`osascript /Users/ghaemifard/Documents/buyGold.scpt`)
    elseif str == ":s:"
        run(`osascript /Users/ghaemifard/Documents/sellGold.scpt`)
    elseif str == ":l:"
        run(`osascript /Users/ghaemifard/Documents/setStopLoss.scpt`)
    
    end
end

 begin
    server = Sockets.listen(IPv4(0),4321)
    @async while true
        sock = Sockets.accept(server)
         @async while isopen(sock)
            str = readline(sock)
            if isnothing(str) || isempty(str)
                close(sock)
                break
            end
            parseIncoming(str)
            
        end

    end 
end

sleep(1000000000)

