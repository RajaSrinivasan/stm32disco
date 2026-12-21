# 12_novram - non-volatile variables in top-of-Flash

The STM32F407 Discovery has no EEPROM. This projectlet keeps selected
variables (setpoints, PID gains, sample period, heater enable) across
reset by combining:

1. a **RAM shadow** in SRAM for normal reads and writes,
2. a **per-variable CRC** from the STM32 hardware CRC unit (`toolkit.crc`),
3. a **link-time NOVRAM window** in the highest Flash sectors, with
   ping-pong commits so a power loss during erase/program keeps the
   previous snapshot.

Standalone image at `0x08000000`. CLI on USART1 (PB6/PB7); text log on
USART2 (PA2/PA3), both 115200 8N1.

## Memory map

STM32F407VG Flash is 1 MiB at `0x08000000`–`0x080FFFFF`.

| Region | Sectors | Address | Size |
|--------|---------|---------|------|
| Code, rodata, data load image | 0–9 | `0x08000000`–`0x080BFFFF` | 768 KiB |
| NOVRAM bank A | 10 | `0x080C0000`–`0x080DFFFF` | 128 KiB |
| NOVRAM bank B | 11 | `0x080E0000`–`0x080FFFFF` | 128 KiB |

`ld/novram_rom.ld` shrinks the linker `flash` region to 768 KiB, names a
`novram` region for the top 256 KiB, and exports `__novram_start`,
`__novram_length`, `__novram_end`, `__novram_bank_a`, `__novram_bank_b`.
The link fails if the load image would enter sector 10. The NOVRAM
window is **not** a loadable section, so programming the ELF (or a
`.bin` of the code window) does not erase stored values.

`alire.toml` sets `LOADER = "USER"` so the runtime does not also pass
`common-ROM.ld` (that script maps the whole 1 MiB as code Flash).

## CRC scheme

Each record stores the key, payload length, payload, and a CRC-32 of
`(key field, lengths, payload)` computed with `toolkit.crc` (the
STM32 CRC peripheral).

- **Read (`Value`)**: the Flash record is fetched, the CRC is recomputed,
  and on a match the RAM shadow is refreshed. On a missing record,
  erased Flash (`0xFF`), or CRC mismatch, the declared default is
  loaded and the status is `Defaulted` or `CRC_Error`.
- **Write (`Set`)**: the RAM shadow is updated, a new CRC is computed,
  and a full snapshot is committed to the inactive bank.

The bank header (`NVRM`, sequence, count) has its own CRC. On boot the
valid bank with the higher sequence is used.

## Wear and commit strategy

A commit erases the inactive 128 KiB sector and writes the header plus
one 56-byte record per registered variable, then switches the active
bank. The previous bank stays intact until the new header CRC verifies,
so a reset mid-commit falls back to the last good snapshot.

Unchanged `Set` still commits in this demo (simple and easy to follow).
Sectors 10 and 11 share the wear: each commit uses the other bank.
STM32F4 Flash is rated for about 10 000 erase cycles per sector.

Do not call `Set` from an interrupt handler. Erasing a 128 KiB sector
stalls the core for on the order of a second; interrupts are masked for
the duration of the Flash operation.

## Declaring a non-volatile variable

```ada
with Novram.Variable;

package Oven_Setpoint is new Novram.Variable
  (Item => Float, Default_Value => 180.0, Key => "oven_sp",
   Kind => Novram.Kind_Float);

Target := Oven_Setpoint.Value;  --  CRC checked
Oven_Setpoint.Set (200.0);      --  new CRC, ping-pong commit
```

`Item` must be a definite type of at most 32 bytes. Instantiate one
package per variable; elaboration registers the key, default, and RAM
shadow. Call `Novram.Initialize` once at start-up (the first `Value` /
`Set` also initializes). Keys must be unique and at most 16 characters.

## Demo CLI (USART1)

```
help
nv list
nv get oven_sp
nv set oven_sp 200.0
nv set pid_kp 1.5
nv status
nv verify
nv corrupt oven_sp     # next get reports CRC_Error and 180.0
nv defaults            # erase both banks, restore declared defaults
```

After `nv set`, reset the board: `nv get` should show the stored value
(`Restored`), not the default.

## Wiring

| Signal | Pin | Header | Goes to |
|--------|-----|--------|---------|
| CLI TX / RX | PB6 / PB7 | USART1 | USB-serial adapter |
| Text log TX / RX | PA2 / PA3 | USART2 | USB-serial adapter |
| GND | GND | | common ground |

USB-serial adapters must be **3.3 V logic**. The board is powered over
USB (ST-LINK). Green LED PD12 is the toolkit health blinker.

## Build and flash

```
python3 workflow.py build 12_novram
# or:
cd Prj/00_toolkit && alr build
cd ../12_novram && alr build && alr exec -- ./build_images.sh
./flash.sh            # OpenOCD + ST-LINK, programs bin/novram (ELF)
```

Flash the **ELF** (`bin/novram`), not a `.bin` that has been padded out
to 1 MiB. `build_images.sh` checks the map symbols and load segments.

Needs GNAT `gnat_arm_elf` 15 or later (built with 16.1).

## Files

* `ld/novram_rom.ld` - code window + NOVRAM symbols
* `src/flash_if.ads/.adb` - STM32F4 unlock / erase / program / lock
* `src/novram.ads/.adb` - banks, records, CRC, ping-pong commit
* `src/novram-variable.ads/.adb` - generic transparent variable
* `src/demo_vars.ads` - sample setpoints and tuning parameters
* `src/console.*`, `src/cmd.*`, `src/novram_app.adb` - CLI demo
