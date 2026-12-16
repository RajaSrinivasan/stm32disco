#!/usr/bin/env python3
"""Pictorial wiring diagrams for the STM32F4 Discovery SPI2 weather logger.

Three variants (same drawing code, same board art):
  sd    Discovery + microSD module            (11_0_sdcard)
  bme   Discovery + BME280 only               (11_1_weather)
  both  Discovery + microSD + BME280          (12_spiproj, 11_x combined)

    python3 draw_wiring.py --variant all --outdir .

Pin assignments come from the Ada sources (ground truth):
  Prj/11_shared/src/spi_bus.adb, Prj/12_spiproj/src/spi_bus.adb
      SPI2 SCK PB13, MISO PB14, MOSI PB15 (AF5); SD CS PB12; BME280 CS PD8
  Prj/00_toolkit/src/toolkit-logs.adb      text log   USART2  PA2 TX / PA3 RX
  Prj/00_toolkit/src/toolkit-datalogs.adb  binary log USART3  PB10 TX / PB11 RX
Header pin numbers are from ST UM1472 (STM32F4DISCOVERY) Fig. 11 / Fig. 10.
Board art is schematic, not to scale (module pin pitch is enlarged for legibility).
"""
import argparse, itertools, os, random
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Circle, FancyBboxPatch, Polygon

matplotlib.rcParams["svg.fonttype"] = "none"
matplotlib.rcParams["font.family"] = "DejaVu Sans"

W, H = 292.0, 150.0          # drawing area in mm (H is set per variant)
INCH_PER_MM = 0.105

# ---------------------------------------------------------------- colours
C = dict(
    V5="#d11a1a", V3="#ff8c00", GND="#111111",
    SCK="#1565c0", MISO="#2e9d3a", MOSI="#00a3b8",
    CS_SD="#7b4a2a", CS_BME="#e0218a",
    TX2="#b59b00", RX2="#7a6a00", TX3="#5c6bc0", RX3="#8d99d6",
)

# ---------------------------------------------------------------- Discovery geometry (UM1472 Fig.10)
BW, BH = 66.0, 97.0
PITCH = 2.54
BX, BY = 128.0, 18.0          # board bottom-left, mm (BY set per variant)
YC = 64.0
ROW1_FROM_BOTTOM = 2.22 + 24 * PITCH
COLS = {"P1": (6.33, 8.87), "P2": (BW - 8.87, BW - 6.33)}   # (odd, even) x from board left


def pin_xy(hdr, n):
    row = (n + 1) // 2
    x = BX + COLS[hdr][0 if n % 2 else 1]
    y = BY + ROW1_FROM_BOTTOM - (row - 1) * PITCH
    return x, y


