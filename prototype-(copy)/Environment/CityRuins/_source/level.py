"""Chapter level layout: ABANDONED CITY RUINS (5 areas, 300x46 tiles of 32px).
Produces level.json (cell lists per TileMapLayer, already autotiled) and a
full-resolution + overview PNG preview composed from the sprite sheets.

Movement budget (from the existing player.gd): jump ~2 tiles, double jump ~4 tiles.
Every required step up is <= 3 tiles; optional/secret routes may need double jumps."""
import json, sys, random
import numpy as np
from PIL import Image
from gen_terrain import reduce_mask, N, NE, E, SE, S, SW, W, NW

SRC = sys.argv[1]
OUT = sys.argv[2]
T = 32
LW, LH = 300, 46

tmeta = json.load(open(f'{SRC}/terrain_city.json'))
bmeta = json.load(open(f'{SRC}/building_city.json'))
pmeta = json.load(open(f'{SRC}/props_urban.json'))
nmeta = json.load(open(f'{SRC}/nature.json'))

ASPHALT, CONCRETE, SIDEWALK, MOSS, GRASS, RUBBLE, UNDER = range(7)
FACADE, INTERIOR, UGWALL = range(3)
SRC_TERRAIN, SRC_BUILD, SRC_PROPS, SRC_NATURE = 0, 1, 2, 3

rnd = random.Random(7)


def index_blob(meta):
    """mask -> {terrain: {'base': (x,y), 'fill': [...], 'top': [...]}}"""
    idx = {}
    for t in meta['tiles']:
        if t.get('terrain', -1) < 0:
            continue
        d = idx.setdefault(t['terrain'], {}).setdefault(t['mask'], {'base': None, 'var': []})
        if t['kind'] == 'blob':
            d['base'] = (t['x'], t['y'])
        else:
            d['var'].append(((t['x'], t['y']), t['prob']))
    return idx


TIDX = index_blob(tmeta)
BIDX = index_blob(bmeta)
NAMED = {t['name']: (SRC_TERRAIN, t['x'], t['y']) for t in tmeta['tiles'] if 'name' in t}
NAMED.update({t['name']: (SRC_BUILD, t['x'], t['y']) for t in bmeta['tiles'] if 'name' in t})
PROPS = {p['name']: (SRC_PROPS, p) for p in pmeta['props']}
PROPS.update({p['name']: (SRC_NATURE, p) for p in nmeta['props']})


class Level:
    def __init__(self):
        self.ground = np.full((LH, LW), -1, int)      # terrain id (collision)
        self.secret = np.zeros((LH, LW), bool)         # ground cells that are fake (no collision)
        self.wall = np.full((LH, LW), -1, int)         # back wall terrain
        self.cells = {k: {} for k in ('Platforms', 'BuildingDetail', 'Props', 'Nature', 'ForegroundDecor')}
        self.markers = {}
        self.areas = []
        self.lights = []

    # ---------- ground
    def fill(self, x0, x1, y0, y1, mat):
        self.ground[y0:y1 + 1, x0:x1 + 1] = mat

    def column_ground(self, x0, x1, top, mat, bottom=LH - 1):
        self.fill(x0, x1, top, bottom, mat)

    def clear(self, x0, x1, y0, y1):
        self.ground[y0:y1 + 1, x0:x1 + 1] = -1

    def make_secret(self, x0, x1, y0, y1, mat):
        self.fill(x0, x1, y0, y1, mat)
        self.secret[y0:y1 + 1, x0:x1 + 1] = True

    # ---------- back walls
    def backwall(self, x0, x1, y0, y1, mat):
        self.wall[y0:y1 + 1, x0:x1 + 1] = mat

    # ---------- single tiles
    def tile(self, layer, name, x, y):
        s, ax, ay = NAMED[name]
        self.cells[layer][(x, y)] = (s, ax, ay)

    def run(self, layer, prefix, x0, x1, y):
        """L/M/R run of a 3-part platform (slab_/girder_/steel_beam_h_/balcony_/rooftop_parapet_)."""
        for x in range(x0, x1 + 1):
            part = 'L' if x == x0 else ('R' if x == x1 else 'M')
            self.tile(layer, prefix + part, x, y)

    def prop(self, name, x, ybottom, layer=None):
        """Place a multi-cell prop with its bottom-left cell at (x, ybottom)."""
        s, p = PROPS[name]
        if layer is None:
            layer = 'Nature' if s == SRC_NATURE else 'Props'
        self.cells[layer][(x, ybottom)] = (s, p['x'], p['y'])

    def detail_multi(self, name, x, ybottom):
        s, ax, ay = NAMED[name]
        self.cells['BuildingDetail'][(x, ybottom)] = (s, ax, ay)

    def top_of(self, x):
        for y in range(LH):
            if self.ground[y, x] >= 0:
                return y
        return LH

    # ---------- autotile
    def autotile(self, grid, idx, src, solid_fn):
        out = []
        H, W_ = grid.shape
        for y in range(H):
            for x in range(W_):
                m = grid[y, x]
                if m < 0:
                    continue
                def s(dx, dy):
                    X, Y = x + dx, y + dy
                    if X < 0 or X >= W_ or Y >= H:
                        return True          # level border counts as solid (no edge art)
                    if Y < 0:
                        return False
                    return solid_fn(Y, X)
                mask = 0
                for bit, (dx, dy) in ((N, (0, -1)), (NE, (1, -1)), (E, (1, 0)), (SE, (1, 1)),
                                      (S, (0, 1)), (SW, (-1, 1)), (W, (-1, 0)), (NW, (-1, -1))):
                    if s(dx, dy):
                        mask |= bit
                mask = reduce_mask(mask)
                d = idx[m][mask]
                ax, ay = d['base']
                if d['var']:
                    # weighted pick: base weight 1, variants their probability
                    tot = 1.0 + sum(p for _, p in d['var'])
                    r = rnd.random() * tot
                    if r > 1.0:
                        r -= 1.0
                        for (c, p) in d['var']:
                            if r <= p:
                                ax, ay = c; break
                            r -= p
                out.append((x, y, src, ax, ay))
        return out


