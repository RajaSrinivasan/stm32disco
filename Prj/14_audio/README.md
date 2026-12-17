# 14_audio - tonelib songs on the on-board headphone jack

Plays notes and songs from **tonelib** (the portable synthesizer in
[ada23/audio-library](https://gitlab.com/ada23/audio-library)) through the
Discovery board's own audio path: STM32F407 I2S3 -> CS43L22 DAC -> 3.5 mm
headphone jack (CN5). Pure Ada, Ada_Drivers_Library, Alire.

> Named **14_audio**, not 12_audio: `Prj/12_spiproj` already uses 12 and
> `13_watchdog` is open as MR !22.

Standalone image at `0x08000000`; no bootloader.

## What the demo does

Forever, in a loop:

1. C major scale C4 .. C5 on the flute; the **blue LED (PD15)** toggles on each note.
2. *Ode to Joy*: flute melody (panned left), violin harmony (panned right), sine bass (center).
3. Pan sweep: square wave from hard left to hard right.
4. Logs the DMA statistics, waits 2 s, starts again.

The **green LED (PD12)** blinks at 1 Hz all the time (`toolkit.led.health`),
so you can see the program is alive even with the headphones unplugged.

Log (`toolkit.logs`, USART2, 115200 8N1) looks like:

```
14_audio ...: tonelib on CS43L22 headphone jack, stereo 256 frames per DMA half
codec up, CS43L22 ID register 227 (expect 224 .. 231)
pass 1: scale
pass 1: Ode to Joy
pass 1: pan sweep left to right
DMA halves filled 4321, late 0
```

`late` must stay 0: it counts refills that missed the 5.3 ms deadline (audible clicks).
An ID outside 224 .. 231 (0xE0 .. 0xE7) means the codec did not answer on I2C1.

## Wiring

**None for audio.** Plug headphones (or powered speakers) straight into the
3.5 mm jack. Everything below is on the Discovery PCB:

| Function | Pin | Notes |
|---|---|---|
| I2S3 MCK (master clock to CS43L22) | PC7 | AF6 |
| I2S3 SCK (bit clock) | PC10 | AF6 |
| I2S3 SD (data) | PC12 | AF6 |
| I2S3 WS (L/R clock) | PA4 | AF6 |
| CS43L22 reset | PD4 | GPIO out |
| CS43L22 control, I2C1 SCL / SDA | PB6 / PB9 | 100 kHz, AF4 |
| Text log, USART2 TX / RX | PA2 / PA3 | 115200 8N1 |
| Green LED (alive), blue LED (notes) | PD12, PD15 | |

Supply: the CS43L22 is powered from the board's own 3.3 V rail; no external
supply. For the log, connect a **3.3 V** USB-serial adapter: its RX to PA2
(P1-14), its GND to board GND. **Do not use a 5 V TTL adapter** and do not
put 5 V on any of the pins above: the STM32 I/O and the CS43L22 are 3.3 V
parts.

Conflicts: I2S3 *is* the SPI3 peripheral, so SPI3 cannot be used while audio
runs (12_spiproj uses SPI2, which is free). I2C1 (PB6/PB9) is shared with
the codec; other I2C1 devices must have different addresses (CS43L22 is
0x94/0x4A). PA4 cannot be used as DAC/ADC input. DMA1 Stream 5 is taken.

## How it is built

```
audio-library/            git submodule (top of this repo), tonelib sources
Prj/14_audio/
  tonelib_board.gpr       builds audio-library/src as a static library
  audio.gpr               the application (with toolkit, common, tonelib_board)
  src/tonelib_stm32f4.*   board sink: I2S3 + DMA + CS43L22
  src/audio.adb           demo main
```

* **Board sink `Tonelib_STM32F4`** (`src/tonelib_stm32f4.ads`) calls ADL's
  `STM32.Board.Initialize_Audio` (I2S3 master transmit, 48 kHz, 16-bit
  Philips, PLLI2S; CS43L22 reset on PD4 and init over I2C1), then streams
  with **DMA1 Stream 5, channel 0 (SPI3_TX)** in circular double-buffer mode.
  On each transfer-complete interrupt a feeder task (priority
  `System.Priority'Last`) refills the half that just finished with
  `Tonelib.Render.Fill_Frames`. The renderer lives in a protected object,
  so `Play_Note` / `Play_Song` / `Busy` are safe from any task.
* **DMA double buffer: 2 x 256 stereo frames x 4 bytes = 2 KB** (5.33 ms per
  half). The compile-time switch `Tonelib_STM32F4.Output` selects
  `Stereo` (default, per-voice pan) or `Mono_Downmix` (`Fill_Samples`,
  same signal on L and R, 2 x 128 frames = **1 KB**, rendered in place).
* **Why `tonelib_board.gpr` and not `with "tonelib.gpr"`:** tonelib's own
  project applies `tonelib.adc` (or `tonelib_host.adc`), whose
  restrictions (`Max_Tasks => 0`, `No_Protected_Types`, ...) are
  partition-wide: gnatbind then rejects the toolkit and this sink, which use
  tasks and protected objects ("tonelib.ads has restriction Max_Tasks => 0").
  `tonelib_board.gpr` compiles the same submodule sources at `-O2`
  without those pragmas; audio-library's CI still checks the core against
  the full restriction set.

Sizes (GNAT 16.1 arm-elf, development profile): whole image Flash
~174 KB, RAM ~38 KB. Of that, tonelib is ~17 KB Flash (11 KB wavetables and
pan LUT, 4.5 KB code), the sink ~3 KB Flash and ~5 KB RAM (2 KB DMA buffers,
feeder task stack, renderer).

## Build and flash

The audio-library submodule must be checked out:

```sh
git submodule update --init audio-library
cd Prj/00_toolkit && alr build && cd ../14_audio
alr build
alr exec -- ./build_images.sh   # bin/audio.bin, sizes in bin/audio.size.txt
./flash.sh                      # OpenOCD + ST-LINK
```

Volume: `Tonelib_STM32F4.Start (Initial_Volume => 60)` in `src/audio.adb`
(0 .. 100). **Start with the headphones off your ears** and lower it if it is
too loud.

CI: job `build_14_audio` builds it and keeps `bin/` (ELF, .bin, .map,
size) and its logs as artifacts (when: always, 30 days).