def draw_discovery(ax, used):
    z = 1
    ax.add_patch(FancyBboxPatch((BX, BY), BW, BH, boxstyle="round,pad=0,rounding_size=2",
                                fc="#c9d6c4", ec="#4a5a48", lw=2.2, zorder=z))
    # mounting holes
    for hx, hy in [(6.3, BH - 3.3), (BW - 6.3, BH - 3.3), (6.3, 3.3), (BW - 6.3, 3.3)]:
        ax.add_patch(Circle((BX + hx, BY + hy), 1.3, fc="#f4f4f0", ec="#4a5a48", lw=1, zorder=z + 1))
    # ST-LINK mini USB at the top
    ax.add_patch(Rectangle((BX + 27, BY + BH - 9), 12, 9.5, fc="#b8bcc2", ec="#555", lw=1.2, zorder=z + 1))
    ax.text(BX + 33, BY + BH - 4.5, "ST-LINK\nmini-USB", ha="center", va="center", fontsize=8, zorder=z + 2, color="#222")
    ax.add_patch(Rectangle((BX + 28.5, BY + BH - 22), 7, 7, fc="#222", ec="#000", lw=1, zorder=z + 1))
    ax.text(BX + 32, BY + BH - 18.5, "ST-LINK", ha="center", va="center", fontsize=5.5, color="#ddd", zorder=z + 2)
    # SWD header
    ax.add_patch(Rectangle((BX + 4.6, BY + BH - 26), 2.6, 16, fc="#222", ec="#000", zorder=z + 1))
    ax.text(BX + 8.3, BY + BH - 18, "SWD", rotation=90, fontsize=7, ha="center", va="center", color="#333", zorder=z + 2)
    # title silk
    ax.text(BX + 33, BY + BH - 30, "STM32F4DISCOVERY", ha="center", va="center", fontsize=9.5,
            fontweight="bold", color="#2a3a28", zorder=z + 2)
    ax.text(BX + 33, BY + BH - 33.3, "MB997  (STM32F407VG)", ha="center", va="center", fontsize=7, color="#2a3a28", zorder=z + 2)
    # MCU
    ax.add_patch(Rectangle((BX + 26, BY + 42), 14, 14, fc="#222", ec="#000", lw=1, zorder=z + 1))
    ax.add_patch(Circle((BX + 27.8, BY + 44), 0.7, fc="#777", ec="none", zorder=z + 2))
    ax.text(BX + 33, BY + 49, "STM32\nF407VGT6", ha="center", va="center", fontsize=6.5, color="#e8e8e8", zorder=z + 2)
    # buttons
    for bx_, lab, col in [(18, "USER", "#2f5fb3"), (48, "RESET", "#333")]:
        ax.add_patch(Rectangle((BX + bx_ - 3.5, BY + 28.5), 7, 7, fc="#d8d8d8", ec="#444", zorder=z + 1))
        ax.add_patch(Circle((BX + bx_, BY + 32), 2.3, fc=col, ec="#000", zorder=z + 2))
        ax.text(BX + bx_, BY + 25.5, lab, ha="center", va="center", fontsize=6.5, color="#222", zorder=z + 2)
    # LEDs (PD12 green, PD13 orange, PD14 red, PD15 blue)
    for dx, dy, col, nm in [(-3, 0, "#2eb82e", "PD12"), (0, 3, "#ff9a1f", "PD13"),
                            (3, 0, "#e02020", "PD14"), (0, -3, "#2a6ae0", "PD15")]:
        ax.add_patch(Circle((BX + 33 + dx, BY + 32 + dy), 1.1, fc=col, ec="#222", lw=0.8, zorder=z + 2))
    ax.text(BX + 33, BY + 26.6, "LEDs PD12-15", ha="center", fontsize=5.5, color="#222", zorder=z + 2)
    # audio jack / micro USB at the bottom
    ax.add_patch(Rectangle((BX + 16, BY + 1.5), 9, 13, fc="#e4e4e4", ec="#555", zorder=z + 1))
    ax.text(BX + 20.5, BY + 8, "audio", fontsize=6, rotation=90, ha="center", va="center", color="#333", zorder=z + 2)
    ax.add_patch(Rectangle((BX + 31, BY - 0.5), 9, 6, fc="#b8bcc2", ec="#555", zorder=z + 1))
    ax.text(BX + 35.5, BY + 2.6, "USB OTG", fontsize=5.5, ha="center", va="center", zorder=z + 2, color="#222")
    # headers
    for hdr in ("P1", "P2"):
        xo, xe = COLS[hdr]
        ax.add_patch(Rectangle((BX + xo - 1.7, BY + ROW1_FROM_BOTTOM - 24 * PITCH - 1.5),
                               xe - xo + 3.4, 24 * PITCH + 3.0, fc="#1d1d1d", ec="#000", lw=1, zorder=z + 2))
        for n in range(1, 51):
            x, y = pin_xy(hdr, n)
            key = (hdr, n)
            fc, ec, s = "#d6b24a", "#6b5510", 1.5
            if key in used:
                fc, ec, s = used[key], "#fff", 1.9
            ax.add_patch(Rectangle((x - s / 2, y - s / 2), s, s, fc=fc, ec=ec, lw=0.6, zorder=z + 3))
        # pin-number hints (pairs) on the interior side
        for r in range(1, 26):
            n_odd = 2 * r - 1
            if any((hdr, k) in used for k in range(n_odd - 3, n_odd + 5)):
                continue
            if r not in (1, 5, 10, 15, 20, 25):
                continue
            x, y = pin_xy(hdr, n_odd)
            if hdr == "P1":
                ax.text(BX + COLS[hdr][1] + 2.8, y, f"{n_odd}|{n_odd+1}", fontsize=5.5, color="#3a4a38",
                        va="center", ha="left", zorder=z + 2)
            else:
                ax.text(BX + COLS[hdr][0] - 2.8, y, f"{n_odd}|{n_odd+1}", fontsize=5.5, color="#3a4a38",
                        va="center", ha="right", zorder=z + 2)
    ax.text(BX + COLS["P1"][0] + 1.3, BY + ROW1_FROM_BOTTOM + 3.6, "P1", fontsize=9, fontweight="bold",
            ha="center", va="bottom", zorder=z + 4, color="#222")
    ax.text(BX + COLS["P2"][1] - 1.3, BY + ROW1_FROM_BOTTOM + 3.6, "P2", fontsize=9, fontweight="bold",
            ha="center", va="bottom", zorder=z + 4, color="#222")
    ax.text(BX + BW / 2, BY - 3.2, "Discovery, top view; pin 1 of P1 and P2 is at the ST-LINK end. "
            "Pin names are printed on the board next to each pin.",
            ha="center", va="top", fontsize=6.8, color="#333")


