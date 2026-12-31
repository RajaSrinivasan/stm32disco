# Plan: `memuse` CLI command

Status: proposed. This document is a plan only; implementation follows separately after review.

## Goal

Add a `memuse` command to `toolkit.cli` that lists each segment of the running STM32F407VG image, with its start address, end address, and size: `.text` (or combined code and constants), `.rodata` where separable, `.data`, `.ccmdata`, `.bss`, interrupt stacks, main stack, and heap. Follow the table with flash and RAM totals.

## Design

### New package `toolkit.memmap`

Add `Prj/00_toolkit/src/toolkit-memmap.ads` and `toolkit-memmap.adb`. The toolkit project already compiles everything in `src/`, so no GPR change is needed.

- Import each required linker symbol with `pragma Import`, giving the linker symbol name. Use the imported object's **address** as the numeric value. Never read the contents at that address.
- Use `Interfaces.Unsigned_32` for addresses and sizes, converting with `System.Storage_Elements.To_Integer`.
- Return a small, fixed-size table of segments, each with a name, start, size, end, and an optional flash load address. Other code can use this table without going through the CLI. Avoid heap allocation.
- Also return the flash and main RAM totals from this package.

**Existing import pattern.** On current `main`, `toolkit.novram` (`Prj/00_toolkit/src/toolkit-novram*`) stores its flash locations as constants such as `Novram_Start` in `toolkit-novram.ads`; it no longer imports linker symbols. Before commit `09a68cf`, the NOVRAM code did import them in `Prj/12_novram/src/novram_map.adb` (see `85e2cf5`). Follow that pattern, which also survives in `Prj/attic/11_2_bootloader/src/flashprog.adb`:

```ada
--  Illustrative import for toolkit.memmap.
Data_Start_Mark : Interfaces.Unsigned_8;
pragma Import (C, Data_Start_Mark, "__data_start");

--  The value is the address of Data_Start_Mark:
--  Unsigned_32 (System.Storage_Elements.To_Integer (Data_Start_Mark'Address))
```

The former NOVRAM code declared the same byte markers with the `Import` aspect. The parent package `Toolkit` (`toolkit.ads`) also declares some linker imports, but `__flash_start` and `__flash_end`, which it declares there, are not defined by either linker script checked below. Do not use those two symbols.

### Built-in command

- Add `memuse` next to `version` in `Prj/00_toolkit/src/toolkit-cli-cmd.adb`: dispatch it in `Execute`, add it to `Is_Builtin` so projects cannot register the same name, and add a help line, for example `memuse - List memory segments of the running image`.
- The command takes no arguments. It only formats and prints the information from `toolkit.memmap`.
- No project registration is needed, and existing project sources remain unchanged.

## Verified linker and startup symbols

Checked against the installed GNAT ARM ELF 16.1.0 `embedded-stm32f4` runtime (the runtime used by `Prj/common.gpr`) and `Prj/00_toolkit/etc/novram_rom.ld` on `main` (`fa920bf`). The same results were found in the GNAT 13.2.1 and 14.2.1 `embedded-stm32f4` runtimes.

### Initial vector table

The runtime startup file `gnat/start-rom.S` does **not** define `__vectors`. The first label in its `.vectors` input section is `__vectors0`, a local symbol at the start of flash.

A global `__vectors` does exist, but it is the **second** vector table, defined in `gnarl/handler.S` under `.text`. The tasking runtime switches VTOR to this table. In an existing linked image, `__vectors0` was `0x08000000` and `__vectors` was `0x0802F800`. Using `__vectors` would therefore skip the beginning of the image, and a fallback that triggers only when `__vectors` is undefined would never trigger.

**Revised approach:** start the report at `0x08000000`. Both linker scripts place flash there: the runtime's `memory-map.ld` sets `flash` origin to `0x08000000`, and `novram_rom.ld` does the same and asserts `ADDR(.text) == ORIGIN(flash)`. Do not import `__vectors`. (A fixed linker expression such as `ADDR(.text)` cannot be imported directly by Ada unless a named symbol is exported for it.)

### Segment boundaries

All 15 of the following boundary and load symbols are defined, with the same meaning and defining expressions, in both the runtime `ld/common-ROM.ld` and `Prj/00_toolkit/etc/novram_rom.ld`. Each end symbol is the address just past the segment.

