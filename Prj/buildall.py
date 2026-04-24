import glob
import os
from argparse import ArgumentParser

parser = ArgumentParser()
parser.add_argument("-c", "--clean",
                    action="store_true", dest="clean" , default=False,
                    help="perform alr clean")
parser.add_argument("-n", "--no-build",
                    action="store_true", dest="nobuild" , default=False,
                    help="perform alr build")
parser.add_argument("-s", "--setup",
                    action="store_true", dest="setup" , default=False,
                    help="perform project setup.")

args = parser.parse_args()
 
def build_project(project_dir):
    print("Building " , project_dir)
    os.chdir(project_dir)
    if args.clean == True:
        os.system("alr clean")
    if args.setup == True:
        os.system("mkdir .codemd")
    if args.nobuild == False:
        os.system("alr build")
    else:
        print("Not building")

    os.chdir("..")

    
projects = glob.glob("*/alire.toml")
projects.sort()
for p in projects:    
    print(p  , end="") 
    print(" in " ,  end="")
    print( os.path.dirname(p) )
    build_project( os.path.dirname(p))

