#/bin/bash
export PATH=$PATH:$HOME/bin

pushd ../.. ; source setup.sh ; popd
cd ${CI_PROJECT_DIR}/Prj/98_Utils
echo "--------------------------"
alr -n toolchain --select gnat_native
echo "--------------------------"
mkdir bin
pushd ../00_std ; alr build ; popd
pushd 03_logger ; alr build ; cp -rv bin/* ../bin ; popd
pushd 08_blog ; alr build ; cp -rv bin/* ../bin ; popd
pushd 09_i2c ; alr build ;  cp -rv bin/* ../bin ; popd
pushd 10_light ; alr build ; cp -rv bin/* ../bin ; popd
# 12_spiproj moved to ../attic/12_spiproj and is not built.