def build():
    L = Level()
    # ===== borders + bedrock
    L.fill(0, 1, 0, LH - 1, CONCRETE)
    L.fill(LW - 2, LW - 1, 0, LH - 1, UNDER)

    # ===================== AREA 1 - ABANDONED HIGHWAY (x 2..59)
    L.areas.append(('Area1_AbandonedHighway', 2, 59))
    L.column_ground(2, 53, 38, RUBBLE)                    # lower street under the highway
    L.fill(2, 20, 38, 38, SIDEWALK)
    for x, top in zip(range(54, 60), (37, 36, 35, 34, 34, 34)):   # steps up to downtown street level
        L.column_ground(x, x, top, CONCRETE)
    L.fill(2, 39, 30, 32, ASPHALT)                        # elevated deck
    L.fill(47, 53, 30, 32, ASPHALT)
    L.run('Platforms', 'girder_', 41, 45, 31)             # broken span: steel girder to hop across
    for px_ in (9, 21, 33, 50):                            # deck support pillars (back detail)
        for y in range(33, 38):
            L.tile('BuildingDetail', 'pillar_mid' if y > 33 else 'pillar_top', px_, y)
        L.tile('BuildingDetail', 'pillar_cracked', px_, 36)
    # secret room under the highway start, hidden by a fake wall
    L.make_secret(6, 6, 33, 37, CONCRETE)
    L.fill(2, 6, 33, 33, CONCRETE)
    L.backwall(2, 5, 34, 37, UGWALL)
    L.markers['Secret1'] = (3, 37)
    L.tile('BuildingDetail', 'drain_pipe_outlet', 14, 37)
    L.tile('BuildingDetail', 'drain_grate', 26, 37)
    # props on deck
    L.markers['PlayerSpawn'] = (4, 29)
    L.prop('streetlight', 3, 29); L.prop('sign_direction', 7, 29)
    L.prop('car_blue', 11, 29); L.prop('vehicle_debris', 16, 29)
    L.prop('streetlight_bent', 19, 29); L.prop('motorcycle', 22, 29)
    L.prop('bus_wreck', 26, 29); L.prop('broken_glass', 33, 29)
    L.prop('car_red_crushed', 35, 29); L.prop('sign_warning', 39, 29)
    L.prop('concrete_fragments_a', 38, 29)
    L.prop('vehicle_rusted_wreck', 48, 29); L.prop('traffic_light', 52, 29); L.prop('sign_round', 58, 33)
    # lower street props
    L.prop('debris_pile_large', 10, 37); L.prop('fence_chainlink_torn', 17, 37)
    L.prop('electric_pole', 30, 37); L.prop('cable_hanging', 31, 33, 'ForegroundDecor')
    L.prop('vehicle_rusted_wreck', 36, 37); L.prop('grass_tuft_a', 44, 37); L.prop('debris_pile_small', 46, 37)
    L.prop('grass_tuft_b', 25, 37)

    # ===================== AREA 2 - COLLAPSED DOWNTOWN (x 60..129)
    L.areas.append(('Area2_CollapsedDowntown', 60, 129))
    L.column_ground(60, 129, 34, CONCRETE)
    L.fill(60, 63, 34, 34, SIDEWALK)
    L.fill(79, 91, 34, 34, RUBBLE)
    # debris mound between buildings (3 tiles, double-jumpable)
    for x, h in zip(range(82, 89), [1, 2, 3, 3, 2, 1, 1]):
        L.fill(x, x, 34 - h, 33, RUBBLE)
    # Building A: climbable interior
    L.backwall(64, 78, 16, 33, FACADE)
    for y in (18, 21, 24, 27, 30):
        for x in (66, 70, 74):
            L.tile('BuildingDetail', ['window_broken', 'window_dark', 'window_vines', 'window_boarded'][(x + y) % 4], x, y)
    L.run('Platforms', 'slab_', 65, 69, 31)
    L.run('Platforms', 'slab_', 71, 76, 28)
    L.run('Platforms', 'slab_', 65, 70, 25)
    L.run('Platforms', 'slab_', 72, 77, 22)
    L.run('Platforms', 'slab_', 65, 70, 19)
    L.run('BuildingDetail', 'rooftop_parapet_', 64, 69, 16)
    L.run('BuildingDetail', 'rooftop_parapet_', 74, 78, 16)
    L.fill(64, 69, 16, 16, CONCRETE); L.fill(74, 78, 16, 16, CONCRETE)   # roof collision
    L.tile('BuildingDetail', 'wall_broken_edge_T', 70, 17); L.tile('BuildingDetail', 'wall_broken_edge_T', 72, 17)
    L.tile('BuildingDetail', 'wall_broken_edge_R', 79, 25)
    L.prop('rooftop_sapling', 65, 15); L.prop('ac_unit', 76, 15); L.prop('rooftop_plant_pot', 67, 15)
    L.prop('vines_a', 78, 19, 'ForegroundDecor')
    L.prop('sofa_ruined', 72, 27); L.prop('chair_broken', 67, 24); L.prop('desk_office', 73, 21)
    L.prop('shelf_fallen', 68, 33); L.prop('poster_a', 75, 32)
    # girder bridge roof A -> roof B (gap at 85)
    L.run('Platforms', 'girder_', 79, 84, 17)
    L.run('Platforms', 'girder_', 86, 91, 17)
    L.tile('BuildingDetail', 'steel_beam_v_snapped', 85, 18)
    # Building B
    L.backwall(92, 106, 18, 33, INTERIOR)
    L.backwall(92, 106, 17, 17, FACADE)
    L.fill(92, 106, 18, 18, CONCRETE)                      # roof
    L.clear(92, 94, 18, 18)                                # collapsed roof corner (way in)
    L.run('BuildingDetail', 'rooftop_parapet_', 95, 106, 17)
    L.run('Platforms', 'slab_', 93, 99, 22)
    L.run('Platforms', 'slab_', 100, 105, 26)
    L.run('Platforms', 'slab_', 93, 99, 30)
    L.fill(107, 108, 18, 30, CONCRETE)                     # B right wall (street-level doorway open)
    # hidden basement under building B: fake floor tiles drop the player into it
    L.clear(100, 106, 35, 37)
    L.make_secret(102, 103, 34, 34, CONCRETE)
    L.backwall(100, 106, 35, 37, UGWALL)
    L.run('Platforms', 'slab_', 104, 105, 36)              # step to climb back out (jump up-left through the hole)
    L.markers['Secret2'] = (101, 37)
    L.prop('robot_head_parts', 100, 37)
    for x in (95, 101):
        L.detail_multi('doorway_tall', x, 33)
    L.prop('security_terminal', 103, 33); L.prop('display_damaged', 96, 29)
    L.prop('poster_b', 98, 21); L.prop('vines_b', 104, 21, 'ForegroundDecor')
    # street props
    L.prop('streetlight', 61, 33); L.prop('car_blue', 80, 33); L.prop('debris_pile_small', 89, 33)
    L.prop('fence_chainlink', 115, 33); L.prop('traffic_light', 118, 33)
    L.prop('bus_stop', 120, 33); L.prop('concrete_fragments_b', 124, 33); L.prop('street_ad_board', 126, 33)
    L.prop('grass_tuft_a', 63, 33); L.prop('bush_small', 117, 33)
    L.backwall(115, 128, 22, 33, FACADE)                   # half-collapsed facade behind bus stop
    for x in range(115, 129):
        top = 22 + int(abs(np.sin(x * .7)) * 5)
        L.wall[22:top, x] = -1
    L.tile('BuildingDetail', 'window_lit', 118, 28); L.tile('BuildingDetail', 'window_broken', 124, 27)

    # ===================== AREA 3 - ABANDONED COMMERCIAL DISTRICT (x 130..199)
    L.areas.append(('Area3_CommercialDistrict', 130, 199))
    L.column_ground(130, 199, 34, SIDEWALK)
    L.fill(130, 199, 35, LH - 1, CONCRETE)
    # mall shell
    L.fill(134, 190, 10, 11, CONCRETE)                     # roof
    L.clear(180, 183, 10, 11)                              # skylight hole -> rooftop
    L.fill(134, 135, 12, 29, CONCRETE)                     # left wall (entrance y30-33)
    L.fill(189, 190, 12, 29, CONCRETE)                     # right wall (exit y30-33)
    L.backwall(136, 188, 12, 33, INTERIOR)
    L.backwall(130, 133, 14, 33, FACADE)
    L.fill(136, 188, 24, 25, CONCRETE)                     # 2nd floor
    L.clear(148, 151, 24, 25)                              # escalator well
    L.clear(172, 175, 24, 25)                              # collapsed floor
    # escalator remains (one-way steps)
    L.run('Platforms', 'slab_', 139, 141, 32)
    L.run('Platforms', 'slab_', 142, 144, 30)
    L.run('Platforms', 'slab_', 145, 147, 28)
    L.run('Platforms', 'slab_', 148, 151, 26)
    # route to skylight
    L.run('Platforms', 'slab_', 176, 178, 21)
    L.run('Platforms', 'girder_', 180, 182, 18)
    L.run('Platforms', 'slab_', 184, 186, 15)
    L.run('Platforms', 'girder_', 179, 183, 13)
    # shopfronts and tech remnants
    for x in range(138, 188, 6):
        if 147 <= x <= 152 or 171 <= x <= 176: continue
        L.detail_multi('shopfront_window_tall', x, 23)
        L.detail_multi('shopfront_window_tall', x + 2, 33)
    L.prop('neon_sign_f0', 154, 19); L.prop('holo_ad_f0', 160, 23); L.prop('display_damaged', 165, 21)
    L.prop('neon_sign_f0', 140, 27); L.prop('holo_ad_f0', 157, 33); L.prop('security_terminal', 168, 33)
    L.prop('robot_arm_broken', 178, 33); L.prop('surveillance_camera', 137, 26)
    L.prop('surveillance_camera', 186, 14); L.prop('shelf_fallen', 162, 33); L.prop('desk_office', 181, 23)
    L.prop('broken_glass', 150, 33); L.prop('poster_c', 145, 21); L.prop('debris_pile_small', 172, 33)
    for (lx, ly) in ((155, 18), (161, 20), (141, 26), (158, 30), (169, 31)):
        L.lights.append(('cyan', lx, ly))
    # rooftop
    L.prop('billboard_broken', 140, 9); L.prop('ac_unit', 150, 9); L.prop('ac_unit', 152, 9)
    L.prop('billboard_broken', 160, 9); L.prop('rooftop_plant_pot', 170, 9); L.prop('cable_hanging', 186, 9)
    L.prop('pipes_broken', 174, 9)
    L.markers['Secret3'] = (166, 9)   # optional rooftop route
    # street outside
    L.prop('subway_entrance', 191, 33); L.prop('streetlight_bent', 196, 33)
    L.prop('car_red_crushed', 130, 33, 'Props')

    # ===================== AREA 4 - OVERGROWN CITY (x 200..259)
    L.areas.append(('Area4_OvergrownCity', 200, 259))
    L.column_ground(200, 259, 33, GRASS)
    L.fill(200, 259, 34, LH - 1, MOSS)
    L.fill(212, 217, 32, 32, MOSS); L.fill(213, 216, 31, 31, MOSS)     # small overgrown hill
    L.fill(200, 201, 33, 33, SIDEWALK)
    # floating overgrown ruins (optional vertical route, 3-tile steps)
    L.run('Platforms', 'scaffold_', 224, 225, 30)
    L.fill(228, 234, 27, 28, MOSS)
    L.fill(237, 242, 24, 25, MOSS)
    L.fill(245, 250, 21, 22, MOSS)
    L.fill(251, 258, 18, 19, MOSS)
    L.fill(251, 258, 14, 15, MOSS)                        # canopy roof of the hidden alcove
    L.fill(258, 258, 16, 17, MOSS)
    L.make_secret(251, 253, 16, 17, MOSS)                 # fake moss wall -> alcove x254-257
    L.backwall(254, 257, 16, 17, FACADE)
    L.backwall(228, 234, 22, 26, FACADE); L.backwall(245, 250, 15, 20, FACADE)
    L.markers['Secret4'] = (255, 17)
    L.prop('tree_through_building', 204, 32); L.prop('tree_around_car', 219, 32)
    L.prop('roots_wall_a', 228, 30); L.prop('roots_wall_b', 245, 22)
    for x in (229, 233, 238, 241, 246, 249, 252, 256):
        L.prop(['vines_a', 'vines_b', 'vines_c'][x % 3], x, (28 if x < 236 else 25 if x < 244 else 22 if x < 251 else 19) + 3,
               'ForegroundDecor')
    for x, n in ((209, 'bush_wide'), (224, 'bush_small'), (236, 'grass_tuft_flower'), (243, 'bush_small_b'),
                 (247, 'grass_tuft_a'), (252, 'bush_wide'), (258, 'grass_tuft_b'), (202, 'grass_tuft_b')):
        L.prop(n, x, 32 if not 212 <= x <= 217 else 30)
    L.prop('moss_patch_floor', 230, 26); L.prop('rooftop_sapling', 238, 23); L.prop('rooftop_plant_pot', 247, 20)
    L.prop('motorcycle', 226, 32); L.prop('streetlight', 241, 32)

    # ===================== AREA 5 - UNDERGROUND ENTRANCE (x 260..297)
    L.areas.append(('Area5_UndergroundEntrance', 260, 297))
    L.column_ground(260, 265, 33, CONCRETE)
    L.column_ground(266, 271, 35, UNDER)
    L.column_ground(272, 277, 37, UNDER)
    L.column_ground(278, 283, 39, UNDER)
    L.column_ground(284, 297, 41, UNDER)
    L.fill(266, 297, 20, 23, UNDER)                       # massive concrete overhang
    L.fill(262, 265, 20, 21, UNDER)
    L.backwall(266, 297, 24, 40, UGWALL)
    for x in range(266, 297, 6):
        L.tile('BuildingDetail', 'pipe_h', x, 25); L.tile('BuildingDetail', 'pipe_h', x + 1, 25)
        L.tile('BuildingDetail', 'cable_bundle_%d' % (x % 2), x + 3, 26)
    for x in (270, 276, 282, 288, 294):
        for y in range(27, 30): L.tile('BuildingDetail', 'steel_beam_v_mid', x, y)
    L.detail_multi('underground_blast_door', 291, 40)
    L.prop('power_generator', 285, 40); L.prop('security_terminal', 289, 40)
    L.prop('robot_head_parts', 279, 38); L.prop('cable_hanging', 273, 27, 'ForegroundDecor')
    L.prop('neon_sign_f0', 294, 37); L.prop('surveillance_camera', 296, 33)
    L.prop('debris_pile_small', 262, 32); L.prop('sign_warning', 264, 32)
    for (lx, ly) in ((268, 26), (280, 26), (292, 26), (292, 38), (287, 38), (295, 36)):
        L.lights.append(('cyan', lx, ly))
    L.markers['ChapterEnd'] = (293, 40)
    return L


