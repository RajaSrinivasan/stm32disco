#!/usr/bin/env python3
"""Host tests for the SD-card bootloader (issues #17-#23).

Runs the real bootloader.adb, fat.adb and crc32.adb, built natively by
sim.gpr against simulated flash and SD card (stubs/), over FAT12, FAT16,
FAT32 and MBR-partitioned card images made with mkfs.fat and mtools.

    python3 tests/host/run_tests.py APP.bin

APP.bin is the application flash image (arm-eabi-objcopy -O binary
bin/weather). Needs mkfs.fat, fsck.fat and mtools on PATH (or /usr/sbin).
These tests say nothing about the SPI, flash controller, clock or LED
code: that still needs the board.
"""

import os
import random
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
PRJ = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(PRJ, "tools"))

import bootstrap_image as bi  # noqa: E402
from elf_hashes import crc32_stm32  # noqa: E402

SIM = os.path.join(HERE, "bin", "bootloader")
CRC = os.path.join(HERE, "bin", "crc_vector")
FLASH_BASE = 0x08000000
FLASH_SIZE = 0x100000
APP_OFF = bi.APP_ORIGIN - FLASH_BASE
BOOT_SENTINEL = bytes((i * 7 + 0x5A) & 0xFF for i in range(0x10000))

os.environ["PATH"] += os.pathsep + "/usr/sbin" + os.pathsep + "/sbin"
os.environ["MTOOLS_SKIP_CHECK"] = "1"

failures = []
passed = 0


def ok(cond, what):
    global passed
    if cond:
        passed += 1
        print(f"  ok   {what}")
    else:
        failures.append(what)
        print(f"  FAIL {what}")


def sh(*cmd, check=True, **kw):
    return subprocess.run(cmd, check=check, capture_output=True, text=True, **kw)


def flash_with(app: bytes | None) -> bytearray:
    f = bytearray(b"\xff" * FLASH_SIZE)
    f[0:0x10000] = BOOT_SENTINEL
    if app is not None:
        f[APP_OFF:APP_OFF + len(app)] = app
    return f


