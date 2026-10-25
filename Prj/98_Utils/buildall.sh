#/bin/bash
export PATH=$PATH:$HOME/bin
alr -n toolchain --select gnat_native
pushd .. ; source setup.sh ; popd

pushd 03_logger ; alr build ; popd
pushd 08_blog ; alr build ; popd
pushd 09_i2c ; alr build ; popd
pushd 10_light ; alr build ; popd
