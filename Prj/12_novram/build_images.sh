#!/bin/bash
#
# After "alr build": write bin/novram.bin and check that the image stays
# out of the NOVRAM window (sectors 10-11). Standalone image at 0x08000000.
# Program the ELF with OpenOCD so sectors 10-11 are left intact:
#   openocd -f interface/stlink.cfg -f target/stm32f4x.cfg \
#     -c "init; reset halt; program bin/novram verify reset exit"

set -e
cd "$(dirname "$0")"
arm-eabi-objcopy -O binary bin/novram bin/novram.bin
arm-eabi-size bin/novram

python3 - <<'PY'
from pathlib import Path
import subprocess
import sys

elf = Path("bin/novram")
binary = Path("bin/novram.bin")
# Code window is 768 KiB; a .bin larger than that would include NOVRAM.
if binary.stat().st_size > 768 * 1024:
    sys.exit(f"novram.bin is {binary.stat().st_size} bytes; overlaps NOVRAM")

nm = subprocess.check_output(["arm-eabi-nm", str(elf)], text=True)
needed = {
    "__novram_start": "080c0000",
    "__novram_end": "08100000",
    "__code_flash_end": "080c0000",
    "__novram_bank_a": "080c0000",
    "__novram_bank_b": "080e0000",
}
found = {}
for line in nm.splitlines():
    parts = line.split()
    if len(parts) >= 3:
        found[parts[2]] = parts[0].lower()
missing = [name for name in needed if name not in found]
if missing:
    sys.exit("missing linker symbols: " + ", ".join(missing))
for name, addr in needed.items():
    if found[name] != addr:
        sys.exit(f"{name} is 0x{found[name]}, expected 0x{addr}")

# Load segments must stay below 0x080C0000.
readelf = subprocess.check_output(["arm-eabi-readelf", "-l", str(elf)], text=True)
for line in readelf.splitlines():
    if "LOAD" in line:
        cols = line.split()
        # Typ Off VirtAddr PhysAddr
        if len(cols) >= 4 and cols[0] == "LOAD":
            phys = int(cols[3], 16)
            memsz = int(cols[5], 16) if len(cols) > 5 else 0
            if 0x08000000 <= phys < 0x08100000 and phys + memsz > 0x080C0000:
                sys.exit(f"LOAD segment overlaps NOVRAM: {line}")
print("NOVRAM map check: code ends at 0x080C0000, banks at 0x080C0000/0x080E0000")
PY