class Card:
    """A card image; offset is the partition start in bytes (0 = superfloppy)."""

    def __init__(self, path, fat, mbr=False):
        self.path = path
        size_mb = {12: 8, 16: 64, 32: 64}[fat]
        self.offset = 2048 * 512 if mbr else 0
        with open(path, "wb") as fh:
            fh.truncate(size_mb * 1024 * 1024 + self.offset)
        args = ["mkfs.fat", "-F", str(fat)]
        if fat == 32:
            args += ["-s", "1"]
        if mbr:
            args += ["--offset", "2048"]
            sectors = size_mb * 2048
            sh(*args, path, str(sectors // 2))
            mbr_blk = bytearray(512)
            ptype = {12: 0x01, 16: 0x06, 32: 0x0C}[fat]
            ent = bytes([0x00, 0, 0, 0, ptype, 0, 0, 0]) + \
                (2048).to_bytes(4, "little") + sectors.to_bytes(4, "little")
            mbr_blk[446:462] = ent
            mbr_blk[510:512] = b"\x55\xaa"
            with open(path, "r+b") as fh:
                fh.write(mbr_blk)
        else:
            sh(*args, path)

    @property
    def spec(self):
        return f"{self.path}@@{self.offset}" if self.offset else self.path

    def put(self, name, data):
        with tempfile.NamedTemporaryFile(delete=False) as t:
            t.write(data)
        sh("mcopy", "-o", "-i", self.spec, t.name, "::" + name)
        os.unlink(t.name)

    def delete(self, name):
        sh("mdel", "-i", self.spec, "::" + name)

    def names(self):
        r = sh("mdir", "-b", "-i", self.spec, "::/", check=False)
        return [os.path.basename(l).lower() for l in r.stdout.split()]

    def fsck(self):
        if self.offset:
            img = self.path + ".part"
            with open(self.path, "rb") as a, open(img, "wb") as b:
                a.seek(self.offset)
                shutil.copyfileobj(a, b)
        else:
            img = self.path
        r = sh("fsck.fat", "-n", img, check=False)
        return r.returncode, r.stdout + r.stderr


def run(work, card_path, flash, cut=0):
    fpath = os.path.join(work, "flash.bin")
    with open(fpath, "wb") as fh:
        fh.write(flash)
    env = dict(os.environ, SIM_DISK=card_path or os.path.join(work, "none"),
               SIM_FLASH=fpath, SIM_POWER_CUT_AFTER=str(cut))
    r = subprocess.run([SIM], env=env, capture_output=True, text=True,
                       timeout=120)
    with open(fpath, "rb") as fh:
        after = bytearray(fh.read())
    msgs = [l.split(":", 2)[2] if l[:1].isdigit() else l
            for l in r.stdout.splitlines()]
    return r.returncode, msgs, after, r.stdout


def app_ok(after, app):
    return after[APP_OFF:APP_OFF + len(app)] == app


def test_crc(app):
    print("CRC32: Ada crc32 vs Python crc32_stm32")
    rnd = random.Random(16)
    cases = [b"", b"\x01", b"\x01\x02", b"\x01\x02\x03",
             (0x12345678).to_bytes(4, "little")]
    cases += [rnd.randbytes(n) for n in (5, 7, 508, 509, 510, 511, 512,
                                          1021, 4097, 65537)]
    cases.append(app)
    with tempfile.TemporaryDirectory() as d:
        for i, data in enumerate(cases):
            p = os.path.join(d, f"c{i}")
            with open(p, "wb") as fh:
                fh.write(data)
            ada = int(sh(CRC, p).stdout.strip(), 16)
            ok(ada == crc32_stm32(data),
               f"crc len={len(data)} ada={ada:#010x} py={crc32_stm32(data):#010x}")
    ok(crc32_stm32((0x12345678).to_bytes(4, "little")) == 0xDF8A8A2B,
       "vector 0x12345678 -> 0xDF8A8A2B")
    ok(crc32_stm32(b"\x01\x02\x03") == 0x615EAB4A, "vector 01 02 03 -> 0x615EAB4A")


def forged(payload, load=None, magic=b"SPB1", hdr_len=32, reserved=0,
           length=None, crc=None):
    """A header with a correct header CRC but chosen fields."""
    load = bi.APP_ORIGIN if load is None else load
    length = len(payload) if length is None else length
    crc = crc32_stm32(payload) if crc is None else crc
    head = magic + hdr_len.to_bytes(4, "little") + length.to_bytes(4, "little") \
        + load.to_bytes(4, "little") + crc.to_bytes(4, "little")
    return head + crc32_stm32(head).to_bytes(4, "little") \
        + reserved.to_bytes(8, "little") + payload


def test_flow(app):
    old = bytearray(app)
    old[-4:] = bytes(b ^ 0xA5 for b in old[-4:])   # same vectors, other build
    old = bytes(old)
    good = bi.pack(app, bi.APP_ORIGIN)
    sectors_needed = sum(1 for s, n in bi_sectors()
                         if s < bi.APP_ORIGIN + len(app) and s + n > bi.APP_ORIGIN)

    with tempfile.TemporaryDirectory() as work:
        print("No card / no file")
        rc, m, after, _ = run(work, None, flash_with(old))
        ok(rc == 0 and "sd_init_failed" in m and after == flash_with(old),
           "no card: jumps to the old app, flash untouched")
        rc, m, after, _ = run(work, None, flash_with(None))
        ok(rc == 2 and "app_invalid" in m, "no card, empty flash: halts (red)")

        for fat, mbr in ((12, False), (16, False), (32, False), (32, True), (16, True)):
            tag = f"FAT{fat}{' MBR' if mbr else ''}"
            print(tag)
            cpath = os.path.join(work, f"sd{fat}{mbr}.img")
            card = Card(cpath, fat, mbr)
            rc, m, after, _ = run(work, cpath, flash_with(old))
            ok(rc == 0 and "no_bootstrap" in m and after == flash_with(old),
               f"{tag}: no bootstrap -> old app, no erase")

            # fragment the free space so the file's cluster chain is not
            # contiguous
            for i in range(12):
                card.put(f"pad{i}.bin", os.urandom(3000 + i * 517))
            for i in range(0, 12, 2):
                card.delete(f"pad{i}.bin")
            card.put("bootstrap", good)
            rc, m, after, out = run(work, cpath, flash_with(old))
            ok(rc == 0 and "verify_ok" in m and "bootstrap_deleted" in m,
               f"{tag}: update programs, verifies, deletes, jumps")
            ok(app_ok(after, app), f"{tag}: flash holds the new payload")
            ok(after[:0x10000] == BOOT_SENTINEL, f"{tag}: sectors 0-3 untouched")
            ok(f"erased_sectors= {sectors_needed}" in out,
               f"{tag}: erased exactly {sectors_needed} sectors")
            ok("bootstrap" not in card.names(), f"{tag}: file gone from the card")
            ok(all(f"pad{i}.bin" in card.names() for i in range(1, 12, 2)),
               f"{tag}: other files intact")
            rc_f, out_f = card.fsck()
            clean = rc_f == 0 or (fat == 32 and "Free cluster summary" in out_f
                                  and "lost" not in out_f.lower())
            ok(clean, f"{tag}: fsck.fat -n clean"
               + (" (FSInfo free count stale, see README)"
                  if rc_f and clean else "") + ("" if clean else "\n" + out_f))

            rc, m, after2, out = run(work, cpath, after)
            ok(rc == 0 and "no_bootstrap" in m and after2 == after
               and "erased_sectors= 0" in out, f"{tag}: second reset boots, no erase")

        print("Rejections (FAT32): nothing erased, file kept, old app runs")
        cpath = os.path.join(work, "rej.img")
        card = Card(cpath, 32)
        flipped = bytearray(good); flipped[100] ^= 1
        hflip = bytearray(good); hflip[9] ^= 1
        big = b"\0" * (bi.APP_LENGTH + 4)
        bad_vec = bytearray(app); bad_vec[4:8] = (0x08000101).to_bytes(4, "little")
        cases = {
            "bootstrap_bad_crc": bytes(flipped),
            "bootstrap_bad_header": bytes(hflip),
            "bootstrap_bad_magic": b"SPB0" + good[4:],
            "bootstrap_short": good[:20],
            "bootstrap_bad_length": good[:-1],
            "bootstrap_bad_address": forged(app, load=0x08000000),
            "bootstrap_bad_length ": forged(big[:bi.APP_LENGTH + 4]),
            "bootstrap_bad_vector": forged(bytes(bad_vec)),
            "bootstrap_bad_header ": forged(app, reserved=1),
        }
        for want, blob in cases.items():
            card.put("bootstrap", blob)
            rc, m, after, out = run(work, cpath, flash_with(old))
            ok(rc == 0 and want.strip() in m and after == flash_with(old)
               and "bootstrap" in card.names(), f"{want.strip()}")
        card.delete("bootstrap")

        print("Subdirectory (FAT32): only the root directory counts")
        sh("mmd", "-i", card.spec, "::/sub")
        card.put("sub/bootstrap", good)
        rc, m, after, _ = run(work, cpath, flash_with(old))
        ok(rc == 0 and "no_bootstrap" in m and after == flash_with(old),
           "sub/bootstrap is ignored")
        card.delete("sub/bootstrap")

        print("Power cut during programming (FAT32)")
        card.put("bootstrap", good)
        rc, m, after, _ = run(work, cpath, flash_with(old), cut=100)
        ok(rc == 3 and not app_ok(after, app) and "bootstrap" in card.names(),
           "cut after 100 blocks: app half written, file kept")
        rc, m, after, _ = run(work, cpath, after)
        ok(rc == 0 and "verify_ok" in m and app_ok(after, app)
           and "bootstrap" not in card.names(), "next reset finishes the update")

        print("Already programmed but file left behind (cut before delete)")
        card.put("BOOTSTRAP", good)
        rc, m, after2, out = run(work, cpath, after)
        ok(rc == 0 and "already_programmed" in m and "erased_sectors= 0" in out
           and "bootstrap" not in card.names(), "file deleted without erasing")

        print("Interop: bootstrap_image.py check / describe")
        p = os.path.join(work, "bootstrap")
        with open(p, "wb") as fh:
            fh.write(good)
        ok(bi.check(good) is None, "check accepts the packed image")
        ok(bi.check(bytes(flipped)) is not None, "check rejects a flipped payload bit")
        for what, blob in (("wrong magic", b"SPB0" + good[4:]),
                           ("truncated payload", good[:-1]),
                           ("flipped payload byte", bytes(flipped)),
                           ("flipped header byte", bytes(hflip)),
                           ("load address 0x08000000", forged(app, load=0x08000000)),
                           ("payload > 960 KiB", forged(big))):
            msg = bi.check(blob)
            ok(msg is not None, f"check rejects {what}: {msg}")
        try:
            bi.pack(app, 0x08000000)
            ok(False, "pack refuses load address 0x08000000")
        except (SystemExit, ValueError) as e:
            ok(True, f"pack refuses load address 0x08000000: {e}")
        elf = os.path.join(PRJ, "bin", "weather")
        if os.path.exists(elf):
            out = os.path.join(work, "from_elf")
            sh(sys.executable, os.path.join(PRJ, "tools", "bootstrap_image.py"),
               "pack", elf, out)
            with open(out, "rb") as fh:
                ok(fh.read() == good, "pack bin/weather (ELF) == pack of the .bin")


def bi_sectors():
    out, a = [], FLASH_BASE
    for n in [16] * 4 + [64] + [128] * 7:
        out.append((a, n * 1024)); a += n * 1024
    return out


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    with open(sys.argv[1], "rb") as fh:
        app = fh.read()
    test_crc(app)
    test_flow(app)
    print(f"\n{passed} passed, {len(failures)} failed")
    for f in failures:
        print("  FAILED:", f.splitlines()[0])
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
