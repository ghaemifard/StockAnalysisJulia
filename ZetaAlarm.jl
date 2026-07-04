
open("/Users/ghaemifard/Code/julia/test0/pid.txt","w") do file
    write(file,"$(getpid())\n");
end

import WAV
using Dates


y, fs = WAV.wavread("/Users/ghaemifard/Code/-WPTBEEP.WAV")
y2, fs2 = WAV.wavread("/Users/ghaemifard/Code/mixkit-street-public-alarm-997.wav")
 



function playSound(type)
    @async WAV.wavplay(y, fs)
    sleep(8) 
    
    @async WAV.wavplay(y2, fs2)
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
 


