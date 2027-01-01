# Corner map ring and arrows (0.17). Drawn once, so the game never has to redraw them.
import os, math
from PIL import Image, ImageDraw
T = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/textures/'
S, K = 64, 4
ring = Image.new('RGBA', (S * K, S * K), (0, 0, 0, 0)); d = ImageDraw.Draw(ring)
d.ellipse((0, 0, S * K - 1, S * K - 1), outline=(46, 40, 84, 255), width=2 * K)
d.ellipse((K, K, S * K - 1 - K, S * K - 1 - K), outline=(255, 255, 255, 255), width=2 * K)
d.ellipse((27 * K, 0, 37 * K, 10 * K), fill=(46, 40, 84, 255))
d.line([(30 * K, 8 * K), (30 * K, 3 * K), (34 * K, 8 * K), (34 * K, 3 * K)], fill=(255, 255, 255, 255), width=K)
ring.resize((S, S), Image.LANCZOS).save(T + 'af_map_ring.png')
for i in range(16):
    a = i * math.pi / 8
    im = Image.new('RGBA', (S * K, S * K), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    def pt(along, side):
        fx, fz = -math.sin(a), math.cos(a)
        x, z = fx * along + fz * side, fz * along - fx * side
        return ((32 + x) * K, (32 - z) * K)
    d.polygon([pt(7, 0), pt(-5, 5), pt(-2.5, 0), pt(-5, -5)], fill=(255, 82, 100, 255), outline=(255, 255, 255, 255), width=K)
    im.resize((S, S), Image.LANCZOS).save(T + 'af_map_arrow_%d.png' % i)
