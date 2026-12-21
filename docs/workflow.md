# Unified workflow

`workflow.py` is the single entry point for building, documenting, generating
nanopb artifacts, and collecting release images.

## Why a Python CLI

This repository is a set of Alire crates. Each projectlet already has
`alire.toml` and a GPR file; several also compile nanopb C sources listed in
those GPR files. Documentation is `codemd` plus Quarto, not a compiler
target.

| Option | Fit |
| --- | --- |
| CMake | Would restate every GPR project and still call `alr` or `gprbuild`. Extra toolchain on macOS. |
| West | Zephyr workspace manager. No Alire, `codemd`, or Quarto support. |
| Make only | Possible, but directory selection, dry-run, and release packaging become shell again. |
| Python CLI | Standard library only. Invokes `alr`, nanopb's generator, `codemd`, and `objcopy`. Same commands on a MacBook and in Linux CI. |

The driver therefore orchestrates; it does not replace Alire.

## Commands

```text
python3 workflow.py build   [dirs...]
python3 workflow.py nanopb  [dirs...]
python3 workflow.py proto   [dirs...]
python3 workflow.py codemd  [dirs...]
python3 workflow.py docs    [dirs...]
python3 workflow.py utils   [dirs...]
python3 workflow.py images  [dirs...]
python3 workflow.py release [dirs...]
python3 workflow.py attic   [dirs...]
python3 workflow.py list    [dirs...]
python3 workflow.py env
python3 workflow.py pushdoc
python3 workflow.py ci-app
```

Global flags: `--dry-run` / `-n`, `--verbose` / `-v`, `--keep-going` / `-k`,
`--skip-deps`, `--skip-nanopb`, `--config`.

## Dependency order

1. `00_common` proto precompilation (source-only; no `.gpr`)
2. `00_toolkit` (embedded library) or `00_std` (native library)
3. nanopb generation for projects with `messages/*.proto`
4. the requested applications
5. `11_sdcard` after `10_light`, because `sdcard_log.gpr` withs `light.gpr`

Host utilities under `Prj/98_Utils` compile the matching embedded sources and
nanopb runtime, so `utils` regenerates those `.proto` files first.

## nanopb / C libraries

`workflow.py nanopb` runs `nanopb/generator/protoc --nanopb_out=<project>/c_src`
for each project `messages/*.proto`. `workflow.py proto` does the same for
standardized files under `Prj/00_common/proto` (starting with `updtime.proto`)
and can be run on its own. If `grpcio-tools` is missing, the driver creates
`.workflow-venv` and installs `protobuf` plus `grpcio-tools`. The generated
`.pb.c` / `.pb.h` files, project `shim.c` / `getsetlib.c`, the common
`updtime_shim.c`, and the nanopb runtime in the `nanopb` submodule are then
compiled by the existing GPR `Source_Dirs`. `00_toolkit` and `00_std` include
`Prj/00_common` directly; that tree has no `.gpr` of its own. There is no
separate CMake C library.

## Release

`release` builds the selected applications, converts each ELF in `bin/` to a
`.bin` with `arm-eabi-objcopy` (or runs an existing `build_images.sh`), and
writes `release/<project>/`, `release/MANIFEST.txt`, and `release/SHA256SUMS`.

## Compatibility wrappers

The old script paths still work and forward to `workflow.py`:

- `Prj/buildall.sh`
- `Prj/codemdall.sh`
- `Prj/docall.sh`
- `Prj/makedoc.sh`
- `Prj/98_Utils/buildall.sh`
- `Prj/attic/build11x.sh`
- `Prj/*/messages/build.sh`
