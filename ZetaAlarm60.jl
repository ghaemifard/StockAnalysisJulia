 
import WAV
using Dates

 
y2, fs2 = WAV.wavread("/Users/ghaemifard/sounds/timeout.wav")
 



function playSound(type)
     
     WAV.wavplay(y2, fs2)
end

const alarmSec = 55

waitSec = 0

secs = second(now())

if secs < alarmSec
    waitSec = alarmSec - secs
elseif secs > alarmSec
    waitSec = 60 - (secs - alarmSec)
else
    waitSec = 60
end

 
@async for i in 1:1000
    try
    global waitSec
    sleep(waitSec)
    waitSec = 60  
    @async playSound(1)
    catch
        println("Something bad happened at $(i) iterator")
    end 
    # println(i)
end

sleep(60*1000*1000)
 


