

function isZlemaCrossed(name,pevDays = 0)
    zlema = getZlemaRaw(name)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].daily.bars[end - pevDays]
    prevBar = boxMap[name].daily.bars[end-1 - pevDays]
    if  zlema[end-pevDays] < bar.close && zlema[end-pevDays-1] > prevBar.close   && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  )
        return true
    end
    return false
end


function isZlemaUp(name,pevDays = 0)
    zlema = getZlemaRaw(name)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].daily.bars[end - pevDays] 
    if  zlema[end-pevDays] < bar.close 
        return true
    end
    return false
end



function isZlemaCrossedDown(name,pevDays = 0)
    zlema = getZlemaRaw(name)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].daily.bars[end - pevDays]
    prevBar = boxMap[name].daily.bars[end-1 - pevDays]
    if  zlema[end-pevDays] > bar.close && zlema[end-pevDays-1] < prevBar.close   
        return true
    end
    return false
end



function isZlemaCrossed5(name,pevDays = 0)
    zlema = getZlemaRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays]
    prevBar = boxMap[name].fiveMin.bars[end-1 - pevDays]
    if  zlema[end-pevDays] < bar.close && zlema[end-pevDays-1] > prevBar.close   && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  )
        return true
    end
    return false
end

function isZlemaCrossedDown5(name,pevDays = 0)
    zlema = getZlemaRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays]
    prevBar = boxMap[name].fiveMin.bars[end-1 - pevDays]
    if  zlema[end-pevDays] > bar.close && zlema[end-pevDays-1] < prevBar.close 
        return true
    end
    return false
end
function isZlemaUp5(name,pevDays = 0)
    zlema = getZlemaRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays] 
    if  zlema[end-pevDays] <= bar.close  
        return true
    end
    return false
end
function isZlemaDown5(name,pevDays = 0)
    zlema = getZlemaRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays] 
    if  zlema[end-pevDays] >= bar.close  
        return true
    end
    return false
end


 

function isZlemaCrossedMed(name,pevDays = 0)
    zlema = getZlemaMedRaw(name)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].daily.bars[end - pevDays]
    prevBar = boxMap[name].daily.bars[end-1 - pevDays]
    if  zlema[end-pevDays] < bar.close && zlema[end-pevDays-1] > prevBar.close   && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  )
        return true
    end
    return false
end

function isZlemaCrossedMedDown(name,pevDays = 0)
    zlema = getZlemaMedRaw(name)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].daily.bars[end - pevDays]
    prevBar = boxMap[name].daily.bars[end-1 - pevDays]
    if  zlema[end-pevDays] > bar.close && zlema[end-pevDays-1] < prevBar.close 
        return true
    end
    return false
end



function isZlemaCrossedMed5(name,pevDays = 0)
    zlema = getZlemaMedRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays]
    prevBar = boxMap[name].fiveMin.bars[end-1 - pevDays]
    if  zlema[end-pevDays] < bar.close && zlema[end-pevDays-1] > prevBar.close   && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  )
        return true
    end
    return false
end

function isZlemaCrossedMedDown5(name,pevDays = 0)
    zlema = getZlemaMedRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays]
    prevBar = boxMap[name].fiveMin.bars[end-1 - pevDays]
    if  zlema[end-pevDays] > bar.close && zlema[end-pevDays-1] < prevBar.close  
        return true
    end
    return false
end

function isZlemaMedDown5(name,pevDays = 0)
    zlema = getZlemaMedRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays] 
    if  zlema[end-pevDays] > bar.close  
        return true
    end
    return false
end

function isZlemaMedUp5(name,pevDays = 0)
    zlema = getZlemaMedRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays] 
    if  zlema[end-pevDays] < bar.close  
        return true
    end
    return false
end



