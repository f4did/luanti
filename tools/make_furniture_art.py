# Textures for furniture and decoration blocks (0.11).
import os, random
from PIL import Image, ImageDraw
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = ROOT + '/games/afcraft/mods/afcraft/textures/'
def hx(c): return tuple(int(c[i:i+2], 16) for i in (1, 3, 5))
def sh(c, d): return tuple(max(0, min(255, v + d)) for v in c)
def noise(base, var=8, seed=0):
    r = random.Random(seed); im = Image.new('RGBA', (16, 16))
    for y in range(16):
        for x in range(16): im.putpixel((x, y), sh(base, r.randint(-var, var)) + (255,))
    return im
def blank():
    im = Image.new('RGBA', (16, 16), (0, 0, 0, 0)); return im, ImageDraw.Draw(im)
def save(n, im): im.save(T + 'af_' + n + '.png')
def rect(im, box, c, var=5, seed=1):
    r = random.Random(seed)
    for y in range(box[1], box[3] + 1):
        for x in range(box[0], box[2] + 1): im.putpixel((x, y), sh(c, r.randint(-var, var)) + (255,))

COLOURS = [('white','#ecebe6'),('grey','#8b8e93'),('black','#27282d'),('red','#b83a35'),('orange','#de7a28'),('yellow','#e8c334'),
    ('green','#4f9138'),('cyan','#2a9aa3'),('blue','#3457b0'),('purple','#7b45a8'),('pink','#dc7ca0'),('brown','#7d5232')]
WOOD, DARK, CREAM = (160, 116, 70), (92, 64, 40), (240, 238, 232)

for i, (n, h) in enumerate(COLOURS):
    c = hx(h)
    # soft woven cloth for sofas and carpets
    im = noise(c, 6, i)
    for y in range(0, 16, 4):
        for x in range(16): im.putpixel((x, y), sh(im.getpixel((x, y))[:3], -12) + (255,))
    save('cloth_' + n, im)
    # checker tile
    im = noise((232, 232, 228), 4, 40 + i)
    other = c if n != 'white' else (60, 62, 68)
    for q in ((0, 0), (8, 8)): rect(im, (q[0], q[1], q[0] + 7, q[1] + 7), other, 5, i)
    save('checker_' + n, im)
    # neon light block: bright core, coloured frame
    bright = sh(c, 70) if n != 'black' else (120, 90, 200)
    im = Image.new('RGBA', (16, 16), sh(bright, -60) + (255,)); d = ImageDraw.Draw(im)
    d.rectangle((1, 1, 14, 14), fill=bright + (255,)); d.rectangle((3, 3, 12, 12), fill=sh(bright, 40) + (255,))
    d.rectangle((5, 5, 10, 10), fill=sh(bright, 80) + (255,))
    save('neon_' + n, im)
    # coloured brick
    im = noise(c, 9, 80 + i); d = ImageDraw.Draw(im); m = sh(c, 55) + (255,)
    for y in (3, 7, 11, 15): d.line((0, y, 15, y), fill=m)
    for x, y0 in ((3, 0), (11, 4), (3, 8), (11, 12)): d.line((x, y0, x, y0 + 2), fill=m)
    save('cbrick_' + n, im)

for n, h in (('red','#b83a35'),('blue','#3457b0'),('green','#4f9138'),('white','#d9dbe4'),('purple','#7b45a8')):
    c = hx(h)
    for part in ('foot', 'head'):
        top = noise(c, 5, 7)
        if part == 'foot':
            rect(top, (0, 14, 15, 15), WOOD)
            rect(top, (1, 10, 14, 10), sh(c, -35), 2)
        else:
            rect(top, (0, 0, 15, 1), WOOD)
            rect(top, (0, 2, 15, 9), CREAM, 3)          # sheet
            rect(top, (3, 3, 12, 7), (255, 255, 255), 2)  # pillow
            d = ImageDraw.Draw(top); d.rectangle((3, 3, 12, 7), outline=(196, 196, 204, 255))
            rect(top, (0, 9, 15, 10), sh(c, 35), 3)     # folded blanket edge
        save('bed_%s_%s' % (part, n), top)
    side = noise(WOOD, 7, 9)
    rect(side, (0, 6, 15, 6), CREAM, 3)
    rect(side, (0, 7, 15, 10), c, 5)
    rect(side, (0, 11, 15, 11), DARK, 3)
    save('bed_side_' + n, side)

