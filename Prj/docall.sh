#/bin/bash
export PATH=$PATH:$HOME/bin

pushd 01_blinker/doc ; quarto render  ; popd
pushd 02_cli/doc ; quarto render  ; popd
pushd 03_logger/doc ; quarto render  ; popd
pushd 04_crc/doc ; quarto render  ; popd
pushd 04a_crc/doc ; quarto render  ; popd
pushd 05_button/doc ; quarto render  ; popd
pushd 06_pot/doc ; quarto render  ; popd
pushd 07_timers/doc ; quarto render ; popd
pushd 08_blog/doc ; quarto render ; popd
pushd 09_i2c/doc ; quarto render ; popd
pushd 10_light/doc ; quarto render ; popd
pushd 11_sdcard/doc ; quarto render ; popd