| Displayed segment | Start | Exclusive end | Notes |
|---|---|---|---|
| `code+const` | `0x08000000` | `__rom_end` | Initial vectors, code, unwind and initialization data, and read-only constants. `__rom_end` is the end of `.rodata`, not the end of the whole flash image. |
| `.data (ram)` | `__data_start` | `__data_end` | Flash copy at `__data_load`. |
| `.ccmdata` | `__ccmdata_start` | `__ccmdata_end` | CCM RAM; flash copy at `__ccmdata_load`. |
| `.bss` | `__bss_start` | `__bss_end` | |
| `irq stacks` | `__interrupt_stack_start` | `__interrupt_stack_end` | |
| `main stack` | `__stack_start` | `__stack_end` | Default 4 KiB unless overridden by `__stack_size`. |
| `heap (free)` | `__heap_start` | `__heap_end` | RAM remaining after the stacks. This is the size reserved for the heap, not a measurement of currently unallocated heap blocks. |

`__code_flash_end` exists only in `novram_rom.ld`, where it is `0x080C0000` (exclusive). Neither script currently defines `__text_end`, and the runtime script has no `.text`/`.rodata` boundary symbol.

Memory capacities are 1024 KiB flash (768 KiB code flash with the NOVRAM script), 128 KiB main RAM at `0x20000000`, and 64 KiB CCM RAM at `0x10000000`.

### Splitting code and constants

- By default, show one `code+const` row.
- Add `__text_end = .;` immediately before the closing brace of `.text` in `Prj/00_toolkit/etc/novram_rom.ld`.
- Since several sections (`.ARM.extab`, `.ARM.exidx`, initialization arrays, and others) sit between `.text` and `.rodata`, also add `__rodata_start = .;` at the beginning of `.rodata` in the same script.
- Import these optional symbols, and `__code_flash_end`, with `pragma Import` plus `pragma Weak_External`. When a weak symbol's address is zero, treat it as absent.
- Images linked with the NOVRAM script show `.text` from flash start to `__text_end`, a `flash other` row for the intermediate sections (only if nonempty), and `.rodata` from `__rodata_start` to `__rom_end`. Images linked with the runtime script still link and show the combined row.

## Output

Example output only; all addresses and sizes below, including where `...` appears, are illustrative:

```text
memuse
Segment      Start       End         Size
code+const   0x08000000  0x08012F3B   77,628
.data (ram)  0x20000000  0x2000049F    1,184   load 0x08012F3C
.ccmdata     0x10000000  -                 0
.bss         0x200004A0  0x20003A17   13,688
irq stacks   ...
main stack   ...
heap (free)  ...
Flash used 78,812 of 786,432 (10%)   RAM used ... of 131,072
Task stacks are included in .bss.
```

- End is the **last byte**: start + size - 1. Sizes are in bytes. Linker symbols and ELF tools give the address after the segment, so their endpoints differ by one.
- An empty segment shows size `0` and `-` in the End column. Omit its load address.
- Print addresses as `0x` followed by eight hex digits (the existing `Hex.Image` can format them) and sizes with thousands separators.
- Task stacks live inside `.bss` and are already counted there. Print a note saying so.

### Totals

- **Flash used** = `(__ccmdata_load + size of .ccmdata) - 0x08000000`. This includes code and constants, the flash copies of `.data` and `.ccmdata`, and any padding between them. It is the same flash end that `novram_rom.ld` calls `__flash_image_end`. Do not stop at `__rom_end`, and do not derive the end from unused ELF load addresses of empty sections.
- **Flash limit** = `__code_flash_end - 0x08000000` when that weak symbol is present (768 KiB = 786,432 bytes with the NOVRAM script); otherwise 1 MiB = 1,048,576 bytes. The reserved 256 KiB NOVRAM area is not counted as code flash.
- **Main RAM used** = `__heap_start - 0x20000000`, out of 131,072 bytes. This counts `.data`, `.bss`, both reserved stacks, and alignment padding, without counting anything twice.
- CCM is separate from main RAM and is not included in the main RAM total. Optionally add a one-line CCM summary showing the `.ccmdata` size out of 65,536 bytes.

## `memcrc`: CRC and timing for each segment

### Command

Add a built-in `memcrc` command to `toolkit.cli.cmd`, with a help line, a dispatcher entry, and an entry in `Is_Builtin`, just like `memuse`. No project registration is needed. It uses the same segment table returned by `toolkit.memmap` and computes an independent CRC over each segment from its start through its inclusive end.

For each segment, print the segment name, start address, size, CRC, elapsed time in microseconds, and throughput in bytes per millisecond. End with a total line.

