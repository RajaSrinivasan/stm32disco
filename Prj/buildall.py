import glob
import os
from argparse import ArgumentParser

parser = ArgumentParser()
parser.add_argument("-d", "--documentation",
                    action="store_true", dest="builddoc", default=False,
                    help="generate doc with codemd")
args = parser.parse_args()

def build_project(project_dir):
    print("Building " , project_dir)
    os.chdir(project_dir)
    if args.builddoc == True:
        os.system( "codemd -Ddoc src/*")
    else:
        os.system("alr build")
    os.chdir("..")

    
projects = glob.glob("*/alire.toml")
projects.sort()
for p in projects:    
    print(p  , end="") 
    print(" in " ,  end="")
    print( os.path.dirname(p) )
    build_project( os.path.dirname(p))

