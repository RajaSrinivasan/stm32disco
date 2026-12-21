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

The linker script `ld/novram_rom.ld` maps code into Flash sectors 0-9
and leaves sectors 10 and 11 (`0x080C0000`-`0x080FFFFF`) as two
ping-pong banks. Application code instantiates `Novram.Variable` with a
type, a default, and a key. Elaboration registers a RAM shadow. `Value`
re-reads Flash and checks the CRC; `Set` writes the shadow, computes a
new CRC, and commits a snapshot to the inactive bank.

See `Prj/12_novram/README.md` for the memory map, record layout, CLI,
and wiring.