# ---------------------------------------------------------------- modules
class Module:
    def __init__(self, key, title, kind, pins, height, banner=None):
        self.key, self.title, self.kind, self.pins = key, title, kind, pins
        self.height, self.banner = height, banner
        self.x0, self.x1 = 6.0, 46.0           # body span; header strip at the right
        self.ytop = 0.0
        self.pitch = 4.3

    def pin_pos(self, name):
        i = [p[0] for p in self.pins].index(name)
        return self.x1 + 1.2, self.ytop - 7.5 - i * self.pitch

    def draw(self, ax, used_pins):
        x0, x1, yt, h = self.x0, self.x1, self.ytop, self.height
        z = 3
        if self.kind == "sd":
            pcb, ec = "#1f63b5", "#0d3566"
        elif self.kind == "bme":
            pcb, ec = "#6b2d9a", "#3a1558"
        else:
            pcb, ec = "#1d6a6a", "#0b3a3a"
        ax.add_patch(FancyBboxPatch((x0, yt - h), x1 - x0, h, boxstyle="round,pad=0,rounding_size=1.5",
                                    fc=pcb, ec=ec, lw=2, zorder=z))
        ax.add_patch(Circle((x0 + 3, yt - 3), 1.1, fc="#ddd", ec=ec, zorder=z + 1))
        ax.add_patch(Circle((x0 + 3, yt - h + 3), 1.1, fc="#ddd", ec=ec, zorder=z + 1))
        # components
        if self.kind == "sd":
            ax.add_patch(Rectangle((x0 - 0.5, yt - h + 4), 13, h - 8, fc="#c9ccd1", ec="#555", zorder=z + 1))
            ax.text(x0 + 6, yt - h / 2, "microSD\nslot", rotation=90, ha="center", va="center", fontsize=7.5, zorder=z + 2, color="#222")
            ax.add_patch(Rectangle((x0 + 15, yt - 11), 6, 4, fc="#1a1a1a", ec="#000", zorder=z + 1))
            ax.text(x0 + 18, yt - 13, "AMS1117\n3.3 V reg.", ha="center", va="top", fontsize=5.8, color="#fff", zorder=z + 2)
            ax.add_patch(Rectangle((x0 + 15, yt - h + 7), 6, 3, fc="#1a1a1a", ec="#000", zorder=z + 1))
            ax.text(x0 + 18, yt - h + 5.8, "level shifter", ha="center", va="top", fontsize=5.8, color="#fff", zorder=z + 2)
        elif self.kind == "bme":
            ax.add_patch(Rectangle((x0 + 5, yt - 14), 8, 8, fc="#cfd2d6", ec="#555", zorder=z + 1))
            ax.add_patch(Circle((x0 + 6.3, yt - 7.3), 0.45, fc="#555", ec="none", zorder=z + 2))
            ax.text(x0 + 9, yt - 10, "BME280", fontsize=5.8, ha="center", va="center", zorder=z + 2, color="#111")
            ax.add_patch(Rectangle((x0 + 17, yt - 9), 3, 2, fc="#222", ec="none", zorder=z + 1))
            ax.add_patch(Rectangle((x0 + 17, yt - 13), 3, 2, fc="#222", ec="none", zorder=z + 1))
        else:
            ax.add_patch(Rectangle((x0 - 3.5, yt - h / 2 - 5), 9, 10, fc="#c9ccd1", ec="#555", zorder=z + 1))
            ax.text(x0 + 1, yt - h / 2, "USB", ha="center", va="center", fontsize=6.5, zorder=z + 2, color="#222")
            ax.add_patch(Rectangle((x0 + 10, yt - h / 2 - 2.5), 6, 5, fc="#1a1a1a", ec="#000", zorder=z + 1))
            ax.text(x0 + 13, yt - h / 2 - 3.6, "UART bridge", ha="center", va="top", fontsize=5.5, color="#fff", zorder=z + 2)
        # title on the board
        ax.text((x0 + x1) / 2 - 3, yt + 1.6, self.title, ha="center", va="bottom", fontsize=9.6,
                fontweight="bold", color="#111", zorder=z + 3)
        # header strip + pins
        hx = x1 + 1.2
        n = len(self.pins)
        ax.add_patch(Rectangle((hx - 1.6, yt - 7.5 - (n - 1) * self.pitch - 2.0), 3.2,
                               (n - 1) * self.pitch + 4.0, fc="#1d1d1d", ec="#000", zorder=z + 1))
        for i, (nm, lab) in enumerate(self.pins):
            y = yt - 7.5 - i * self.pitch
            col = used_pins.get((self.key, nm), "#d6b24a")
            ec_ = "#fff" if (self.key, nm) in used_pins else "#6b5510"
            ax.add_patch(Rectangle((hx - 0.95, y - 0.95), 1.9, 1.9, fc=col, ec=ec_, lw=0.6, zorder=z + 3))
            ax.text(x1 - 1.6, y, lab, ha="right", va="center", fontsize=9.2, color="#fff",
                    fontweight="bold", zorder=z + 3)
        if self.banner:
            txt, fc, ec_, tc = self.banner
            nl = txt.count("\n") + 1
            bh = 4.0 * nl + 2.6
            ax.add_patch(FancyBboxPatch((x0, yt - h - 1.2 - bh), x1 - x0 + 3, bh, boxstyle="round,pad=0,rounding_size=1",
                                        fc=fc, ec=ec_, lw=2.2, zorder=z))
            ax.text(x0 + (x1 - x0 + 3) / 2, yt - h - 1.2 - bh / 2, txt, ha="center", va="center", fontsize=10.2,
                    fontweight="bold", color=tc, zorder=z + 1, linespacing=1.15)
        return


