# 12_spiproj - weather monitor on SPI2

Migrated from the standalone [spiproj](https://github.com/RajaSrinivasan/spiproj)
repository (work item #16). A BME280 and a microSD card share SPI2. Every 10
seconds the BME280 is sampled and the sample is

* logged as text through `toolkit.logs` (USART2, PA2 TX / PA3 RX, 115200)
* appended to `WEATHER.CSV` on the card (`SD_Log`, Ada_Drivers_Library `File_IO` / FAT)
* sent as a nanopb `Weather` record through `toolkit.datalogs` (USART3, PB10 TX /
  PB11 RX, 115200) as message type `Toolkit.Packets.msg_Weather` (16#31#)

The Linux companion `98_Utils/12_spiproj` decodes the records, writes them to a
CSV file and keeps the board RTC in step by sending `Msg_DateTime`.

## Wiring

| Signal | Discovery pin | Header | Goes to | Notes |
|--------|---------------|--------|---------|-------|
| 5 V supply | 5V | P2-3 (also P2-4) | microSD module VCC | **SD module only.** Its on-board AMS1117 regulator makes 3.3 V |
| 3.3 V supply | 3V | P2-5 (also P2-6) | BME280 VCC | **BME280 only, never 5 V** (absolute max 4.25 V) |
| GND | GND | P1-49 | SD GND, BME280 GND, adapter GND | one common ground |
| SPI2 SCK | PB13 | P1-37 | SD SCK, BME280 SCL/SCK | AF5 |
| SPI2 MISO | PB14 | P1-38 | SD MISO, BME280 SDO | AF5 |
| SPI2 MOSI | PB15 | P1-39 | SD MOSI, BME280 SDA/SDI | AF5 |
| microSD CS | PB12 | P1-36 | SD CS | push-pull output, idle high |
| BME280 CS | PD8 | P1-40 | BME280 CSB | push-pull output, idle high. **Was PB11 in spiproj**: PB11 is USART3 RX for the binary log here |
| Text log TX | PA2 | P1-14 | USB-serial adapter RXD | USART2, 115200 8N1 |
| Text log RX | PA3 | P1-13 | USB-serial adapter TXD | USART2 |
| Binary log TX | PB10 | P1-34 | USB-serial adapter #2 RXD | USART3, nanopb records to the Linux companion |
| Binary log RX | PB11 | P1-35 | USB-serial adapter #2 TXD | USART3 |

Header pin numbers are from ST UM1472 (STM32F4DISCOVERY).

**Power: two separate supply rails.** The microSD module (the common 6-pin
kind with an AMS1117 3.3 V regulator and a level shifter) is powered from the
Discovery **5V** pin. Powering it from 3V failed CMD0 (tested 2026-12-07). The
purple BME280 breakout is powered from the Discovery **3V** pin **only**: its
absolute maximum is 4.25 V, so never connect it to 5 V. The two rails are
separate wires; only ground is shared.

| Module | Supply from Discovery | Voltage | Note |
|--------|-----------------------|---------|------|
| microSD module | 5V (P2-3 / P2-4) | 5.0 V | own AMS1117 regulator and level shifter; 3V fails CMD0 |
| BME280 | 3V (P2-5 / P2-6) | 3.3 V | **3.3 V only, never 5 V** (absolute max 4.25 V) |
| USB-serial adapter(s) | none, GND only | 3.3 V logic | USB powers it; leave its 3V3 pin unconnected; do not use a 5 V adapter |
| All modules | GND (P1-49) | 0 V | one common ground |

**Pull-ups.** In the code (`src/spi_bus.adb`) the SPI2 pins PB13/PB14/PB15 are
configured `Floating`, and the two chip-select outputs PB12 and PD8 use the
STM32's internal pull-up. External 10 kΩ pull-ups to 3.3 V on MISO or the
chip-selects are optional; the code does not rely on them.

![STM32F4 Discovery with the microSD module and the BME280 on separate 5 V and 3.3 V rails](doc/wiring_both.png)

## Packages

* `SPI_Bus`, `SD_SPI`, `SD_Volume`, `BME280` - drivers carried over from spiproj
* `SD_Log` - mount the card and append rows to `WEATHER.CSV`
* `Weather_Sample` - a sample as scaled integers and its CSV / text forms
* `getset` + `c_src/shim.c` - nanopb pack / unpack (`SetWeather`, `GetWeather`,
  `SetTimestamp`, `GetTimestamp`), shared with the host companion
* `services` - handles `Msg_DateTime` from the host (sets the RTC)

## Build

```sh
source ../../setup.sh          # TOP, PRJ, NANOPBDIR ...
(cd messages ; source build.sh) # regenerate c_src/weather.pb.[ch]
alr build                       # bin/bootloader and bin/weather
alr exec -- ./build_images.sh  # window checks, .bin files, bin/bootstrap
./flash.sh                      # first time: both images (see below)
```

`alire.toml` asks for `gnat_arm_elf >= 15` (Alire's 13.x/14.x fail on the
toolkit); CI on `devops:latest` selects 16.1.0, and 15.3 works too. The
`ld/sections.ld` layout follows the 16.1 runtime script, whose light runtime
needs the init/fini array symbols; with 15.x those sections are empty.
`alire.toml` also lists both projects (`project-files`) and sets the runtimes'
`LOADER` external to `USER`, so both links use the scripts in `ld/` instead
of the runtime's `common-ROM.ld`. Without Alire:

```sh
gprbuild -P spiproj.gpr   -XLOADER=USER   # bin/weather    at 0x08010000
gprbuild -P bootloader.gpr -XLOADER=USER  # bin/bootloader at 0x08000000
```

A link fails if an image grows past its window (`ld/sections.ld` asserts).
`Prj/buildall.sh` runs both steps (and stops the CI job if either fails), and CI keeps `bin/bootloader`,
`bin/weather` (ELF, `.bin`, `.map`), `bin/weather.crc32.txt` and
`bin/bootstrap` as artifacts of the `buildapp` job.

## Bootloader

Ported from spiproj PR #5 (issues #17 - #23). A small bootloader sits in
the first 64 KiB of flash. On reset it looks for a file named `bootstrap`
on the microSD card and, when the file is a valid image that is not
already in flash, writes it into the application window and deletes it.
Then it branches to the application.

### Flash map

The STM32F407VG has 1 MiB of flash; erase is per sector, so the two
programs meet on a sector boundary. The addresses live in one place,
`ld/layout_symbols.ld`; the bootloader reads the same symbols.

| Region      | Sectors | Address      | Size    |
|-------------|---------|--------------|---------|
| Bootloader  | 0 .. 3  | `0x08000000` | 64 KiB  |
| Application | 4 .. 11 | `0x08010000` | 960 KiB |

Sectors 0-3 are 16 KiB, sector 4 is 64 KiB, sectors 5-11 are 128 KiB. The
Ravenscar runtime points `VTOR` at the application's vector table during
its own startup, so `weather` needs no change to run at `0x08010000`.

The bootloader (`boot/`, `bootloader.gpr`) is register level: light
runtime, `-Os`, `-gnatp`, no exception propagation, no
Ada_Drivers_Library, its own SPI2 / SD / FAT / flash code. It is about
11 KiB of flash and 2.7 KiB of RAM. It drives only PB12 (SD select) and
PD8 (BME280 select, held high), SPI2 (PB13-15), USART2 (PA2/PA3) and the
LEDs. It does not touch USART3 (PB10/PB11, `toolkit.datalogs`).

### First-time flashing

Write both images through the ST-LINK, then reset:

```sh
./flash.sh          # = ./flash.sh all: bootloader, then weather
./flash.sh boot     # bootloader only
./flash.sh app      # weather only
```

OpenOCD erases only the sectors each ELF covers. A bootloader with an
empty application window logs `app_invalid` and halts (red LED), and a
`weather` image without the bootloader does not start (nothing at the
reset vector), so the board needs both once. After that the application
can be updated from the card. The bootloader never erases its own sectors;
replacing it is `./flash.sh boot`.

### The `bootstrap` file

A 32-byte little-endian header followed by the raw application image
(`arm-eabi-objcopy -O binary bin/weather`). Not an ELF.

| Offset | Size | Field                                    |
|--------|------|------------------------------------------|
| 0      | 4    | ASCII `SPB1`                             |
| 4      | 4    | header length, 32                        |
| 8      | 4    | payload length                           |
| 12     | 4    | load address, must be `0x08010000`       |
| 16     | 4    | STM32 CRC-32 of the payload              |
| 20     | 4    | STM32 CRC-32 of bytes 0 .. 19            |
| 24     | 8    | reserved, zero                           |
| 32     | N    | payload, vector table at the first byte |

The CRC is the STM32F4 CRC unit's: polynomial `0x04C11DB7`, initial value
`0xFFFFFFFF`, no reflection, no final XOR, little-endian 32-bit words, a
1-3 byte tail packed into a zero-padded word. It catches corruption; it
is not a signature. Shared test vectors (`tools/elf_hashes.py --self-test`
and `tests/host`, which runs the bootloader's `CRC32` package on the same
bytes): the word `0x12345678` (bytes `78 56 34 12`) gives `0xDF8A8A2B`; the
bytes `01 02 03` give `0x615EAB4A`.

```sh
python3 tools/bootstrap_image.py pack bin/weather bootstrap       # from the ELF
python3 tools/bootstrap_image.py pack bin/weather.bin bootstrap   # from objcopy -O binary
python3 tools/bootstrap_image.py check bootstrap
python3 tools/bootstrap_image.py describe bootstrap
python3 tools/bootstrap_image.py check-elf bin/weather app        # window check
```

`pack` takes the ELF (its flash `PT_LOAD` segments, which must start at
`0x08010000`) or a `.bin`; both give the same file. `check` rejects a wrong
magic, a truncated or oversized (> 960 KiB) payload, a flipped header or
payload byte, a load address other than `0x08010000` and a bad vector
table, with a message naming the problem. `build_images.sh` writes
`bin/bootstrap`.

### Updating from the card

1. Build, run `./build_images.sh`.
2. Copy `bin/bootstrap` to the root directory of the card, named exactly
   `bootstrap` (no extension; any case). The card must already be FAT12,
   FAT16 or FAT32, whole-card or first MBR partition. `WEATHER.CSV` can
   stay.
3. Insert the card and reset.

The bootloader checks the header, the length against the file size, the
payload CRC and the vector table (stack pointer in SRAM, Thumb reset
handler inside the payload) before it erases anything. Then it erases only
the sectors the payload covers, programs it, reads the flash back, compares
bytes and CRC, and only then deletes the file and branches.

### What happens when something is wrong

* No card, unreadable card, no file, or a file that fails any check:
  nothing is erased, the file is left alone, and the bootloader branches to
  the application already in flash (if its vector table looks sane;
  otherwise `app_invalid` and halt).
* Erase, program or verify fails, or power is lost during the update: the
  old application may be gone. The file stays on the card, the bootloader
  halts (red LED), and the next reset does the whole update again. It never
  branches into a half-written image.
* The flash already holds the file's bytes (for example the delete was cut
  off): `already_programmed`, the delete is retried, nothing is erased.
* The delete fails after a good verify: `delete_failed` is logged and the
  application still starts; the next reset takes the `already_programmed`
  path.

### Log (USART2, 115200 8N1) and LEDs

The bootloader writes `sample:type:payload` lines on USART2, the same port
as `toolkit.logs`. A normal update:

```text
sample:type:payload
1:INFO:bootloader
2:INFO:layout:boot:08000000:00010000:app:08010000:000F0000
3:INFO:bootstrap_ok:0003FD4C:61818B88
4:INFO:erase
5:INFO:program
6:INFO:verify_ok
7:INFO:bootstrap_deleted
8:INFO:jump_app:08010000
```

`bootstrap_ok` gives the payload length and CRC (the values above are this
build's, as `describe` prints them). Without a file line 3 is
`INFO:no_bootstrap`. `ERR` lines before any erase, after which the
application starts: `sd_init_failed`, `sd_mount_failed`, `bootstrap_short`,
`bootstrap_bad_magic`, `bootstrap_bad_header`, `bootstrap_bad_address`,
`bootstrap_bad_length`, `bootstrap_bad_crc`, `bootstrap_bad_vector`,
`bootstrap_io`. `ERR` lines followed by a halt: `erase_failed`,
`program_failed`, `verify_failed`, `app_invalid`, `clock_switch_failed`.

* Blue: the bootloader is running; off at the branch.
* Orange: erase and program in progress.
* Red (with blue): halted; the application did not start.

The green LED belongs to the application (`toolkit` health blinker).

### Limitations

* On FAT32 the delete frees the clusters but does not update the FSInfo
  free-cluster hint. Linux `fsck.fat` reports "Free cluster summary wrong";
  that is harmless (the hint is advisory) and `fsck.fat -a` rewrites it.
* No signature: anyone who can write the card can load an image.
* The periodic flash CRC of spiproj (`HASH` lines) is not ported;
  `tools/elf_hashes.py` is kept as the reference CRC and `build_images.sh`
  writes the ELF's segment CRCs to `bin/weather.crc32.txt`.

### Host tests

`tests/host` builds the real `bootloader.adb`, `fat.adb` and `crc32.adb`
natively, with simulated flash (same sector map and protection rules) and
an SD card backed by an image file, and runs the update flow over FAT12,
FAT16, FAT32 and MBR-partitioned images (`mkfs.fat`, `mtools`), including
fragmented files, every rejection, a power cut while programming and a
left-behind file. It also compares the Ada CRC with the Python one.

```sh
gprbuild -P tests/host/sim.gpr        # native GNAT
python3 tests/host/run_tests.py bin/weather.bin
```

These do not exercise the SPI, the flash controller, clocks or LEDs; that
needs the board.
