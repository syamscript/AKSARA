"""Urban props + nature sprite sheets. Every prop sits in a bounding box that is a
whole number of 32px cells and is bottom-aligned, so it can be placed as a
multi-cell atlas tile on a TileMapLayer or as a Sprite2D region."""
import json, math, sys
import numpy as np
from px import Canvas, T, P, crack, BAYER4, ramp_pick, periodic_noise

OUT = sys.argv[1]
CL = (0, 0, 0, 0)
rng = np.random.default_rng(321)


def box(cv, x0, y0, x1, y1, base, light, dark, outline='b0'):
    cv.rect(x0, y0, x1, y1, base)
    cv.hline(x0, x1, y0, light); cv.vline(x0, y0, y1, light)
    cv.hline(x0, x1, y1, dark); cv.vline(x1, y0, y1, dark)


def rust_spots(cv, x0, y0, x1, y1, n, cols=('r1', 'r0', 'r2')):
    for _ in range(n):
        x, y = int(rng.integers(x0, x1 + 1)), int(rng.integers(y0, y1 + 1))
        if cv.opaque(x, y):
            cv.px(x, y, cols[int(rng.integers(0, len(cols)))])
            if cv.opaque(x + 1, y) and rng.random() < .5: cv.px(x + 1, y, cols[0])


def grime(cv, amount=0.15, col='b0'):
    """Darken bottom part of opaque pixels with dither (dirt/age)."""
    h = cv.h
    for y in range(h):
        f = (y / h - 0.72) / 0.28
        t = amount * max(0.0, f) * 1.5
        for x in range(cv.w):
            if cv.a[y, x, 3] and BAYER4[y % 4, x % 4] < t:
                cv.px(x, y, col)


def leaves(cv, cx, cy, rx, ry, seed, ramp=('g0', 'g1', 'g2', 'g3', 'g4', 'g5')):
    r = np.random.default_rng(seed)
    for _ in range(int(rx * ry / 3)):
        x = cx + r.normal(0, rx / 2); y = cy + r.normal(0, ry / 2)
        rr = r.integers(2, 5)
        for yy in range(int(y - rr), int(y + rr) + 1):
            for xx in range(int(x - rr), int(x + rr) + 1):
                if (xx - x) ** 2 + (yy - y) ** 2 <= rr * rr:
                    # light from top-left
                    v = 0.5 - ((xx - cx) / rx * .3 + (yy - cy) / ry * .5)
                    v += ((xx - x) * -.08 + (yy - y) * -.1)
                    cv.px(xx, yy, ramp_pick(list(ramp), float(np.clip(v, 0, 1)), xx, yy))


def outline_dark(cv, col='b0'):
    cv.outline(col)


# =================================================================== URBAN
def streetlight(broken=False):
    cv = Canvas(T * (2 if broken else 1), T * 4)
    x = 14
    cv.rect(x, 20, x + 3, 127, 'c3'); cv.vline(x, 20, 127, 'c5'); cv.vline(x + 3, 20, 127, 'c1')
    cv.rect(x - 3, 118, x + 6, 127, 'c2'); cv.hline(x - 3, x + 6, 118, 'c4')
    if not broken:
        cv.line(x + 1, 20, x + 1, 12, 'c3'); cv.line(x + 1, 12, x + 12, 8, 'c3')
        cv.rect(x + 8, 7, x + 17, 10, 'c2'); cv.hline(x + 8, x + 17, 7, 'c4')
        cv.hline(x + 9, x + 16, 11, 'w0')   # dead bulb
    else:
        cv.line(x + 1, 20, x + 14, 26, 'c3'); cv.line(x + 1, 21, x + 14, 27, 'c1')
        cv.line(x + 14, 26, x + 26, 40, 'c3'); cv.line(x + 15, 26, x + 27, 40, 'c1')
        cv.rect(x + 23, 40, x + 30, 46, 'c2'); cv.hline(x + 24, x + 29, 47, 'q1')
        cv.line(x + 27, 47, x + 26, 70, 'b0')   # dangling wire
    rust_spots(cv, x, 30, x + 3, 120, 25)
    for y in range(60, 100, 3):   # torn flyer
        cv.hline(x - 1, x + 4, y, 'n4' if y < 80 else 'n3')
    grime(cv, .2)
    return cv


def traffic_light():
    cv = Canvas(T, T * 4)
    cv.rect(14, 30, 17, 127, 'c2'); cv.vline(14, 30, 127, 'c4')
    box(cv, 9, 4, 22, 34, 'b1', 'c3', 'b0')
    for i, c in enumerate(['m0', 'y0', 'k0']):
        cv.ellipse(15.5, 10 + i * 9, 3, 3, 'b0'); cv.ellipse(15.5, 10 + i * 9, 2, 2, c)
        cv.hline(11, 20, 6 + i * 9, 'b2')  # visor
    cv.px(14, 9, 'm1')
    cv.rect(11, 120, 20, 127, 'c2')
    rust_spots(cv, 9, 4, 22, 127, 30)
    return cv


