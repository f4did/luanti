#!/usr/bin/env python3
"""Icons and the jump pad top for the 0.22 toys. All drawn here, 16x16."""
import pathlib
from PIL import Image, ImageDraw
out = pathlib.Path(__file__).resolve().parents[1] / 'games/afcraft/mods/afcraft/textures'
def new(bg=(0, 0, 0, 0)):
    im = Image.new('RGBA', (16, 16), bg); return im, ImageDraw.Draw(im)

im, d = new((34, 38, 48, 255))
d.rectangle((0, 0, 15, 15), outline=(62, 230, 160, 255))
for y in (3, 8):
    d.line((3, y + 4, 7, y), fill=(62, 230, 160, 255), width=2); d.line((8, y, 12, y + 4), fill=(62, 230, 160, 255), width=2)
im.save(out / 'af_jump_pad.png')

im, d = new()
d.line((2, 14, 9, 7), fill=(120, 82, 50, 255), width=3)
d.line((9, 7, 12, 4), fill=(190, 198, 212, 255), width=2)
for p in ((9, 1, 13, 3), (13, 3, 14, 7), (7, 3, 10, 2)): d.line(p, fill=(70, 200, 255, 255), width=2)
im.save(out / 'af_grapple.png')

im, d = new()
d.pieslice((1, 1, 14, 13), 180, 360, fill=(255, 77, 109, 255))
d.pieslice((5, 1, 10, 13), 180, 360, fill=(255, 226, 120, 255))
for x in (1, 5, 10, 14): d.line((x, 7, 7 if x < 8 else 8, 13), fill=(225, 230, 240, 255))
d.rectangle((6, 12, 9, 15), fill=(90, 100, 130, 255))
im.save(out / 'af_parachute.png')

im, d = new()
d.line((3, 15, 8, 9), fill=(150, 110, 70, 255))
d.polygon([(6, 8), (10, 3), (13, 6), (9, 11)], fill=(230, 60, 60, 255))
d.polygon([(10, 3), (14, 1), (13, 6)], fill=(255, 210, 63, 255))
for p in ((2, 3), (4, 1), (15, 10), (13, 12), (1, 8)): d.point(p, fill=(255, 210, 63, 255))
im.save(out / 'af_firework.png')
