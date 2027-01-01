# The app icon and menu emblem, cut from the artwork the owner supplied (art/logo_source.png).
import os
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = Image.open(ROOT + '/tools/art/logo_clean.png').convert('RGB')

def rounded(im, size, radius):
    im = im.resize((size, size), Image.LANCZOS).convert('RGBA')
    m = Image.new('L', (size * 4, size * 4), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size * 4 - 1, size * 4 - 1), radius * 4, fill=255)
    im.putalpha(m.resize((size, size), Image.LANCZOS))
    return im

icon = rounded(src, 512, 112)
ImageDraw.Draw(icon).rounded_rectangle((6, 6, 505, 505), 106, outline=(255, 196, 80, 255), width=10)
icon.save(ROOT + '/games/afcraft/menu/icon.png')
icon.resize((256, 256), Image.LANCZOS).save(ROOT + '/menu/afcraft/emblem.png')