function isZlemaCrossedLong(name,pevDays = 0)
    zlema = getZlemaLongRaw(name)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].daily.bars[end - pevDays]
    prevBar = boxMap[name].daily.bars[end-1 - pevDays]
    if  zlema[end-pevDays] < bar.close && zlema[end-pevDays-1] > prevBar.close   && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  )
        return true
    end
    return false
end


function isZlemaCrossedLongDown(name,pevDays = 0)
    zlema = getZlemaLongRaw(name)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].daily.bars[end - pevDays]
    prevBar = boxMap[name].daily.bars[end-1 - pevDays]
    if  zlema[end-pevDays] > bar.close && zlema[end-pevDays-1] < prevBar.close  
        return true
    end
    return false
end



function isZlemaCrossedLong5(name,pevDays = 0)
    zlema = getZlemaLongRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays]
    prevBar = boxMap[name].fiveMin.bars[end-1 - pevDays]
    if  zlema[end-pevDays] < bar.close && zlema[end-pevDays-1] > prevBar.close   && ((bar.close + bar.high + bar.low) / 3 > (prevBar.close + prevBar.high + prevBar.low) / 3  )
        return true
    end
    return false
end


function isZlemaCrossedLongDown5(name,pevDays = 0)
    zlema = getZlemaLongRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays]
    prevBar = boxMap[name].fiveMin.bars[end-1 - pevDays]
    if  zlema[end-pevDays] > bar.close && zlema[end-pevDays-1] < prevBar.close   
        return true
    end
    return false
end

function isZlemaLongDown5(name,pevDays = 0)
    zlema = getZlemaLongRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays] 
    if  zlema[end-pevDays] > bar.close    
        return true
    end
    return false
end

function isZlemaLongUp5(name,pevDays = 0)
    zlema = getZlemaLongRaw(name,60*1000*5)
    isnothing(zlema) && return false
    length(zlema) - pevDays <14 && return false 
    bar = boxMap[name].fiveMin.bars[end - pevDays] 
    if  zlema[end-pevDays] < bar.close    
        return true
    end
    return false
end


function isSuperCrossed(name,pevDays = 0)
    super = getSuperTrendRaw(name)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==0 && (super[2])[end-pevDays] ==1
        return true
    end
    return false
end

function isSuperCrossedDown(name,pevDays = 0)
    super = getSuperTrendRaw(name)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]== 1 && (super[2])[end-pevDays] == 0
        return true
    end
    return false
end


