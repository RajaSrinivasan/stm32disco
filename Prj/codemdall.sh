#/bin/bash
export PATH=$PATH:$HOME/bin
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
pushd 00_toolkit ; source ../makedoc.sh ; popd
pushd 01_blinker ; source ../makedoc.sh ; popd
pushd 02_cli ; source ../makedoc.sh ; popd
pushd 03_logger ; source ../makedoc.sh ; popd
pushd 04_crc ; source ../makedoc.sh ; popd
pushd 04a_crc ; source ../makedoc.sh ; popd
pushd 05_button ; source ../makedoc.sh ; popd
pushd 06_pot ; source ../makedoc.sh ; popd
pushd 07_timers ; source ../makedoc.sh ; popd
pushd 08_blog ; source ../makedoc.sh ; popd
pushd 09_i2c ; source ../makedoc.sh ; popd
pushd 10_light ; source ../makedoc.sh ; popd
pushd 12_spiproj ; source ../makedoc.sh ; popd
