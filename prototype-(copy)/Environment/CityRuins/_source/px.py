"""Shared pixel-art helpers: palette, periodic noise, drawing primitives.
All art is drawn with a fixed palette (no smooth gradients); shading uses
ordered (Bayer) dithering between palette steps."""
import math, random
import numpy as np
from PIL import Image

T = 32  # tile size

def hx(h):
    h = h.lstrip('#')
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)

PAL = {
    # concrete greys (dark -> light)
    'c0': '#16181d', 'c1': '#23262d', 'c2': '#32363e', 'c3': '#444952', 'c4': '#5a606a',
    'c5': '#737a84', 'c6': '#8f969e', 'c7': '#aeb4b9',
    # dark blues (night / shadow / distance)
    'b0': '#0a0e18', 'b1': '#111829', 'b2': '#1a2439', 'b3': '#26344d', 'b4': '#354865',
    'b5': '#4a6182', 'b6': '#6a83a3',
    # moss greens
    'g0': '#141f14', 'g1': '#1f301c', 'g2': '#2d4526', 'g3': '#3e5d30', 'g4': '#537a3a',
    'g5': '#6f9748', 'g6': '#93b65e',
    # dull browns
    'n0': '#221813', 'n1': '#33251c', 'n2': '#4a3628', 'n3': '#624a35', 'n4': '#7d6446',
    'n5': '#9a8160',
    # rust / faded paint
    'r0': '#4e2418', 'r1': '#73361f', 'r2': '#9a4d28', 'r3': '#bd6c35',
    'y0': '#6e5f2a', 'y1': '#9c873e', 'y2': '#c4ad5a',
    'm0': '#5a2228', 'm1': '#86343a',
    # asphalt (blue-ish greys)
    'a0': '#17191e', 'a1': '#1f2228', 'a2': '#292d34', 'a3': '#343941', 'a4': '#41474f',
    # cyan tech accent
    'k0': '#0b3a44', 'k1': '#126a75', 'k2': '#21a8b0', 'k3': '#4fe0dc', 'k4': '#b8fff8',
    # warm light (sun shafts, old bulbs)
    'w0': '#8c7a52', 'w1': '#c9b27a', 'w2': '#efe0b0',
    # glass
    'q0': '#1b2c38', 'q1': '#2b4655', 'q2': '#4d7486', 'q3': '#8db3bf',
}
P = {k: hx(v) for k, v in PAL.items()}
CLEAR = (0, 0, 0, 0)

BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0


def new(w, h):
    return Image.new('RGBA', (w, h), CLEAR)