function isSuperCrossed5(name,pevDays = 0)
    super = getSuperTrendRaw(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==0 && (super[2])[end-pevDays] ==1
        return true
    end
    return false
end

function isSuperCrossedDown5(name,pevDays = 0)
    super = getSuperTrendRaw(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==1 && (super[2])[end-pevDays] ==0
        return true
    end
    return false
end


function isSuperDown5(name,pevDays = 0)
    super = getSuperTrendRaw(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if   (super[2])[end-pevDays] ==0
        return true
    end
    return false
end


function isSuperUp5(name,pevDays = 0)
    super = getSuperTrendRaw(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if   (super[2])[end-pevDays] == 1
        return true
    end
    return false
end





function isSuperMedCrossed(name,pevDays = 0)
    super = getSuperTrendRawMed(name)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==0 && (super[2])[end-pevDays] ==1
        return true
    end
    return false
end

function isSuperMedCrossedDown(name,pevDays = 0)
    super = getSuperTrendRawMed(name)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==1 && (super[2])[end-pevDays] ==0
        return true
    end
    return false
end


function isSuperMedCrossed5(name,pevDays = 0)
    super = getSuperTrendRawMed(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==0 && (super[2])[end-pevDays] ==1
        return true
    end
    return false
end

function isSuperMedCrossedDown5(name,pevDays = 0)
    super = getSuperTrendRawMed(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==1 && (super[2])[end-pevDays] ==0
        return true
    end
    return false
end


function isSuperMedDown5(name,pevDays = 0)
    super = getSuperTrendRawMed(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if   (super[2])[end-pevDays] ==0
        return true
    end
    return false
end

function isSuperMedUp5(name,pevDays = 0)
    super = getSuperTrendRawMed(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if   (super[2])[end-pevDays] == 1
        return true
    end
    return false
end



function isSuperLongCrossed(name,pevDays = 0)
    super = getSuperTrendRawLong(name)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==0 && (super[2])[end-pevDays] ==1
        return true
    end
    return false
end


function isSuperLongCrossedDown(name,pevDays = 0)
    super = getSuperTrendRawLong(name)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==1 && (super[2])[end-pevDays] ==0
        return true
    end
    return false
end



function isSuperLongCrossed5(name,pevDays = 0)
    super = getSuperTrendRawLong(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==0 && (super[2])[end-pevDays] ==1
        return true
    end
    return false
end


function isSuperLongCrossedDown5(name,pevDays = 0)
    super = getSuperTrendRawLong(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if (super[2])[end-1 - pevDays]==1 && (super[2])[end-pevDays] ==0
        return true
    end
    return false
end


function isSuperLongDown5(name,pevDays = 0)
    super = getSuperTrendRawLong(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if   (super[2])[end-pevDays] ==0
        return true
    end
    return false
end


function isSuperLongUp5(name,pevDays = 0)
    super = getSuperTrendRawLong(name,60*1000*5)
    isnothing(super) && return false
    length(super) != 2  && return false 
    length(super[2]) <14 && return false 
    if   (super[2])[end-pevDays] == 1
        return true
    end
    return false
end



function isChalkinCrossed(name,pevDays = 0)
    chk = getChalkinRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if chk[end-1 - pevDays]<=0 && chk[end-pevDays] >=0
        return true
    end
    return false
end

 


function isChalkinCrossed5(name,pevDays = 0)
    chk = getChalkinRaw(name,60*1000*5)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if chk[end-1 - pevDays]<=0 && chk[end-pevDays] >=0
        return true
    end
    return false
end

function isMacdCrossed(name,pevDays = 0)
    mac = getRawMacd(name)
    isnothing(mac) && return false
    length(mac[1]) <14 && return false
     
    if mac[3][end-1 - pevDays]<=0 && mac[3][end-pevDays] >=0
        return true
    end
    return false
end

function isMacdCrossed5(name,pevDays = 0)
    mac = getRawMacd(name,60*1000*5)
    isnothing(mac) && return false
    length(mac[1]) <14 && return false
     
    if mac[3][end-1 - pevDays]<=0 && mac[3][end-pevDays] >=0
        return true
    end
    return false
end


function isMacdUp5(name,pevDays = 0)
    mac = getRawMacd(name,60*1000*5)
    isnothing(mac) && return false
    length(mac[1]) <14 && return false
     
    if   mac[3][end-pevDays] >=0
        return true
    end
    return false
end



function isMacdDown5(name,pevDays = 0)
    mac = getRawMacd(name,60*1000*5)
    isnothing(mac) && return false
    length(mac[1]) <14 && return false
     
    if   mac[3][end-pevDays] <=0
        return true
    end
    return false
end



function isForceCrossed(name,pevDays = 0)
    frc = getForceRaw(name)
    isnothing(frc) && return false
    length(frc) <14 && return false 
    if frc[end-1 - pevDays]<=0 && frc[end-pevDays] >=0
        return true
    end
    return false
end


function isRsiCrossed(name,pevDays = 0)
    rsi = getRsiRaw(name)
    isnothing(rsi) && return false
    length(rsi) <14 && return false 
    if rsi[end-1 - pevDays]<50 && rsi[end-pevDays] >=48
        return true
    end
    return false
end


function isForceUp(name,pevDays = 0)
    frc = getForceRaw(name)
    isnothing(frc) && return false
    length(frc) <14 && return false 
    if frc[end-pevDays] >=0
        return true
    end
    return false
end


function isForceCrossed5(name,pevDays = 0)
    frc = getForceRaw(name,60*1000*5)
    isnothing(frc) && return false
    length(frc) <14 && return false 
    if frc[end-1 - pevDays]<=0 && frc[end-pevDays] >=0
        return true
    end
    return false
end

function isRsiCrossed5(name,pevDays = 0)
    rsi = getRsiRaw(name,60*1000*5)
    isnothing(rsi) && return false
    length(rsi) <14 && return false 
    if rsi[end-1 - pevDays]<=50 && rsi[end-pevDays] >=50
        return true
    end
    return false
end




function isForceDown5(name,pevDays = 0)
    frc = getForceRaw(name,60*1000*5)
    isnothing(frc) && return false
    length(frc) <14 && return false 
    if  frc[end-pevDays] <=0
        return true
    end
    return false
end

function isForceUp5(name,pevDays = 0)
    frc = getForceRaw(name,60*1000*5)
    isnothing(frc) && return false
    length(frc) <14 && return false 
    if  frc[end-pevDays] >=0
        return true
    end
    return false
end




function isVigorCrossed(name,pevDays = 0)
    rvi = getRVIRaw(name)
    isnothing(rvi) && return false
    length(rvi[1]) < 14 && return false
    
    if rvi[1][end-1 - pevDays] <= rvi[2][end-1 - pevDays]  && rvi[1][end - pevDays] >= rvi[2][end - pevDays]
        return true
    end
    return false
end

function isVigorUp(name,pevDays = 0)
    rvi = getRVIRaw(name)
    isnothing(rvi) && return false
    length(rvi[1]) < 14 && return false
    
    if  rvi[1][end - pevDays] >= rvi[2][end - pevDays]
        return true
    end
    return false
end


function isVigorCrossedDown(name,pevDays = 0)
    rvi = getRVIRaw(name)
    isnothing(rvi) && return false
    length(rvi[1]) < 14 && return false
    
    if rvi[1][end-1 - pevDays] >= rvi[2][end-1 - pevDays]  && rvi[1][end - pevDays] <= rvi[2][end - pevDays]
        return true
    end
    return false
end


function isVigorCrossed5(name,pevDays = 0)
    rvi = getRVIRaw(name,60*1000*5)
    isnothing(rvi) && return false
    length(rvi[1]) < 14 && return false
    
    if rvi[1][end-1 - pevDays] <= rvi[2][end-1 - pevDays]  && rvi[1][end - pevDays] >= rvi[2][end - pevDays]
        return true
    end
    return false
end
 

function isVigorCrossedDown5(name,pevDays = 1)
    rvi = getRVIRaw(name,60*1000*5)
    isnothing(rvi) && return false
    length(rvi[1]) < 14 && return false
    
    if rvi[1][end-1 - pevDays] >= rvi[2][end-1 - pevDays]  && rvi[1][end - pevDays] <= rvi[2][end - pevDays]
        return true
    end
    return false
end


function isVigorDown5(name,pevDays = 0)
    rvi = getRVIRaw(name,60*1000*5)
    isnothing(rvi) && return false
    length(rvi[1]) < 14 && return false
    
    if  rvi[1][end - pevDays] <= rvi[2][end - pevDays]
        return true
    end
    return false
end



function isVigorUp5(name,pevDays = 0)
    rvi = getRVIRaw(name,60*1000*5)
    isnothing(rvi) && return false
    length(rvi[1]) < 14 && return false
    
    if  rvi[1][end - pevDays] >= rvi[2][end - pevDays]
        return true
    end
    return false
end


function isKlingerCrossed(name,pevDays = 0)
    kl = getKlingerRaw(name)
    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]<=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end

function isKlingerCrossedDown(name,pevDays = 0)
    kl = getKlingerRaw(name)
    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]>=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]<=kl[2][end - pevDays]
        return true
    end
    return false
end


function isKlingerCrossed5(name,pevDays = 0)
    kl = getKlingerRaw(name,60*1000*5)
    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]<=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end


function isKlingerCrossedDown5(name,pevDays = 0)
    kl = getKlingerRaw(name,60*1000*5)
    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]>=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]<=kl[2][end - pevDays]
        return true
    end
    return false
end


function isKlingerDown5(name,pevDays = 0)
    kl = getKlingerRaw(name,60*1000*5)
    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if   kl[1][end - pevDays]<=kl[2][end - pevDays]
        return true
    end
    return false
end



function isKlingerUp5(name,pevDays = 0)
    kl = getKlingerRaw(name,60*1000*5)
    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if   kl[1][end - pevDays] >= kl[2][end - pevDays]
        return true
    end
    return false
end



function isDiDiCrossed(name,pevDays = 0)
    didi = getDiDIRaw(name)
    isnothing(didi) && return false
    length(didi) != 2 && return false
    length(didi[1]) < 14 && return false
     
    if didi[2][end-1 - pevDays]<=didi[1][end-1 - pevDays]  && didi[2][end - pevDays]>=didi[1][end - pevDays]
        return true
    end
    return false
end

function isDiDiCrossedDown(name,pevDays = 0)
    didi = getDiDIRaw(name)
    isnothing(didi) && return false
    length(didi) != 2 && return false
    length(didi[1]) < 14 && return false
     
    if didi[2][end-1 - pevDays]>=didi[1][end-1 - pevDays]  && didi[2][end - pevDays]<=didi[1][end - pevDays]
        return true
    end
    return false
end


function isDiDiCrossed5(name,pevDays = 0)
    didi = getDiDIRaw(name,60*1000*5)
    isnothing(didi) && return false
    length(didi) != 2 && return false
    length(didi[1]) < 14 && return false
     
    if didi[2][end-1 - pevDays]<=didi[1][end-1 - pevDays]  && didi[2][end - pevDays]>=didi[1][end - pevDays]
        return true
    end
    return false
end


function isDiDiCrossedDown5(name,pevDays = 0)
    didi = getDiDIRaw(name,60*1000*5)
    isnothing(didi) && return false
    length(didi) != 2 && return false
    length(didi[1]) < 14 && return false
     
    if didi[2][end-1 - pevDays]>=didi[1][end-1 - pevDays]  && didi[2][end - pevDays]<=didi[1][end - pevDays]
        return true
    end
    return false
end




function isDiDiDown5(name,pevDays = 0)
    didi = getDiDIRaw(name,60*1000*5)
    isnothing(didi) && return false
    length(didi) != 2 && return false
    length(didi[1]) < 14 && return false
     
    if  didi[2][end - pevDays]<=didi[1][end - pevDays]
        return true
    end
    return false
end


function isDiDiUp5(name,pevDays = 0)
    didi = getDiDIRaw(name,60*1000*5)
    isnothing(didi) && return false
    length(didi) != 2 && return false
    length(didi[1]) < 14 && return false
     
    if  didi[2][end - pevDays]>=didi[1][end - pevDays]
        return true
    end
    return false
end



function isKnowSureCrossed(name,pevDays = 0)
    kl = getKSTRaw(name)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]<=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end

function isKnowSureCrossed5(name,pevDays = 0)
    kl = getKSTRaw(name,60*1000*5)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]<=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end



function isStochasticBelow(name,pevDays = 0)
    kl = getStochasticRaw(name)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if  kl[1][end - pevDays]<=33
        return true
    end
    return false
end

function isStochasticBelow5(name,pevDays = 0)
    kl = getStochasticRaw(name,60*1000*5)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if  kl[1][end - pevDays]<=33
        return true
    end
    return false
end


function isStochasticCrossed(name,pevDays = 0)
    kl = getStochasticRaw(name)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]<=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end



function isStochasticUp(name,pevDays = 0)
    kl = getStochasticRaw(name)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if   kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end



function isStochasticCrossedDown(name,pevDays = 0)
    kl = getStochasticRaw(name)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]>=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]<=kl[2][end - pevDays]
        return true
    end
    return false
