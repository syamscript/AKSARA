"""Main terrain tileset: 7 collision materials, each a full 47-tile blob autotile
(Godot terrain mode 'Match Corners and Sides') + 8 fill variants + 8 top-surface
variants, plus a misc block of one-way platforms, slopes and drainage tiles.

Writes: terrain_city.png and terrain_city.json (tile metadata for the Godot builder)."""
import json, math, sys
import numpy as np
from px import Canvas, P, T, periodic_noise, ramp_pick, crack, BAYER4

OUT = sys.argv[1]

N, NE, E, SE, S, SW, W, NW = 1, 2, 4, 8, 16, 32, 64, 128


def reduce_mask(m):
    if not (m & N and m & E): m &= ~NE
    if not (m & S and m & E): m &= ~SE
    if not (m & S and m & W): m &= ~SW
    if not (m & N and m & W): m &= ~NW
    return m


_ALL = sorted({reduce_mask(m) for m in range(256)})
_CLASSIC = []
for _v in [S, N | S, N, 0]:            # rows: top, middle, bottom, single
    for _h in [E, W | E, W, 0]:        # cols: left, middle, right, single
        _CLASSIC.append(reduce_mask(_v | _h | NE | SE | SW | NW))
BLOB = _CLASSIC + [m for m in _ALL if m not in _CLASSIC]
assert len(BLOB) == 47


def prof(seed, amp, period=T):
    """Periodic integer edge profile (0..amp) of length 32 that tiles."""
    rng = np.random.default_rng(seed)
    ph = rng.random(3) * 6.28
    xs = np.arange(period)
    v = (np.sin(xs * 2 * math.pi / period + ph[0]) * .5 + np.sin(xs * 4 * math.pi / period + ph[1]) * .35
         + np.sin(xs * 8 * math.pi / period + ph[2]) * .15)
    v = (v - v.min()) / (v.max() - v.min() + 1e-9)
    return np.round(v * amp).astype(int)


# ------------------------------------------------------------------ materials
class Mat:
    name = ''
    ramp = ['c1', 'c2', 'c3', 'c4']
    cap_depth = 3
    hi = 'c5'      # left-edge highlight
    lo = 'c0'      # right/bottom outline
    top_amp, side_amp, bot_amp = 1, 2, 2
    seed = 0

    def __init__(self):
        self.noise = periodic_noise(T, T, 16, self.seed, 3)
        self.fine = periodic_noise(T, T, 4, self.seed + 7, 2)
        self.ptop = prof(self.seed + 1, self.top_amp)
        self.pbot = prof(self.seed + 2, self.bot_amp)
        self.pl = prof(self.seed + 3, self.side_amp)
        self.pr = prof(self.seed + 4, self.side_amp)

    contrast = 0.38
    speck = 14

    def body(self, cv, rng):
        for y in range(T):
            for x in range(T):
                v = self.noise[y, x] * .75 + self.fine[y, x] * .25
                v = min(1, max(0, 0.5 + (v - 0.5) * self.contrast * 1.6))
                cv.px(x, y, ramp_pick(self.ramp, v, x, y))
        r = np.random.default_rng(self.seed + 5)   # periodic aggregate pebbles
        for _ in range(self.speck):
            x, y = int(r.integers(0, T)), int(r.integers(0, T))
            cv.px(x, y, self.ramp[-1]); cv.px(x, (y + 1) % T, self.ramp[0])

    def detail(self, cv, rng, k):
        """Interior-only decoration for fill variant k (keeps 3px from edges)."""
        if k == 0:
            return
        if k in (1, 4, 6):
            crack(cv, rng, int(rng.integers(6, 26)), int(rng.integers(6, 24)), int(rng.integers(8, 16)),
                  self.lo, None)
        if k in (2, 5):
            for _ in range(int(rng.integers(2, 5))):  # pits
                x, y = int(rng.integers(4, 28)), int(rng.integers(4, 28))
                cv.px(x, y, self.lo); cv.px(x + 1, y, self.ramp[0]); cv.px(x, y + 1, self.ramp[-1])
        if k == 3:  # exposed rebar stub
            y = int(rng.integers(8, 24))
            for x in range(6, 26):
                if rng.random() < .8:
                    cv.px(x, y, 'r1')
                    cv.px(x, y + 1, 'r0')
            cv.px(6, y, 'r2')
        if k == 7:  # embedded chunk
            x, y = int(rng.integers(8, 20)), int(rng.integers(8, 20))
            cv.rect(x, y, x + 5, y + 3, self.ramp[-1])
            cv.hline(x, x + 5, y + 4, self.lo)
            cv.vline(x + 6, y, y + 4, self.lo)
            cv.hline(x, x + 4, y, self.hi)

    def cap(self, cv, x, y0, depth, rng, variant):
        """Colour the exposed-top band at column x starting at y0."""
        cv.px(x, y0, self.hi)
        for d in range(1, depth):
            cv.px(x, y0 + d, self.ramp[-1] if d == 1 else self.ramp[-2])
        cv.px(x, y0 + depth, self.lo if (x % 7) else self.ramp[0])

    def top_variant(self, cv, rng, k, topy):
        pass

    def bottom_extra(self, cv, rng, xs_bottom):
        pass


