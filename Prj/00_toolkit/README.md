# toolkit

Embedded support library for the STM32F407 Discovery projectlets.

## CLI project commands

`toolkit.cli` owns the USART1 console (PB6 TX, PB7 RX). `toolkit.cli.Service_Type`
reads a line and calls `toolkit.cli.cmd.Execute`. The built-in commands are
`help`, `version`, `random`, `date`, `time`, `led`, `crc`, `i2c`, `memuse`,
and `memcrc`.

### memuse

`memuse` lists the segments of the running image from the linker symbols:
`code+const`, or `.text`, `flash other` and `.rodata` when the image is linked
with `etc/novram_rom.ld`, then `.data (ram)`, `.ccmdata`, `.bss`, `irq stacks`,
`main stack` and `heap (free)`. Each row shows the start address, the address
of the last byte, and the size. `.data (ram)` and `.ccmdata` also show the
flash address of their initial contents (`load`). The totals give flash used
(through the flash copy of `.ccmdata`) out of the code flash limit, RAM used
out of 128 KiB, and CCM used out of 64 KiB. Task stacks are included in
`.bss`. The layout is also available to other code through `toolkit.memmap`.

### memcrc

`memcrc [segment] [count]` computes the STM32 CRC-32 of each segment with
`toolkit.crc` (hardware CRC unit, polynomial `0x04C11DB7`) and reports the
elapsed time in microseconds and the throughput in bytes per millisecond.
Without a segment it checks every row of `memuse`, plus the flash copies of
`.data` and `.ccmdata` as `.data (flash)` and `.ccmdata (flash)`. Segment names
are `code`, `text`, `other`, `rodata`, `data`, `data-flash`, `ccmdata`,
`ccmdata-flash`, `bss`, `irq`, `stack` and `heap`; `code` is the whole range
from the start of flash to `__rom_end`. `count` (1..100) repeats the CRC and
reports the average time; a row is marked `changed` if repeated CRCs differ.
Empty segments are skipped.

The flash rows (`code+const`, `.text`, `flash other`, `.rodata`,
`.data (flash)`, `.ccmdata (flash)`) do not change while the program runs and
can be compared with the devops CRC tool applied to the same ELF. The RAM rows
change while the program runs, so their CRCs are snapshots. The hardware CRC
works on little-endian 32-bit words without reflection, so it does not match a
standard CRC-32 unless the host tool uses the same algorithm. Times are
approximate, because the CLI task can be preempted.

The CRC unit is shared with the `crc` command and `toolkit.novram`. `memcrc`
does not lock it; do not use `memcrc` while another task may be using
`toolkit.crc`.

A project adds its own commands without replacing that console or the built-in
dispatcher:

1. Write a library-level action procedure that receives the full input line.
2. Call `toolkit.cli.cmd.Register` with the command name, help text, and the
   action.
3. Start the console with `with toolkit.services`, or declare a
   `toolkit.cli.Service_Type`, or call `Execute` from the project's own loop
   after `toolkit.cli.Initialize`.

`Execute` matches built-in names first, then registered project names. `help`
prints the built-in list and then each registered command. Applications that
never call `Register` keep the previous CLI behaviour.

```ada
with toolkit.cli;
with toolkit.cli.cmd;
with toolkit.services;
pragma Elaborate (toolkit.services);

procedure Nv_Command (Line : String) is
   Cursor   : Integer := Line'First;
   From, To : Integer;
begin
   toolkit.cli.cmd.Next_Token (Line, Cursor, From, To);  --  command name
   toolkit.cli.cmd.Next_Token (Line, Cursor, From, To);  --  first argument
   if To < From then
      toolkit.cli.Put_Line ("usage: nv list|get|set ...");
      return;
   end if;
   --  parse Line (From .. To) and any further tokens
   toolkit.cli.Put_Line ("...");
end Nv_Command;

--  at startup:
if not toolkit.cli.cmd.Register
     (Name   => "nv",
      Help   => "nv list|get|set  non-volatile variables",
      Action => Nv_Command'Access)
then
   toolkit.cli.Put_Line ("could not register nv");
end if;
```

Limits: 16 registered commands, names up to 16 characters, help text up to 72
characters. A built-in name cannot be registered. Nested procedures are not
used as actions; keep the action at library level so `'Access` is valid.

Reply with `toolkit.cli.Put`, `Put_Line`, and `New_Line`. Those are the same
USART1 writers the built-in commands use.

## NOVRAM console commands

`toolkit.novram.cli` implements the `nv` commands (`list`, `get`, `set`,
`status`, `verify`, `corrupt`, `defaults`, `dump`, `help`) against
`toolkit.novram`. The commands use slot keys, kinds, and payloads. They
do not depend on any one application's variables.

An application that already called `toolkit.novram.Initialize` enables
them with:

```ada
if not toolkit.novram.cli.Register then
   toolkit.cli.Put_Line ("could not register nv");
end if;
```

`Register` calls `toolkit.cli.cmd.Register`. After that, `help` lists
`nv`, and `toolkit.cli.Service_Type` (or a project loop that calls
`toolkit.cli.cmd.Execute`) dispatches `nv ...` lines. Projects that do
not use NOVRAM never call `Register`, so their CLI stays unchanged.

`12_novram` registers these commands and keeps its own `nv> ` receive
loop.