end



function isStochasticCrossed5(name,pevDays = 0)
    kl = getStochasticRaw(name,60*1000*5)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]<=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end

 
function isStochasticCrossedDown5(name,pevDays = 1)
    kl = getStochasticRaw(name,60*1000*5)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if kl[1][end-1 - pevDays]>=kl[2][end-1 - pevDays]  && kl[1][end - pevDays]<=kl[2][end - pevDays]
        return true
    end
    return false
end

 
function isStochasticDown5(name,pevDays = 0)
    kl = getStochasticRaw(name,60*1000*5)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if   kl[1][end - pevDays]<=kl[2][end - pevDays]
        return true
    end
    return false
end


 
function isStochasticUp5(name,pevDays = 0)
    kl = getStochasticRaw(name,60*1000*5)

    isnothing(kl) && return false
    length(kl) != 2 && return false
    length(kl[1]) < 14 && return false
     
    if   kl[1][end - pevDays]>=kl[2][end - pevDays]
        return true
    end
    return false
end



 
function isCCIAbove(name,pevDays = 0)
    chk = getCCIRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] >=90 && chk[end-pevDays-1] <=90
        return true
    end
    return false
end
 
function isCCIDown(name,pevDays = 0)
    chk = getCCIRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] <=90 && chk[end-pevDays-1] >=90
        return true
    end
    return false
