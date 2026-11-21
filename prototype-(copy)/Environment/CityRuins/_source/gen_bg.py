"""Parallax background layers, 1152x324 each (2x the 576x324 viewport), seamless
horizontally. bg_0 sky (opaque), bg_1 distant skyline, bg_2 midground buildings,
bg_3 atmosphere (fog + light shafts, translucent), fg_4 foreground silhouettes."""
import math, sys
import numpy as np
from px import Canvas, P, BAYER4, hx
from PIL import Image

OUT = sys.argv[1]
W, H = 1152, 324
rng = np.random.default_rng(9)


def sky():
    cv = Canvas(W, H)
    bands = ['b0', 'b1', 'b2', 'b3', 'b4', 'b5', 'b6', 'w0']
    stops = [0, 45, 90, 130, 165, 195, 225, 262]
    for y in range(H):
        # find band
        i = max(k for k in range(len(stops)) if stops[k] <= y)
        if i == len(stops) - 1:
            c0 = c1 = bands[-1]; t = 0
        else:
            c0, c1 = bands[i], bands[i + 1]
            t = (y - stops[i]) / (stops[i + 1] - stops[i])
        for x in range(W):
            # dither only near the band transition (stepped look, no smooth gradient)
            tt = 0 if t < .6 else (t - .6) / .4
            cv.px(x, y, c1 if BAYER4[y % 4, x % 4] < tt else c0)
    # pale sun disc behind haze
    cx, cy = 820, 190
    for r, c in ((34, 'b6'), (24, 'c6'), (16, 'w1')):
        for y in range(cy - r, cy + r + 1):
            for x in range(cx - r, cx + r + 1):
                d = (x - cx) ** 2 + (y - cy) ** 2
                if d <= r * r and (c != 'b6' or BAYER4[y % 4, x % 4] < .5):
                    cv.px(x, y, c)
    # thin cloud streaks
    for k in range(14):
        y = int(rng.integers(40, 200)); x = int(rng.integers(0, W)); L = int(rng.integers(60, 220))
        for i in range(L):
            if BAYER4[y % 4, (x + i) % 4] < .5:
                cv.px((x + i) % W, y, 'b4' if y > 120 else 'b3')
    return cv


