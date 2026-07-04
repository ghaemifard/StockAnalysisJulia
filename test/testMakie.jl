using CairoMakie
using DataFrames
include("../Utils.jl") 


x = 0:.1:10
y = sin.(x)

xx = map((a)->"$(a),",x)
f, ax, _ =lines(x,y;figure=(;resolution = (2000,400)))

lines!(ax,x,cos.(x))
ax.xticks = (0:.1:10,xx)
ax.xticklabelrotation = π/2
f

df = DataFrame(x=1:4,y=4:7)

lines(df.x , df.y)

 



for d in eachrow(dt)
    d[!,:r] = 1  
end 
dt