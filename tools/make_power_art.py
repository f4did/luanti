# Textures for the electricity parts.
import os, random
from PIL import Image, ImageDraw
T = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/textures/'
def tile(name, base, draw, seed):
    r = random.Random(seed); im = Image.new('RGBA', (16, 16))
    for y in range(16):
        for x in range(16):
            d = r.randint(-7, 7); im.putpixel((x, y), tuple(max(0, min(255, c + d)) for c in base) + (255,))
    draw(ImageDraw.Draw(im)); im.save(T + 'af_' + name + '.png')
stone, dark = (132, 134, 142), (48, 50, 58)
tile('cable_off', (96, 62, 50), lambda d: None, 1)
tile('cable_on', (255, 196, 60), lambda d: None, 2)
for state, c in (('off', (110, 40, 40)), ('on', (90, 220, 100))):
    tile('lever_' + state, stone, lambda d: (d.rectangle((5, 4, 10, 11), fill=dark), d.rectangle((6, 2 if state == 'on' else 9, 9, 6 if state == 'on' else 13), fill=c)), 3)
    tile('button_' + state, stone, lambda d: d.ellipse((4, 4, 11, 11), fill=c, outline=dark), 4)
    tile('plate_' + state, stone, lambda d: d.rectangle((1, 1, 14, 14), outline=c, width=2), 5)
tile('power_lamp_off', (92, 82, 66), lambda d: (d.rectangle((0, 0, 15, 15), outline=dark), d.line((0, 0, 15, 15), fill=dark), d.line((15, 0, 0, 15), fill=dark)), 6)
tile('power_lamp_on', (255, 226, 140), lambda d: (d.rectangle((0, 0, 15, 15), outline=(150, 110, 40)), d.rectangle((5, 5, 10, 10), fill=(255, 250, 220))), 7)
tile('sun_sensor', (60, 90, 150), lambda d: (d.ellipse((4, 4, 11, 11), fill=(255, 214, 80)), d.rectangle((0, 0, 15, 15), outline=dark)), 8)
tile('launch_pad', (70, 74, 88), lambda d: (d.polygon([(8, 2), (13, 9), (3, 9)], fill=(255, 160, 40)), d.rectangle((6, 9, 9, 13), fill=(255, 160, 40))), 9)
tile('alarm', (176, 48, 44), lambda d: (d.ellipse((3, 3, 12, 12), outline=(255, 230, 200), width=2), d.point((8, 8), fill=(255, 230, 200))), 10)