def skyline_layer(seed, base_y, cols, hmin, hmax, wmin, wmax, win_col, lit_chance, detail):
    r = np.random.default_rng(seed)
    cv = Canvas(W, H)
    x = 0
    while x < W:
        w = int(r.integers(wmin, wmax))
        h = int(r.integers(hmin, hmax))
        top = base_y - h
        body, light, dark = cols
        # building body, wrapped horizontally for seamless repeat
        for xx in range(x, x + w):
            X = xx % W
            for y in range(top, H):
                cv.px(X, y, body)
            cv.px(X, top, light)
        for y in range(top, H):
            cv.px(x % W, y, light); cv.px((x + w - 1) % W, y, dark)
        # broken / collapsed roof
        if r.random() < .55:
            cut = int(r.integers(w // 4, w * 3 // 4))
            depth = int(r.integers(8, max(10, h // 3)))
            for xx in range(x + cut, x + w):
                d = int(depth * (xx - x - cut) / max(1, w - cut)) + int(r.integers(0, 3))
                for y in range(top, top + d):
                    cv.px(xx % W, y, (0, 0, 0, 0))
            for k in range(3):   # exposed beams
                bx = x + cut + int(r.integers(0, max(1, w - cut)))
                for y in range(top - int(r.integers(4, 14)), top + 4):
                    if not cv.opaque(bx % W, y): cv.px(bx % W, y, dark)
        # communication tower (broken)
        if detail and r.random() < .18:
            tx = x + w // 2
            th = int(r.integers(40, 90))
            for y in range(top - th, top):
                cv.px(tx % W, y, dark); cv.px((tx + 1) % W, y, body)
                if (y - top) % 8 == 0:
                    for k in range(-3, 4): cv.px((tx + k) % W, y, dark)
            # snapped tip leaning
            for i in range(18):
                cv.px((tx + i // 2) % W, top - th - i, dark)
        # windows grid
        if win_col:
            for wy in range(top + 6, H - 4, 7):
                for wx in range(x + 3, x + w - 3, 5):
                    if r.random() < (.18 if detail > 1 else .3):
                        lit = r.random() < lit_chance
                        c = win_col[1] if lit else win_col[0]
                        cv.px(wx % W, wy, c); cv.px((wx + 1) % W, wy, c)
                        if detail > 1:
                            for dy in (1, 2): cv.px(wx % W, wy + dy, c); cv.px((wx + 1) % W, wy + dy, c)
        x += w + int(r.integers(-4, 10))
    return cv


def midground():
    cv = skyline_layer(21, 310, ('b2', 'b3', 'b1'), 60, 190, 60, 130, ('b0', 'k1'), .03, 2)
    r = np.random.default_rng(22)
    # elevated highway bridge crossing the layer, with a collapsed span
    y0 = 190
    for x in range(W):
        if 430 < x < 560:   # collapsed gap
            continue
        cv.px(x, y0, 'b5'); cv.px(x, y0 + 1, 'b4')
        for y in range(y0 + 2, y0 + 10): cv.px(x, y, 'b3' if y < y0 + 8 else 'b1')
        if x % 7 == 0: cv.px(x, y0 - 1, 'c3'); cv.px(x, y0 - 2, 'c3')   # railing
    for px_ in range(40, W, 150):
        if 420 < px_ < 580: continue
        for y in range(y0 + 10, H):
            for k in range(10):
                cv.px(px_ + k, y, 'b2' if k else 'b3')
    for i in range(30):   # hanging deck chunk
        cv.px(430 - i // 3, y0 + 10 + i, 'b4'); cv.px(431 - i // 3, y0 + 10 + i, 'b2')
    # vines / greenery on midground facades
    for _ in range(60):
        x = int(r.integers(0, W)); y = int(r.integers(120, 300))
        if cv.opaque(x, y):
            L = int(r.integers(4, 24))
            for k in range(L):
                if cv.opaque(x, y + k): cv.px(x, y + k, 'g1' if k % 3 else 'g2')
    # treetops at the base
    for x in range(0, W, 3):
        h = int(10 + 8 * math.sin(x / 23) + 5 * math.sin(x / 7) + r.integers(0, 4))
        for y in range(H - h, H):
            cv.px(x, y, 'g1'); cv.px((x + 1) % W, y, 'g1'); cv.px((x + 2) % W, y, 'g0' if y > H - h + 3 else 'g2')
    return cv


def atmosphere():
    img = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    a = np.zeros((H, W, 4), np.uint8)
    fog = hx('#9aa8b8')
    # low fog bands, dithered with fixed alpha (no smooth alpha gradients)
    for y in range(H):
        dens = 0.0
        if y > 225: dens = min(.5, (y - 225) / 140)
        dens += .0
        for x in range(W):
            n = (.08 * math.sin(x / 41 + y / 13) + .05 * math.sin(x / 13)) if dens > 0 else 0
            if BAYER4[y % 4, x % 4] < dens + n:
                a[y, x] = (*fog[:3], 70)
    # sun shafts from upper right through the buildings
    shaft = hx('#efe0b0')
    for s in range(3):
        x0 = 700 + s * 150 + int(rng.integers(-20, 20))
        wdt = int(rng.integers(14, 34))
        for y in range(H):
            xs = x0 - int(y * 0.55)
            for x in range(xs, xs + wdt):
                if BAYER4[y % 4, x % 4] < .3 and y > 40:
                    a[y, x % W] = (*shaft[:3], 34)
    # dust motes
    for _ in range(260):
        x, y = int(rng.integers(0, W)), int(rng.integers(0, H))
        a[y, x] = (*hx('#d8d0b8')[:3], 150)
    return Image.fromarray(a, 'RGBA')


def foreground():
    cv = Canvas(W, H)
    r = np.random.default_rng(44)
    # rubble silhouettes along the bottom (only lower 40 px, never mid-screen)
    x = 0
    while x < W:
        w = int(r.integers(40, 120)); h = int(r.integers(10, 24))
        for xx in range(x, x + w):
            hh = int(h * math.sin(math.pi * (xx - x) / w)) + int(r.integers(0, 3))
            for y in range(H - hh, H):
                cv.px(xx % W, y, 'b0' if y > H - hh + 2 else 'b1')
        for k in range(3):
            bx = x + int(r.integers(0, w))
            cv.line(bx % W, H - h // 2, (bx + int(r.integers(-8, 8))) % W, H - h - int(r.integers(6, 16)), 'b1')
        x += w + int(r.integers(160, 360))
    # hanging cables from the top
    for k in range(4):
        x0 = int(r.integers(0, W - 200)); span = int(r.integers(140, 260)); sag = int(r.integers(20, 60))
        for i in range(span):
            y = int(sag * math.sin(math.pi * i / span))
            cv.px(x0 + i, y, 'b0'); cv.px(x0 + i, y + 1, 'b0')
    # overhanging broken slab in a corner + dangling vines
    for x in range(0, 180):
        h = 18 + int(6 * math.sin(x / 13)) - x // 12
        for y in range(0, max(0, h)): cv.px(x, y, 'b0')
    for x in range(10, 170, 9):
        L = int(r.integers(10, 60))
        for y in range(10, 10 + L): cv.px(x + int(2 * math.sin(y / 6)), y, 'g0')
    # wild plants silhouettes at bottom
    for _ in range(40):
        x = int(r.integers(0, W)); hgt = int(r.integers(8, 30))
        for y in range(hgt):
            cv.px((x + int(3 * math.sin(y / 4))) % W, H - 1 - y, 'g0')
    return cv


def particle():
    cv = Canvas(4, 4)
    cv.px(1, 1, 'w2'); cv.px(2, 1, 'w1'); cv.px(1, 2, 'w1')
    return cv


if __name__ == '__main__':
    sky().img().save(OUT + '/bg_0_sky.png')
    skyline_layer(11, 280, ('b4', 'b5', 'b3'), 90, 250, 26, 70, ('b3', 'b6'), .0, 1).img().save(OUT + '/bg_1_skyline.png')
    midground().img().save(OUT + '/bg_2_midground.png')
    atmosphere().save(OUT + '/bg_3_atmosphere.png')
    foreground().img().save(OUT + '/fg_4_foreground.png')
    particle().img().save(OUT + '/dust_particle.png')
    # composite preview
    comp = Image.new('RGBA', (W, H))
    for n in ['bg_0_sky', 'bg_1_skyline', 'bg_2_midground', 'bg_3_atmosphere', 'fg_4_foreground']:
        comp.alpha_composite(Image.open(f'{OUT}/{n}.png'))
    comp.save(OUT + '/parallax_preview.png')
    print('bg done')