```text
memcrc                  -- all segments, once
memcrc <segment>        -- one segment, once
memcrc <count>          -- all segments, N times each
memcrc <segment> <count> -- one segment, N times
```

- Use single-word names: `code`, `text`, `other`, `rodata`, `data`, `data-flash`, `ccmdata`, `ccmdata-flash`, `bss`, `irq`, `stack`, and `heap`. `code` means the combined `code+const` row, or the whole code-and-constants flash range up to `__rom_end` when the linker splits that range.
- If a requested segment does not exist in the current image (for example `rodata` with the runtime linker script), list the available names. Reject unknown names, extra arguments, and invalid counts.
- In addition to the memory rows listed by `memuse`, add rows for the flash copies of `.data` and `.ccmdata`, derived from the same table's load addresses and sizes. These let the board compare the original initialized data with the host even after the RAM copies change.

### CRC implementation

1. **`toolkit.crc`** (`Prj/00_toolkit/src/toolkit-crc.ads/.adb`) already drives the STM32F4 hardware CRC unit directly through `STM32_SVD.CRC`, and enables its clock when the package elaborates. It computes a **32-bit CRC** with polynomial **0x04C11DB7**, initial value **0xFFFFFFFF**, left-shifting (no reflection), and no final XOR. Each word is four bytes read in little-endian order. A final 1 to 3 bytes are packed into the low bytes of a word padded with zeros.
   - `Calculate (DataPtr : System.Address; Length : Positive)` already computes a CRC directly over any raw address range in flash or RAM, without copying the whole range. Other overloads take a single word or a block of words.
   - It is **not incremental through its public API**: every call resets the peripheral. The hardware itself accumulates successive words, but the reset and feed helpers are private. No incremental API is needed here, because one call covers an entire segment. Separately calling `Calculate` on several chunks and combining the results would not give the CRC of the whole range.
   - `Length` is `Positive`, so skip empty segments instead of calling it with zero.
2. **Ada_Drivers_Library** provides `STM32.CRC` in `arch/ARM/STM32/drivers/crc_stm32f4/`, which is included by the STM32F407 Discovery full project (checked at the pinned ADL commit `52d4596`). It uses the same hardware unit. `Reset_Calculator`, repeated `Update_CRC` calls, and `Value` allow incremental calculation over words or arrays of 32-, 16-, or 8-bit values. `STM32.CRC.DMA` adds DMA transfers. The 8-bit and 16-bit overloads send each element to the CRC register as a separate value, so feeding individual bytes does not match packing four bytes into one word. The caller must also enable the peripheral clock.
   - `Prj/04_crc/NOTES.md` records an earlier problem: "STM32.CRC was faulty because it was not updating the register at the hardware address". The pinned ADL now maps `STM32.Device.CRC_Unit` to the CRC base address, and the cause of that earlier problem was not reinvestigated.

**Default: use `toolkit.crc` unchanged.** It already implements exactly the required raw-memory CRC with correct handling of trailing bytes, and the existing `crc` CLI command and `toolkit.novram` use the same algorithm.

**Do not add a second CRC option in the first version.** `STM32.CRC` drives the same peripheral and gives the same word-wise result, so offering it would add another command mode without a new capability. A standard byte-oriented CRC-32 option could be added later if host compatibility without conversion becomes important.

