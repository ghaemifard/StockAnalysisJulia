using Blink
d = Dict()
d["allowRunningInsecureContent"] = true
win = Window(d,async=false)



loadurl(win,"http://www.tsetmc.com/Loader.aspx?ParTree=15131F")

 

handle(win,"press") do args
    @show args
    x = args
    y = 2x+1
    @js_ win testt($y)
end

handle(win,"timeChanged") do (h,m,s)
    @info h
    y = h * 3600+m*60+s
    @js_ win updateQu1(y)
end

 
loadjs!(win,"https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js")

loadjs!(win,"https://maxcdn.bootstrapcdn.com/bootstrap/3.4.1/js/bootstrap.min.js")


body!(win,read("/Users/ghaemifard/Code/julia/test0/test.html",String))

 
tools(win)
