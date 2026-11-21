"""Building structures tileset (back-wall layer + structural detail tiles).
3 wall materials as 47-blob terrains (facade, interior, underground wall) +
a detail block (windows, pillars, steel, balconies, stairs, rooftop, collapse edges).
Walls are drawn darker than the collision terrain so the playable path stays readable."""
import json, sys
import numpy as np
from px import Canvas, T, ramp_pick, crack, BAYER4
import gen_terrain as gt
from gen_terrain import Mat, BLOB, reduce_mask, draw_blob, N, E, S, W, NE, SE, SW, NW

OUT = sys.argv[1]
CL = (0, 0, 0, 0)


class Facade(Mat):
    name = 'wall_facade'; seed = 101
    ramp = ['b1', 'b2', 'b2', 'b3']
    hi, lo = 'c4', 'b0'
    cap_depth = 4
    top_amp, side_amp, bot_amp = 2, 3, 2
    contrast = 0.22

    def body(self, cv, rng):
        super().body(cv, rng)
        for y in range(0, T, 16):   # faint cladding panel joints
            for x in range(T):
                if self.fine[y, x] > .3: cv.px(x, y, 'b2')

    def cap(self, cv, x, y0, depth, rng, variant):  # cornice
        cv.px(x, y0, 'c4'); cv.px(x, y0 + 1, 'c3'); cv.px(x, y0 + 2, 'c2'); cv.px(x, y0 + 3, 'b0')


class Interior(Mat):
    name = 'wall_interior'; seed = 113
    ramp = ['b1', 'n0', 'n0', 'n1']
    hi, lo = 'n2', 'b0'
    cap_depth = 3
    side_amp = 3
    contrast = 0.22

    def body(self, cv, rng):
        super().body(cv, rng)
        # faded wallpaper stripes, peeling
        for x in range(0, T, 8):
            for y in range(T):
                if self.fine[y, x] > .45: cv.px(x + 3, y, 'n1' if self.fine[y, x] > .7 else 'b2')

    def detail(self, cv, rng, k):
        if k in (1, 5):   # peeled patch shows concrete
            x, y = int(rng.integers(6, 18)), int(rng.integers(4, 14))
            cv.rect(x, y, x + 7, y + 6, 'c2'); cv.hline(x, x + 7, y, 'n4'); cv.vline(x + 8, y, y + 6, 'b0')
        elif k in (2, 6):  # picture-frame shadow
            cv.rect(9, 6, 22, 17, 'b1'); cv.rect(10, 7, 21, 16, 'n1')
        elif k == 3:  # bullet/impact pocks
            for _ in range(6):
                x, y = int(rng.integers(4, 28)), int(rng.integers(4, 22)); cv.px(x, y, 'b0'); cv.px(x + 1, y, 'n3')
        else:
            super().detail(cv, rng, k)


class UGWall(Mat):
    name = 'wall_underground'; seed = 127
    ramp = ['b0', 'b1', 'b2', 'k0']
    hi, lo = 'b4', 'b0'
    cap_depth = 3
    side_amp = 1
    contrast = 0.25

    def body(self, cv, rng):
        super().body(cv, rng)
        for y in range(T):
            cv.px(0, y, 'b2' if y % 2 else 'b1')
        for x in range(T):
            cv.px(x, 0, 'b2' if x % 2 else 'b1')
        for (x, y) in ((3, 3), (28, 3), (3, 19), (28, 19)):
            cv.px(x, y, 'c3')

    def detail(self, cv, rng, k):
        if k in (2, 5):
            cv.rect(6, 6, 25, 9, 'b0'); cv.rect(7, 7, 24, 8, 'k1'); cv.hline(8, 23, 7, 'k2')
        elif k == 4:  # pipe run
            cv.rect(0, 20, 31, 24, 'c2'); cv.hline(0, 31, 20, 'c4'); cv.hline(0, 31, 24, 'b0')
            cv.rect(14, 19, 17, 25, 'c3')
        else:
            super().detail(cv, rng, k)


WALLS = [Facade(), Interior(), UGWall()]


