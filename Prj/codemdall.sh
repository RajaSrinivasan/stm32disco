#/bin/bash
export PATH=$PATH:$HOME/bin

pushd 00_toolkit ; source ../makedoc.sh ; popd
pushd 01_blinker ; source ../makedoc.sh ; popd
pushd 02_cli ; source ../makedoc.sh ; popd
pushd 03_logger ; source ../makedoc.sh ; popd
pushd 04_crc ; source ../makedoc.sh ; popd
pushd 04a_crc ; source ../makedoc.sh ; popd
pushd 05_button ; source ../makedoc.sh ; popd
pushd 06_pot ; source ../makedoc.sh ; popd

