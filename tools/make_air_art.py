# Old village materials and the flight desk (0.19).
import os, random
from PIL import Image, ImageDraw
T = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/textures/'
r = random.Random(19)
def base(c, n=10):
    im = Image.new('RGBA', (16, 16), c + (255,))
    for x in range(16):
        for y in range(16):
            k = r.randint(-n, n); im.putpixel((x, y), tuple(max(0, min(255, v + k)) for v in c) + (255,))
    return im, ImageDraw.Draw(im)
im, d = base((206, 168, 80), 16)
for i in range(46):
    x, y = r.randrange(16), r.randrange(16); d.line((x, y, x + r.randint(-1, 1), y + 4), fill=r.choice(((232, 200, 110, 255), (164, 128, 56, 255))))
d.line((0, 7, 15, 7), fill=(130, 96, 40, 255)); d.line((0, 15, 15, 15), fill=(130, 96, 40, 255)); im.save(T + 'af_thatch.png')
im, d = base((172, 124, 82), 8)
for i in range(12):
    x, y = r.randrange(15), r.randrange(15); d.line((x, y, x + 2, y), fill=(204, 162, 104, 255))
im.save(T + 'af_mud_wall.png')
im, d = base((112, 76, 48), 6)
for x in (3, 8, 12): d.line((x, 0, x, 15), fill=(86, 56, 34, 255))
d.rectangle((0, 0, 15, 15), outline=(70, 44, 28, 255)); im.save(T + 'af_timber.png')
im, d = base((232, 222, 196), 5)
for i in range(8): d.point((r.randrange(16), r.randrange(16)), fill=(196, 184, 156, 255))
im.save(T + 'af_lime_plaster.png')
im, d = base((184, 88, 56), 8)
for row in range(4):
    y = row * 4
    for x in range(-2 if row % 2 else 0, 16, 4): d.arc((x, y - 2, x + 4, y + 3), 0, 180, fill=(120, 50, 34, 255))
im.save(T + 'af_clay_tile.png')
im = Image.new('RGBA', (32, 32), (36, 84, 170, 255)); d = ImageDraw.Draw(im)
d.rectangle((0, 0, 31, 31), outline=(20, 30, 70, 255), width=2)
d.polygon([(15, 4), (17, 4), (18, 12), (28, 18), (28, 21), (18, 18), (18, 24), (21, 27), (21, 29), (16, 27), (11, 29), (11, 27), (14, 24), (14, 18), (4, 21), (4, 18), (14, 12)], fill=(255, 255, 255, 255))
im.save(T + 'af_flight_desk.png')
im = Image.new('RGBA', (16, 16), (40, 42, 50, 255)); d = ImageDraw.Draw(im)
d.ellipse((3, 3, 12, 12), fill=(255, 196, 70, 255)); d.ellipse((5, 5, 10, 10), fill=(255, 246, 200, 255)); im.save(T + 'af_runway_light.png')
