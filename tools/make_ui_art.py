# Menu and in-game interface art (0.11): rounded glass panels, buttons, icons,
# the animated island on the start screen, the logo shine and drifting sparks.
import os, math, random
from PIL import Image, ImageDraw, ImageFilter, ImageChops
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = ROOT + '/games/afcraft/mods/afcraft/textures/'
M = ROOT + '/menu/afcraft/'

# ---------------------------------------------------------------- panels and buttons
def rounded(size, radius, top, bottom, edge, width=2, shine=40, ss=4):
    w = h = size * ss
    grad = Image.new('RGBA', (1, h))
    for y in range(h):
        k = y / (h - 1)
        grad.putpixel((0, y), tuple(int(a + (b - a) * k) for a, b in zip(top, bottom)))
    grad = grad.resize((w, h))
    mask = Image.new('L', (w, h), 0); ImageDraw.Draw(mask).rounded_rectangle((0, 0, w - 1, h - 1), radius * ss, fill=255)
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); im.paste(grad, (0, 0), mask)
    over = Image.new('RGBA', (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(over)
    d.rounded_rectangle((0, 0, w - 1, h - 1), radius * ss, outline=edge, width=width * ss)
    d.line((radius * ss, (width + 1) * ss, w - radius * ss, (width + 1) * ss), fill=(255, 255, 255, shine), width=ss)
    im.alpha_composite(over)
    return im.resize((size, size), Image.LANCZOS)

def chunky(size, radius, fill, lip, drop=4, edge=None, ss=4):
    """A flat rounded tile with a darker lip underneath, like a toy button."""
    w = size * ss
    im = Image.new('RGBA', (w, w), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, w - 1, w - 1), radius * ss, fill=lip)
    d.rounded_rectangle((0, 0, w - 1, w - 1 - drop * ss), radius * ss, fill=fill, outline=edge, width=3 * ss if edge else 0)
    return im.resize((size, size), Image.LANCZOS)

SKINS = {
    'panel': (48, 15, (38, 34, 70, 244), (24, 20, 48, 244), 3),
    'card': (48, 15, (58, 52, 100, 255), (58, 52, 100, 255), 0),
    'btn': (48, 15, (98, 88, 170, 255), (64, 54, 124, 255), 4),
    'btn_hover': (48, 15, (120, 108, 200, 255), (64, 54, 124, 255), 4),
    'btn_press': (48, 15, (84, 74, 150, 255), (64, 54, 124, 255), 1),
    'gold': (48, 15, (255, 190, 62, 255), (214, 126, 30, 255), 5),
    'gold_hover': (48, 15, (255, 208, 96, 255), (214, 126, 30, 255), 5),
    'gold_press': (48, 15, (240, 172, 48, 255), (214, 126, 30, 255), 2),
    'blue': (48, 15, (86, 184, 240, 255), (48, 130, 190, 255), 4),
    'pink': (48, 15, (250, 126, 170, 255), (196, 76, 122, 255), 4),
    'mint': (48, 15, (84, 208, 164, 255), (44, 150, 116, 255), 4),
}
for n, a in SKINS.items():
    chunky(*a).save(M + n + '.png')
    chunky(*a).save(T + 'af_' + n + '.png')

# ---------------------------------------------------------------- icons
def icon(name, draw, out=M, size=32):
    im = Image.new('RGBA', (128, 128), (0, 0, 0, 0)); draw(ImageDraw.Draw(im))
    im.resize((size, size), Image.LANCZOS).save(out + name + '.png')
W = (255, 255, 255, 255); K = (60, 32, 4, 255)
icon('i_play', lambda d: d.polygon([(34, 20), (108, 64), (34, 108)], fill=K))
icon('i_resume', lambda d: (d.polygon([(20, 26), (66, 64), (20, 102)], fill=W), d.polygon([(66, 26), (112, 64), (66, 102)], fill=W)))
icon('i_friends', lambda d: [d.ellipse((24, 14, 62, 52), fill=W), d.pieslice((10, 56, 76, 132), 180, 360, fill=W),
    d.ellipse((72, 28, 102, 58), fill=(64, 232, 210, 255)), d.pieslice((62, 62, 116, 124), 180, 360, fill=(64, 232, 210, 255))])
def gear(d):
    for k in range(8):
        a = k * math.pi / 4
        d.line((64, 64, 64 + 54 * math.cos(a), 64 + 54 * math.sin(a)), fill=W, width=22)
    d.ellipse((26, 26, 102, 102), fill=W); d.ellipse((48, 48, 80, 80), fill=(0, 0, 0, 0))
icon('i_gear', gear)
icon('i_info', lambda d: (d.ellipse((12, 12, 116, 116), outline=W, width=12), d.ellipse((55, 30, 73, 48), fill=W), d.rectangle((56, 56, 72, 100), fill=W)))
icon('i_power', lambda d: (d.arc((20, 24, 108, 112), 305, 235, fill=(255, 140, 130, 255), width=14), d.line((64, 12, 64, 64), fill=(255, 140, 130, 255), width=14)))

# ---------------------------------------------------------------- backdrop
base = Image.open(ROOT + '/tools/menu_source.png').convert('RGB')
def backdrop():
    w, h = base.size
    tint = Image.new('RGB', (1, h))
    for y in range(h):
        k = y / (h - 1)
        tint.putpixel((0, y), tuple(int(a + (b - a) * k) for a, b in zip((22, 20, 64), (6, 26, 40))))
    im = Image.blend(base.filter(ImageFilter.GaussianBlur(2)), tint.resize((w, h)), 0.55)
    vig = Image.new('L', (w // 8, h // 8), 0); ImageDraw.Draw(vig).ellipse((-30, -24, w // 8 + 30, h // 8 + 24), fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(16)).resize((w, h))
    return Image.composite(im, Image.new('RGB', (w, h), (4, 6, 16)), vig)
backdrop().save(M + 'backdrop.png', optimize=True)

# ---------------------------------------------------------------- the island
SIZE, FRAMES = 340, 12
TW, TH, BH = 13, 6.5, 13
def mix(c, k): return tuple(max(0, min(255, int(v * k))) for v in c[:3]) + (c[3] if len(c) > 3 else 255,)
def project(x, y, z): return (SIZE / 2 + (x - z) * TW, 112 + (x + z) * TH - y * BH)

def island(f):
    rng = random.Random(3)
    t = f / FRAMES * 2 * math.pi
    im = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0)); d = ImageDraw.Draw(im, 'RGBA')
    bob = round(math.sin(t) * 3)
    # soft glow behind
    glow = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0)); g = ImageDraw.Draw(glow)
    g.ellipse((46, 62, 294, 300), fill=(70, 190, 230, 70)); im.alpha_composite(glow.filter(ImageFilter.GaussianBlur(28)))
    d = ImageDraw.Draw(im, 'RGBA')
    cubes = {}
    def put(x, y, z, c): cubes[(x, y, z)] = c
    GRASS, DIRT, STONE, WOOD, LOG, LEAF, ROOF, WALL, SAND = (104, 186, 74), (140, 96, 62), (128, 130, 140), (190, 144, 90), (110, 80, 52), (66, 146, 70), (196, 78, 62), (236, 226, 204), (226, 208, 148)
    N = 11
    for x in range(N):
        for z in range(N):
            r = math.hypot(x - 5, z - 5)
            if r > 5.8: continue
            jitter = rng.uniform(0.94, 1.06)
            put(x, 0, z, mix(GRASS, jitter))
            depth = int((5.8 - r) * 1.15 + rng.random())
            for k in range(1, depth + 1): put(x, -k, z, mix(DIRT if k < 3 else STONE, rng.uniform(0.85, 1.1)))
    water = [(7, 0, 4), (7, 0, 5), (8, 0, 5), (8, 0, 6), (9, 0, 6), (10, 0, 6), (6, 0, 4)]
    for k, (x, y, z) in enumerate(water):
        wave = 1 + 0.16 * math.sin(t + k * 1.3)
        put(x, 0, z, mix((64, 156, 224), wave))
    # house
    for x in range(2, 5):
        for z in range(2, 5):
            for y in (1, 2): put(x, y, z, WALL if (x, z) not in ((2, 2), (4, 4), (2, 4), (4, 2)) else LOG)
    for x in range(1, 6):
        for z in range(1, 6): put(x, 3, z, mix(ROOF, rng.uniform(0.92, 1.06)))
    for x in range(2, 5):
        for z in range(2, 5): put(x, 4, z, mix(ROOF, rng.uniform(0.92, 1.06)))
    put(3, 5, 3, ROOF)
    put(2, 5, 2, STONE)
    put(3, 1, 4, mix(LOG, 0.8))  # door
    put(4, 2, 3, (255, 214, 110) if f % 6 else (255, 228, 150))  # lit window
    # trees
    for tx, tz, h in ((8, 1, 3), (1, 8, 2)):
        for y in range(1, h + 1): put(tx, y, tz, LOG)
        for dx in (-1, 0, 1):
            for dz in (-1, 0, 1): put(tx + dx, h + 1, tz + dz, mix(LEAF, rng.uniform(0.85, 1.15)))
        put(tx, h + 2, tz, LEAF)
    # windmill tower
    for y in range(1, 5): put(7, y, 8, mix(STONE, 1.15 if y % 2 else 1.05))
    put(7, 5, 8, WOOD)
    for x, z in ((3, 6), (3, 7), (4, 8), (5, 8)): put(x, 0, z, SAND)
    # flowers are drawn after the ground
    ox = 0
    for (x, y, z) in sorted(cubes, key=lambda c: (c[0] + c[2], c[1], c[0])):
        c = cubes[(x, y, z)]
        a, b, cc, dd = project(x, y + 1, z), project(x + 1, y + 1, z), project(x + 1, y + 1, z + 1), project(x, y + 1, z + 1)
        def off(p, down=0): return (p[0] + ox, p[1] + bob + down)
        if (x, y + 1, z) not in cubes:
            d.polygon([off(a), off(b), off(cc), off(dd)], fill=mix(c, 1.12))
        if (x, y, z + 1) not in cubes:
            d.polygon([off(dd), off(cc), off(cc, BH), off(dd, BH)], fill=mix(c, 0.82))
            if y == 0 and c[1] > 150 and c[0] < 130: d.polygon([off(dd, 4), off(cc, 4), off(cc, BH), off(dd, BH)], fill=mix(DIRT, 0.85))
        if (x + 1, y, z) not in cubes:
            d.polygon([off(cc), off(b), off(b, BH), off(cc, BH)], fill=mix(c, 0.64))
            if y == 0 and c[1] > 150 and c[0] < 130: d.polygon([off(cc, 4), off(b, 4), off(b, BH), off(cc, BH)], fill=mix(DIRT, 0.66))
    for k, (fx, fz) in enumerate(((1.5, 5.5), (5.5, 9.3), (9.2, 3.5), (6.5, 6.8), (2.4, 9.4), (9.3, 8.4))):
        px, py = project(fx, 1, fz)
        col = ((255, 96, 112), (255, 214, 80), (190, 140, 255))[k % 3]
        d.line((px, py + bob, px, py + bob - 6), fill=(50, 120, 50, 255), width=2)
        d.rectangle((px - 2, py + bob - 9, px + 2, py + bob - 5), fill=col + (255,))
    # waterfall off the right edge
    wx, wy = project(11, 1, 6.2)
    for k in range(9):
        y = wy + bob + ((k * 12 + f * 9) % 108)
        fade = int(235 * (1 - (y - wy - bob) / 115))
        d.rectangle((wx - 6, y, wx + 1, y + 11), fill=(120, 200, 255, max(0, fade)))
        d.rectangle((wx - 4, y + 3, wx - 2, y + 8), fill=(235, 250, 255, max(0, fade)))
    # windmill blades turn a quarter turn per loop
    hx, hy = project(7.5, 5.6, 9.1)
    hy += bob
    for k in range(4):
        a = f / FRAMES * math.pi / 2 + k * math.pi / 2
        ex, ey = hx + math.cos(a) * 34, hy + math.sin(a) * 34
        nx, ny = -math.sin(a) * 8, math.cos(a) * 8
        d.polygon([(hx + math.cos(a) * 8, hy + math.sin(a) * 8), (ex, ey), (ex + nx, ey + ny), (hx + math.cos(a) * 8 + nx, hy + math.sin(a) * 8 + ny)], fill=(246, 240, 224, 255), outline=(150, 120, 90, 255))
        d.line((hx, hy, ex, ey), fill=(120, 88, 60, 255), width=3)
    d.ellipse((hx - 4, hy - 4, hx + 4, hy + 4), fill=(90, 62, 40, 255))
    # chimney smoke
    sx, sy = project(2.5, 6, 2.5)
    for k in range(3):
        p = ((f + k * 4) % FRAMES) / FRAMES
        s = 3 + p * 7
        x, y = sx + p * 18 + math.sin(p * 6) * 3, sy + bob - p * 46
        d.rectangle((x - s, y - s, x + s, y + s), fill=(232, 236, 244, int(190 * (1 - p))))
    # clouds and floating blocks around the island
    for k, (cx, cy, s) in enumerate(((52, 74, 1.0), (268, 52, 0.8), (288, 246, 0.6))):
        x = cx + math.sin(t + k * 2) * 8
        for bx, by, bw in ((0, 0, 40), (10, -10, 22), (26, -4, 28)):
            d.rectangle((x + bx * s - 20, cy + by * s, x + (bx + bw) * s - 20, cy + (by + 12) * s), fill=(236, 242, 255, 215))
    for k, (cx, cy, col) in enumerate(((34, 210, (90, 232, 226)), (308, 140, (255, 200, 72)), (60, 296, (190, 140, 255)))):
        y = cy + math.sin(t + k * 2.1) * 7
        r = 8
        d.polygon([(cx, y - r), (cx + r, y - r / 2), (cx, y), (cx - r, y - r / 2)], fill=mix(col, 1.2))
        d.polygon([(cx - r, y - r / 2), (cx, y), (cx, y + r), (cx - r, y + r / 2)], fill=mix(col, 0.85))
        d.polygon([(cx, y), (cx + r, y - r / 2), (cx + r, y + r / 2), (cx, y + r)], fill=mix(col, 0.62))
    return im

