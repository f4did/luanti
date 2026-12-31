# Sky Islands textures (0.16).
import os, random, math
from PIL import Image, ImageDraw
T = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/textures/'
r = random.Random(16)
im = Image.new('RGBA', (16, 16), (0, 0, 0, 0))
for y in range(16):
    for x in range(16):
        if r.random() < .86:
            c = r.choice([(240, 150, 190), (226, 120, 170), (250, 180, 212), (210, 100, 155)]); im.putpixel((x, y), c + (255,))
im.save(T + 'af_sky_leaves.png')
im = Image.new('RGBA', (16, 16))
for y in range(16):
    for x in range(16):
        d = math.hypot(x - 7.5, y - 7.5); a = math.atan2(y - 7.5, x - 7.5)
        if x in (0, 15) or y in (0, 15): c = (255, 195, 72)
        elif x in (1, 14) or y in (1, 14): c = (60, 66, 100)
        else:
            k = (math.sin(d * 1.5 - a * 2) + 1) / 2; c = (int(70 + 90 * k), int(120 + 120 * k), 255)
        im.putpixel((x, y), c + (255,))
im.save(T + 'af_sky_gate.png')
