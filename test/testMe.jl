module testt
export chap    


mutable struct person
    name::String
    family:: String
    age
    function person(n,f)
        if !isdefined(Mohammad,1)
            Mohammad[] = new(n,f,12)
        end
        return Mohammad[]
    end

end
const Mohammad = Base.RefValue{person}()
function printMe(p::person)
    println("Name: $(p.name) Family: $(p.family) Age: $(p.age)")
end
function chap()
    println("Testttt")
end
end