# appliances and containers
def metal(c, seed=3): return noise(c, 3, seed)
im = metal((214, 219, 226)); d = ImageDraw.Draw(im)
d.rectangle((0, 0, 15, 15), outline=(150, 156, 166, 255)); d.line((1, 6, 14, 6), fill=(150, 156, 166, 255))
d.line((12, 2, 12, 4), fill=(90, 94, 104, 255)); d.line((12, 8, 12, 12), fill=(90, 94, 104, 255)); save('fridge_front', im)
save('fridge_side', metal((204, 209, 216), 4))
im = noise(DARK, 7, 5); d = ImageDraw.Draw(im)
for x in range(0, 16, 4): d.line((x, 0, x, 15), fill=(66, 46, 30, 255))
for y in (2, 13): d.rectangle((0, y, 15, y + 1), fill=(120, 122, 128, 255))
save('barrel_side', im)
im = noise(WOOD, 7, 6); d = ImageDraw.Draw(im); d.ellipse((1, 1, 14, 14), outline=(92, 64, 40, 255)); d.ellipse((5, 5, 10, 10), outline=(92, 64, 40, 255))
save('barrel_top', im)
im = noise((186, 142, 90), 8, 8); d = ImageDraw.Draw(im); b = (112, 78, 48, 255)
d.rectangle((0, 0, 15, 15), outline=b); d.rectangle((1, 1, 14, 14), outline=b); d.line((2, 2, 13, 13), fill=b, width=2); save('crate', im)
im = noise(WOOD, 6, 11); d = ImageDraw.Draw(im); d.rectangle((0, 0, 15, 15), outline=DARK + (255,)); d.line((8, 1, 8, 14), fill=DARK + (255,))
d.rectangle((5, 7, 6, 9), fill=(230, 196, 90, 255)); d.rectangle((10, 7, 11, 9), fill=(230, 196, 90, 255)); save('cabinet_front', im)
im = noise(WOOD, 6, 12); d = ImageDraw.Draw(im); d.rectangle((0, 0, 15, 2), fill=(70, 74, 84, 255))
for x0 in (1, 9): d.rectangle((x0, 5, x0 + 5, 14), outline=DARK + (255,)); d.line((x0 + 2, 7, x0 + 3, 7), fill=(230, 196, 90, 255))
save('counter_front', im)
save('counter_top', noise((76, 80, 92), 10, 13))
im = noise((76, 80, 92), 10, 13); d = ImageDraw.Draw(im); d.rectangle((3, 3, 12, 12), fill=(150, 160, 174, 255), outline=(200, 208, 220, 255))
d.rectangle((5, 6, 10, 10), fill=(80, 150, 214, 255)); d.rectangle((7, 1, 8, 5), fill=(214, 219, 226, 255)); save('sink_top', im)

# screens: off, and a 4 frame picture
def bezel():
    im = noise((34, 36, 42), 3, 14); return im, ImageDraw.Draw(im)
im, d = bezel(); d.rectangle((1, 1, 14, 12), fill=(14, 18, 26, 255)); d.line((3, 3, 6, 3), fill=(60, 68, 84, 255)); save('tv_off', im)
def strip(n, frames, fn):
    s = Image.new('RGBA', (16, 16 * frames))
    for f in range(frames): s.paste(fn(f), (0, 16 * f))
    save(n, s)
def tv(f):
    im, d = bezel(); d.rectangle((1, 1, 14, 12), fill=[(70, 150, 230), (90, 170, 235), (110, 180, 230), (90, 165, 240)][f] + (255,))
    d.rectangle((1, 9, 14, 12), fill=(80, 160, 80, 255)); d.ellipse((2 + f * 2, 2, 5 + f * 2, 5), fill=(255, 224, 90, 255))
    d.polygon([(6, 9), (10, 5), (14, 9)], fill=(110, 118, 140, 255)); d.point((13, 14), fill=(90, 255, 120, 255)); return im
