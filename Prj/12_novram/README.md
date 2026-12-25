# 12_novram - non-volatile variables in top-of-Flash

The STM32F407 Discovery has no EEPROM. This projectlet keeps selected
variables (setpoints, PID gains, sample period, heater enable) across
reset by combining:

1. a **RAM shadow** in SRAM for normal reads and writes,
2. a **per-variable CRC** from the STM32 hardware CRC unit (`toolkit.crc`),
3. a **link-time NOVRAM window** in the highest Flash sectors, with
   ping-pong commits so a power loss during erase/program keeps the
   previous snapshot.

Standalone image at `0x08000000`. Console output and USART1 setup use
`toolkit.cli` (`Initialize`, `Put`, `Put_Line`, `New_Line`, `COM_cli`) on
PB6/PB7; text log on USART2 (PA2/PA3), both 115200 8N1. The prompt is
`nv> `. The `nv` commands live in `toolkit.novram.cli`. This application
calls `toolkit.novram.cli.Register`, which attaches `nv` through
`toolkit.cli.cmd.Register`. The receive loop stays here because
`toolkit.cli.Receive` is not public, and the prompt is `nv> ` rather
than `cli> `. Each line is dispatched with `toolkit.cli.cmd.Execute`,
so `help`, `version`, `date`, `time`, the other toolkit commands, and
`nv` stay available.

## Memory map

STM32F407VG Flash is 1 MiB at `0x08000000`–`0x080FFFFF`.

| Region | Sectors | Address | Size |
|--------|---------|---------|------|
| Code, rodata, data load image | 0–9 | `0x08000000`–`0x080BFFFF` | 768 KiB |
| NOVRAM bank A | 10 | `0x080C0000`–`0x080DFFFF` | 128 KiB |
| NOVRAM bank B | 11 | `0x080E0000`–`0x080FFFFF` | 128 KiB |

`../00_toolkit/etc/novram_rom.ld` shrinks the linker `flash` region to 768 KiB, names a
`novram` region for the top 256 KiB, and exports `__novram_start`,
`__novram_length`, `__novram_end`, `__novram_bank_a`, `__novram_bank_b`.
The link fails if the load image would enter sector 10. The NOVRAM
window is **not** a loadable section, so programming the ELF (or a
`.bin` of the code window) does not erase stored values.

`alire.toml` sets `LOADER = "USER"` so the runtime does not also pass
`common-ROM.ld` (that script maps the whole 1 MiB as code Flash).

## Database header

Each bank starts with a 64-byte header, design version 1:

| Field | Meaning |
|-------|---------|
| Magic `NVRM` | image marker |
| Version | `toolkit.novram.Design_Version` (currently 1) |
| Flags | must be 0. Bit 0 is reserved for a future encrypted image |
| Name | database name, up to 16 characters (`disco` in the demo) |
| Created | RTC stamp captured the first time this database is written |
| Sequence | commit counter; the higher valid bank wins |
| Slots available / occupied | `Max_Slots` (16) and how many records follow |
| Contents CRC | CRC-32 of the record bytes, separate from each record's CRC |
| Header CRC | CRC-32 of the header with the CRC word itself left out |
| Last commit | RTC stamp of this snapshot |

A bank whose version, name, or flags do not match this firmware is left
intact. `Initialize` reports the mismatch, and every later NOVRAM
operation (reads, writes, commits, corrupt, and any Flash effect of
bind/register) fails until an explicit wipe. The wipe is `nv defaults`
(`toolkit.novram.Restore_Defaults`). Bump `Design_Version` when the on-Flash
layout changes; do not expect the firmware to erase the old image.
Erased Flash (`0xFF`) is a first boot, not a version mismatch.

Encryption is not implemented. A future version can set `Flag_Encrypted`
and store ciphertext. This firmware treats any non-zero flags as an
image it must not decode, reports a mismatch, and leaves the banks
untouched.

## CRC scheme

Each record stores the key, payload length, payload, and a CRC-32 of
`(key field, lengths, payload)` computed with `toolkit.crc` (the
STM32 CRC peripheral). A payload may be a scalar or a definite record;
the CRC covers the whole value.

- **Read (`Value`)**: the Flash record is fetched, the CRC is recomputed,
  and on a match the RAM shadow is refreshed. On a missing record,
  erased Flash (`0xFF`), or CRC mismatch, the declared default is
  loaded and the status is `Defaulted` or `CRC_Error`.
