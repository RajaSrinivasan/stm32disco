import glob
import os

def build_project(project_dir):
    os.chdir(project_dir)
    os.system("alr build")
    os.chdir("..")
    
projects = glob.glob("*/alire.toml")
projects.sort()
for p in projects:    
    print(p  , end="") 
    print(" in " ,  end="")
    print( os.path.dirname(p) )
    build_project( os.path.dirname(p))

