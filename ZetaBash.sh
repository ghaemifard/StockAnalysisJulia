file="pid.txt"
while :
do
julia-1.10.2 --threads 4 ZetaAlarm.jl &
sleep 2
while IFS= read line
do
    
    sleep 298
    kill -9 "$line"
done <"$file"

done