def build_modules(variant):
    mods = []
    mods.append(Module("u2", "USB-serial adapter  (text log, USART2)", "uart",
                       [("GND", "GND"), ("RXD", "RXD"), ("TXD", "TXD"), ("V", "3V3 (n/c)")], 23,
                       banner=("3.3 V logic only.  Leave 3V3 pin unconnected", "#fff3cd", "#b58900", "#6b4e00")))
    if variant == "both":
        mods.append(Module("u3", "USB-serial #2 (binary log, USART3)", "uart",
                           [("GND", "GND"), ("RXD", "RXD"), ("TXD", "TXD"), ("V", "3V3 (n/c)")], 23,
                           banner=("Only for 12_spiproj + host companion", "#eceff1", "#607d8b", "#37474f")))
    if variant in ("sd", "both"):
        mods.append(Module("sd", "microSD module (AMS1117 + level shifter)", "sd",
                           [("GND", "GND"), ("VCC", "VCC  (5 V)"), ("MISO", "MISO"), ("MOSI", "MOSI"),
                            ("SCK", "SCK"), ("CS", "CS")], 34,
                           banner=("VCC = 5 V  (Discovery 5V pin).\n3 V fails CMD0 (tested 2026-12-07)",
                                   "#ffe1e1", "#d11a1a", "#8a0f0f")))
    if variant in ("bme", "both"):
        mods.append(Module("bme", "BME280 breakout (purple)", "bme",
                           [("VCC", "VCC  (3.3 V)"), ("GND", "GND"), ("SCL", "SCL / SCK"), ("SDA", "SDA / SDI"),
                            ("CSB", "CSB"), ("SDO", "SDO")], 34,
                           banner=("\u26a0  3.3 V ONLY, never 5 V\n(absolute max 4.25 V)", "#ffd6d6", "#d11a1a", "#b00000")))
    # stack top to bottom, centred on the board
    gap = 7.0
    def total(m): return m.height + (4.0 * (m.banner[0].count("\n") + 1) + 4.0 if m.banner else 0)
    tot = sum(total(m) for m in mods) + gap * (len(mods) - 1)
    y = YC + tot / 2
    for m in mods:
        m.ytop = y
        y -= total(m) + gap
    return {m.key: m for m in mods}, mods, tot


