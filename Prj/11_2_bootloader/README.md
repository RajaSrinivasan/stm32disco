# 11_2_bootloader

The SD-card bootloader from `12_spiproj/boot`, sources unchanged (the build is byte-identical). Flash sectors 0-3. On reset it looks for `bootstrap` on the card, programs it at `0x08010000` and starts the application; details in `12_spiproj/README.md`, "Bootloader".

Shared code, flash layout, build and flashing: `../11_shared/README.md`.