end

 
function isCCIAbove5(name,pevDays = 0)
    chk = getCCIRaw(name,60*1000*5)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] >=90 && chk[end-pevDays-1] <=90
        return true
    end
    return false
end


 
function isSchaffUp(name,pevDays = 0)
    chk = getSchaffRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] >=50 && chk[end-pevDays-1] <=50 
        return true
    end
    return false
end
 
function isSchaffDown(name,pevDays = 0)
    chk = getSchaffRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] <=50 && chk[end-pevDays-1] >=50 
        return true
    end
    return false
end


function isSchaffUp5(name,pevDays = 0)
    chk = getSchaffRaw(name,60*1000*5)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] >=50 && chk[end-pevDays-1] <=50 
        return true
    end
    return false
end

function isSchaffDown5(name,pevDays = 0)
    chk = getSchaffRaw(name,60*1000*5)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] <=50 && chk[end-pevDays-1] >=50 
        return true
    end
    return false
end

function isSchaff_Down5(name,pevDays = 0)
    chk = getSchaffRaw(name,60*1000*5)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] <=50 
        return true
    end
    return false
end

function isSchaff_Up5(name,pevDays = 0)
    chk = getSchaffRaw(name,60*1000*5)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] >=50 
        return true
    end
    return false
end



function isSchaffBelow(name,pevDays = 0)
    chk = getSchaffRaw(name)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] <=7  
        return true
    end
    return false
