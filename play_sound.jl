using TimerOutputs
using Dates
using HTTP
using  Sockets

function play_sound(filename)
    run(`afplay $(filename)`);
end

function schedule_sounds()
    

    while true

        now = Dates.now() 
        second = Dates.second(now)
        mintu = Dates.minute(now);
        try
        if second == 47
            
                play_sound("/Users/ghaemifard/Code/-WPTBEEP.WAV")
           
        elseif second == 58
            
                # play_sound("/Users/ghaemifard/sounds/timeout.wav")
                play_sound("/Users/ghaemifard/sounds/Polaris.wav")
        elseif second == 1+1+1 && ((mintu+1) % 5) ==0
                play_sound("/Users/ghaemifard/sounds/naughty.wav")
        end
        catch
        end

        # Wait 1 second before checking the time again
        sleep(1)
    end
end

function handle_request(request::HTTP.Request)
    # Replace this with your desired command
    @async play_sound("/Users/ghaemifard/sounds/happy.wav")

    # Respond with a simple string
    return HTTP.Response(200, "a")
end

function start_server()
    # Start the HTTP server
    HTTP.serve(handle_request, IPv4(0), 5432)
end
@async start_server()
schedule_sounds()

