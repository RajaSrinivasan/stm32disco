using CSV, DataFrames
file = CSV.File("potentio.csv" , DataFrame; header=false; delim=";")
file.Column3
