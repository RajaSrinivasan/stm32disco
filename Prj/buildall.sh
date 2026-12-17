#/bin/bash
export PATH=$PATH:$HOME/bin
alr -n toolchain --select gnat_arm_elf
pushd .. ; source setup.sh ; popd
pushd 00_toolkit ; alr build ; popd
pushd 01_blinker ; alr build ; popd
pushd 02_cli ; alr build ; popd
pushd 03_logger ; alr build ; popd
pushd 04_crc ; alr build ; popd
pushd 04a_crc ; alr build ; popd
pushd 05_button ; alr build ; popd
pushd 06_pot ; alr build ; popd
pushd 07_timers ; alr build ; popd
pushd 08_blog/messages ; source build.sh ; popd
pushd 08_blog ; alr build ; popd
pushd 09_i2c/messages ; source build.sh ; popd
pushd 09_i2c ; alr build ; popd
pushd 10_light/messages ; source build.sh ; popd
pushd 10_light ; alr build ; popd
pushd 11_sdcard ; alr build ; popd

# 12_spiproj is in attic/12_spiproj and is not built.
#pushd attic/12_spiproj/messages ; source build.sh ; popd
#pushd attic/12_spiproj ; ( alr build && alr exec -- ./build_images.sh ) || exit 1 ; popd