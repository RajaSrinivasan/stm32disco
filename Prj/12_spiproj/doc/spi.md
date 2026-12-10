# spi (Serial Peripheral Interface)

```
This chapter is based on the projectlet:

- 12_spiproj

and supported by:

- 98_Utils/12_spiproj

```

## Projectlet Goals

I2C gave us a clocked, addressed bus on two wires. The price is speed and a
protocol in which every transfer carries an address and acknowledgements.
The [**Serial Peripheral Interface**](https://en.wikipedia.org/wiki/Serial_Peripheral_Interface)
takes the opposite trade: a clock, a data line in each direction and one
**chip select** per device. There are no addresses. The master pulls one
select low, clocks bytes out on MOSI and, on the same clock edges, receives
bytes on MISO. It is simple, full duplex and fast, which is why sensors,
displays, flash chips and SD cards all offer it.

This projectlet puts two very different devices on the same SPI bus:

- a [**BME280**](https://www.bosch-sensortec.com/products/environmental-sensors/humidity-sensors-bme280/)
  temperature, pressure and humidity sensor - a handful of registers
- a **microSD card** - 512-byte blocks, a FAT file system, and a protocol of
  its own carried over SPI

Every 10 seconds the BME280 is sampled. The sample is written as text to the
log, appended to a CSV file on the card and sent as a **nanoprotobuf**
record over the binary log to a Linux companion, which decodes it and keeps
the board's clock in step.

The card then gets a second job. A small **bootloader** in the first 64 KiB
of flash looks for a file named `bootstrap` on the card at every reset and,
when it holds a valid new application image, programs it. Copying a file to
a card becomes a way to update the firmware without a debug probe.

### The roadmap

- Bring up SPI2 and the two chip selects with the Ada Drivers Library.
- Talk to the BME280: register reads and writes, calibration, compensation.
- Talk to the SD card in SPI mode, mount its FAT volume and append to a file.
- Carry each sample as scaled integers through the CSV row, the text log and
  a nanopb `Weather` record; decode it on Linux.
- Split the flash between a bootloader and the application, define an image
  format, and write the bootloader that validates, programs and verifies it.

## The SPI bus

The STM32F407 has three SPI peripherals. SPI2 is used here, on port B.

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

![STM32F4 Discovery with the microSD module and the BME280 on separate 5 V and 3.3 V rails](wiring_both.png)

The bus runs in **mode 0** (clock idle low, data sampled on the rising
edge), 8 bits, most significant bit first. The chip selects are ordinary
GPIO outputs (software slave management): the hardware NSS pin can only
drive one device.

{{< include ../.codemd/spiinit.md >}}

SD cards must be initialised with a clock between 100 and 400 kHz, so the
bus starts with the largest prescaler and `Set_Prescaler` speeds it up once
the card is ready. Only one device may own MISO at a time, so selecting
one device always deselects the other:

{{< include ../.codemd/spiselect.md >}}

### The BME280

A BME280 register read is two bytes on the bus. The first carries the
register address with bit 7 set to mark a read; the device answers during
the second.

{{< include ../.codemd/bmeread.md >}}

The raw readings are 20-bit (temperature, pressure) and 16-bit (humidity)
values. They become physical units through the compensation formulas of the
datasheet, using calibration ("trim") constants read once from the device.
Temperature has to be read first: it produces the `T_Fine` value that the
pressure and humidity formulas use. Ada does not fix the order in which
actual parameters are evaluated, so the application reads the three values
one at a time into constants rather than in a single call.

### The SD card in SPI mode

An SD card speaks its own command protocol, which can be carried over SPI.
Each command is a 6-byte frame - a start bit and the command index, a
32-bit argument and a CRC7 - followed by an R1 status byte:

{{< include ../.codemd/sdcommand.md >}}

Initialisation follows the sequence in the SD specification: at least 74
clocks with the card deselected, `CMD0` to enter SPI mode, `CMD8` to check
the voltage range, `ACMD41` until the card leaves the idle state, and
`CMD58` to find out whether it uses block (SDHC/SDXC) or byte (SDSC)
addressing. After that, single 512-byte blocks are read with `CMD17` and
written with `CMD24`.

## Logging to the SD card

The block driver (`SD_SPI`) is wrapped as an Ada Drivers Library block
device, so the library's FAT file system (`Filesystem.FAT`, `File_IO`) can mount the card
(`SD_Volume`) and `SD_Log` can append rows to `WEATHER.CSV`. The header is
written only when the file is new:

{{< include ../.codemd/sdappend.md >}}

The card is optional. Without it the samples still go to both logs, and the
red LED shows a failed write. The orange LED blinks for each row written.

## The weather sample

`Weather_Sample` holds one reading as scaled integers: hundredths of a
degree, pascals and hundredths of a percent. The embedded runtime has no
floating point text formatting, and the integers mean the CSV row, the text
log and the binary record all carry exactly the same numbers. The main loop
samples, stores and sends:

{{< include ../.codemd/weatherloop.md >}}

### The binary record

As in the earlier projectlets, the binary log carries **nanoprotobuf**
records. The `Weather` message reuses the `Timestamp` of the other messages:

{{< include ../.codemd/weatherproto.md >}}

It travels as message type `msg_Weather` (`16#31#`) through
`toolkit.datalogs` on USART3 (PB10 TX, PB11 RX, 115200). The packing is a
small C shim around the nanopb generated code, called from Ada:

{{< include ../.codemd/setweather.md >}}

{{< include ../.codemd/getsetweather.md >}}

### The Linux companion

`98_Utils/12_spiproj` reads the binary log through a USB-UART adapter,
decodes each record with the same shim, prints it and appends it to a CSV
file. At start, and then every 60 records, it sends the host's clock to the
board as `Msg_DateTime`, so the board RTC - and the timestamps in the
records - follow the host.

{{< include ../.codemd/weatherdecode.md >}}

```bash
cd 98_Utils/12_spiproj
./run.sh /dev/ttyUSB1 weather.csv
```

## The bootloader

### Flash layout

The STM32F407VG has 1 MiB of flash. It is erased a sector at a time, so the
bootloader and the application meet on a sector boundary.

| Region      | Sectors | Address      | Size    |
|-------------|---------|--------------|---------|
| Bootloader  | 0 .. 3  | `0x08000000` | 64 KiB  |
| Application | 4 .. 11 | `0x08010000` | 960 KiB |

Sectors 0-3 are 16 KiB, sector 4 is 64 KiB and sectors 5-11 are 128 KiB.
The numbers are kept in one file, read by both linker scripts and by the
bootloader itself:

{{< include ../.codemd/flashlayout.md >}}

The runtime's own linker script places everything at `0x08000000`. Both
programs are therefore linked with the scripts in `ld/`, and the runtimes'
`LOADER` external is set to `USER` (in `alire.toml`) so the runtime script
is left out. The Ravenscar runtime points the vector table register (`VTOR`)
at the application's own table during startup, so the application source
does not change.

The bootloader is a separate program: the **light** runtime, `-Os`, no
exception propagation, no Ada Drivers Library and its own register-level
SPI, SD, FAT and flash code. That is what fits it in about 11 KiB of flash
and under 3 KiB of RAM. Its first act is to drive both chip selects high,
and it never touches USART3:

{{< include ../.codemd/bootcs.md >}}

### The bootstrap image

The file on the card is a 32-byte little-endian header followed by the raw
application image (`arm-eabi-objcopy -O binary`), not an ELF file.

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

The CRC is the one computed by the STM32F4 CRC unit (and used in the CRC
projectlet): polynomial `0x04C11DB7`, initial value `0xFFFFFFFF`, no
reflection, no final XOR, little-endian 32-bit words, with a 1-3 byte tail
packed into a zero-padded word. The word `0x12345678` gives `0xDF8A8A2B`;
the bytes `01 02 03` give `0x615EAB4A`. It detects corruption; it is not a
signature.

`tools/bootstrap_image.py` builds and checks the file on the host:

{{< include ../.codemd/pypack.md >}}

```bash
python3 tools/bootstrap_image.py pack bin/weather bootstrap      # ELF or .bin
python3 tools/bootstrap_image.py check bootstrap
python3 tools/bootstrap_image.py describe bootstrap
python3 tools/bootstrap_image.py check-elf bin/weather app       # window check
```

`check` rejects a wrong magic, a truncated or oversized payload, a damaged
header or payload, a load address other than `0x08010000` and a vector
table that does not look bootable.

### The update flow

At every reset the bootloader brings up USART2 (the same port as the text
log), SPI2 and the card. A missing card, a card it cannot mount or no
`bootstrap` file in the root directory sends it straight to the
application.

When the file is there, the whole of it is checked **before anything is
erased**: header, length against the file size, payload CRC and the vector
table. A file that fails stays on the card, the reason is logged and the
existing application starts.

{{< include ../.codemd/bootvalidate.md >}}

If flash already holds exactly these bytes (an earlier update was cut off
before the delete), the delete is retried without erasing. Otherwise only
the sectors the payload covers are erased - never sectors 0-3 - and the
payload is programmed and read back:

{{< include ../.codemd/bootprogram.md >}}

{{< include ../.codemd/flasherase.md >}}

Only after the read-back matches, bytes and CRC, is the file deleted. If
erasing, programming or verifying fails, or power is lost on the way, the
old application may already be gone: the file stays on the card, the red
LED comes on and the bootloader stops, so the next reset tries the whole
update again. It never branches into a half-written image.

Handing over means silencing SysTick and the interrupts, returning the clock
to the internal oscillator, pointing `VTOR` at the application, loading its
stack pointer and branching to its reset handler:

{{< include ../.codemd/bootjump.md >}}

The bootloader reports on USART2 in `sample:type:payload` lines:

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

Without a file, line 3 is `INFO:no_bootstrap`. Problems found before any
erase are `ERR` lines (`sd_init_failed`, `sd_mount_failed`,
`bootstrap_short`, `bootstrap_bad_magic`, `bootstrap_bad_header`,
`bootstrap_bad_address`, `bootstrap_bad_length`, `bootstrap_bad_crc`,
`bootstrap_bad_vector`, `bootstrap_io`), after which the application
starts. `erase_failed`, `program_failed`, `verify_failed`, `app_invalid` and
`clock_switch_failed` are followed by a halt.

| LED            | Meaning |
|----------------|---------|
| Blue           | bootloader running; off at the hand-over |
| Orange         | erase and program in progress |
| Red (and blue) | halted; the application did not start |

On FAT32 the delete frees the file's clusters but does not update the
FSInfo free-cluster hint. A PC disk check reports the stale count, which is
harmless.

### Testing on the host

`tests/host` builds the real `bootloader.adb`, `fat.adb` and `crc32.adb`
with a native compiler against simulated flash (same sector map and erase
rules) and an SD card that is an image file. `run_tests.py` creates FAT12,
FAT16 and FAT32 images, with and without a partition table, and checks the
update, every rejection, a power cut while programming and a file left
behind. It also compares the Ada CRC with the Python one. These tests say
nothing about the SPI, flash controller, clock or LED code; that needs the
board.

```bash
gprbuild -P tests/host/sim.gpr          # native GNAT
python3 tests/host/run_tests.py bin/weather.bin
```

## Build and flash

The crate builds both programs, `bin/weather` and `bin/bootloader`. It asks
for GNAT 15 or later (`gnat_arm_elf >= 15` in `alire.toml`).

```bash
cd 12_spiproj
(cd messages ; source build.sh)    # regenerate c_src/weather.pb.[ch]
alr build                          # bin/weather and bin/bootloader
alr exec -- ./build_images.sh      # window checks, .bin files, bin/bootstrap
```

A new board needs both images once, through the ST-LINK:

{{< include ../.codemd/flashsh.md >}}

```bash
./flash.sh          # bootloader, then weather
./flash.sh app      # weather only
./flash.sh boot     # bootloader only
```

OpenOCD erases only the sectors each ELF file covers. After that the
application can be updated from the card: copy `bin/bootstrap` to the root
of the card, named `bootstrap`, insert it and reset.
