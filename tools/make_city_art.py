# Textures for the dashboard, weather, streets and city blocks (0.13).
import os, random, math
from PIL import Image, ImageDraw
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = ROOT + '/games/afcraft/mods/afcraft/textures/'
def sh(c, d): return tuple(max(0, min(255, v + d)) for v in c)
def noise(base, var=8, seed=0):
    r = random.Random(seed); im = Image.new('RGBA', (16, 16))
    for y in range(16):
        for x in range(16): im.putpixel((x, y), sh(base, r.randint(-var, var)) + (255,))
    return im
def blank(w=16, h=16):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); return im, ImageDraw.Draw(im)
def save(n, im): im.save(T + 'af_' + n + '.png')

# steering wheel, nine turns from full right to full left (drawn large, then shrunk)
for i in range(9):
    im, d = blank(384, 384)
    d.ellipse((12, 12, 372, 372), outline=(34, 30, 60, 235), width=58)
    d.ellipse((24, 24, 360, 360), outline=(98, 88, 170, 255), width=28)
    d.ellipse((136, 136, 248, 248), fill=(40, 36, 72, 255))
    for a in (90, 210, 330):
        r = math.radians(a); d.line((192, 192, 192 + 150 * math.cos(r), 192 + 150 * math.sin(r)), fill=(40, 36, 72, 255), width=38)
    d.ellipse((162, 162, 222, 222), fill=(255, 195, 72, 255))
    d.rounded_rectangle((172, 16, 212, 64), 10, fill=(255, 195, 72, 255))
    save('wheel_%d' % i, im.rotate((i - 4) * 28, resample=Image.BICUBIC).resize((128, 128), Image.LANCZOS))