# ---------------------------------------------------------------- nets
# name -> (colour key, source, label, [(module, pin)...])
def net_defs(variant):
    d = []
    has = lambda k: variant in {"sd": ("sd",), "bme": ("bme",), "both": ("sd", "bme")}[variant] if False else None
    sd = variant in ("sd", "both")
    bme = variant in ("bme", "both")
    d.append(dict(name="TX2", col="TX2", src=("P1", 14), lab="PA2  USART2_TX  (P1-14)", tg=[("u2", "RXD")]))
    d.append(dict(name="RX2", col="RX2", src=("P1", 13), lab="PA3  USART2_RX  (P1-13)", tg=[("u2", "TXD")]))
    if variant == "both":
        d.append(dict(name="TX3", col="TX3", src=("P1", 34), lab="PB10  USART3_TX  (P1-34)", tg=[("u3", "RXD")]))
        d.append(dict(name="RX3", col="RX3", src=("P1", 35), lab="PB11  USART3_RX  (P1-35)", tg=[("u3", "TXD")]))
    if sd:
        d.append(dict(name="CS_SD", col="CS_SD", src=("P1", 36), lab="PB12  SD chip-select  (P1-36)", tg=[("sd", "CS")]))
    sck = [("sd", "SCK")] * sd + [("bme", "SCL")] * bme
    miso = [("sd", "MISO")] * sd + [("bme", "SDO")] * bme
    mosi = [("sd", "MOSI")] * sd + [("bme", "SDA")] * bme
    d.append(dict(name="MISO", col="MISO", src=("P1", 38), lab="PB14  SPI2_MISO  (P1-38)", tg=miso))
    d.append(dict(name="SCK", col="SCK", src=("P1", 37), lab="PB13  SPI2_SCK  (P1-37)", tg=sck))
    if bme:
        d.append(dict(name="CS_BME", col="CS_BME", src=("P1", 40), lab="PD8  BME280 CSB  (P1-40)", tg=[("bme", "CSB")]))
    d.append(dict(name="MOSI", col="MOSI", src=("P1", 39), lab="PB15  SPI2_MOSI  (P1-39)", tg=mosi))
    gnd = [("u2", "GND")] + [("u3", "GND")] * (variant == "both") + [("sd", "GND")] * sd + [("bme", "GND")] * bme
    d.append(dict(name="GND", col="GND", src=("P1", 49), lab="GND  (P1-49)", tg=gnd))
    if sd:
        d.append(dict(name="V5", col="V5", src=("P2", 3), lab="5V  (P2-3, also P2-4)", tg=[("sd", "VCC")], power=True))
    if bme:
        d.append(dict(name="V3", col="V3", src=("P2", 5), lab="3V  (P2-5, also P2-6)", tg=[("bme", "VCC")], power=True))
    return d


