using CSV, DataFrames
using Plots
file = CSV.File("potentio1.csv" , header=false; delim=";")
plot(file.Column5)
savefig("potentio1.png")