def detail_block(sheet, bx, by):
    tiles = []
    rng = np.random.default_rng(77)

    def put(cv, x, y, coll, name, size=(1, 1)):
        sheet.paste(cv, (bx + x) * T, (by + y) * T)
        tiles.append({'x': bx + x, 'y': by + y, 'w': size[0], 'h': size[1], 'collision': coll,
                      'name': name, 'kind': 'detail'})

    fac = WALLS[0]

    def wall_cv(w=1, h=1, mat=fac):
        cv = Canvas(T * w, T * h)
        for j in range(h):
            for i in range(w):
                t = Canvas(T, T); mat.body(t, rng); cv.paste(t, i * T, j * T)
        return cv

    # ---- row 0: windows (on facade background)
    def window(kind):
        cv = wall_cv()
        cv.rect(5, 4, 26, 24, 'c2'); cv.rect(6, 5, 25, 23, 'b0')       # frame + void
        cv.hline(5, 26, 25, 'c4'); cv.hline(5, 26, 26, 'b0')            # sill
        if kind == 'dark':
            cv.rect(7, 6, 24, 22, 'q0'); cv.vline(15, 6, 22, 'c2'); cv.line(9, 20, 14, 8, 'q1')
        elif kind == 'broken':
            cv.rect(7, 6, 24, 22, 'b0')
            for (x, y, c) in ((7, 6, 'q1'), (8, 6, 'q1'), (7, 7, 'q1'), (24, 6, 'q2'), (23, 6, 'q1'),
                              (24, 7, 'q1'), (24, 8, 'q1'), (7, 22, 'q2'), (8, 21, 'q1')):
                cv.px(x, y, c)
            cv.line(7, 9, 11, 6, 'q2'); cv.line(20, 22, 24, 17, 'q1')
        elif kind == 'boarded':
            cv.rect(7, 6, 24, 22, 'b0')
            for y in (8, 14, 19):
                cv.rect(5, y, 26, y + 2, 'n3'); cv.hline(5, 26, y, 'n4'); cv.hline(5, 26, y + 2, 'n1')
        elif kind == 'lit':   # rare flicker of old tech light inside
            cv.rect(7, 6, 24, 22, 'k0'); cv.rect(9, 16, 22, 22, 'b1'); cv.hline(8, 23, 7, 'k1')
        elif kind == 'vines':
            cv.rect(7, 6, 24, 22, 'b0')
            for x in range(6, 26, 3):
                L = int(rng.integers(3, 14)); cv.vline(x, 5, 5 + L, 'g2'); cv.px(x, 5 + L, 'g4')
        return cv
    for i, k in enumerate(['dark', 'broken', 'boarded', 'lit', 'vines']):
        put(window(k), i, 0, 'none', 'window_' + k)
    # tall shop window 1x2 (cols 5, rows 0-1) and doorway 1x2 (col 6)
    cv = wall_cv(1, 2)
    cv.rect(2, 4, 29, 60, 'c3'); cv.rect(4, 6, 27, 58, 'b0')
    cv.line(6, 50, 20, 8, 'q1'); cv.line(10, 54, 25, 12, 'q0'); cv.rect(4, 56, 27, 58, 'q2')
    for x in range(5, 27, 4): cv.px(x, 57, 'q3')
    put(cv, 5, 0, 'none', 'shopfront_window_tall', (1, 2))
    cv = wall_cv(1, 2)
    cv.rect(4, 10, 27, 63, 'c2'); cv.rect(6, 12, 25, 63, 'b0'); cv.rect(6, 12, 25, 14, 'b1')
    cv.rect(7, 2, 24, 7, 'c1'); cv.hline(8, 23, 4, 'k1'); cv.px(10, 4, 'k3')   # dead EXIT plate
    put(cv, 6, 0, 'none', 'doorway_tall', (1, 2))
    # ---- row 1: pillar (top/mid/bottom/broken), rebar cluster
    def pillar(part):
        cv = Canvas(T, T)
        cv.rect(8, 0, 23, 31, 'c3'); cv.vline(8, 0, 31, 'c5'); cv.vline(9, 0, 31, 'c4')
        cv.vline(22, 0, 31, 'c2'); cv.vline(23, 0, 31, 'c0')
        for y in range(4, 32, 9): cv.hline(10, 21, y, 'c2')
        if part == 'top':
            cv.rect(4, 0, 27, 5, 'c4'); cv.hline(4, 27, 0, 'c6'); cv.hline(4, 27, 5, 'c1')
        if part == 'bottom':
            cv.rect(5, 26, 26, 31, 'c4'); cv.hline(5, 26, 26, 'c6'); cv.hline(5, 26, 31, 'c1')
        if part == 'broken':
            for x in range(8, 24):
                h = 6 + int(abs(np.sin(x * 1.7)) * 8)
                cv.rect(x, 0, x, h, CL)
                cv.px(x, h + 1, 'c6')
            for x in (11, 15, 19):
                cv.line(x, 10, x + (x - 15) // 2, 0, 'r1')
        if part == 'cracked':
            crack(cv, rng, 12, 6, 18, 'c0', 'c5', 1)
        return cv
    for i, p in enumerate(['top', 'mid', 'bottom', 'broken', 'cracked']):
        put(pillar(p), i, 1, 'none', 'pillar_' + p)
    # ---- row 2: steel I-beam vertical top/mid/bottom, horizontal L/M/R, diagonal, rebar mesh
    def ibeam_v(part):
        cv = Canvas(T, T)
        cv.rect(10, 0, 21, 31, 'r0'); cv.rect(10, 0, 11, 31, 'r2'); cv.rect(20, 0, 21, 31, 'r0')
        cv.rect(14, 0, 17, 31, 'r1'); cv.vline(14, 0, 31, 'r2')
        for y in range(3, 32, 8): cv.px(12, y, 'c4'); cv.px(19, y, 'c4')
        if part == 'top': cv.rect(8, 0, 23, 3, 'r1'); cv.hline(8, 23, 0, 'r3')
        if part == 'bottom':
            cv.rect(6, 27, 25, 31, 'c3'); cv.hline(6, 25, 27, 'c5')
        if part == 'snapped':
            cv.rect(10, 0, 21, 9, CL)
            for x in range(10, 22): cv.px(x, 10 + (x % 3), 'r3')
        return cv
    for i, p in enumerate(['top', 'mid', 'bottom', 'snapped']):
        put(ibeam_v(p), i, 2, 'none', 'steel_beam_v_' + p)
    for i, p in enumerate('LMR'):
        cv = Canvas(T, T)
        cv.rect(0, 10, 31, 21, 'r0'); cv.hline(0, 31, 10, 'r3'); cv.hline(0, 31, 11, 'r2')
        cv.hline(0, 31, 20, 'r0'); cv.hline(0, 31, 21, 'b0'); cv.rect(0, 14, 31, 17, 'r1')
        for x in range(3, 32, 8): cv.px(x, 12, 'c4'); cv.px(x, 19, 'c4')
        if p == 'L': cv.rect(0, 8, 3, 23, 'c3'); cv.vline(0, 8, 23, 'c5')
        if p == 'R':
            for y in range(10, 22): cv.rect(26 + (y % 3), y, 31, y, CL)
        put(cv, 4 + i, 2, 'oneway', 'steel_beam_h_' + p)
    cv = Canvas(T, T)
    for d in range(-2, 3): cv.line(0, 31 + d, 31, 0 + d, 'r1')
    cv.line(0, 29, 29, 0, 'r3'); cv.line(2, 31, 31, 2, 'r0')
    put(cv, 7, 2, 'none', 'steel_brace_diag')
    # ---- row 3: balcony L/M/R (one-way), rooftop parapet L/M/R (full), rebar mesh, AC bracket
    for i, p in enumerate('LMR'):
        cv = Canvas(T, T)
        cv.rect(0, 22, 31, 27, 'c3'); cv.hline(0, 31, 22, 'c5'); cv.hline(0, 31, 27, 'c0')
        cv.hline(0, 31, 6, 'c4'); cv.hline(0, 31, 7, 'c1')            # railing
        for x in range(1, 32, 4):
            if not (p == 'M' and 12 <= x <= 20): cv.vline(x, 8, 21, 'c2')
        if p == 'M': cv.line(12, 7, 18, 16, 'c4'); cv.rect(13, 6, 19, 7, CL)  # bent railing
        if p == 'L': cv.vline(0, 6, 27, 'c5')
        if p == 'R':
            cv.rect(26, 22, 31, 27, CL); cv.line(25, 23, 29, 30, 'r1'); cv.vline(28, 6, 21, CL)
        for x in range(0, 32, 6): cv.px(x, 28, 'c1'); cv.px(x, 29 + (x % 2), 'b0')  # drip stains
        put(cv, i, 3, 'oneway_low', 'balcony_' + p)
    for i, p in enumerate('LMR'):
        cv = Canvas(T, T)
        fac.body(cv, rng)
        cv.rect(0, 0, 31, 9, 'c3'); cv.hline(0, 31, 0, 'c6'); cv.hline(0, 31, 1, 'c5')
        cv.hline(0, 31, 9, 'c0'); cv.hline(0, 31, 10, 'b0')
        for x in range(0, 32, 16): cv.vline(x, 2, 8, 'c2')
        for x in range(T):
            if gt.MATS[3].noise[2, x] > .55: cv.px(x, 0, 'g4'); cv.px(x, 1, 'g3')
        if p == 'L': cv.rect(0, 0, 2, 31, 'c2'); cv.vline(0, 0, 31, 'c5')
        if p == 'R': cv.rect(29, 0, 31, 31, 'c1'); cv.vline(31, 0, 31, 'b0')
        put(cv, 3 + i, 3, 'full', 'rooftop_parapet_' + p)
    cv = Canvas(T, T)
    for y in range(2, 32, 6): cv.hline(0, 31, y, 'r1')
    for x in range(2, 32, 6): cv.vline(x, 0, 31, 'r0')
    for x in range(2, 32, 6):
        for y in range(2, 32, 6): cv.px(x, y, 'r2')
    put(cv, 6, 3, 'none', 'rebar_mesh')
    # ---- row 4: stairs (damaged) up-right / up-left, stair underside, landing
    for i, up in enumerate('RL'):
        cv = Canvas(T, T)
        for s in range(4):   # 4 steps of 8px
            x0 = s * 8 if up == 'R' else 24 - s * 8
            y0 = 24 - s * 8
            cv.rect(x0, y0, x0 + 7, 31, 'c3')
            cv.hline(x0, x0 + 7, y0, 'c6'); cv.hline(x0, x0 + 7, y0 + 1, 'c5')
            cv.vline(x0 if up == 'L' else x0 + 7, y0, y0 + 7, 'c1')
        if i == 0: cv.rect(8, 16, 12, 18, CL); crack(cv, rng, 4, 28, 10, 'c0', None, 1)
        put(cv, i, 4, 'slope_' + up, 'stairs_up_' + up)
    cv = Canvas(T, T)
    cv.rect(0, 0, 31, 31, 'c2')
    for y in range(T):
        cv.rect(0, y, max(-1, 31 - y - 2), y, CL)
    for y in range(T): cv.px(31 - y, y, 'c4')
    put(cv, 2, 4, 'none', 'stairs_underside_R')
    # collapse edges: wall broken edge right / left / top + hole in wall
    for i, side in enumerate(['R', 'L', 'T']):
        cv = wall_cv()
        d = 12
        for k in range(T):
            d = int(np.clip(d + rng.integers(-3, 4), 5, 22))
            if side == 'R': cv.rect(T - d, k, T - 1, k, CL); cv.px(T - d - 1, k, 'c3')
            if side == 'L': cv.rect(0, k, d - 1, k, CL); cv.px(d, k, 'c3')
            if side == 'T': cv.rect(k, 0, k, d - 1, CL); cv.px(k, d, 'c3')
        for k in range(0, T, 7):  # rebar poking out
            if side == 'R': cv.hline(T - 18, T - 3, k + 3, 'r1')
            if side == 'T': cv.vline(k + 2, 3, 16, 'r1')
        put(cv, 3 + i, 4, 'none', 'wall_broken_edge_' + side)
    cv = wall_cv()
    cv.ellipse(15.5, 15.5, 11, 9, 'b0'); cv.ellipse(15.5, 17, 8, 6, (5, 7, 12, 255))
    for k in range(0, 360, 30):
        a = np.radians(k); cv.px(int(15.5 + 12 * np.cos(a)), int(15.5 + 10 * np.sin(a)), 'c4')
    cv.line(6, 12, 2, 5, 'r1'); cv.line(25, 20, 30, 24, 'r1')
    put(cv, 6, 4, 'none', 'wall_hole')
    # ---- row 5: underground features: blast door 2x2 (cols 0-1 rows 5-6), cable bundle, pipe joints
    cv = Canvas(T * 2, T * 2)
    cv.rect(0, 0, 63, 63, 'c1'); cv.rect(2, 2, 61, 61, 'c2')
    cv.rect(6, 8, 57, 63, 'b1'); cv.vline(31, 8, 63, 'b0'); cv.vline(32, 8, 63, 'c3')
    for y in range(12, 63, 10):
        cv.hline(6, 30, y, 'b2'); cv.hline(33, 57, y, 'b2')
    for x in range(6, 58, 6): cv.px(x, 4, 'y1'); cv.px(x + 1, 5, 'y1')
    cv.rect(26, 2, 37, 6, 'b0'); cv.rect(28, 3, 35, 5, 'k2'); cv.px(30, 4, 'k4')
    put(cv, 0, 5, 'none', 'underground_blast_door', (2, 2))
    for i in range(2):
        cv = Canvas(T, T)
        for k, c in enumerate(['b0', 'r0', 'c1', 'k0', 'n1']):
            yy = 8 + k * 3
            for x in range(T):
                y = yy + int(2 * np.sin((x + i * 16) / 32 * 2 * np.pi + k))
                cv.px(x, y, c); cv.px(x, y + 1, 'b0')
        put(cv, 2 + i, 5, 'none', 'cable_bundle_%d' % i)
    for i, p in enumerate(['h', 'v', 'elbow']):
        cv = Canvas(T, T)
        if p in ('h', 'elbow'):
            cv.rect(0 if p == 'h' else 10, 10, 31, 21, 'c3'); cv.hline(0 if p == 'h' else 10, 31, 10, 'c5')
            cv.hline(0, 31, 21, 'b0')
            if p == 'h': cv.rect(12, 8, 19, 23, 'c4'); cv.vline(12, 8, 23, 'c6')
        if p in ('v', 'elbow'):
            cv.rect(10, 0 if p == 'v' else 0, 21, 31 if p == 'v' else 21, 'c3')
            cv.vline(10, 0, 31 if p == 'v' else 21, 'c5'); cv.vline(21, 0, 31 if p == 'v' else 21, 'b0')
        if p == 'elbow':
            cv.rect(10, 10, 21, 21, 'c4')
        for k in range(3): cv.px(14 + k * 2, 16, 'r1')
        put(cv, 4 + i, 5, 'none', 'pipe_' + p)
    return tiles


def build():
    block = 8
    sheet = Canvas(2 * block * T, 2 * block * T)
    meta = {'tile_size': T, 'texture': 'building_city.png', 'terrains': [], 'tiles': []}
    for mi, mat in enumerate(WALLS):
        bx, by = (mi % 2) * block, (mi // 2) * block
        meta['terrains'].append({'id': mi, 'name': mat.name, 'color': mat.hi})
        rng = np.random.default_rng(2000 + mi)
        for i, m in enumerate(BLOB):
            if i < 16: tx, ty = bx + i % 4, by + i // 4
            else:
                j = i - 16
                if j < 16: tx, ty = bx + 4 + j % 4, by + j // 4
                else: tx, ty = bx + (j - 16) % 8, by + 4 + (j - 16) // 8
            sheet.paste(draw_blob(mat, m, rng), tx * T, ty * T)
            meta['tiles'].append({'x': tx, 'y': ty, 'terrain': mi, 'mask': m, 'collision': 'none',
                                  'prob': 1.0, 'kind': 'blob'})
        full = reduce_mask(255)
        slots = [(bx + 7, by + 5)] + [(bx + k, by + 6) for k in range(8)] + [(bx + k, by + 7) for k in range(8)]
        for k, (tx, ty) in enumerate(slots):
            sheet.paste(draw_blob(mat, full, rng, fill_variant=k % 8), tx * T, ty * T)
            meta['tiles'].append({'x': tx, 'y': ty, 'terrain': mi, 'mask': full, 'collision': 'none',
                                  'prob': 0.012, 'kind': 'fill_variant'})
    meta['tiles'] += detail_block(sheet, block, block)
    sheet.img().save(OUT + '/building_city.png')
    json.dump(meta, open(OUT + '/building_city.json', 'w'), indent=1)
    print('building tiles', len(meta['tiles']))


if __name__ == '__main__':
    build()