end

function isSchaffBelow5(name,pevDays = 0)
    chk = getSchaffRaw(name,60*1000*5)
    isnothing(chk) && return false
    length(chk) <14 && return false 
    if  chk[end-pevDays] <=7  
        return true
    end
    return false
end



function isHawkeye(name,result=[1],pevDays = 0)
    hawk = getHawkRaw(name)
    isnothing(hawk) && return false
    length(hawk[1]) - pevDays < 4 && return false
    if hawk[1][end-pevDays] ∈ result
        return true
    end 
    return false
end

function isHawkeye5(name,result=[1],pevDays = 0)
    hawk = getHawkRaw(name,60*1000*5)
    isnothing(hawk) && return false
    length(hawk[1]) - pevDays < 4 && return false
    if hawk[1][end-pevDays] ∈ result
        return true
    end 
    return false
end

function isHawkeyeGreen(name,pevDays = 0)
    return isHawkeye(name,[1],pevDays)
end
function isHawkeyeGreen5(name,pevDays = 0)
    return isHawkeye5(name,[1],pevDays)
end


function isHawkeyeRed(name,pevDays = 0)
    return isHawkeye(name,[-1],pevDays)
end
function isHawkeyeCrossedGreen(name,pevDays = 0)
    return isHawkeye(name,[0,-1],pevDays+1) && isHawkeye(name,[1],pevDays)