- **Write (`Set`)**: the RAM shadow is updated, a new per-value CRC and
  a new contents CRC are computed, and a full snapshot is committed to
  the inactive bank.

The header has its own CRC. On boot the compatible bank with the higher
sequence and a matching contents CRC is used.

## Wear and commit strategy

A commit erases the inactive 128 KiB sector and writes the header plus
one 88-byte record per registered variable, then switches the active
bank. The previous bank stays intact until the new header CRC verifies,
so a reset mid-commit falls back to the last good snapshot.

Unchanged `Set` still commits in this demo (simple and easy to follow).
Sectors 10 and 11 share the wear: each commit uses the other bank.
STM32F4 Flash is rated for about 10 000 erase cycles per sector.

Do not call `Set` from an interrupt handler. Erasing a 128 KiB sector
stalls the core for on the order of a second; interrupts are masked for
the duration of the Flash operation.

## Declaring a non-volatile variable

Instantiate `toolkit.novram.slots` once per type. Each variable is an object.
`Bind` registers it; call `toolkit.novram.Initialize` after every `Bind`.

```ada
package Float_NV is new toolkit.novram.slots
  (Item => Float, Kind => toolkit.novram.Kind_Float);

Oven_Setpoint : Float_NV.Variable;
...
Float_NV.Bind (Oven_Setpoint, "oven_sp", 180.0);
toolkit.novram.Initialize ("disco");

Target := Oven_Setpoint.Value;  --  CRC checked
Oven_Setpoint.Set (200.0);      --  new CRC, ping-pong commit
```

A record is one slot. Its CRC covers the whole representation:

```ada
type Pid_Gains is record
   Kp : Float := 1.25;
   Ki : Float := 0.05;
end record;

package Pid_NV is new toolkit.novram.slots
  (Item => Pid_Gains, Kind => toolkit.novram.Kind_Record);
Pid : Pid_NV.Variable;
Pid_NV.Bind (Pid, "pid", (Kp => 1.25, Ki => 0.05));
```

`Item` must be definite and at most 64 bytes. Keys are unique and at
most 16 characters. The database name is at most 16 characters.

Another application uses the same store by linking
`Prj/00_toolkit/etc/novram_rom.ld` with `LOADER = "USER"`, declaring its
own `toolkit.novram.slots` objects, calling `toolkit.novram.Initialize`,
and calling `toolkit.novram.cli.Register` if it wants the `nv` console
commands. The demo variables and this application stay in `12_novram`.

## Demo CLI (USART1, `toolkit.cli` output)

The prompt is `nv> `. Toolkit commands (`help`, `version`, `date`,
`time`, `random`, `crc`, `i2c enum`, `led`) run through
`toolkit.cli.cmd`. NOVRAM commands come from `toolkit.novram.cli`:

```
nv list
nv get oven_sp
nv set oven_sp 200.0
nv set pid 1.5 0.08
nv status              # name, version, created, slots, contents CRC
nv verify
nv corrupt oven_sp     # next get reports CRC_Error and 180.0
nv defaults            # wipe both banks, restore declared defaults
nv dump
```

After `nv set`, reset the board: `nv get` should show the stored value
(`Restored`), not the default.

If the stored header does not match this firmware, boot logs a mismatch
and leaves both banks unchanged. `nv status` shows `mismatch TRUE`, the
stored name/version/flags, and the firmware identity. `nv get`,
`nv set`, `nv list`, `nv verify`, and `nv corrupt` print the mismatch
and fail. `nv dump` still shows the mismatched header. `nv defaults`
is the explicit wipe that rebuilds from the declared defaults.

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

* `../00_toolkit/etc/novram_rom.ld` - code window + NOVRAM symbols, shared by any app that uses `toolkit.novram`
* `../00_toolkit/src/toolkit-flash.ads/.adb` - STM32F4 unlock / erase / program / lock
* `../00_toolkit/src/toolkit-novram.ads/.adb` - banks, records, CRC, ping-pong commit
* `../00_toolkit/src/toolkit-novram-slots.ads/.adb` - one generic per type; variables are objects
* `../00_toolkit/src/toolkit-novram-cli.ads/.adb` - `nv` console commands
* `src/demo_vars.ads/.adb` - setpoints, a Pid_Gains record, period, heater
* `src/novram_app.adb` - demo application; registers `nv` and keeps the `nv> ` console
