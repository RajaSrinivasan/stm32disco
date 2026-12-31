# Notes

## Build, documentation, and release

The historic shell helpers (`Prj/buildall.sh`, `Prj/codemdall.sh`, `Prj/docall.sh`,
`Prj/makedoc.sh`, `Prj/98_Utils/buildall.sh`, `messages/build.sh`, and the
`build_images.sh` packaging steps) are orchestrated by one Python driver:
`workflow.py`. Alire still compiles the Ada/GPR projects. The driver sets the
same workspace environment as `setup.sh`, builds libraries before applications,
regenerates nanopb C sources, and collects flashable images.

CMake and West were evaluated and rejected for this tree: the projects are
Alire crates with GPR files, `codemd` listings, Quarto books, and nanopb
generation. A GPR/CMake rewrite would duplicate Alire, and West is a Zephyr
meta-tool. A standard-library Python CLI (`argparse`, `subprocess`, `pathlib`,
`tomllib`) stays zero-dependency on a MacBook and in Linux CI, and can still
invoke `alr`, the nanopb generator, `codemd`, and `objcopy`.

```sh
python3 workflow.py --help
python3 workflow.py list
python3 workflow.py build                  # default projectlets, toolkit first
python3 workflow.py build 08_blog 11_sdcard 12_novram
python3 workflow.py nanopb                 # 08_blog, 09_i2c, 10_light
python3 workflow.py nanopb 10_light
python3 workflow.py proto                  # Prj/00_common, starting with updtime.proto
python3 workflow.py proto updtime
python3 workflow.py codemd
python3 workflow.py docs
python3 workflow.py utils                  # native Prj/98_Utils, after 00_std
python3 workflow.py release                # build + .bin images + release/
python3 workflow.py --dry-run build 01_blinker
python3 workflow.py --keep-going --verbose build
```

Pass directory names to limit the command. With no names, `workflow.toml`
supplies the default list. Dependencies such as `00_toolkit` and nanopb
generation for `08_blog` / `09_i2c` / `10_light` are included automatically.
`--skip-deps` builds only the named directories. `--skip-nanopb` uses the
committed `c_src/*.pb.[ch]` files. Shared sources and standardized `.proto`
files live in `Prj/00_common` (no `.gpr`); `00_toolkit` and `00_std` compile
those directories, and `python3 workflow.py proto` regenerates the nanopb C.

Thin wrappers remain at the old script paths so existing notes and CI jobs
keep working. `14_audio` is catalogued but not in the default list until the
`audio-library` submodule is restored. Attic projects are opt-in:
`python3 workflow.py attic`.

## Linker script

Projects link with the runtime's default linker script unless their `.gpr`
says otherwise. `Prj/00_toolkit/etc/novram_rom.ld` is an alternative script
that reserves Flash sectors 10-11 (`0x080C0000`) for NOVRAM and defines
`__text_end`, `__rodata_start` and `__code_flash_end`. It is not picked up
automatically: a project uses it only if its `.gpr` passes it to the linker.
Today only `12_novram` does:

```ada
package Linker is
   for Default_Switches ("Ada") use
     ("-Wl,-T," & Project'Project_Dir & "../00_toolkit/etc/novram_rom.ld", ...);
end Linker;
```

The toolkit CLI commands `memuse` and `memcrc` work with either script. The
extra symbols are weak imports, so with the runtime script code and constants
show as one `code+const` row; with `novram_rom.ld` they split into `.text`
and `.rodata` rows, and the Flash total uses the 768 KiB below NOVRAM.

To use the script in another project, add the same `Linker` package to its
`.gpr`, or move the switch into a shared project that every app imports.

## Resource Usage

| Projectlet    | Function/Example | Resource |
|---------------|------------------|----------|
| 01_blinker | External LED | PC1 |
| 02_cli | Terminal Interaction | USART_1, AF_USART1_7 |
| | | TX = PB6 |
| | | RX = PB7 |
| 03_logger | Text Log output | USART_2 , AF_USART2_7 |
| | | TX = PA2 |
| | (input not consumed) | RX = PA3 |
| 04_crc, 04a_crc | Crc computation | CRC_Periph |
| 05_button | External push button | PD0 |
| 06_pot | Battery Voltage test | PB0 |
| | Potentiometer | PB1 |
| 08_blog | Binary Log output | USART_3 , AF_USART3_7 |
| | | TX = PB10 |
| | (input) | RX = PB11 |
| 09_i2c | I2C Network | I2C3 |
| | (Yellow) I2C3_SCL | PA8 |
| | (Blue) I2C3_SDA | PC9 |
| 10_light | Light Sensor | I2C3 |
| | (Yellow) I2C3_SCL | PA8 |
| | (Blue) I2C3_SDA | PC9 |
| 11_sdcard | microSD card logging (SPI) | SPI2, AF_SPI2_5 |
| | SCK / MISO / MOSI | PB13 / PB14 / PB15 |
| | microSD CS | PB12 |
| | Text log (toolkit.logs) | USART_2 PA2 / PA3 |
| | Binary log (toolkit.datalogs, sdapp) | USART_3 PB10 / PB11 |
| 12_novram | Non-volatile setpoints in top-of-Flash | Internal Flash sectors 10-11 (`0x080C0000`) |
| | CLI (USART_1) | TX = PB6, RX = PB7 |
| | Text log (toolkit.logs) | USART_2 PA2 / PA3 |
| 13_watchdog | Software watchdog (toolkit.watchdog) | Orange LED PD13 (onboard; 4 Hz when the app dies) |
| | Text log (toolkit.logs) | USART_2 PA2 / PA3 |
| | Optional hardware reset (off by default) | IWDG |
| 14_audio | tonelib songs on the headphone jack (CS43L22) | I2S3, AF6, DMA1 Stream 5 |
| | MCK / SCK / SD / WS | PC7 / PC10 / PC12 / PA4 |
| | CS43L22 reset / I2C1 SCL / SDA | PD4 / PB6 / PB9 |
| | Text log (toolkit.logs) | USART_2 PA2 / PA3 |
