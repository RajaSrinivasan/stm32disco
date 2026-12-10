import glob
import os
from argparse import ArgumentParser

parser = ArgumentParser()
parser.add_argument("-D", "--doc-top-level",
                    action="store", dest="builddocdir", default="doc" ,
                    help="push the doc files to the specified directory tree")
args = parser.parse_args()
targetabs = os.path.abspath(args.builddocdir)


def push_docs(project_dir):
    print("Building " , project_dir)
    os.chdir(project_dir)
    mdfiles=glob.glob("doc/*.md")
    for f in mdfiles:
        print("Pushing " , f , " to " , targetabs)
        destfilename = os.path.splitext(os.path.basename(f))[0]
        os.system( "cp -v " + f + " " + targetabs + "/src/" + destfilename + ".qmd")
        if len(glob.glob("doc/*.png")) > 0:
            os.system( "cp -v " + "doc/*.png " + targetabs + "/src/" )
        if len(glob.glob("doc/*.svg")) > 0:
            os.system( "cp -v " + "doc/*.svg " + targetabs + "/src/" )
        os.system( "cp -v " + ".codemd/*.md " + targetabs + "/.codemd/" )
    os.chdir("..")
    
projects = glob.glob("*/alire.toml")
projects.sort()
for p in projects:    
    print(p  , end="") 
    print(" in " ,  end="")
    print( os.path.dirname(p) )
    push_docs( os.path.dirname(p))