class Asphalt(Mat):
    name = 'asphalt_road'; seed = 11
    ramp = ['a1', 'c1', 'a2', 'c2']  # concrete road bed/gravel below the road
    hi, lo = 'a4', 'a0'
    cap_depth = 10
    top_amp = 1

    def cap(self, cv, x, y0, depth, rng, variant):
        cv.px(x, y0, 'a4' if x % 5 else 'c4')
        for d in range(1, depth):
            v = self.fine[(y0 + d) % T, x]
            cv.px(x, y0 + d, ramp_pick(['a1', 'a2', 'a3'], v, x, y0 + d))
        # aggregate speckles
        if rng.random() < .12:
            cv.px(x, y0 + int(rng.integers(2, depth)), 'a4')
        cv.px(x, y0 + depth, 'a0')
        cv.px(x, y0 + depth + 1, 'c2' if x % 3 else 'c1')  # base course
        cv.px(x, y0 + depth + 2, 'c1')

    def top_variant(self, cv, rng, k, topy):
        if k == 1:  # faded lane dash
            for x in range(4, 28):
                cv.px(x, topy + 1, 'y0' if BAYER4[1, x % 4] < .7 else 'a3')
        elif k == 2:  # pothole
            cx = int(rng.integers(10, 22))
            for x in range(cx - 5, cx + 6):
                dd = 3 - abs(x - cx) // 2
                for d in range(0, max(1, dd)):
                    cv.px(x, topy + d, (0, 0, 0, 0) if d < dd - 1 else 'a0')
        elif k == 3:  # long crack
            crack(cv, rng, 3, topy + 3, 26, 'a0', 'a4', 1)
        elif k == 4:  # manhole cover edge
            cv.hline(8, 23, topy, 'c5'); cv.hline(8, 23, topy + 1, 'c3')
            for x in range(9, 23, 3): cv.px(x, topy + 1, 'c1')
        elif k == 5:  # grass sprouting through crack
            crack(cv, rng, 10, topy + 2, 12, 'a0', None, 1)
            for x in (12, 13, 15):
                cv.vline(x, topy - 2, topy, 'g4'); cv.px(x, topy - 3, 'g5')
        elif k == 6:  # faded white edge line
            for x in range(0, 32):
                cv.px(x, topy + 2, 'c6' if (x // 3) % 3 else 'a3')
        elif k == 7:  # broken glass glints
            for _ in range(5):
                x = int(rng.integers(2, 30)); cv.px(x, topy, 'q3'); cv.px(x + 1, topy + 1, 'q1')


class Concrete(Mat):
    name = 'cracked_concrete'; seed = 23
    ramp = ['c1', 'c2', 'c3', 'c4']
    hi, lo = 'c6', 'c0'
    cap_depth = 3

    def body(self, cv, rng):
        super().body(cv, rng)
        # formwork seams (period 16) for a cast-concrete feel
        for x in range(T):
            if self.fine[15, x] > .35:
                cv.px(x, 15, 'c2')


class Sidewalk(Mat):
    name = 'sidewalk'; seed = 37
    ramp = ['c1', 'c2', 'c3', 'n2']
    hi, lo = 'c7', 'c0'
    cap_depth = 7
    top_amp = 0

    def cap(self, cv, x, y0, depth, rng, variant):
        grout = (x % 16 == 15)
        cv.px(x, y0, 'c7' if not grout else 'c4')
        for d in range(1, 5):
            c = 'c5' if d < 3 else 'c4'
            if grout: c = 'c2'
            if self.fine[d, x] > .7: c = 'g3' if d == 4 and grout else c
            cv.px(x, y0 + d, c)
        cv.px(x, y0 + 5, 'c3')       # curb face
        cv.px(x, y0 + 6, 'c2')
        cv.px(x, y0 + 7, 'c0')

    def top_variant(self, cv, rng, k, topy):
        if k in (1, 4):  # broken paver
            x = int(rng.integers(2, 14)) + (16 if k == 4 else 0)
            cv.rect(x, topy, x + 6, topy + 1, (0, 0, 0, 0))
            cv.hline(x, x + 6, topy + 2, 'c1')
        elif k == 2:  # moss in grout
            cv.vline(15, topy + 1, topy + 4, 'g4'); cv.px(14, topy, 'g5'); cv.px(16, topy, 'g4')
        elif k == 3:  # tilted slab
            cv.hline(17, 30, topy - 1, 'c7'); cv.hline(17, 30, topy, 'c5')
        elif k == 5:
            crack(cv, rng, 4, topy + 1, 14, 'c1', None, 1)
        elif k == 6:  # weed
            for x, h in ((6, 3), (7, 5), (8, 2), (9, 4)):
                cv.vline(x, topy - h, topy, 'g4'); cv.px(x, topy - h, 'g6')
        elif k == 7:  # yellow tactile strip remnant
            for x in range(2, 30):
                if x % 2 == 0: cv.px(x, topy + 1, 'y1')


class Moss(Mat):
    name = 'moss_concrete'; seed = 41
    ramp = ['c1', 'c2', 'c2', 'g1']
    hi, lo = 'g5', 'g0'
    cap_depth = 5
    top_amp = 2

    def cap(self, cv, x, y0, depth, rng, variant):
        cv.px(x, y0, 'g6' if self.fine[0, x] > .55 else 'g5')
        for d in range(1, depth):
            v = self.fine[d, x]
            cv.px(x, y0 + d, ramp_pick(['g2', 'g3', 'g4'], 1 - d / depth * .7 + v * .2 - .2, x, y0 + d))
        # drips of moss downward
        L = int(self.noise[3, x] * 7) - 2
        for d in range(depth, depth + max(0, L)):
            cv.px(x, y0 + d, 'g2' if d < depth + L - 1 else 'g1')

    def bottom_extra(self, cv, rng, bottoms):
        for x, yb in bottoms:
            if self.noise[5, x] > .62:
                L = int((self.noise[5, x] - .6) * 18)
                for d in range(1, L):
                    if yb + d < T: cv.px(x, yb + d, 'g2' if d < L - 1 else 'g3')

    def top_variant(self, cv, rng, k, topy):
        if k in (1, 3, 5):
            for _ in range(3):
                x = int(rng.integers(3, 29))
                cv.vline(x, topy - 3, topy, 'g4'); cv.px(x, topy - 4, 'g6')
                cv.px(x - 1, topy - 2, 'g5')
        if k in (2, 6):  # tiny flower
            x = int(rng.integers(5, 27)); cv.vline(x, topy - 3, topy, 'g3'); cv.px(x, topy - 4, 'y2')
        if k == 4:
            cv.ellipse(16, topy, 6, 2, 'g4'); cv.hline(12, 20, topy - 2, 'g6')
        if k == 7:  # fern
            for i in range(5):
                cv.line(16, topy, 10 + i * 3, topy - 4 + abs(i - 2), 'g4')


class GrassAsphalt(Asphalt):
    name = 'grass_asphalt'; seed = 53
    cap_depth = 9

    def cap(self, cv, x, y0, depth, rng, variant):
        super().cap(cv, x, y0, depth, rng, variant)
        h = int(self.noise[1, x] * 6) - 1
        for d in range(h):
            yy = y0 - d
            if yy >= 0:
                cv.px(x, yy, 'g4' if d < h - 1 else ('g6' if x % 3 else 'g5'))
        if h > 0:
            cv.px(x, y0, 'g3')
            if self.fine[2, x] > .5:
                cv.px(x, y0 + 1, 'g2')

    def top_variant(self, cv, rng, k, topy):
        if k in (1, 4):
            for x in range(4, 28, 2):
                cv.vline(x, max(0, topy - 7), topy, 'g4'); cv.px(x, max(0, topy - 8), 'g6')
        elif k == 2:
            crack(cv, rng, 6, topy + 2, 18, 'a0', 'g3', 1)
        elif k == 3:  # dandelion
            cv.vline(20, max(0, topy - 7), topy, 'g3'); cv.px(20, max(0, topy - 8), 'y2'); cv.px(19, max(0, topy - 8), 'y1')
        elif k == 5:
            super().top_variant(cv, rng, 1, topy + 2)
        elif k == 6:
            super().top_variant(cv, rng, 2, topy + 2)


class Rubble(Mat):
    name = 'rubble_ground'; seed = 67
    ramp = ['n1', 'c1', 'c2', 'n2']
    hi, lo = 'c5', 'n0'
    cap_depth = 2
    top_amp, side_amp, bot_amp = 3, 3, 3

    def body(self, cv, rng):
        super().body(cv, rng)
        # chunky stones: periodic placement so tiles connect
        r = np.random.default_rng(self.seed + 99)
        for _ in range(9):
            x, y = int(r.integers(0, T)), int(r.integers(0, T))
            w, h = int(r.integers(3, 8)), int(r.integers(2, 5))
            col = ['c3', 'c4', 'n3', 'c2'][int(r.integers(0, 4))]
            for yy in range(h):
                for xx in range(w):
                    if (xx in (0, w - 1)) and yy in (0, h - 1):
                        continue
                    X, Y = (x + xx) % T, (y + yy) % T
                    c = col
                    if yy == 0: c = 'c5' if col != 'n3' else 'n4'
                    if yy == h - 1 or xx == w - 1: c = 'c1'
                    cv.px(X, Y, c)

    def top_variant(self, cv, rng, k, topy):
        if k:
            x = int(rng.integers(3, 22)); w = int(rng.integers(4, 9))
            cv.rect(x, topy - 3, x + w, topy, 'c4'); cv.hline(x, x + w, topy - 3, 'c6')
            cv.vline(x + w, topy - 3, topy, 'c1')
            if k % 2:
                cv.line(x + 1, topy - 4, x + w + 2, topy - 6, 'r1')  # bent rebar


class Underground(Mat):
    name = 'underground_concrete'; seed = 79
    ramp = ['b1', 'b2', 'c1', 'b3']
    hi, lo = 'c4', 'b0'
    cap_depth = 4
    top_amp = 0

    def body(self, cv, rng):
        super().body(cv, rng)
        for x in range(T):
            cv.px(x, 0, 'b2')     # panel seam (period 32)
            cv.px(x, 31, 'b1')
        for y in range(T):
            cv.px(0, y, 'b3'); cv.px(31, y, 'b1')

    def cap(self, cv, x, y0, depth, rng, variant):
        cv.px(x, y0, 'c5')
        cv.px(x, y0 + 1, 'c4' if x % 8 != 3 else 'c6')   # bolts
        cv.px(x, y0 + 2, 'c3')
        cv.px(x, y0 + 3, 'b0')
        cv.px(x, y0 + 4, 'k1' if (x // 4) % 4 == 0 else 'b2')  # dim cyan strip

    def detail(self, cv, rng, k):
        if k in (2, 6):  # cyan indicator light
            x, y = int(rng.integers(8, 22)), int(rng.integers(8, 22))
            cv.rect(x, y, x + 3, y + 1, 'k2'); cv.px(x + 1, y, 'k4'); cv.rect(x - 1, y - 1, x + 4, y - 1, 'b0')
        elif k == 3:  # vent grille
            for yy in range(10, 20, 2): cv.hline(9, 22, yy, 'b0'); cv.hline(9, 22, yy + 1, 'b3')
        elif k == 5:  # water stain
            for y in range(4, 28):
                cv.px(14 + (y % 3 == 0), y, 'b0' if y % 2 else 'b1')
        else:
            super().detail(cv, rng, k)

    def top_variant(self, cv, rng, k, topy):
        if k in (1, 5):  # hazard stripe remnant
            for x in range(4, 28):
                cv.px(x, topy + 2, 'y1' if (x // 2) % 2 else 'c1')
        elif k == 2:
            cv.hline(6, 26, topy + 4, 'k3')
        elif k == 3:
            crack(cv, rng, 8, topy + 1, 12, 'b0', None, 1)


MATS = [Asphalt(), Concrete(), Sidewalk(), Moss(), GrassAsphalt(), Rubble(), Underground()]


# ------------------------------------------------------------------ blob tile
def draw_blob(mat, mask, rng, fill_variant=0, top_variant=0):
    cv = Canvas(T, T)
    mat.body(cv, rng)
    mat.detail(cv, rng, fill_variant)
    ex_n, ex_s, ex_w, ex_e = not mask & N, not mask & S, not mask & W, not mask & E
    keep = np.ones((T, T), bool)
    for y in range(T):
        for x in range(T):
            if ex_n and y < mat.ptop[x]: keep[y, x] = False
            if ex_s and y > T - 1 - mat.pbot[x]: keep[y, x] = False
            if ex_w and x < mat.pl[y]: keep[y, x] = False
            if ex_e and x > T - 1 - mat.pr[y]: keep[y, x] = False
            ch = 4
            if ex_n and ex_w and x + y < ch: keep[y, x] = False
            if ex_n and ex_e and (T - 1 - x) + y < ch: keep[y, x] = False
            if ex_s and ex_w and x + (T - 1 - y) < ch + 1: keep[y, x] = False
            if ex_s and ex_e and (T - 1 - x) + (T - 1 - y) < ch + 1: keep[y, x] = False
    cv.a[~keep] = 0

    def first(col_iter):
        for v in col_iter:
            if v is not None:
                return v
    # side shading
    if ex_w:
        for y in range(T):
            xs = [x for x in range(T) if keep[y, x]]
            if xs:
                cv.px(xs[0], y, mat.lo); cv.px(xs[0] + 1, y, mat.hi)
    if ex_e:
        for y in range(T):
            xs = [x for x in range(T) if keep[y, x]]
            if xs:
                cv.px(xs[-1], y, mat.lo); cv.px(xs[-1] - 1, y, mat.ramp[0])
    bottoms = []
    if ex_s:
        for x in range(T):
            ys = [y for y in range(T) if keep[y, x]]
            if ys:
                cv.px(x, ys[-1], mat.lo); cv.px(x, ys[-1] - 1, mat.ramp[0])
                bottoms.append((x, ys[-1]))
        mat.bottom_extra(cv, rng, bottoms)
    topy = None
    if ex_n:
        tops = []
        for x in range(T):
            ys = [y for y in range(T) if keep[y, x]]
            if ys:
                tops.append(ys[0])
                mat.cap(cv, x, ys[0], mat.cap_depth, rng, top_variant)
        topy = min(tops) if tops else 0
        mat.top_variant(cv, rng, top_variant, int(np.median(tops)) if tops else 0)
    # inner corners: small shadow notch + cap continuation
    def inner(cx, cy, sx, sy):
        for i in range(3):
            for j in range(3 - i):
                X, Y = cx + sx * i, cy + sy * j
                cv.px(X, Y, mat.lo if (i == 0 or j == 0) else mat.ramp[0])
    if mask & N and mask & W and not mask & NW: inner(0, 0, 1, 1)
    if mask & N and mask & E and not mask & NE: inner(T - 1, 0, -1, 1)
    if mask & S and mask & W and not mask & SW: inner(0, T - 1, 1, -1)
    if mask & S and mask & E and not mask & SE: inner(T - 1, T - 1, -1, -1)
    return cv


PEER = [  # godot peering bit names for our mask bits
    (N, 'top_side'), (NE, 'top_right_corner'), (E, 'right_side'), (SE, 'bottom_right_corner'),
    (S, 'bottom_side'), (SW, 'bottom_left_corner'), (W, 'left_side'), (NW, 'top_left_corner')]


def build():
    block = 8  # tiles per side of a material block
    cols = 2
    rows_blocks = 4
    W_ = cols * block * T
    H_ = rows_blocks * block * T
    sheet = Canvas(W_, H_)
    meta = {'tile_size': T, 'texture': 'terrain_city.png', 'terrains': [], 'tiles': []}
    for mi, mat in enumerate(MATS):
        bx, by = (mi % cols) * block, (mi // cols) * block
        meta['terrains'].append({'id': mi, 'name': mat.name, 'color': mat.hi})
        rng = np.random.default_rng(1000 + mi)
        for i, m in enumerate(BLOB):
            if i < 16:
                tx, ty = bx + i % 4, by + i // 4
            else:
                j = i - 16           # remaining 31 masks fill cols 4..7 rows 0..3, then rows 4..5
                if j < 16:
                    tx, ty = bx + 4 + j % 4, by + j // 4
                else:
                    tx, ty = bx + (j - 16) % 8, by + 4 + (j - 16) // 8
            t = draw_blob(mat, m, rng)
            sheet.paste(t, tx * T, ty * T)
            meta['tiles'].append({'x': tx, 'y': ty, 'terrain': mi, 'mask': m, 'collision': 'full',
                                  'prob': 1.0, 'kind': 'blob'})
        # slot 47 + row 6: fill variants; row 7: top-edge variants
        full = reduce_mask(255)
        top_mask = reduce_mask(E | SE | S | SW | W)
        slots = [(bx + 7, by + 5)] + [(bx + k, by + 6) for k in range(8)]
        for k, (tx, ty) in enumerate(slots):
            t = draw_blob(mat, full, rng, fill_variant=k % 8)
            sheet.paste(t, tx * T, ty * T)
            meta['tiles'].append({'x': tx, 'y': ty, 'terrain': mi, 'mask': full, 'collision': 'full',
                                  'prob': 0.025, 'kind': 'fill_variant'})
        for k in range(8):
            tx, ty = bx + k, by + 7
            t = draw_blob(mat, top_mask, rng, top_variant=k)
            sheet.paste(t, tx * T, ty * T)
            meta['tiles'].append({'x': tx, 'y': ty, 'terrain': mi, 'mask': top_mask, 'collision': 'full',
                                  'prob': 0.2 if k else 0.0, 'kind': 'top_variant'})
    # ---- misc block (block slot 7 -> right column, 4th row)
    bx, by = 1 * block, 3 * block
    misc = build_misc(sheet, bx, by)
    meta['tiles'] += misc
    sheet.img().save(OUT + '/terrain_city.png')
    meta['blob_masks'] = BLOB
    meta['peering'] = PEER
    json.dump(meta, open(OUT + '/terrain_city.json', 'w'), indent=1)
    print('terrain tiles:', len(meta['tiles']))


def build_misc(sheet, bx, by):
    tiles = []
    rng = np.random.default_rng(5)

    def put(cv, x, y, coll, name):
        sheet.paste(cv, (bx + x) * T, (by + y) * T)
        tiles.append({'x': bx + x, 'y': by + y, 'terrain': -1, 'collision': coll, 'name': name, 'kind': 'misc'})

    # row 0: one-way concrete slab L/M/R, steel girder L/M/R, plank L/R
    for i, part in enumerate('LMR'):
        cv = Canvas(T, T)
        cv.rect(0, 0, 31, 9, 'c3'); cv.hline(0, 31, 0, 'c6'); cv.hline(0, 31, 1, 'c5')
        cv.hline(0, 31, 9, 'c0'); cv.hline(0, 31, 8, 'c1')
        for x in range(T):
            if (x * 7 + i * 3) % 11 == 0: cv.px(x, 4, 'c1')
        if part == 'L':
            cv.rect(0, 0, 1, 9, (0, 0, 0, 0)); cv.vline(2, 1, 9, 'c6'); cv.px(2, 0, (0, 0, 0, 0))
            cv.line(3, 10, 5, 14, 'r1')  # hanging rebar
        if part == 'R':
            cv.rect(30, 0, 31, 9, (0, 0, 0, 0)); cv.vline(29, 1, 9, 'c0')
            cv.line(26, 10, 28, 15, 'r1'); cv.px(28, 16, 'r2')
        if part == 'M':
            crack(cv, rng, 10, 3, 10, 'c1', None, 1)
        put(cv, i, 0, 'oneway', 'slab_' + part)
    for i, part in enumerate('LMR'):
        cv = Canvas(T, T)
        cv.rect(0, 0, 31, 2, 'c5'); cv.hline(0, 31, 0, 'c6')
        cv.rect(0, 3, 31, 7, 'r0')
        for x in range(0, T, 8):  # lattice webbing
            cv.line(x, 3, x + 4, 7, 'r1'); cv.line(x + 4, 7, x + 8, 3, 'r1')
        cv.rect(0, 8, 31, 9, 'c3'); cv.hline(0, 31, 10, 'c0')
        for x in range(2, T, 8): cv.px(x, 1, 'c2')  # rivets
        if part == 'L': cv.rect(0, 0, 0, 10, (0, 0, 0, 0)); cv.vline(1, 0, 10, 'c6')
        if part == 'R': cv.rect(31, 0, 31, 10, (0, 0, 0, 0)); cv.vline(30, 0, 10, 'c0')
        put(cv, 3 + i, 0, 'oneway', 'girder_' + part)
    for i, part in enumerate('LR'):
        cv = Canvas(T, T)
        cv.rect(0, 0, 31, 4, 'n3'); cv.hline(0, 31, 0, 'n5'); cv.hline(0, 31, 4, 'n1')
        for x in range(0, T, 10): cv.vline(x, 1, 3, 'n2')
        cv.vline(4 if part == 'L' else 27, 5, 31, 'c2'); cv.vline(5 if part == 'L' else 28, 5, 31, 'c1')
        put(cv, 6 + i, 0, 'oneway', 'scaffold_' + part)
    # row 1: slopes (45 deg) for concrete and asphalt, up-right and up-left
    for i, (mat, up) in enumerate([(MATS[1], 'R'), (MATS[1], 'L'), (MATS[0], 'R'), (MATS[0], 'L')]):
        cv = Canvas(T, T)
        mat.body(cv, rng)
        for y in range(T):
            for x in range(T):
                solid = (x >= T - 1 - y) if up == 'R' else (x <= y)
                if not solid: cv.px(x, y, (0, 0, 0, 0))
        for x in range(T):
            y = T - 1 - x if up == 'R' else x
            cv.px(x, y, mat.hi); cv.px(x, y + 1, mat.ramp[-1]); cv.px(x, y + 2, mat.ramp[-1])
            cv.px(x, y + 3, mat.lo)
        put(cv, i, 1, 'slope_' + up, ('concrete' if i < 2 else 'asphalt') + '_slope_up_' + up)
    # half-height broken pavement
    for i in range(2):
        cv = Canvas(T, T)
        MATS[2].body(cv, rng)
        cv.a[:16] = 0
        for x in range(T): MATS[2].cap(cv, x, 16 + (1 if (x // 5 + i) % 3 == 0 else 0), 7, rng, 0)
        if i: cv.rect(20, 16, 31, 18, (0, 0, 0, 0))
        put(cv, 4 + i, 1, 'half', 'broken_pavement_half_%d' % i)
    # row 2: drainage tiles (collision full) : grate, pipe outlet, channel wall, channel floor
    cv = Canvas(T, T); MATS[6].body(cv, rng)
    cv.rect(2, 2, 29, 12, 'b0')
    for x in range(3, 29, 3): cv.vline(x, 3, 11, 'c3'); cv.vline(x + 1, 3, 11, 'c1')
    cv.hline(2, 29, 2, 'c4'); cv.hline(2, 29, 13, 'c2')
    put(cv, 0, 2, 'full', 'drain_grate')
    cv = Canvas(T, T); MATS[6].body(cv, rng)
    cv.ellipse(15.5, 14, 9, 9, 'c4'); cv.ellipse(15.5, 14, 7, 7, 'b0'); cv.ellipse(15.5, 15, 5, 5, 'b0')
    cv.rect(13, 22, 18, 31, 'b4'); cv.vline(15, 22, 31, 'b6'); cv.px(14, 26, 'k3')
    for y in range(9, 20, 3): cv.px(8, y, 'r1')
    put(cv, 1, 2, 'full', 'drain_pipe_outlet')
    cv = Canvas(T, T); MATS[6].body(cv, rng)
    for y in range(0, T, 4): cv.hline(0, 31, y, 'b1')
    for y in range(18, T): cv.hline(0, 31, y, 'b2' if y % 2 else 'b1')
    cv.hline(0, 31, 18, 'g2'); cv.hline(0, 31, 19, 'g1')
    put(cv, 2, 2, 'full', 'drain_channel_wall')
    for i in range(2):  # water surface (non-colliding, animated by 2 frames)
        cv = Canvas(T, T)
        for y in range(6, T):
            for x in range(T):
                cv.px(x, y, 'b3' if y < 9 else ('b2' if (x + y + i * 2) % 7 else 'b4'))
        for x in range(T):
            if (x + i * 3) % 6 < 3: cv.px(x, 6, 'q3')
            else: cv.px(x, 6, 'b5')
        put(cv, 3 + i, 2, 'none', 'drain_water_f%d' % i)
    cv = Canvas(T, T); MATS[6].body(cv, rng)  # ladder rungs embedded (climb W)
    for y in range(2, T, 6): cv.hline(8, 23, y, 'c5'); cv.hline(8, 23, y + 1, 'c2')
    cv.vline(8, 0, 31, 'c3'); cv.vline(23, 0, 31, 'c3')
    put(cv, 5, 2, 'none', 'ladder_bg')
    return tiles


if __name__ == '__main__':
    build()