def strip(path, frames):
    w, h = frames[0].size
    s = Image.new('RGBA', (w, h * len(frames)), (0, 0, 0, 0))
    for i, fr in enumerate(frames): s.paste(fr, (0, i * h))
    s.save(path, optimize=True)
strip(M + 'island.png', [island(f) for f in range(FRAMES)])

# ---------------------------------------------------------------- shine across the logo
logo = Image.open(M + 'logo.png').convert('RGBA')
logo = logo.resize((logo.width // 2, logo.height // 2), Image.LANCZOS)
alpha = logo.getchannel('A')
def shine(f, n=30):
    band = Image.new('L', logo.size, 0); d = ImageDraw.Draw(band)
    x = -90 + f * (logo.width + 180) / 14
    d.polygon([(x, logo.height), (x + 34, logo.height), (x + 74, 0), (x + 40, 0)], fill=150)
    # only the bright letters catch the light, not their dark outline
    bright = logo.convert('L').point(lambda v: 255 if v > 70 else 0)
    band = ImageChops.multiply(ImageChops.multiply(band.filter(ImageFilter.GaussianBlur(3)), alpha), bright)
    out = logo.copy(); out.paste((255, 255, 240, 255), (0, 0), band)
    out.putalpha(alpha)
    return out
strip(M + 'logo_shine.png', [shine(f) for f in range(30)])

# ---------------------------------------------------------------- drifting sparks
def sparks(f, n=20):
    im = Image.new('RGBA', (320, 200), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    r = random.Random(11)
    for i in range(22):
        x, y0, s = r.randrange(320), r.randrange(50), r.choice((1, 1, 2))
        col = r.choice(((90, 232, 226), (255, 200, 72), (170, 150, 255)))
        phase = r.random() * 6.28
        for k in range(4):
            y = (y0 + k * 50 - f * 50 / n) % 200
            a = int(60 + 110 * (0.5 + 0.5 * math.sin(f / n * 6.28 + phase + k * 1.7)))
            xx = x + math.sin(f / n * 6.28 + phase) * 3 + (k * 83) % 320
            px, py = int(xx) % 320, int(y)
            d.rectangle((px, py, px + s - 1, py + s - 1), fill=col + (a,))
    return im
strip(M + 'sparks.png', [sparks(f) for f in range(20)])

# ---------------------------------------------------------------- in-game HUD
def pixel(name, rows, colours, scale=3, out=T):
    h, w = len(rows), len(rows[0])
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch in colours: im.putpixel((x, y), colours[ch])
    im.resize((w * scale, h * scale), Image.NEAREST).save(out + name + '.png')
HEART = ['........', '.oo..oo.', 'oxxooxxo', 'oxwxxxxo', 'oxxxxxdo', '.oxxxdo.', '..oxdo..', '...oo...']
DRUM = ['...oooo.', '..oxxxxo', '..oxwxxo', '..oxxxdo', '...oxdo.', '..bbooo.', '.bb.....', '.b......']
DROP = ['...oo...', '...oo...', '..oxxo..', '.oxxxxo.', 'oxwxxxxo', 'oxxxxxdo', '.oxxxdo.', '..oooo..']
dim = {'o': (20, 22, 34, 255), 'x': (58, 62, 80, 255), 'w': (76, 80, 100, 255), 'd': (48, 52, 68, 255), 'b': (76, 80, 100, 255)}
pixel('heart', HEART, {'o': (50, 8, 16, 255), 'x': (246, 62, 84, 255), 'w': (255, 196, 204, 255), 'd': (188, 30, 60, 255)})
pixel('heart_gone', HEART, dim)
pixel('af_food', DRUM, {'o': (60, 30, 8, 255), 'x': (214, 134, 58, 255), 'w': (255, 208, 140, 255), 'd': (162, 90, 36, 255), 'b': (240, 232, 214, 255)})
pixel('af_food_gone', DRUM, dim)
pixel('af_drop', DROP, {'o': (6, 34, 66, 255), 'x': (54, 164, 240, 255), 'w': (214, 244, 255, 255), 'd': (30, 108, 196, 255)})
pixel('af_drop_gone', DROP, dim)

im = Image.new('RGBA', (31, 31), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for box in ((14, 6, 16, 11), (14, 19, 16, 24), (6, 14, 11, 16), (19, 14, 24, 16)):
    d.rectangle((box[0] - 1, box[1] - 1, box[2] + 1, box[3] + 1), fill=(0, 0, 0, 120))
for box in ((14, 6, 16, 11), (14, 19, 16, 24), (6, 14, 11, 16), (19, 14, 24, 16)): d.rectangle(box, fill=(255, 255, 255, 235))
d.rectangle((15, 15, 15, 15), fill=(90, 232, 226, 255))
im.save(T + 'crosshair.png')

cell = chunky(48, 13, (48, 42, 86, 205), (34, 28, 64, 205), 3)
bar = Image.new('RGBA', (8 * 48 + 8, 56), (0, 0, 0, 0))
ImageDraw.Draw(bar).rounded_rectangle((0, 0, bar.width - 1, 55), 18, fill=(20, 16, 40, 150))
for i in range(8): bar.alpha_composite(cell, (4 + i * 48, 4))
bar.save(T + 'af_hotbar.png')
chunky(64, 18, (255, 190, 62, 60), (255, 190, 62, 0), 0, (255, 205, 90, 255)).save(T + 'af_hotbar_selected.png')

# ---------------------------------------------------------------- character portraits
# A front view drawn from the real model and skin, for the character chooser.
def portrait(model, tex, name):
    base = ROOT + '/games/afcraft/mods/afcraft/'
    skin = Image.open(base + 'textures/' + tex).convert('RGBA')
    v, vt, faces = [], [], []
    for line in open(base + 'models/' + model):
        p = line.split()
        if not p: continue
        if p[0] == 'v': v.append(tuple(map(float, p[1:4])))
        elif p[0] == 'vt': vt.append(tuple(map(float, p[1:3])))
        elif p[0] == 'f': faces.append([tuple(int(i) - 1 for i in c.split('/')[:2]) for c in p[1:]])
    S = 180
    out = Image.new('RGBA', (240, 400), (0, 0, 0, 0))
    front = [f for f in faces if len({round(v[i][2], 4) for i, _ in f}) == 1]
    for f in sorted(front, key=lambda f: v[f[0][0]][2]):  # nearest (largest z) last
        pts = [(v[i], vt[j]) for i, j in f]
        x0, x1 = min(p[0][0] for p in pts), max(p[0][0] for p in pts)
        y0, y1 = min(p[0][1] for p in pts), max(p[0][1] for p in pts)
        u = [p[1][0] * skin.width for p in pts]; w = [(1 - p[1][1]) * skin.height for p in pts]
        box = (int(round(min(u))), int(round(min(w))), int(round(max(u))), int(round(max(w))))
        size = (max(1, round((x1 - x0) * S)), max(1, round((y1 - y0) * S)))
        part = skin.crop(box).resize(size, Image.NEAREST)
        out.alpha_composite(part, (round(120 + x0 * S), round(392 - y1 * S)))
    out.save(T + 'af_portrait_%s.png' % name)
for g in 'mf': portrait('af_player_%s.obj' % g, 'af_player_%s.png' % g, g)
import glob
for path in glob.glob(ROOT + '/games/afcraft/mods/afcraft/models/af_villager_*.obj'):
    job = os.path.basename(path)[len('af_villager_'):-4]
    portrait('af_villager_%s.obj' % job, 'af_mob_villager_%s.png' % job, job)

# ---------------------------------------------------------------- books and pets
for n, col in (('builder', (232, 150, 50)), ('farming', (92, 170, 80)), ('wires', (70, 150, 220)), ('travel', (170, 100, 200)), ('story', (224, 80, 110))):
    pixel('af_book_' + n, ['..oooooooo......', '.oxxxxxxxxo.....', '.oxdxxxxxxo.....', '.oxdxwwwwxo.....', '.oxdxwwwwxo.....', '.oxdxxxxxxo.....',
                           '.oxdxxwwxxo.....', '.oxdxxxxxxo.....', '.oxdxxxxxxo.....', '.oxdxxxxxxo.....', '.oxxxxxxxxo.....', '.opppppppppo....', '..oooooooooo....'],
          {'o': (40, 28, 50, 255), 'x': col + (255,), 'd': tuple(int(v * .7) for v in col) + (255,), 'w': (255, 244, 214, 255), 'p': (246, 240, 224, 255)}, 1)
def face(n, fur, ears, extra):
    im = Image.new('RGBA', (16, 16), (0, 0, 0, 0)); d = ImageDraw.Draw(im); ears(d); d.rounded_rectangle((2, 4, 13, 14), 4, fill=fur)
    for x in (4, 10): d.rectangle((x, 8, x + 1, 9), fill=(34, 26, 40, 255)); d.point((x, 8), fill=(255, 255, 255, 255))
    extra(d); im.resize((32, 32), Image.NEAREST).save(T + 'af_icon_' + n + '.png')
face('dog', (210, 156, 96, 255), lambda d: (d.rectangle((0, 4, 3, 11), fill=(128, 82, 50, 255)), d.rectangle((12, 4, 15, 11), fill=(128, 82, 50, 255))),
     lambda d: (d.rectangle((6, 10, 9, 13), fill=(244, 228, 200, 255)), d.rectangle((7, 10, 8, 11), fill=(40, 30, 30, 255)), d.point((8, 13), fill=(232, 100, 116, 255))))
face('cat', (164, 164, 178, 255), lambda d: (d.polygon([(2, 7), (2, 1), (7, 5)], fill=(150, 150, 166, 255)), d.polygon([(13, 7), (13, 1), (8, 5)], fill=(150, 150, 166, 255))),
     lambda d: (d.rectangle((7, 11, 8, 11), fill=(240, 130, 160, 255)), d.line((0, 11, 4, 11), fill=(255, 255, 255, 255)), d.line((11, 11, 15, 11), fill=(255, 255, 255, 255))))
face('rabbit', (244, 240, 238, 255), lambda d: (d.rectangle((4, 0, 6, 7), fill=(244, 240, 238, 255)), d.rectangle((9, 0, 11, 7), fill=(244, 240, 238, 255)), d.line((5, 1, 5, 5), fill=(240, 160, 176, 255)), d.line((10, 1, 10, 5), fill=(240, 160, 176, 255))),
     lambda d: d.rectangle((7, 11, 8, 11), fill=(240, 130, 160, 255)))
face('parrot', (214, 62, 56, 255), lambda d: (d.polygon([(6, 5), (8, 0), (11, 5)], fill=(70, 190, 100, 255))),
     lambda d: (d.polygon([(6, 10), (10, 10), (8, 14)], fill=(250, 190, 50, 255))))
