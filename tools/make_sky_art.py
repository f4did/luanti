# Lift, jetpack, touch arrows, storm, night sky and season textures and sounds (0.15).
import os, random, math, subprocess, wave
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
M = ROOT + '/games/afcraft/mods/afcraft/'
T = M + 'textures/'
def noise(base, var=8, seed=0, a=255):
    r = random.Random(seed); im = Image.new('RGBA', (16, 16))
    for y in range(16):
        for x in range(16):
            d = r.randint(-var, var); im.putpixel((x, y), tuple(max(0, min(255, v + d)) for v in base) + (a,))
    return im
def blank(w=16, h=16):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); return im, ImageDraw.Draw(im)
def save(n, im): im.save(T + n + '.png')

# lift floor: steel plate with an up and a down arrow
im = noise((150, 158, 176), 5, 1); d = ImageDraw.Draw(im); d.rectangle((0, 0, 15, 15), outline=(255, 195, 72, 255))
d.polygon([(8, 2), (4, 6), (12, 6)], fill=(60, 66, 90, 255)); d.polygon([(8, 13), (4, 9), (12, 9)], fill=(60, 66, 90, 255)); save('af_lift_top', im)
im = noise((110, 118, 140), 5, 2); d = ImageDraw.Draw(im); d.line((0, 3, 15, 3), fill=(255, 195, 72, 255)); d.line((0, 12, 15, 12), fill=(70, 76, 96, 255)); save('af_lift_side', im)

# the two touch buttons, like a lift panel: thin red arrows, see-through, no background
for name, up in (('jump_btn', True), ('down', False)):
    im, d = blank(128, 128)
    pts = [(30, 84), (64, 40), (98, 84)] if up else [(30, 44), (64, 88), (98, 44)]
    d.line(pts, fill=(235, 60, 60, 150), width=9, joint='curve')
    im.save(T + name + '.png')

# jetpack flame
im, d = blank(8, 8); d.ellipse((1, 1, 6, 6), fill=(255, 150, 50, 210)); d.ellipse((3, 3, 4, 4), fill=(255, 245, 180, 255)); save('af_flame', im)

# lightning bolt
im, d = blank(128, 256); r = random.Random(7); x = 64; pts = [(x, 0)]
for y in range(24, 257, 24): x = max(20, min(108, x + r.randint(-26, 26))); pts.append((x, y))
d.line(pts, fill=(190, 200, 255, 120), width=9); d.line(pts, fill=(255, 255, 255, 255), width=3)
for i in (3, 6):
    px, py = pts[i]; d.line([(px, py), (px - 22, py + 26), (px - 26, py + 52)], fill=(220, 225, 255, 200), width=2)
save('af_bolt', im)

# aurora curtain and shooting star
im, d = blank(64, 64); r = random.Random(3)
for x in range(64):
    top = 8 + int(8 * math.sin(x / 7.0)) + r.randint(0, 3)
    for y in range(top, 60):
        k = (y - top) / (60 - top); a = int(105 * math.sin(math.pi * min(1, k + .08)) * (0.6 + 0.4 * math.sin(x / 2.3)))
        im.putpixel((x, y), (int(70 + 120 * (1 - k)), 255 if k > .35 else 170, int(170 + 60 * (1 - k)), max(0, a)))
edge = Image.new('L', (64, 64), 255)
for x in range(64):
    for y in range(64): edge.putpixel((x, y), int(255 * min(1, min(x, 63 - x) / 14)))
im.putalpha(Image.composite(im.getchannel('A'), Image.new('L', (64, 64), 0), edge)); save('af_aurora', im)
im, d = blank(16, 64)
for y in range(64): d.line((7, y, 8, y), fill=(255, 240, 200, int(255 * (y / 63) ** 2)))
d.ellipse((5, 56, 10, 63), fill=(255, 255, 255, 255)); save('af_meteor', im)

# winter cover
save('af_season_snow', noise((238, 244, 252), 6, 4))
im = noise((168, 206, 240), 8, 5, 210); d = ImageDraw.Draw(im); d.line((2, 12, 7, 7), fill=(235, 246, 255, 230)); d.line((9, 6, 13, 2), fill=(235, 246, 255, 230)); save('af_season_ice', im)

# hanging vine with little lights, and crystal clusters
im, d = blank(); r = random.Random(9)
for x in (3, 8, 12):
    for y in range(0, 16):
        xx = x + (1 if (y // 3) % 2 else 0); im.putpixel((xx, y), (70, 140 + r.randint(-20, 20), 70, 255))
        if y % 3 == 1: im.putpixel((max(0, xx - 1), y), (90, 170, 80, 255))
for p in ((4, 5), (9, 11), (13, 3), (3, 13)):
    d.rectangle((p[0], p[1], p[0] + 1, p[1] + 1), fill=(255, 214, 110, 255))
save('af_glow_vine', im)
for n, c in (('purple', (190, 110, 240)), ('blue', (100, 180, 250))):
    im, d = blank()
    for x, h, w in ((3, 8, 2), (7, 14, 3), (12, 10, 2)):
        d.polygon([(x - w, 15), (x - w, 16 - h + 2), (x, 16 - h), (x + w, 16 - h + 2), (x + w, 15)], fill=c + (255,))
        d.line((x, 16 - h + 1, x, 14), fill=(236, 220, 255, 255))
    save('af_cluster_' + n, im)

# sounds
R = 44100
def t(s): return np.arange(int(R * s)) / R
def sound(name, x):
    fade = np.minimum(1, np.arange(len(x))[::-1] / 400)
    x = (x * fade / np.abs(x).max() * .6 * 32767).astype('<i2')
    w = wave.open('/tmp/af.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes(x.tobytes()); w.close()
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', '/tmp/af.wav', '-c:a', 'libvorbis', M + 'sounds/' + name + '.ogg'], check=True)
rng = np.random.default_rng(15)
def low(s, k): x = np.convolve(rng.standard_normal(int(R * s)), np.ones(k) / k, 'same'); return x
x = low(2.6, 220) * np.exp(-t(2.6) * 1.4) * (1 + .6 * np.sin(2 * np.pi * 5 * t(2.6)))
x[:int(R * .12)] += low(.12, 6) * .15
sound('af_thunder', x)
sound('af_lift', np.sin(2 * np.pi * 880 * t(.35)) * np.exp(-t(.35) * 9) + np.roll(np.sin(2 * np.pi * 1320 * t(.35)) * np.exp(-t(.35) * 9), int(R * .09)))
sound('af_jetpack', low(.5, 30) * np.sin(np.pi * t(.5) / .5))
print('ok')
