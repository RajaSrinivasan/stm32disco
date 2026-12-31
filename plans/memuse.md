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

## Checks

1. Build both `Prj/02_cli` (runtime linker script) and `Prj/12_novram` (`novram_rom.ld`). Confirm that both link and that weak symbols resolve as expected.
2. Run `memuse` on the board with each of those images. Compare its output with `arm-eabi-objdump -h` and `arm-eabi-size -A` on the **same ELF**, using `arm-eabi-nm -n` for the individual linker symbols. Save the console output and tool output together.
   - The ELF `.bss` section also contains the interrupt stacks and main stack, so compare it with the sum of those three displayed rows, including alignment padding. Its size does not necessarily include the heap.
   - For `.data` and `.ccmdata`, compare the displayed flash load address with the ELF LMA and the displayed start with the VMA.
   - Allow for the difference between inclusive displayed ends and exclusive linker ends.
3. Confirm that `help` lists `memuse` and that existing commands still work.

### Optional CI follow-up

An optional later step could save `arm-eabi-size -A` output for each application as a CI artifact. Every CI job should save its test runs and outputs as artifacts, always, including on failure. This would be a workflow change requiring Raja's approval and a token with workflow scope. It is a follow-up only; neither this plan nor the initial implementation changes `.github/workflows` or `.gitlab-ci.yml`.

## Documentation

- Add markers around the new command and the relevant `toolkit.memmap` code, in the existing form:
  `-- codemd: begin segment=cmdmemuse caption="memuse : list memory segments of the running image"`
  and `-- codemd: end`.
- Generate the fragments as for the other commands and include them in `Prj/02_cli/doc/cli.md`.
- Add `memuse` to the list of built-in commands in `Prj/00_toolkit/README.md`.

## Out of scope and open questions

- **Changed from the initial proposal:** the flash start uses `0x08000000` instead of `__vectors`, for the reason given above.
- **Changed from the initial proposal:** an additional weak `__rodata_start` symbol separates unwind and initialization sections from the actual `.rodata`. If Raja prefers only two rows, `.rodata` can instead start at `__text_end` and be labeled as also containing those intermediate sections.
- **To verify during implementation:** that `pragma Weak_External` resolves absent symbols to address zero with the ARM toolchain used for these projects, including optimized builds. If it does not, resolve this before merging the implementation.
- Archived bootloader and application images in `Prj/attic` use their own linker scripts and may start at a different flash address. They are outside the initial scope; check them before extending `memuse` to those images. RAM-loaded images and native builds are also out of scope.
- Live heap allocation, stack high-water marks, and individual task stack usage are out of scope. This command reports the static layout defined at link time.