end
function isHawkeyeCrossedRed(name,pevDays = 0)
    return isHawkeye(name,[0,1],pevDays+1) && isHawkeye(name,[-1],pevDays)
end
 

function isHawkeyeRed5(name,pevDays = 0)
    return isHawkeye5(name,[-1],pevDays)
end
function isHawkeyeCrossedGreen5(name,pevDays = 0)
    return isHawkeye5(name,[0,-1],pevDays+1) && isHawkeye5(name,[1],pevDays)
end
function isHawkeyeCrossedRed5(name,pevDays = 0)
    return isHawkeye5(name,[0,1],pevDays+1) && isHawkeye5(name,[-1],pevDays)
end
 



function isWeisWave(name,result=1,pevDays = 0)
    weis = getWeisRaw(name)
    isnothing(weis) && return false
    length(weis[3]) - pevDays < 4 && return false
    if weis[3][end-pevDays] == result
        return true
    end
    return false
end

function isWeisWave5(name,result=1,pevDays = 0)
    weis = getWeisRaw(name,60*1000*5)
    isnothing(weis) && return false
    length(weis[3]) - pevDays < 4 && return false
    if weis[3][end-pevDays] == result
        return true
    end
    return false
end


function isWeisGreen(name,pevDays = 0)
    return isWeisWave(name,1,pevDays)
end
function isWeisRed(name,pevDays = 0)
    return isWeisWave(name,-1,pevDays)
end
function isWeisCrossedGreen(name,pevDays = 0)
    return isWeisWave(name,-1,pevDays+1) && isWeisWave(name,1,pevDays)
end
function isWeisCrossedRed(name,pevDays = 0)
    return isWeisWave(name,1,pevDays+1) && isWeisWave(name,-1,pevDays)
end


function isWeisGreen5(name,pevDays = 0)
    return isWeisWave5(name,1,pevDays)
end
function isWeisRed5(name,pevDays = 0)
    return isWeisWave5(name,-1,pevDays)
end
function isWeisCrossedGreen5(name,pevDays = 0)
    return isWeisWave5(name,-1,pevDays+1) && isWeisWave5(name,1,pevDays)
end
function isWeisCrossedRed5(name,pevDays = 0)
    return isWeisWave5(name,1,pevDays+1) && isWeisWave5(name,-1,pevDays)
end


function isPriceAbove(name,perc=2.5)
    nem = returnNemad(name)
    isnothing(nem) && return false
    !haskey(RunningUI.Mofid.portfolio,nem.isin) && return false
    bars = boxMap[name].daily.bars
    avgPrice = parse(Int64,"$(RunningUI.Mofid.portfolio[nem.isin].averagePrice)")
    (isnothing(bars) || length(bars) == 0) && return false
    bar = bars[end]
    p = ((bar.close-avgPrice) / avgPrice) *100 
    if p > perc
        return true
    end
    return false 
end

function isPriceBelow(name,perc=-8.0)
    nem = returnNemad(name)
    isnothing(nem) && return false
    !haskey(RunningUI.Mofid.portfolio,nem.isin) && return false
    avgPrice = parse(Int64,"$(RunningUI.Mofid.portfolio[nem.isin].averagePrice)")
    bars = boxMap[name].daily.bars
    (isnothing(bars) || length(bars) == 0) && return false
    bar = bars[end]
    p = ((bar.close-avgPrice) / avgPrice) *100
    # @info "per for $(name) is $(p)"
    if p < perc
        return true
    end
    return false 
end