def compose(L, ground_cells, wall_cells, scale_out):
    sheets = {SRC_TERRAIN: Image.open(f'{SRC}/terrain_city.png'), SRC_BUILD: Image.open(f'{SRC}/building_city.png'),
              SRC_PROPS: Image.open(f'{SRC}/props_urban.png'), SRC_NATURE: Image.open(f'{SRC}/nature.png')}
    size_of = {}
    for t in bmeta['tiles']:
        size_of[(SRC_BUILD, t['x'], t['y'])] = (t.get('w', 1), t.get('h', 1))
    for p in pmeta['props']: size_of[(SRC_PROPS, p['x'], p['y'])] = (p['w'], p['h'])
    for p in nmeta['props']: size_of[(SRC_NATURE, p['x'], p['y'])] = (p['w'], p['h'])
    from px import P
    img = Image.new('RGBA', (LW * T, LH * T), P['b0'])
    # parallax (static preview): horizon placed just under street level, as the camera would see it
    oy = 37 * T - 324
    for n in ['bg_0_sky', 'bg_1_skyline', 'bg_2_midground', 'bg_3_atmosphere']:
        bg = Image.open(f'{SRC}/{n}.png')
        for ox in range(0, LW * T, bg.width):
            img.alpha_composite(bg, (ox, oy))
        if n == 'bg_2_midground':   # extend building bases downward
            base = bg.crop((0, 323, bg.width, 324)).resize((bg.width, LH * T - oy - 324))
            for ox in range(0, LW * T, bg.width):
                img.alpha_composite(base, (ox, oy + 324))

    def draw(cells, dim=None):
        for (x, y, s, ax, ay) in cells:
            w, h = size_of.get((s, ax, ay), (1, 1))
            tile = sheets[s].crop((ax * T, ay * T, (ax + w) * T, (ay + h) * T))
            img.alpha_composite(tile, (x * T, (y - h + 1) * T))
    draw(wall_cells)
    for layer in ('BuildingDetail', 'Props', 'Nature'):
        draw([(x, y, *v) for (x, y), v in L.cells[layer].items()])
    draw(ground_cells)
    draw([(x, y, *v) for (x, y), v in L.cells['Platforms'].items()])
    draw([(x, y, *v) for (x, y), v in L.cells['ForegroundDecor'].items()])
    img.save(f'{OUT}/level_preview_full.png')
    ov = img.resize((LW * T // scale_out, LH * T // scale_out), Image.NEAREST)
    ov.save(f'{OUT}/level_preview_overview.png')
    # annotated area strips at 1/2 scale
    for name, x0, x1 in L.areas:
        crop = img.crop((max(0, x0 - 2) * T, 6 * T, min(LW, x1 + 3) * T, LH * T))
        crop = crop.resize((crop.width // 2, crop.height // 2), Image.NEAREST)
        crop.save(f'{OUT}/preview_{name}.png')


def deepen(L):
    """Below the top 2 rows of any solid column, swap busy surface materials for a calm core."""
    for x in range(LW):
        depth = 0
        for y in range(LH):
            m = L.ground[y, x]
            if m < 0 or L.secret[y, x]:
                depth = 0; continue
            depth += 1
            if depth > 2 and m in (RUBBLE, SIDEWALK, GRASS, ASPHALT):
                L.ground[y, x] = {RUBBLE: CONCRETE, SIDEWALK: CONCRETE, GRASS: MOSS, ASPHALT: CONCRETE}[m]


def main():
    L = build()
    deepen(L)
    solid_any = lambda y, x: L.ground[y, x] >= 0
    gcells_all = L.autotile(L.ground, TIDX, SRC_TERRAIN, solid_any)
    ground_cells = [c for c in gcells_all if not L.secret[c[1], c[0]]]
    secret_cells = [c for c in gcells_all if L.secret[c[1], c[0]]]
    wall_cells = L.autotile(L.wall, BIDX, SRC_BUILD, lambda y, x: L.wall[y, x] >= 0)
    data = {
        'size': [LW, LH], 'tile_size': T,
        'layers': {
            'BuildingBack': wall_cells,
            'BuildingDetail': [(x, y, *v) for (x, y), v in L.cells['BuildingDetail'].items()],
            'Props': [(x, y, *v) for (x, y), v in L.cells['Props'].items()],
            'Nature': [(x, y, *v) for (x, y), v in L.cells['Nature'].items()],
            'Ground': ground_cells,
            'Platforms': [(x, y, *v) for (x, y), v in L.cells['Platforms'].items()],
            'SecretWalls': secret_cells,
            'ForegroundDecor': [(x, y, *v) for (x, y), v in L.cells['ForegroundDecor'].items()],
        },
        'markers': L.markers, 'areas': L.areas, 'lights': L.lights,
    }
    json.dump(data, open(f'{OUT}/level.json', 'w'))
    compose(L, ground_cells + secret_cells, wall_cells, 4)
    print({k: len(v) for k, v in data['layers'].items()})


if __name__ == '__main__':
    main()
