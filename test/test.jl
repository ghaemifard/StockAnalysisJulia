using DataFrames, ShiftedArrays

function cum_prod(array)
    array2 = []
    foreach(i->!ismissing(i) ? push!(array2,i) : push!(array2,1),array)
    return cumprod(array2)
end
df = DataFrame(x=[95,105,995,1005,14000,15000],
               y=[105,100,1005,1100,15000,0])

df2 = transform(df, :x => lead => :prev_x)

df2[!, :coeff ] = df2[!, :y ] ./ df2[!, :prev_x ]
transform!(df2, :coeff => lag => :coeff)
df3 = transform(df2, :coeff => cum_prod => :r_coeff)

df3[!,:xx] = df3[!,:r_coeff] .* df3[!,:x]
 

Base.@kwdef mutable struct testt
    name::String  
    id::Int64 = 1

    df::DataFrame = DataFrame()
end


n1 = testt(name="aaa")
n1.name = "Ali"
n2 = testt(name="zzz")
n2.name = "reza"

@info n1
@info n2


function main(func::Function)
    func(11,22)
end

main() do t...
    println("Yes $(t)")
end
