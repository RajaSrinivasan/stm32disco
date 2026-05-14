using CSV, DataFrames
using Plots
file = CSV.File("potentio.csv" , header=false; delim=";")
plot(file.Column3)
savefig("potentio1.png")
