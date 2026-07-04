
import WAV
using Dates


y, fs = WAV.wavread("/Users/ghaemifard/Code/-WPTBEEP.WAV")
 



function playSound(type)
   WAV.wavplay(y, fs)
     
end

const alarmSec = 47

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
 