class Canvas:
    """Thin wrapper over a numpy RGBA array with pixel-art primitives."""
    def __init__(self, w, h, arr=None):
        self.w, self.h = w, h
        self.a = np.zeros((h, w, 4), dtype=np.uint8) if arr is None else arr

    def img(self):
        return Image.fromarray(self.a, 'RGBA')

    def px(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h and c is not None:
            self.a[y, x] = P[c] if isinstance(c, str) else c

    def get(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return tuple(self.a[y, x])
        return CLEAR

    def opaque(self, x, y):
        return 0 <= x < self.w and 0 <= y < self.h and self.a[y, x, 3] > 0

    def rect(self, x0, y0, x1, y1, c):  # inclusive
        for y in range(max(0, y0), min(self.h, y1 + 1)):
            for x in range(max(0, x0), min(self.w, x1 + 1)):
                self.px(x, y, c)

    def hline(self, x0, x1, y, c):
        self.rect(x0, y, x1, y, c)

    def vline(self, x, y0, y1, c):
        self.rect(x, y0, x, y1, c)

    def line(self, x0, y0, x1, y1, c):
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            self.px(x0, y0, c)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy; x0 += sx
            if e2 <= dx:
                err += dx; y0 += sy

    def dither_rect(self, x0, y0, x1, y1, c_a, c_b, t):
        """Fill with mix of two colours using Bayer threshold t (0..1 = amount of c_b)."""
        for y in range(max(0, y0), min(self.h, y1 + 1)):
            for x in range(max(0, x0), min(self.w, x1 + 1)):
                self.px(x, y, c_b if BAYER4[y % 4, x % 4] < t else c_a)

    def ellipse(self, cx, cy, rx, ry, c):
        for y in range(int(cy - ry), int(cy + ry) + 1):
            for x in range(int(cx - rx), int(cx + rx) + 1):
                if ((x - cx) / max(rx, .5)) ** 2 + ((y - cy) / max(ry, .5)) ** 2 <= 1.0:
                    self.px(x, y, c)

    def outline(self, c, only_empty=True):
        """1px outline around opaque pixels (outside)."""
        m = self.a[:, :, 3] > 0
        o = np.zeros_like(m)
        o[1:, :] |= m[:-1, :]; o[:-1, :] |= m[1:, :]
        o[:, 1:] |= m[:, :-1]; o[:, :-1] |= m[:, 1:]
        o &= ~m
        ys, xs = np.nonzero(o)
        for y, x in zip(ys, xs):
            self.px(x, y, c)

    def paste(self, other, ox, oy):
        """Alpha-over paste of another Canvas (binary alpha)."""
        for y in range(other.h):
            ty = oy + y
            if not 0 <= ty < self.h:
                continue
            for x in range(other.w):
                tx = ox + x
                if 0 <= tx < self.w and other.a[y, x, 3] > 0:
                    self.a[ty, tx] = other.a[y, x]


# ---------------------------------------------------------------- noise
def periodic_noise(w, h, cell, seed, octaves=2):
    """Value noise that tiles seamlessly with period (w, h). Returns 0..1 array."""
    rng = np.random.default_rng(seed)
    out = np.zeros((h, w))
    amp, tot = 1.0, 0.0
    c = cell
    for _ in range(octaves):
        gw, gh = max(1, w // c), max(1, h // c)
        g = rng.random((gh, gw))
        ys = np.arange(h) / c
        xs = np.arange(w) / c
        y0 = np.floor(ys).astype(int); x0 = np.floor(xs).astype(int)
        fy = ys - y0; fx = xs - x0
        fy = fy * fy * (3 - 2 * fy); fx = fx * fx * (3 - 2 * fx)
        a = g[np.ix_(y0 % gh, x0 % gw)]
        b = g[np.ix_(y0 % gh, (x0 + 1) % gw)]
        cc = g[np.ix_((y0 + 1) % gh, x0 % gw)]
        d = g[np.ix_((y0 + 1) % gh, (x0 + 1) % gw)]
        top = a + (b - a) * fx[None, :]
        bot = cc + (d - cc) * fx[None, :]
        out += amp * (top + (bot - top) * fy[:, None])
        tot += amp
        amp *= 0.5
        c = max(2, c // 2)
    return out / tot


def ramp_pick(ramp, v, x, y, dither=True):
    """Pick a palette key from ramp list using value v (0..1) with Bayer dithering."""
    n = len(ramp)
    f = v * (n - 1)
    i = int(math.floor(f))
    t = f - i
    if i >= n - 1:
        return ramp[-1]
    if not dither:
        return ramp[i + 1] if t >= 0.5 else ramp[i]
    # flat clusters, dither only in a narrow transition band (pixel-art style)
    if t < 0.38:
        return ramp[i]
    if t > 0.62:
        return ramp[i + 1]
    return ramp[i + 1] if BAYER4[y % 4, x % 4] < (t - 0.38) / 0.24 else ramp[i]


def crack(cv, rng, x, y, length, c_dark, c_light=None, dirx=None):
    """Random-walk crack line with optional highlight under it."""
    if dirx is None:
        dirx = rng.choice([-1, 1])
    for _ in range(length):
        cv.px(x, y, c_dark)
        if c_light is not None and cv.opaque(x, y + 1):
            cv.px(x, y + 1, c_light)
        r = rng.random()
        if r < 0.55:
            x += dirx
        elif r < 0.8:
            y += 1
        else:
            y -= 1
        if rng.random() < 0.08:
            # branch
            crack(cv, rng, x, y, length // 3, c_dark, c_light, -dirx)
            length //= 2


def save(cv_or_img, path):
    img = cv_or_img.img() if isinstance(cv_or_img, Canvas) else cv_or_img
    img.save(path)