# ---------------------------------------------------------------- routing
def seg_cross(a, b):
    (x1, y1), (x2, y2) = a
    (x3, y3), (x4, y4) = b

    def orient(p, q, r):
        v = (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
        return 0 if abs(v) < 1e-9 else (1 if v > 0 else -1)
    p1, p2, p3, p4 = (x1, y1), (x2, y2), (x3, y3), (x4, y4)
    o1, o2, o3, o4 = orient(p1, p2, p3), orient(p1, p2, p4), orient(p3, p4, p1), orient(p3, p4, p2)
    return o1 * o2 < 0 and o3 * o4 < 0


def route(variant):
    mods, modlist, _ = build_modules(variant)
    nets = net_defs(variant)
    # source exit points and fan-out
    for n in nets:
        hdr, pn = n["src"]
        x, y = pin_xy(hdr, pn)
        n["pin"] = (x, y)
        if hdr == "P1" and pn % 2 == 0:       # inner column: leave through the gap above
            n["exit"] = [(x, y), (x, y + PITCH / 2)]
            ey = y + PITCH / 2
        else:
            n["exit"] = [(x, y)]
            ey = y
        n["ey"] = ey
    sig = sorted([n for n in nets if not n.get("power")], key=lambda n: -n["ey"])
    SLOT_DX, FAN_X0, FAN_X1 = 84.0, 122.0, 104.0
    sp = 5.6
    cy = BY + 29.0
    for i, n in enumerate(sig):
        n["slot_y"] = cy + (len(sig) - 1) / 2 * sp - i * sp
        pts = list(n["exit"]) + [(FAN_X0, n["ey"]), (FAN_X1, n["slot_y"]), (SLOT_DX, n["slot_y"])]
        n["pre"] = pts
        n["nexit"] = len(n["exit"])   # points up to (FAN_X0, ey) are the thin lead
        n["E"] = (SLOT_DX, n["slot_y"])
        n["lab_xy"] = (94.0, n["slot_y"])
    top = BY + BH
    for n in nets:
        if not n.get("power"):
            continue
        x, y = n["pin"]
        if n["name"] == "V5":
            xi, yl = BX + 53, top + 8.5
        else:
            xi, yl = BX + 49, top + 4.5
        n["pre"] = [(x, y), (xi, y), (xi, yl)]
        n["E"] = (xi, yl)
        n["lab_xy"] = (150.0 if n["name"] == "V5" else 112.0, yl)
    # targets
    for n in nets:
        n["tpos"] = [mods[m].pin_pos(p) for m, p in n["tg"]]
        n["ty"] = [p[1] for p in n["tpos"]]
        n["tx"] = [p[0] for p in n["tpos"]]
    # lane assignment minimising crossings
    lanes = [52.0 + i * (27.0 / max(1, len(nets) - 1)) for i in range(len(nets))]

    def segs_for(n, L):
        s = []
        pts = n["pre"]
        s += list(zip(pts[:-1], pts[1:]))
        E = n["E"]
        s.append((E, (L, E[1])))
        ys = n["ty"] + [E[1]]
        s.append(((L, min(ys)), (L, max(ys))))
        for tx, ty in zip(n["tx"], n["ty"]):
            s.append(((L, ty), (tx, ty)))
        return [q for q in s if q[0] != q[1]]

    def cost(order):
        allsegs = [segs_for(n, lanes[order[i]]) for i, n in enumerate(nets)]
        c = 0
        for i in range(len(nets)):
            for j in range(i + 1, len(nets)):
                for a in allsegs[i]:
                    for b in allsegs[j]:
                        if seg_cross(a, b):
                            c += 1
        return c
    rnd = random.Random(7)
    best, bc = None, 1e9
    for _ in range(40):
        order = list(range(len(nets)))
        rnd.shuffle(order)
        cc = cost(order)
        improved = True
        while improved:
            improved = False
            for i, j in itertools.combinations(range(len(nets)), 2):
                order[i], order[j] = order[j], order[i]
                c2 = cost(order)
                if c2 < cc:
                    cc, improved = c2, True
                else:
                    order[i], order[j] = order[j], order[i]
        if cc < bc:
            bc, best = cc, order[:]
    for i, n in enumerate(nets):
        n["L"] = lanes[best[i]]
    return mods, modlist, nets, bc


def draw_nets(ax, nets):
    for n in nets:
        col = C[n["col"]]
        lw = 6.0 if n.get("power") else 3.8
        z = 6 if n.get("power") else 5
        E, L = n["E"], n["L"]
        poly = list(n["pre"]) + [(L, E[1])]
        kw = dict(color=col, lw=lw, solid_capstyle="round", solid_joinstyle="round", zorder=z)
        k = n.get("nexit", 0)
        if k:   # thin leads while squeezing between header pins
            xs, ys = zip(*poly[:k + 1])
            ax.plot(xs, ys, **dict(kw, lw=2.3))
            poly = poly[k:]
        xs, ys = zip(*poly)
        ax.plot(xs, ys, **kw)
        ysall = n["ty"] + [E[1]]
        ax.plot([L, L], [min(ysall), max(ysall)], **kw)
        for tx, ty in zip(n["tx"], n["ty"]):
            ax.plot([L, tx], [ty, ty], **kw)
            if min(ysall) < ty < max(ysall):
                ax.add_patch(Circle((L, ty), 1.0, fc=col, ec="none", zorder=z + 1))
        # label on the wire
        lx, ly = n["lab_xy"]
        tc = col if n["name"] not in ("GND",) else "#111"
        ax.text(lx, ly, n["lab"], ha="center", va="center", fontsize=9.4, fontweight="bold",
                color=tc, zorder=z + 3,
                bbox=dict(boxstyle="round,pad=0.25", fc="white", ec=col, lw=1.8))


def tables(ax, variant):
    x = 203.0
    y = H - 7.0
    names = {"sd": "Discovery + microSD module   (11_0_sdcard)",
             "bme": "Discovery + BME280 only   (11_1_weather)",
             "both": "Discovery + microSD + BME280   (12_spiproj)"}
    ax.text(6, H - 3.5, "STM32F4 Discovery SPI2 weather logger  -  " + names[variant], fontsize=17,
            fontweight="bold", va="center", ha="left", color="#111")
    sub = {"sd": "5 V rail only. SPI2 shared bus lines + SD chip-select PB12.",
           "bme": "3.3 V rail only. SPI2 + BME280 chip-select PD8 (PB11 is USART3 RX in this repo).",
           "both": "Two separate supply rails: 5 V for the SD module, 3.3 V for the BME280. One common ground."}[variant]
    ax.text(6, H - 8.3, sub, fontsize=9.5, va="center", ha="left", color="#333")
    # legend
    ax.text(x, y - 3, "Legend", fontsize=11, fontweight="bold", va="center")
    items = []
    if variant in ("sd", "both"):
        items.append(("V5", "5 V rail (Discovery 5V)"))
    if variant in ("bme", "both"):
        items.append(("V3", "3.3 V rail (Discovery 3V)"))
    items += [("GND", "Common GND (black)"),
             ("SCK", "SPI2_SCK  PB13"), ("MISO", "SPI2_MISO  PB14  (to SDO / MISO)"),
             ("MOSI", "SPI2_MOSI  PB15  (to SDI / SDA / MOSI)")]
    if variant in ("sd", "both"):
        items.append(("CS_SD", "SD chip-select  PB12"))
    if variant in ("bme", "both"):
        items.append(("CS_BME", "BME280 chip-select  PD8"))
    items += [("TX2", "USART2 TX  PA2  (text log, 115200 8N1)"), ("RX2", "USART2 RX  PA3")]
    if variant == "both":
        items += [("TX3", "USART3 TX  PB10  (binary log)"), ("RX3", "USART3 RX  PB11")]
    yy = y - 7.2
    for k, t in items:
        ax.plot([x, x + 9], [yy, yy], color=C[k], lw=6.0 if k in ("V5", "V3") else 3.8, solid_capstyle="round")
        ax.text(x + 12, yy, t, fontsize=9.8, va="center")
        yy -= 4.6
    # power table
    yy -= 3.5
    ax.text(x, yy, "Power table", fontsize=11, fontweight="bold", va="center")
    yy -= 3.8
    rows = [("Module", "Supply pin", "Volts", "Note")]
    if variant in ("sd", "both"):
        rows.append(("microSD module", "Discovery 5V\n(P2-3 / P2-4)", "5.0 V",
                     "Own AMS1117 + level shifter.\n3V fails CMD0."))
    if variant in ("bme", "both"):
        rows.append(("BME280", "Discovery 3V\n(P2-5 / P2-6)", "3.3 V",
                     "3.3 V ONLY. Never 5 V\n(abs max 4.25 V)."))
    rows.append(("USB-serial\nadapter(s)", "none (GND only)", "3.3 V\nlogic", "USB powers it. Do not wire\nits 3V3 pin; no 5 V adapters."))
    rows.append(("All modules", "Discovery GND\n(P1-49)", "0 V", "One common ground."))
    cw = [15.5, 17.0, 8.5, 38.0]
    tw = sum(cw)
    cx = [x]
    for w_ in cw[:-1]:
        cx.append(cx[-1] + w_)
    for i, r in enumerate(rows):
        nl = max(c.count("\n") + 1 for c in r)
        rh = 4.4 * nl + 2.4
        fc = "#263238" if i == 0 else ("#fff5f5" if (variant in ("sd", "both") and r[0].startswith("microSD")) else
                                       ("#fff4e6" if r[0].startswith("BME") else "#f4f4f4"))
        if i > 0 and r[0].startswith("microSD"):
            fc = "#ffe3e3"
        ax.add_patch(Rectangle((x, yy - rh), tw, rh, fc=fc, ec="#555", lw=1))
        for j, cell in enumerate(r):
            if i > 0 and j == 1 and r[0].startswith("microSD"):
                tc = C["V5"]
            elif i > 0 and j == 1 and r[0].startswith("BME"):
                tc = "#c25e00"
            else:
                tc = "white" if i == 0 else "#111"
            ax.text(cx[j] + 1, yy - rh / 2, cell, fontsize=9.3, va="center", ha="left", color=tc,
                    fontweight="bold" if (i == 0 or j == 0) else "normal", linespacing=1.15)
        for j in range(1, 4):
            ax.plot([cx[j]] * 2, [yy, yy - rh], color="#555", lw=0.8)
        yy -= rh
    yy -= 4
    notes = ["Notes",
             "- SPI2: SCK PB13, MISO PB14, MOSI PB15 (AF5), mode 0, software NSS.",
             "- Chip-selects idle high (push-pull, pull-up): SD PB12, BME280 PD8.",
             "- Header pin numbers (P1-xx / P2-xx) from ST UM1472.",
             "- Module pin order varies by vendor: match the printed labels.",
             "- Module art and pin pitch are schematic, not to scale.",
             "- On-board LEDs PD12-PD15 show status; they need no wiring.",
             "- Internal pull-ups are on for the CS lines; SPI pins are floating.",
             "- External 10 k pull-ups to 3.3 V (MISO, CS) are optional."]
    if variant == "sd":
        notes.append("- BME280 CS (PD8) is driven high by SPI_Bus.Initialize\n  but nothing is connected to it here.")
    if variant == "bme":
        notes.append("- SD CS (PB12) is driven high by SPI_Bus.Initialize\n  but nothing is connected to it here.")
    for i, t in enumerate(notes):
        ax.text(x, yy, t, fontsize=10.5 if i == 0 else 8.8, fontweight="bold" if i == 0 else "normal", va="top", linespacing=1.15)
        yy -= 4.9 + 3.6 * t.count("\n")


SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PRJ_DIR = os.path.dirname(os.path.dirname(SCRIPT_DIR))   # .../Prj when in Prj/12_spiproj/tools
REPO_DIRS = {"both": os.path.join(PRJ_DIR, "12_spiproj", "doc"),
             "sd": os.path.join(PRJ_DIR, "11_0_sdcard", "doc"),
             "bme": os.path.join(PRJ_DIR, "11_1_weather", "doc")}


def default_outdir(variant):
    d = REPO_DIRS[variant]
    if os.path.isdir(os.path.dirname(d)):
        return d
    return SCRIPT_DIR


def make(variant, outdir, dpi):
    global H, BY, YC
    # size the sheet from the module stack, then place the board in its middle
    YC = 0.0
    tot = build_modules(variant)[2]
    H = max(172.0, tot + 44.0)
    YC = H / 2 - 4
    BY = YC - 46.0
    mods, modlist, nets, crossings = route(variant)
    used = {}
    for n in nets:
        used[n["src"]] = C[n["col"]]
    # also the second pin of the 5V / 3V pairs and GND pair stay unmarked on purpose
    modused = {}
    for n in nets:
        for (m, p) in n["tg"]:
            modused[(m, p)] = C[n["col"]]
    fig = plt.figure(figsize=(W * INCH_PER_MM, H * INCH_PER_MM))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, W); ax.set_ylim(0, H); ax.set_aspect("equal"); ax.axis("off")
    fig.patch.set_facecolor("white")
    draw_discovery(ax, used)
    for m in modlist:
        m.draw(ax, modused)
    draw_nets(ax, nets)
    tables(ax, variant)
    if outdir is None:
        outdir = default_outdir(variant)
    os.makedirs(outdir, exist_ok=True)
    base = os.path.join(outdir, f"wiring_{variant}")
    fig.savefig(base + ".svg")
    fig.savefig(base + ".png", dpi=dpi)
    plt.close(fig)
    print(variant, "crossings:", crossings, "->", base + ".png")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--variant", default="all", choices=["sd", "bme", "both", "all"])
    ap.add_argument("--outdir", default=None,
                    help="write every variant here (default: the matching project's doc/ folder)")
    ap.add_argument("--dpi", type=int, default=130)
    a = ap.parse_args()
    for v in (["sd", "bme", "both"] if a.variant == "all" else [a.variant]):
        make(v, a.outdir, a.dpi)