strip('tv_on', 4, tv)
def pc(f):
    im, d = bezel(); d.rectangle((1, 1, 14, 12), fill=(10, 24, 30, 255))
    r = random.Random(20 + f)
    for i, y in enumerate((3, 5, 7, 9)): d.line((3, y, 3 + r.randint(3, 9), y), fill=[(90, 255, 160), (90, 210, 255), (255, 214, 90), (90, 255, 160)][(i + f) % 4] + (255,))
    return im
strip('pc_on', 4, pc)

# fireplace
def hearth(f, lit):
    im = noise((150, 74, 60), 9, 30); d = ImageDraw.Draw(im); m = (200, 182, 166, 255)
    for y in (3, 7, 11, 15): d.line((0, y, 15, y), fill=m)
    d.rectangle((3, 6, 12, 15), fill=(24, 18, 18, 255)); d.line((4, 14, 11, 14), fill=(92, 60, 36, 255), width=2)
    if lit:
        r = random.Random(f)
        for x in range(4, 12):
            h = r.randint(2, 6)
            d.line((x, 13 - h, x, 13), fill=(236, 110, 30, 255)); d.line((x, 13 - h // 2, x, 13), fill=(255, 214, 80, 255))
    return im
save('fireplace_off', hearth(0, False))
strip('fireplace_on', 4, lambda f: hearth(f, True))

im = noise((54, 58, 70), 4, 33); d = ImageDraw.Draw(im); d.rectangle((3, 3, 12, 12), fill=(255, 220, 130, 255)); d.rectangle((6, 6, 9, 9), fill=(255, 248, 210, 255))
d.line((8, 3, 8, 12), fill=(90, 80, 60, 255)); save('lantern', im)
im = noise((54, 58, 70), 4, 34); rect(im, (0, 0, 15, 4), (255, 232, 160), 8); save('lamp_post', im)
for n, c in (('red', (214, 52, 58)), ('yellow', (240, 206, 52)), ('bush', None), ('empty', False)):
    im, d = blank()
    d.polygon([(4, 10), (11, 10), (10, 15), (5, 15)], fill=(178, 92, 60, 255)); d.rectangle((3, 9, 12, 10), fill=(202, 112, 74, 255))
    if c:
        d.line((7, 5, 7, 9), fill=(60, 132, 48, 255)); d.line((7, 7, 10, 6), fill=(60, 132, 48, 255))
        d.ellipse((4, 1, 10, 7), fill=c + (255,)); d.point((7, 4), fill=(255, 240, 180, 255))
    elif c is None:
        d.ellipse((3, 2, 12, 10), fill=(70, 146, 62, 255)); r = random.Random(5)
        for _ in range(14): d.point((r.randint(4, 11), r.randint(3, 8)), fill=(110, 190, 90, 255))
    save('pot_' + n, im)
im = noise(WOOD, 6, 44); d = ImageDraw.Draw(im); d.ellipse((1, 1, 14, 14), fill=(236, 236, 230, 255), outline=(70, 50, 30, 255))
for p in ((8, 2), (8, 13), (2, 8), (13, 8)): d.point(p, fill=(40, 40, 46, 255))
d.line((8, 8, 8, 4), fill=(30, 30, 36, 255)); d.line((8, 8, 11, 8), fill=(30, 30, 36, 255)); save('clock', im)
for n, base in (('oak', (172, 128, 76)), ('birch', (214, 190, 142)), ('pine', (120, 84, 52))):
    im = Image.new('RGBA', (16, 16))
    for qy in (0, 8):
        for qx in (0, 8):
            for y in range(8):
                for x in range(8):
                    a = y if (qx + qy) % 16 == 0 else x
                    im.putpixel((qx + x, qy + y), sh(base, (-18 if a % 4 == 3 else (8 if a < 4 else -4))) + (255,))
    save('parquet_' + n, im)