# pedals: just the pedal, pale and see-through, a little stronger while pressed
for name, tall in (('gas', True), ('brake', False)):
    for on in (False, True):
        im, d = blank(96, 96)
        a = 190 if on else 95
        box = (34, 10, 62, 86) if tall else (18, 28, 78, 68)
        d.rounded_rectangle(box, 11, fill=(20, 20, 28, a // 2), outline=(255, 255, 255, a), width=3)
        for y in range(box[1] + 10, box[3] - 5, 11): d.line((box[0] + 8, y, box[2] - 8, y), fill=(255, 255, 255, a), width=3)
        save('pedal_%s%s' % (name, '_on' if on else ''), im)
im, d = blank(160, 64); d.rounded_rectangle((0, 0, 159, 63), 24, fill=(36, 32, 66, 215), outline=(255, 195, 72, 255), width=3); save('dash', im)

# weather
im, d = blank(4, 16); d.line((2, 0, 1, 15), fill=(150, 190, 255, 190)); save('rain', im)
im, d = blank(8, 8); d.ellipse((1, 1, 6, 6), fill=(255, 255, 255, 235)); save('snowflake', im)
im, d = blank(8, 8); d.ellipse((1, 2, 6, 5), fill=(250, 170, 200, 255)); d.point((3, 3), fill=(255, 220, 235, 255)); save('petal', im)
im, d = blank(8, 8); d.polygon([(0, 4), (3, 1), (7, 3), (4, 6)], fill=(222, 130, 40, 255)); d.line((1, 4, 6, 3), fill=(150, 80, 30, 255)); save('falling_leaf', im)

# streets
asphalt = (62, 64, 72)
save('road', noise(asphalt, 7, 1))
im = noise(asphalt, 7, 2); d = ImageDraw.Draw(im); d.rectangle((7, 2, 8, 13), fill=(244, 206, 70, 255)); save('road_line', im)
im = noise(asphalt, 7, 3); d = ImageDraw.Draw(im)
for x in (1, 6, 11): d.rectangle((x, 0, x + 2, 15), fill=(232, 232, 228, 255))
save('road_zebra', im)
im = noise((176, 170, 160), 6, 4); d = ImageDraw.Draw(im)
for k in (0, 8): d.line((0, k, 15, k), fill=(138, 132, 124, 255)); d.line((k, 0, k, 15), fill=(138, 132, 124, 255))
save('footpath', im)
im = noise((58, 124, 52), 26, 5); save('hedge', im)
for colour, rgb in (('red', (232, 62, 58)), ('yellow', (250, 204, 60)), ('green', (70, 214, 110))):
    im = noise((40, 42, 50), 4, 6); d = ImageDraw.Draw(im)
    for i, (n, c) in enumerate((('red', (232, 62, 58)), ('yellow', (250, 204, 60)), ('green', (70, 214, 110)))):
        y = 1 + i * 5
        d.ellipse((5, y, 10, y + 4), fill=(c if n == colour else sh(c, -165)) + (255,))
    save('signal_' + colour, im)
save('pole', noise((96, 100, 112), 6, 7))
im, d = blank()
for x in (1, 5, 9, 13): d.rectangle((x, 0, x + 1, 15), fill=(130, 136, 150, 255))
for y in (1, 13): d.rectangle((0, y, 15, y + 1), fill=(108, 112, 126, 255))
save('bars', im)
im = noise((70, 74, 88), 4, 8); d = ImageDraw.Draw(im); d.rectangle((2, 2, 13, 7), fill=(120, 232, 180, 255)); d.rectangle((3, 10, 12, 13), fill=(200, 202, 210, 255))
for x in (4, 7, 10): d.point((x, 11), fill=(60, 60, 70, 255))
save('register', im)
im = noise((200, 56, 60), 5, 9); d = ImageDraw.Draw(im); d.rectangle((2, 1, 10, 12), fill=(150, 210, 230, 255))
for y in (3, 6, 9):
    for x in (3, 6, 9): d.rectangle((x, y, x + 1, y + 1), fill=random.Random(x * y).choice([(240, 190, 60, 255), (90, 170, 90, 255), (220, 90, 140, 255)]))
d.rectangle((12, 3, 14, 7), fill=(40, 40, 48, 255)); save('vending', im)
im = noise((228, 90, 50), 5, 10); d = ImageDraw.Draw(im); d.rectangle((3, 2, 12, 7), fill=(230, 236, 240, 255)); d.line((5, 5, 10, 5), fill=(40, 40, 48, 255)); d.line((14, 6, 14, 13), fill=(30, 30, 36, 255), width=2); save('fuel', im)
im = noise((40, 42, 48), 5, 11); d = ImageDraw.Draw(im)
for y in range(1, 16, 3): d.line((3, y, 12, y), fill=(78, 82, 92, 255))
save('belt', im)
im = noise((242, 242, 238), 3, 12); d = ImageDraw.Draw(im); d.rectangle((6, 2, 9, 13), fill=(214, 50, 56, 255)); d.rectangle((2, 6, 13, 9), fill=(214, 50, 56, 255)); save('medical', im)
for i, (n, h) in enumerate((('red', (176, 62, 52)), ('blue', (60, 90, 168)), ('green', (70, 128, 76)), ('grey', (104, 108, 118)),
        ('orange', (212, 116, 52)), ('purple', (120, 72, 150)))):
    im = noise(h, 6, 20 + i); d = ImageDraw.Draw(im)
    for y in (0, 5, 10, 15):
        d.line((0, y, 15, y), fill=sh(h, -50) + (255,))
        for x in range((y // 5 % 2) * 2, 16, 4): d.line((x, y, x, y + 4), fill=sh(h, -30) + (255,))
    save('roof_' + n, im)
print('ok')

# our own quiet versions of two of the engine's touch icons, so they do not cover the pedals
for name, marks in (('jump_btn', ((12, 30),)), ('aux1_btn', ((10, 24), (24, 38)))):
    im, d = blank(128, 128)
    for top, bottom in marks:
        d.line((44, bottom, 64, top), fill=(255, 255, 255, 105), width=6)
        d.line((64, top, 84, bottom), fill=(255, 255, 255, 105), width=6)
    im.save(T + name + '.png')