The hardware CRC processes 32-bit words without reflection. **It will not match the standard CRC-32** computed on a host (for example Python's `zlib.crc32`, which uses reflected input and output and a final XOR) unless the host matches the STM32 processing, including byte order and padding.

### Timing

- Record `Ada.Real_Time.Clock` immediately before and after each call to `Calculate`. Exclude serial output, so the 115,200-baud console does not dominate the measurement.
- Report elapsed time in microseconds by converting the difference with `Ada.Real_Time.To_Duration` to microseconds. Report throughput as **bytes per millisecond** = size × 1,000 / elapsed microseconds. Use 64-bit arithmetic for throughput and totals, and print `-` if the elapsed time rounds to zero.
- **Clock resolution:** in GNAT 16.1.0 `embedded-stm32f4`, the clock runs from the unscaled SysTick counter at 168,000,000 ticks per second, so one tick is about **5.95 ns** (`s-bbpara.ads`, `s-bbbopa.ads`, `s-bbbosu.adb`). SysTick interrupts occur every 1 ms, but the runtime also reads the current counter. Reading the clock itself takes longer than one tick, and the reported value is rounded to microseconds.
- The CLI task can be preempted by other tasks and interrupts. The reported times are wall-clock times and therefore **approximate**. Do not disable interrupts during the CRC.
- **Repeats:** the optional count N defaults to 1. Accept 1 through 100. Reset and compute the segment again for each run, then report the average time per run and the CRC of the first run. If repeated CRCs of the same segment differ, mark the row as changed.
- The **Total** line sums the sizes and average times of the displayed rows and computes overall throughput from those sums. Its CRC column shows `-`, because the rows are separate, sometimes overlapping copies; there is no single meaningful CRC over all of them.

### Meaning of each segment

- **Stable flash contents:** `code+const` (or `.text`, `flash other`, and `.rodata` when split), `.data (flash)`, and `.ccmdata (flash)` do not change while the program runs. Compare them with values computed on the host from the same ELF or binary.
- **Live RAM:** `.data (ram)`, `.ccmdata` in CCM RAM, `.bss`, the interrupt and main stacks, and the heap can change while the program runs. Their CRCs are **snapshots**, not an atomic view of all memory. Computing the CRC can itself change the stack used by the CLI task.
- Print a short note after the table stating which rows are snapshots.

### Host comparison

Generate a binary from the same ELF that was flashed:

```bash
arm-eabi-objcopy -O binary Prj/02_cli/bin/cli /tmp/cli.bin
```

A plain binary starts at `0x08000000` for these images, so a flash address corresponds to file offset `address - 0x08000000`. Use the same linker symbols printed by `arm-eabi-nm -n` to select the ranges:

```python
import sys
from pathlib import Path
sys.path.insert(0, "Prj/attic/11_shared/tools")
from elf_hashes import crc32_stm32

image = Path("/tmp/cli.bin").read_bytes()

def segment(name, start, size):
    offset = start - 0x08000000
    data = image[offset:offset + size]
    if len(data) != size:
        raise ValueError(f"{name}: range is outside the binary")
    print(f"{name}: 0x{crc32_stm32(data):08X}")

# Replace these illustrative addresses with values from the same ELF.
segment("code+const", 0x08000000, 77628)
segment(".data (flash)", 0x08012F3C, 1184)
```

- The archived `Prj/attic/11_shared/tools/elf_hashes.py` already has the matching `crc32_stm32` function. During implementation, reuse or move that function into an active host-tools location rather than depending permanently on the attic. Running that existing script directly is not sufficient: it hashes only the ELF `.text`, `.rodata`, and `.data` sections, which do not cover the combined `code+const` range.
- Alternatively, use pycrc with its `crc-32-mpeg` model (width 32, polynomial `0x04C11DB7`, initial value `0xFFFFFFFF`, no reflection, no final XOR). First reverse the bytes within each 4-byte word, padding any final partial word at the end with zeros. Without that reversal, pycrc's byte-by-byte result will differ. Generate the reversed file, then run `pycrc --model crc-32-mpeg --check-file reversed.bin` (or give the model arguments required by the installed version).
- Include the alignment padding that lies inside each displayed range. If a binary image starts at a different address, adjust the offsets.

### Estimated time for the heap

**Estimate only:** the heap can be up to 128 KiB, or 32,768 words. The STM32F4 CRC peripheral itself takes 4 AHB cycles per word, which would be about 0.78 ms at 168 MHz, but the software loop dominates. An existing `-Og` build of `toolkit.crc` assembles each word from four separate byte loads, with bounds checks, in a loop of roughly 30 instructions. Allowing roughly 40 to 100 cycles per word gives about **8 to 20 ms for 128 KiB**, or roughly **6,500 to 16,000 bytes per millisecond**. Preemption can increase this; flash reads may be slower because of wait states. Replace the estimate with measured values during board testing.

### Safety

- Reading the interrupt-stack, main-stack, and heap ranges is **safe**, because they are plain RAM. `memcrc` only reads memory and accepts only the named segments from the table.
- The NOVRAM sectors are **not in the table** and are not included.
- Empty segments are **skipped**: print their name with CRC and time shown as `-`, and do not call the CRC function.
- The CRC peripheral is shared by the `crc` command, `toolkit.novram`, and other callers. If another task uses it in the middle of a calculation, both results can be wrong. Check whether other tasks can use `toolkit.crc` concurrently; if they can, serialize all callers in `toolkit.crc` while keeping existing callers' behavior. Do not disable interrupts for an entire segment.

### Example output

Example output only; **all addresses, CRCs, sizes, and times below are illustrative**:

```text
memcrc
CRC: STM32 CRC-32 (0x04C11DB7), N=1
Segment         Start         Size   CRC          Time (us)   Bytes/ms
code+const      0x08000000    77628  0x3A91C042        19000       4086
.data (ram)     0x20000000     1184  0x81B2D6E0          280       4229
.data (flash)   0x08012F3C     1184  0x5C07A913          310       3819
.ccmdata        0x10000000        0  -                     -          -
.bss            0x200004A0    13688  0xD44E182B         3300       4148
irq stacks      0x20003A18     2048  0x0F6A73C5          500       4096
main stack      0x20004218     4096  0x92CD3108          990       4137
heap (free)     0x20005218    90216  0xB18F6A72        21500       4196
Total           -            190044  -                 45880       4142
Flash CRCs are stable; RAM CRCs are snapshots. Times are approximate.
```

## Checks

1. Build both `Prj/02_cli` (runtime linker script) and `Prj/12_novram` (`novram_rom.ld`). Confirm that both link and that weak symbols resolve as expected.
2. Run `memuse` on the board with each of those images. Compare its output with `arm-eabi-objdump -h` and `arm-eabi-size -A` on the **same ELF**, using `arm-eabi-nm -n` for the individual linker symbols. Save the console output and tool output together.
   - The ELF `.bss` section also contains the interrupt stacks and main stack, so compare it with the sum of those three displayed rows, including alignment padding. Its size does not necessarily include the heap.
   - For `.data` and `.ccmdata`, compare the displayed flash load address with the ELF LMA and the displayed start with the VMA.
   - Allow for the difference between inclusive displayed ends and exclusive linker ends.
3. Confirm that `help` lists `memuse` and `memcrc` and that existing commands still work.
4. In both `Prj/02_cli` and `Prj/12_novram`, run `memcrc` on the board and compare the `code+const` CRC (or the combined range, plus each split range in `12_novram`) with the host value computed from the **same ELF**. Also compare the flash copies of `.data` and `.ccmdata` when they are nonempty.
5. Record the elapsed times and throughput for each segment, including the heap, with the default single run and with a repeated run such as `memcrc heap 10`. Save the board output and host results together.
6. Check that a single-segment command matches the corresponding full run for flash, that empty segments are skipped, that invalid arguments are rejected, and that the existing `crc` command still returns its known test values.

### Optional CI follow-up

An optional later step could save `arm-eabi-size -A` output for each application as a CI artifact. Every CI job should save its test runs and outputs as artifacts, always, including on failure. This would be a workflow change requiring Raja's approval and a token with workflow scope. It is a follow-up only; neither this plan nor the initial implementation changes `.github/workflows` or `.gitlab-ci.yml`.

## Documentation

- Add markers around the new command and the relevant `toolkit.memmap` code, in the existing form:
  `-- codemd: begin segment=cmdmemuse caption="memuse : list memory segments of the running image"`
  and `-- codemd: end`.
- Add a corresponding `cmdmemcrc` segment for `memcrc`.
- Generate the fragments as for the other commands and include them in `Prj/02_cli/doc/cli.md`.
- Add `memuse` and `memcrc` to the list of built-in commands in `Prj/00_toolkit/README.md`.

## Out of scope and open questions

- **Changed from the initial proposal:** the flash start uses `0x08000000` instead of `__vectors`, for the reason given above.
- **Changed from the initial proposal:** an additional weak `__rodata_start` symbol separates unwind and initialization sections from the actual `.rodata`. If Raja prefers only two rows, `.rodata` can instead start at `__text_end` and be labeled as also containing those intermediate sections.
- **To verify during implementation:** that `pragma Weak_External` resolves absent symbols to address zero with the ARM toolchain used for these projects, including optimized builds. If it does not, resolve this before merging the implementation.
- Archived bootloader and application images in `Prj/attic` use their own linker scripts and may start at a different flash address. They are outside the initial scope; check them before extending `memuse` to those images. RAM-loaded images and native builds are also out of scope.
- Live heap allocation, stack high-water marks, and individual task stack usage are out of scope. `memuse` reports the static layout defined at link time; `memcrc` reads the contents of those ranges.
- **`memcrc` open questions:** confirm that including the extra flash-copy rows by default is preferred, and whether Raja wants a standard host-compatible CRC-32 as an additional option. Confirm during implementation whether concurrent access to the shared CRC peripheral needs serialization.