def sign(kind):
    cv = Canvas(T, T * 2)
    cv.rect(15, 18, 16, 63, 'c3'); cv.vline(15, 18, 63, 'c5')
    if kind == 0:  # warning triangle
        for y in range(0, 16):
            cv.hline(15 - y // 1 // 1 * 1 // 1 - 0 + 0 - y // 2, 16 + y // 2, 2 + y, 'y1')
        for y in range(0, 16):
            cv.px(15 - y // 2, 2 + y, 'b0'); cv.px(16 + y // 2, 2 + y, 'b0')
        cv.hline(7, 24, 18, 'b0'); cv.vline(15, 7, 13, 'b0'); cv.px(15, 15, 'b0')
    elif kind == 1:  # arrow direction plate, bent
        box(cv, 3, 4, 28, 14, 'k0', 'k1', 'b0')
        cv.hline(8, 22, 9, 'c6'); cv.line(18, 6, 22, 9, 'c6'); cv.line(18, 12, 22, 9, 'c6')
        cv.rect(22, 4, 28, 7, CL)
    else:  # round prohibitory sign, faded
        cv.ellipse(15.5, 10, 9, 9, 'm1'); cv.ellipse(15.5, 10, 6, 6, 'c6'); cv.line(11, 6, 20, 14, 'm1')
    rust_spots(cv, 2, 0, 29, 20, 18)
    return cv


def bus_stop():
    cv = Canvas(T * 3, T * 3)
    cv.rect(2, 12, 93, 16, 'c3'); cv.hline(2, 93, 12, 'c5'); cv.hline(2, 93, 16, 'b0')   # roof
    for x in (6, 88):
        cv.rect(x, 17, x + 2, 95, 'c2'); cv.vline(x, 17, 95, 'c4')
    cv.rect(10, 22, 60, 80, 'q0'); cv.rect(10, 22, 60, 23, 'c3')   # glass panel cracked
    cv.line(20, 30, 40, 70, 'q2'); cv.line(40, 70, 55, 50, 'q1'); cv.line(30, 50, 12, 60, 'q1')
    cv.rect(46, 50, 60, 80, CL)  # shattered corner
    cv.rect(64, 26, 84, 60, 'b1'); box(cv, 66, 28, 82, 58, 'b2', 'b3', 'b0')  # ad frame
    cv.rect(68, 40, 80, 46, 'k0'); cv.hline(69, 79, 42, 'k1')
    cv.rect(18, 80, 70, 83, 'n3'); cv.hline(18, 70, 80, 'n4')    # bench
    cv.vline(22, 84, 95, 'c2'); cv.vline(66, 84, 95, 'c2')
    for x in range(2, 94, 5):
        if rng.random() < .5: cv.px(x, 11, 'g4'); cv.px(x, 10, 'g5')
    grime(cv, .25)
    return cv


def pole():
    cv = Canvas(T * 2, T * 5)
    cv.rect(29, 6, 34, 159, 'n2'); cv.vline(29, 6, 159, 'n3'); cv.vline(34, 6, 159, 'n0')
    cv.rect(10, 14, 53, 17, 'n2'); cv.hline(10, 53, 14, 'n3')
    for x in (12, 22, 41, 51):
        cv.rect(x, 10, x + 1, 13, 'c5')
    cv.line(36, 18, 46, 30, 'n1'); cv.line(27, 18, 17, 30, 'n1')
    box(cv, 35, 50, 44, 62, 'c3', 'c4', 'c1')   # transformer
    for y in range(20, 150, 11): cv.hline(28, 35, y, 'n1')
    return cv


def cable_hang():
    cv = Canvas(T * 2, T * 2)
    for k, c in enumerate(['b0', 'c1', 'b0']):
        for x in range(64):
            y = int(4 + k * 3 + 30 * math.sin(math.pi * x / 63) * (0.6 + k * .2))
            cv.px(x, y, c)
    cv.line(40, 34, 44, 60, 'b0'); cv.px(44, 61, 'k3'); cv.px(45, 62, 'k2')   # sparking end
    return cv


def ad_board():
    cv = Canvas(T * 2, T * 2)
    cv.rect(30, 34, 33, 63, 'c2')
    box(cv, 2, 2, 61, 36, 'b1', 'c3', 'b0')
    cv.rect(5, 5, 58, 33, 'm0')
    for y in range(5, 34):
        for x in range(5, 59):
            if (x + y * 2) % 23 < 4: cv.px(x, y, 'n3')
    cv.rect(30, 5, 58, 18, CL); cv.line(30, 18, 40, 5, 'n4')   # torn
    cv.ellipse(18, 18, 7, 7, 'y1'); cv.ellipse(18, 18, 4, 4, 'm1')
    return cv


def billboard():
    cv = Canvas(T * 4, T * 4)
    for x in (30, 92):
        cv.rect(x, 60, x + 5, 127, 'r0'); cv.vline(x, 60, 127, 'r2')
        for y in range(64, 127, 12): cv.line(x, y, x + 5, y + 10, 'r1')
    cv.rect(4, 10, 123, 62, 'b0'); cv.rect(6, 12, 121, 60, 'b2')
    for y in range(12, 61, 7):
        cv.hline(6, 121, y, 'b1')
    # faded print: abstract skyline mural
    for x in range(10, 118, 9):
        hh = 10 + (x * 37) % 28
        cv.rect(x, 58 - hh, x + 6, 58, 'b4')
    cv.ellipse(95, 26, 9, 9, 'w0')
    # collapsed right section
    for y in range(10, 63):
        cut = 100 + int(10 * math.sin(y / 4))
        cv.rect(cut, y, 123, y, CL)
    cv.line(100, 10, 120, 50, 'r1'); cv.line(104, 12, 126, 40, 'r0')
    cv.hline(4, 123, 63, 'r1'); cv.hline(4, 123, 64, 'r0')   # catwalk
    for x in range(8, 100, 18): cv.rect(x, 4, x + 3, 9, 'c3'); cv.px(x + 1, 9, 'w0')
    rust_spots(cv, 4, 10, 123, 127, 80)
    return cv


def subway_entrance():
    cv = Canvas(T * 4, T * 3)
    cv.rect(0, 20, 127, 24, 'c3'); cv.hline(0, 127, 20, 'c5'); cv.hline(0, 127, 24, 'b0')
    for x in (4, 119):
        cv.rect(x, 25, x + 4, 95, 'c2'); cv.vline(x, 25, 95, 'c4')
    box(cv, 30, 4, 97, 19, 'b1', 'b3', 'b0')
    cv.rect(34, 8, 46, 15, 'k1'); cv.ellipse(40, 11, 3, 3, 'k3')            # line badge
    for x in range(52, 92, 6): cv.rect(x, 9, x + 3, 14, 'c4')                # glyphs
    for s in range(7):   # stairs going down into darkness
        y = 40 + s * 8
        cv.rect(10, y, 117, y + 7, 'c2' if s < 3 else 'b1')
        cv.hline(10, 117, y, 'c4' if s < 3 else 'b2')
    cv.rect(10, 92, 117, 95, 'b0')
    cv.rect(0, 26, 3, 95, 'c4')
    cv.line(10, 30, 117, 30, 'c5')   # handrail
    for x in range(20, 110, 14):
        L = int(rng.integers(6, 20)); cv.vline(x, 25, 25 + L, 'g2'); cv.px(x, 25 + L, 'g4')
    grime(cv, .3)
    return cv


def fence(variant):
    cv = Canvas(T * 2, T)
    for x in (2, 61):
        cv.rect(x, 0, x + 1, 31, 'c3')
    cv.hline(2, 62, 1, 'c4')
    for y in range(3, 32):
        for x in range(3, 61):
            if (x + y) % 5 == 0 or (x - y) % 5 == 0:
                cv.px(x, y, 'c4' if y < 16 else 'c3')
    if variant == 1:
        for y in range(0, 32):
            for x in range(20 + y // 3, 46 - y // 4):
                if y < 26: cv.px(x, y, CL)
        cv.line(20, 0, 30, 20, 'c4')
    rust_spots(cv, 0, 0, 63, 31, 40)
    return cv


# ---- vehicles
def car(body='b3', light='b4', dark='b1', variant=0):
    cv = Canvas(T * 3, T * 2)
    # chassis
    cv.rect(4, 36, 91, 54, body)
    cv.hline(4, 91, 36, light)
    # cabin
    for y in range(18, 36):
        x0 = 24 - (y - 18) // 2 * 1 - (0 if y > 26 else 0)
        x1 = 70 + (y - 18) // 3
        cv.hline(max(8, x0 - (y - 18) // 2), x1, y, body)
    cv.hline(16, 70, 18, light)
    cv.rect(24, 22, 44, 34, 'q0'); cv.rect(48, 22, 68, 34, 'q0')
    cv.line(26, 32, 34, 22, 'q2'); cv.rect(48, 22, 60, 28, 'b0')   # shattered window
    cv.vline(46, 20, 54, dark)
    cv.rect(4, 44, 10, 48, 'y0'); cv.rect(86, 44, 91, 48, 'm0')   # lights
    for wx in (20, 74):
        cv.ellipse(wx, 56, 8, 7, 'a0'); cv.ellipse(wx, 56, 4, 4, 'c2'); cv.px(wx, 56, 'c4')
    cv.rect(0, 58, 95, 63, CL)
    for wx in (20, 74):   # flat tyres sitting on ground
        cv.rect(wx - 8, 58, wx + 8, 61, 'a0')
    rust_spots(cv, 4, 18, 91, 54, 70)
    if variant == 1:   # crushed roof + debris
        for x in range(30, 70):
            cv.rect(x, 18, x, 24 + int(4 * math.sin(x / 5)), CL)
        cv.rect(36, 12, 60, 20, 'c3'); cv.hline(36, 60, 12, 'c5'); cv.line(36, 20, 30, 30, 'c1')
    grime(cv, .35)
    outline_dark(cv)
    return cv


def bus():
    cv = Canvas(T * 6, T * 3)
    cv.rect(4, 10, 187, 84, 'y0'); cv.hline(4, 187, 10, 'y1'); cv.rect(4, 70, 187, 84, 'n2')
    for x in range(14, 176, 22):
        cv.rect(x, 20, x + 18, 40, 'q0'); cv.hline(x, x + 18, 20, 'q1')
        if (x // 22) % 2: cv.rect(x + 2, 22, x + 14, 36, 'b0')
    cv.rect(160, 44, 180, 80, 'q0'); cv.vline(170, 44, 80, 'c2')   # door
    cv.rect(4, 50, 187, 53, 'k0')                                  # faded stripe
    for wx in (36, 150):
        cv.ellipse(wx, 86, 11, 9, 'a0'); cv.ellipse(wx, 86, 5, 5, 'c2')
    cv.rect(0, 90, 191, 95, CL)
    for wx in (36, 150): cv.rect(wx - 11, 90, wx + 11, 93, 'a0')
    # front collapsed into ground, tilted look
    for y in range(10, 85):
        cv.rect(0, y, max(0, 18 - (y - 10) // 3), y, CL)
    for x in range(60, 120):   # roof caved in
        cv.rect(x, 10, x, 10 + int(8 * math.sin((x - 60) / 60 * math.pi)), CL)
    rust_spots(cv, 4, 10, 187, 84, 220)
    for x in range(20, 180, 9):   # moss on roof
        cv.px(x, 11, 'g4'); cv.px(x + 1, 11, 'g3')
    grime(cv, .4)
    outline_dark(cv)
    return cv


def motorcycle():
    cv = Canvas(T * 2, T)
    for wx in (12, 50):
        cv.ellipse(wx, 24, 7, 7, 'a0'); cv.ellipse(wx, 24, 4, 4, CL); cv.ellipse(wx, 24, 1, 1, 'c3')
    cv.line(12, 24, 30, 14, 'c2'); cv.line(30, 14, 50, 24, 'c2')
    cv.rect(22, 10, 40, 16, 'm0'); cv.hline(22, 40, 10, 'm1')
    cv.rect(18, 8, 26, 10, 'b1')
    cv.line(46, 6, 50, 24, 'c3'); cv.hline(43, 50, 6, 'c4')
    cv.rect(28, 17, 36, 21, 'c3')
    rust_spots(cv, 10, 6, 54, 31, 40)
    outline_dark(cv)
    return cv


def wreck():
    cv = Canvas(T * 3, T * 2)
    for y in range(24, 60):
        w = int(40 + (y - 24) * 1.2)
        cv.hline(48 - w // 2, 48 + w // 2, y, 'r0' if (y // 5) % 2 else 'r1')
    for y in range(24, 60, 3):
        for x in range(10, 86, 7):
            if cv.opaque(x, y): cv.px(x, y, 'r2')
    cv.rect(30, 30, 46, 40, 'b0'); cv.rect(52, 32, 64, 42, 'b0')
    cv.ellipse(70, 56, 8, 6, 'a0')
    rust_spots(cv, 0, 20, 95, 63, 100, ('r3', 'n2', 'r0'))
    outline_dark(cv)
    return cv


def vehicle_debris():
    cv = Canvas(T * 2, T)
    cv.ellipse(12, 24, 9, 7, 'a0'); cv.ellipse(12, 24, 4, 3, 'a2')          # tyre
    for y in range(14, 30):   # car door
        cv.hline(28, 58 - (y - 14) // 4, y, 'b3')
    cv.rect(32, 16, 50, 21, 'q0'); cv.hline(28, 56, 14, 'b4')
    rust_spots(cv, 28, 14, 60, 30, 40)
    outline_dark(cv)
    return cv


# ---- technology remnants
def holo_ad(frame):
    cv = Canvas(T * 2, T * 3)
    box(cv, 22, 84, 41, 95, 'c2', 'c4', 'b0')   # projector base
    cv.rect(28, 80, 35, 84, 'k1'); cv.px(31, 81, 'k4' if frame == 0 else 'k2')
    # beam
    for y in range(20, 80):
        spread = (80 - y) * 0.4
        for x in range(int(31 - spread), int(32 + spread)):
            if BAYER4[y % 4, x % 4] < .12: cv.px(x, y, 'k1')
    # glitching hologram panel: abstract emblem + scanlines
    off = 0 if frame == 0 else 3
    for y in range(6, 42):
        if y % 2 == 0: continue
        sh = off if 18 < y < 26 else 0
        cv.hline(8 + sh, 55 + sh, y, 'k1')
        if y in (7, 41): cv.hline(8, 55, y, 'k3')
    cv.ellipse(31 + off, 22, 10, 10, 'k2'); cv.ellipse(31 + off, 22, 6, 6, 'k1')
    for i in range(5):  # aksara-like strokes (original glyphs)
        x = 14 + i * 8
        cv.line(x, 34, x + 3, 30, 'k3'); cv.line(x + 3, 30, x + 5, 36, 'k3')
    if frame == 1: cv.rect(8, 12, 55, 15, CL)
    return cv


def display():
    cv = Canvas(T * 2, T * 2)
    box(cv, 2, 4, 61, 44, 'c1', 'c3', 'b0')
    cv.rect(5, 7, 58, 41, 'b0')
    for y in range(8, 41, 2): cv.hline(6, 57, y, 'b1')
    cv.rect(8, 10, 30, 18, 'k0'); cv.hline(9, 28, 12, 'k1'); cv.hline(9, 22, 15, 'k1')
    cv.line(36, 9, 52, 38, 'c4'); cv.line(40, 12, 50, 18, 'c3')   # crack
    cv.rect(28, 45, 35, 63, 'c2'); cv.rect(20, 60, 43, 63, 'c3')
    return cv


def terminal():
    cv = Canvas(T, T * 2)
    box(cv, 4, 16, 27, 63, 'c2', 'c4', 'b0')
    cv.rect(7, 20, 24, 34, 'b0'); cv.rect(8, 21, 23, 33, 'k0')
    cv.hline(9, 18, 24, 'k2'); cv.hline(9, 14, 27, 'k1'); cv.px(20, 30, 'k4')
    for y in range(40, 52, 3):
        for x in range(8, 24, 3): cv.rect(x, y, x + 1, y + 1, 'c4')
    cv.rect(10, 56, 21, 58, 'y0')
    rust_spots(cv, 4, 16, 27, 63, 20)
    return cv


def camera():
    cv = Canvas(T, T)
    cv.rect(2, 4, 5, 14, 'c2')
    cv.line(5, 8, 12, 12, 'c3')
    for y in range(10, 18):
        cv.hline(10, 26 - (y - 10) // 3, y + (0), 'c4')
    cv.hline(10, 26, 10, 'c6'); cv.rect(24, 13, 27, 16, 'b0'); cv.px(25, 14, 'm1')
    cv.line(12, 18, 10, 26, 'b0')
    return cv


def robot_parts(kind):
    if kind == 0:
        cv = Canvas(T * 2, T)
        cv.ellipse(18, 22, 12, 9, 'c3'); cv.ellipse(16, 20, 8, 6, 'c4'); cv.rect(4, 26, 32, 31, CL)
        cv.ellipse(14, 19, 3, 3, 'b0'); cv.px(14, 19, 'k3')   # optic
        cv.line(32, 26, 58, 28, 'c2'); cv.line(32, 27, 58, 29, 'c1')
        cv.ellipse(46, 27, 3, 3, 'c4')
        rust_spots(cv, 4, 10, 60, 31, 40)
        outline_dark(cv)
        return cv
    cv = Canvas(T * 2, T * 2)  # broken robotic arm
    pts = [(6, 60), (18, 38), (40, 30), (54, 12)]
    for (a, b) in zip(pts, pts[1:]):
        for d in range(-2, 3):
            cv.line(a[0], a[1] + d, b[0], b[1] + d, 'c3')
        cv.line(a[0], a[1] - 2, b[0], b[1] - 2, 'c5')
    for p in pts[1:3]:
        cv.ellipse(p[0], p[1], 4, 4, 'c2'); cv.px(p[0], p[1], 'k2')
    cv.line(54, 12, 60, 6, 'c4'); cv.line(54, 12, 61, 14, 'c4')
    for x in range(20, 40, 4): cv.line(x, 34, x - 4, 50, 'b0')   # wires
    rust_spots(cv, 0, 0, 63, 63, 50)
    outline_dark(cv)
    return cv


def neon(frame):
    cv = Canvas(T * 2, T)
    box(cv, 1, 3, 62, 28, 'b1', 'b2', 'b0')
    on, dim = ('k3', 'k1') if frame == 0 else ('k1', 'k0')
    pink_on = 'm1' if frame == 0 else 'm0'
    # original stylised glyph shapes (no real words)
    for i, x in enumerate(range(6, 56, 10)):
        c = on if i != 2 else (pink_on if frame == 0 else 'b2')
        cv.vline(x, 8, 22, c); cv.line(x, 8, x + 6, 14, c)
        if i % 2: cv.hline(x, x + 6, 22, c)
    if frame == 0:
        for x in range(6, 60, 3): cv.px(x, 25, dim)
    cv.line(10, 28, 6, 31, 'b0'); cv.line(54, 28, 58, 31, 'b0')
    return cv


def generator():
    cv = Canvas(T * 3, T * 2)
    box(cv, 4, 14, 91, 60, 'c2', 'c4', 'b0')
    for x in range(10, 50, 5): cv.rect(x, 20, x + 2, 50, 'c1')   # cooling fins
    cv.ellipse(70, 34, 13, 13, 'b1'); cv.ellipse(70, 34, 10, 10, 'k0'); cv.ellipse(70, 34, 4, 4, 'k2')
    cv.px(69, 32, 'k4')
    cv.rect(54, 52, 86, 55, 'y1')
    for x in range(54, 87, 4): cv.rect(x, 52, x + 1, 55, 'b0')
    cv.rect(40, 4, 50, 14, 'c3'); cv.hline(40, 50, 4, 'c5')   # exhaust
    cv.rect(0, 58, 95, 63, 'c1'); cv.hline(0, 95, 58, 'c3')
    rust_spots(cv, 4, 14, 91, 60, 120)
    for x in range(4, 92, 6): cv.vline(x, 54, 57, 'g2')
    return cv


# ---- environmental details
def glass():
    cv = Canvas(T, T)
    for _ in range(9):
        x, y = int(rng.integers(3, 29)), int(rng.integers(22, 31))
        cv.px(x, y, 'q3'); cv.px(x + 1, y, 'q1'); cv.px(x, y - 1, 'q2')
    return cv


def fragments(k):
    cv = Canvas(T, T)
    for i in range(3 + k):
        x = int(rng.integers(2, 22)); w = int(rng.integers(4, 9)); h = int(rng.integers(3, 7))
        y = 31 - h
        box(cv, x, y, x + w, 31, 'c3', 'c5', 'c1')
        if rng.random() < .5: cv.line(x + 2, y, x + 4, y - 4, 'r1')
    return cv


def rust_sheet():
    cv = Canvas(T, T)
    for y in range(18, 31):
        cv.hline(2 + (31 - y) // 3, 29, y, 'r1' if y % 3 else 'r0')
    cv.hline(6, 29, 18, 'r3')
    rust_spots(cv, 0, 18, 31, 31, 30, ('r2', 'n2', 'r0'))
    return cv


def pipes():
    cv = Canvas(T * 2, T)
    for i, (y, c, l) in enumerate([(14, 'c3', 'c5'), (22, 'r1', 'r3')]):
        cv.rect(0, y, 63, y + 5, c); cv.hline(0, 63, y, l); cv.hline(0, 63, y + 5, 'b0')
        cv.rect(20 + i * 18, y - 1, 25 + i * 18, y + 6, l)
    cv.rect(48, 14, 63, 20, CL); cv.vline(47, 14, 19, 'b0')   # broken end
    cv.px(50, 21, 'b4'); cv.px(51, 24, 'b4'); cv.px(51, 28, 'b5')   # drip
    return cv


def ac_unit():
    cv = Canvas(T, T)
    box(cv, 2, 6, 29, 27, 'c4', 'c6', 'c1')
    cv.ellipse(12, 16, 7, 7, 'c2'); cv.ellipse(12, 16, 5, 5, 'b1')
    cv.line(8, 12, 16, 20, 'c3'); cv.line(16, 12, 8, 20, 'c3')
    for y in range(9, 25, 3): cv.hline(21, 27, y, 'c2')
    cv.rect(4, 28, 7, 31, 'c2'); cv.rect(24, 28, 27, 31, 'c2')
    rust_spots(cv, 2, 6, 29, 27, 25)
    return cv


def debris_pile(w):
    cv = Canvas(T * w, T)
    W_ = T * w
    for x in range(W_):
        h = int(14 * math.sin(math.pi * x / (W_ - 1)) + rng.integers(0, 3))
        for y in range(31 - h, 32):
            v = (y - (31 - h)) / max(h, 1)
            cv.px(x, y, ramp_pick(['c4', 'c3', 'n2', 'c1'], v, x, y))
    for _ in range(4 * w):
        x = int(rng.integers(2, W_ - 8)); y = int(rng.integers(20, 28))
        box(cv, x, y, x + int(rng.integers(3, 7)), y + 3, 'c3', 'c5', 'c0')
    for _ in range(2 * w):
        x = int(rng.integers(4, W_ - 4)); cv.line(x, 22, x + 5, 12, 'r1')
    return cv


def furniture(kind):
    if kind == 'sofa':
        cv = Canvas(T * 2, T)
        cv.rect(4, 14, 59, 28, 'm0'); cv.hline(4, 59, 14, 'm1')
        cv.rect(4, 8, 12, 28, 'm0'); cv.rect(52, 8, 59, 28, 'm0'); cv.hline(4, 12, 8, 'm1')
        cv.rect(20, 14, 34, 18, 'n3')   # foam showing
        cv.rect(6, 29, 8, 31, 'n1'); cv.rect(55, 29, 57, 31, 'n1')
        grime(cv, .5); outline_dark(cv)
        return cv
    if kind == 'chair':
        cv = Canvas(T, T)
        cv.rect(8, 6, 10, 31, 'n3'); cv.rect(8, 18, 24, 20, 'n3'); cv.vline(24, 20, 31, 'n2')
        cv.line(10, 6, 14, 4, 'n4'); outline_dark(cv)
        return cv
    if kind == 'desk':
        cv = Canvas(T * 2, T)
        cv.rect(2, 12, 61, 15, 'n3'); cv.hline(2, 61, 12, 'n4')
        cv.rect(4, 16, 22, 31, 'n2'); cv.rect(6, 18, 20, 22, 'n1'); cv.vline(58, 16, 31, 'n2')
        box(cv, 34, 4, 46, 11, 'c2', 'c3', 'b0')   # old monitor
        outline_dark(cv)
        return cv
    cv = Canvas(T, T * 2)   # shelf, tipped
    box(cv, 4, 6, 27, 63, 'n2', 'n3', 'n0')
    for y in range(16, 60, 12):
        cv.hline(5, 26, y, 'n1')
        for x in range(7, 24, 5):
            if rng.random() < .6: cv.rect(x, y - 5, x + 2, y - 1, ['c4', 'k0', 'm0', 'y0'][int(rng.integers(0, 4))])
    return cv


def poster(k):
    cv = Canvas(T, T)
    cols = [('n4', 'm0'), ('c5', 'k1'), ('y1', 'b2')][k]
    cv.rect(5, 3, 26, 28, cols[0])
    if k == 0:
        cv.ellipse(15, 12, 6, 6, cols[1]); cv.hline(8, 23, 22, cols[1]); cv.hline(8, 18, 25, cols[1])
    elif k == 1:
        for y in range(6, 26, 4): cv.hline(8, 8 + (y * 7) % 15, y, cols[1])
    else:
        cv.line(8, 25, 15, 6, cols[1]); cv.line(15, 6, 23, 25, cols[1]); cv.hline(11, 20, 18, cols[1])
    cv.rect(18, 20, 26, 28, CL); cv.line(18, 20, 26, 28, 'n2')   # torn corner
    for y in range(3, 29):
        if BAYER4[y % 4, 1] < .4: cv.px(5, y, 'b2')
    return cv


# =================================================================== NATURE
def tree_through_building():
    cv = Canvas(T * 4, T * 6)
    # broken wall chunk the tree grows through
    from gen_building import WALLS
    wr = np.random.default_rng(3)
    for ty in range(3, 6):
        for tx in range(4):
            t = Canvas(T, T); WALLS[0].body(t, wr); cv.paste(t, tx * T, ty * T)
    top = 100
    for x in range(128):
        top = int(np.clip(top + wr.integers(-3, 4), 92, 112))
        cv.rect(x, 96, x, top, CL); cv.px(x, top + 1, 'c4')
        if x < 6 or x > 121: cv.rect(x, 96, x, 191, CL)
    cv.rect(30, 120, 98, 191, 'b0')  # hole
    cv.hline(30, 98, 120, 'c1')
    # trunk
    for y in range(40, 192):
        w = 7 + (192 - y) // 30
        cx = 64 + int(6 * math.sin(y / 25))
        cv.hline(cx - w, cx + w, y, 'n2')
        cv.px(cx - w, y, 'n4'); cv.px(cx - w + 1, y, 'n3'); cv.px(cx + w, y, 'n0'); cv.px(cx + w - 1, y, 'n1')
    for y in range(50, 190, 7): cv.hline(58, 62, y, 'n1')
    # roots over wall
    for sx, d in ((52, -1), (76, 1), (60, -1), (70, 1)):
        x, y = sx, 150
        for i in range(60):
            cv.px(x, y, 'n2'); cv.px(x, y + 1, 'n0'); cv.px(x, y - 1, 'n3')
            x += d if rng.random() < .7 else 0; y += 1 if rng.random() < .6 else 0
            if not (0 <= x < 128 and y < 192): break
    for (bx, by, ex, ey) in ((64, 80, 24, 54), (64, 70, 104, 40), (64, 95, 108, 70)):
        cv.line(bx, by, ex, ey, 'n2'); cv.line(bx, by + 1, ex, ey + 1, 'n1')
    leaves(cv, 64, 42, 56, 30, 11)
    leaves(cv, 24, 56, 20, 13, 12)
    leaves(cv, 106, 66, 18, 12, 13)
    outline_dark(cv)
    return cv


def roots_wall(k):
    cv = Canvas(T * 2, T * 2)
    r = np.random.default_rng(40 + k)
    for s in range(6):
        x, y = int(r.integers(8, 56)), 0
        th = 2
        while y < 64 and 0 <= x < 64:
            cv.rect(x, y, x + th - 1, y, 'n2'); cv.px(x, y, 'n3'); cv.px(x + th, y, 'n0')
            y += 1
            if r.random() < .35: x += int(r.integers(-1, 2))
            if r.random() < .03 and th > 1: th -= 1
            if r.random() < .04:
                bx, by = x, y
                for i in range(int(r.integers(6, 16))):
                    cv.px(bx, by, 'n1'); bx += 1 if s % 2 else -1; by += int(r.random() < .5)
    for _ in range(10):
        x, y = int(r.integers(0, 64)), int(r.integers(0, 64))
        if cv.opaque(x, y): cv.px(x, y, 'g3'); cv.px(x + 1, y, 'g4')
    return cv


def vines(k):
    cv = Canvas(T, T * 3)
    r = np.random.default_rng(60 + k)
    for s in range(3 + k):
        x = int(r.integers(4, 28)); L = int(r.integers(40, 96))
        for y in range(L):
            xx = x + int(2 * math.sin(y / 7 + s))
            cv.px(xx, y, 'g2')
            if y % 5 == 0:
                cv.px(xx - 1, y, 'g4'); cv.px(xx + 1, y + 1, 'g3'); cv.px(xx - 2, y + 1, 'g5' if y % 10 else 'g3')
        cv.px(x, L, 'g5')
    return cv


def moss_patch(k):
    cv = Canvas(T, T)
    r = np.random.default_rng(80 + k)
    cy = [26, 8, 16][k]
    for _ in range(40):
        x = int(r.normal(16, 6)); y = int(r.normal(cy, 3))
        cv.px(x, y, ['g2', 'g3', 'g4', 'g5'][int(r.integers(0, 4))])
    return cv


def bush(w, k):
    cv = Canvas(T * w, T)
    leaves(cv, T * w // 2, 22, T * w // 2 - 3, 10, 90 + k)
    outline_dark(cv, 'g0')
    return cv


def grass_tuft(k):
    cv = Canvas(T, T)
    r = np.random.default_rng(100 + k)
    for i in range(10 + k * 3):
        x = int(r.integers(3, 29)); h = int(r.integers(4, 14))
        lean = int(r.integers(-3, 4))
        for j in range(h):
            cv.px(x + lean * j // h, 31 - j, 'g3' if j < h // 2 else ('g5' if j < h - 1 else 'g6'))
    if k == 2:
        cv.px(10, 18, 'y2'); cv.px(22, 20, 'w2')
    return cv


def rooftop_plant(k):
    cv = Canvas(T, T)
    if k == 0:   # potted-plant gone wild
        cv.rect(10, 22, 21, 31, 'r1'); cv.hline(10, 21, 22, 'r2')
        leaves(cv, 16, 14, 11, 9, 120)
    else:        # sapling on ledge
        cv.vline(16, 12, 31, 'n2'); cv.line(16, 18, 10, 12, 'n2')
        leaves(cv, 16, 9, 9, 6, 121)
    outline_dark(cv, 'g0')
    return cv


def tree_around_car():
    cv = Canvas(T * 4, T * 4)
    c = car('m0', 'm1', 'r0', 0)
    cv.paste(c, 16, 64)
    for y in range(20, 128):   # trunk growing through the car
        cx = 64 + int(4 * math.sin(y / 18))
        w = 5 + (128 - y) // 25
        cv.hline(cx - w, cx + w, y, 'n2'); cv.px(cx - w, y, 'n3'); cv.px(cx + w, y, 'n0')
    for sx in (40, 90):   # roots wrapping
        for x in range(min(sx, 64), max(sx, 64)):
            y = 118 + int(4 * math.sin(x / 5))
            cv.px(x, y, 'n2'); cv.px(x, y + 1, 'n0')
    leaves(cv, 64, 32, 52, 24, 140)
    outline_dark(cv)
    return cv


# =================================================================== packing
def pack(items, cols_cells, name):
    """Shelf-pack (name, canvas, collision) into a grid-aligned sheet."""
    placed = []
    x = y = 0
    shelf_h = 0
    for nm, cv, coll in items:
        w, h = cv.w // T, cv.h // T
        if x + w > cols_cells:
            x = 0; y += shelf_h; shelf_h = 0
        placed.append((nm, cv, coll, x, y, w, h))
        x += w
        shelf_h = max(shelf_h, h)
    H = y + shelf_h
    sheet = Canvas(cols_cells * T, H * T)
    meta = []
    for nm, cv, coll, x, y, w, h in placed:
        sheet.paste(cv, x * T, y * T)
        entry = {'name': nm, 'x': x, 'y': y, 'w': w, 'h': h, 'collision': coll}
        if coll == 'oneway_top':   # roof height (px from top of the prop box) for the one-way collider
            a = cv.a[:, cv.w // 4: 3 * cv.w // 4, 3]
            rows = np.nonzero(a.max(axis=1))[0]
            entry['roof_y'] = int(rows[0]) if len(rows) else 0
        meta.append(entry)
    sheet.img().save(f'{OUT}/{name}.png')
    json.dump({'tile_size': T, 'texture': name + '.png', 'props': meta}, open(f'{OUT}/{name}.json', 'w'), indent=1)
    print(name, sheet.w, sheet.h, len(meta))


def main():
    urban = [
        # C. infrastructure
        ('streetlight', streetlight(), 'none'), ('streetlight_bent', streetlight(True), 'none'),
        ('traffic_light', traffic_light(), 'none'),
        ('sign_warning', sign(0), 'none'), ('sign_direction', sign(1), 'none'), ('sign_round', sign(2), 'none'),
        ('bus_stop', bus_stop(), 'none'), ('electric_pole', pole(), 'none'),
        ('cable_hanging', cable_hang(), 'none'), ('street_ad_board', ad_board(), 'none'),
        ('billboard_broken', billboard(), 'oneway_top'), ('subway_entrance', subway_entrance(), 'none'),
        ('fence_chainlink', fence(0), 'none'), ('fence_chainlink_torn', fence(1), 'none'),
        # D. vehicles (roof works as one-way platform)
        ('car_blue', car(), 'oneway_top'), ('car_red_crushed', car('m0', 'm1', 'r0', 1), 'oneway_top'),
        ('bus_wreck', bus(), 'oneway_top'), ('motorcycle', motorcycle(), 'none'),
        ('vehicle_rusted_wreck', wreck(), 'oneway_top'), ('vehicle_debris', vehicle_debris(), 'none'),
        # F. technology remnants
        ('holo_ad_f0', holo_ad(0), 'none'), ('holo_ad_f1', holo_ad(1), 'none'),
        ('display_damaged', display(), 'none'), ('security_terminal', terminal(), 'none'),
        ('surveillance_camera', camera(), 'none'), ('robot_head_parts', robot_parts(0), 'none'),
        ('robot_arm_broken', robot_parts(1), 'none'), ('neon_sign_f0', neon(0), 'none'),
        ('neon_sign_f1', neon(1), 'none'), ('power_generator', generator(), 'oneway_top'),
        # G. details
        ('broken_glass', glass(), 'none'), ('concrete_fragments_a', fragments(0), 'none'),
        ('concrete_fragments_b', fragments(2), 'none'), ('rusted_metal_sheet', rust_sheet(), 'none'),
        ('pipes_broken', pipes(), 'none'), ('ac_unit', ac_unit(), 'none'),
        ('debris_pile_small', debris_pile(2), 'none'), ('debris_pile_large', debris_pile(3), 'none'),
        ('sofa_ruined', furniture('sofa'), 'none'), ('chair_broken', furniture('chair'), 'none'),
        ('desk_office', furniture('desk'), 'none'), ('shelf_fallen', furniture('shelf'), 'none'),
        ('poster_a', poster(0), 'none'), ('poster_b', poster(1), 'none'), ('poster_c', poster(2), 'none'),
    ]
    pack(urban, 16, 'props_urban')
    nature = [
        ('tree_through_building', tree_through_building(), 'none'),
        ('tree_around_car', tree_around_car(), 'none'),
        ('roots_wall_a', roots_wall(0), 'none'), ('roots_wall_b', roots_wall(1), 'none'),
        ('vines_a', vines(0), 'none'), ('vines_b', vines(1), 'none'), ('vines_c', vines(2), 'none'),
        ('moss_patch_floor', moss_patch(0), 'none'), ('moss_patch_ceiling', moss_patch(1), 'none'),
        ('moss_patch_wall', moss_patch(2), 'none'),
        ('bush_small', bush(1, 0), 'none'), ('bush_small_b', bush(1, 1), 'none'), ('bush_wide', bush(2, 2), 'none'),
        ('grass_tuft_a', grass_tuft(0), 'none'), ('grass_tuft_b', grass_tuft(1), 'none'),
        ('grass_tuft_flower', grass_tuft(2), 'none'),
        ('rooftop_plant_pot', rooftop_plant(0), 'none'), ('rooftop_sapling', rooftop_plant(1), 'none'),
    ]
    pack(nature, 12, 'nature')


if __name__ == '__main__':
    main()
