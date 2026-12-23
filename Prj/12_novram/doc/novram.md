# NOVRAM

```
This chapter is based on the projectlet :

- 12_novram

```

## Projectlet Goals

Setpoints, tuning parameters and calibration constants must survive a
reset, but the STM32F407 Discovery has no EEPROM. Internal Flash is the
only non-volatile store. The goals of this projectlet are:

1. Designate selected variables as non-volatile.
2. Keep a working copy of each such variable in SRAM.
3. Protect every stored variable with its own CRC.
4. Reserve the highest part of Flash for NOVRAM at link time.
5. Make declaration and use as transparent as Ada allows.

## Design

The linker script `Prj/00_toolkit/etc/novram_rom.ld` maps code into Flash sectors 0-9
and leaves sectors 10 and 11 (`0x080C0000`-`0x080FFFFF`) as two
ping-pong banks. Application code instantiates `toolkit.novram.slots` once per
type and `Bind`s each variable, including record types. `Value`
re-reads Flash and checks that variable's CRC; `Set` writes the shadow,
computes a new CRC, and commits a snapshot. The bank header names the
database, records when it was created, counts free and used slots, and
stores a CRC of the whole image. A different design version, name, or
flags value is reported as a mismatch; the banks stay intact and later
NOVRAM operations fail until `nv defaults`. Encryption is reserved in
the header flags and is not implemented. Console output uses
`toolkit.cli`. The `nv` commands live in `toolkit.novram.cli`;
`12_novram` registers them and keeps the `nv> ` receive loop.

See `Prj/12_novram/README.md` for the memory map, record layout, CLI,
and wiring.
