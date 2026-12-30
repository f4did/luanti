# People, creature variants and survival items.
import os, random
from PIL import Image, ImageDraw
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/'
T, M = ROOT + 'textures/', ROOT + 'models/'

def noise(c, seed):
    r = random.Random(seed); im = Image.new('RGBA', (16, 16))
    for y in range(16):
        for x in range(16):
            d = r.randint(-8, 8); im.putpixel((x, y), tuple(max(0, min(255, v + d)) for v in c) + (255,))
    return im

# atlas quadrants: body, face, head, legs
def atlas(name, body, head, leg, eye=(36, 30, 34), extra=None):
    im = Image.new('RGBA', (32, 32))
    for i, c in enumerate((body, head, head, leg)): im.paste(noise(c, 900 + i), ((i % 2) * 16, (i // 2) * 16))
    d = ImageDraw.Draw(im)
    for x in (19, 26): d.rectangle((x, 5, x + 2, 7), fill=eye + (255,))
    if extra: extra(d)
    im.save(T + 'af_' + name + '.png')

def model(name, boxes):
    V, VT, F = [], [], []
    Q = {'body': (0, 0), 'face': (1, 0), 'head': (0, 1), 'legs': (1, 1)}
    for x0, y0, z0, x1, y1, z1, tex, front in boxes:
        faces = {'+z': [(x1,y0,z1),(x0,y0,z1),(x0,y1,z1),(x1,y1,z1)], '-z': [(x0,y0,z0),(x1,y0,z0),(x1,y1,z0),(x0,y1,z0)],
                 '+x': [(x1,y0,z0),(x1,y0,z1),(x1,y1,z1),(x1,y1,z0)], '-x': [(x0,y0,z1),(x0,y0,z0),(x0,y1,z0),(x0,y1,z1)],
                 '+y': [(x0,y1,z0),(x1,y1,z0),(x1,y1,z1),(x0,y1,z1)], '-y': [(x0,y0,z1),(x1,y0,z1),(x1,y0,z0),(x0,y0,z0)]}
        for k, pts in faces.items():
            qx, qy = Q[front if (k == '+z' and front) else tex]; u, v = qx * .5 + .01, (1 - qy) * .5 + .01
            n = len(V); V += pts; VT += [(u, v), (u + .48, v), (u + .48, v + .48), (u, v + .48)]; F.append(range(n + 1, n + 5))
    with open(M + 'af_' + name + '.obj', 'w') as f:
        for p in V: f.write('v %.3f %.3f %.3f\n' % p)
        for p in VT: f.write('vt %.3f %.3f\n' % p)
        for q in F: f.write('f ' + ' '.join('%d/%d' % (i, i) for i in q) + '\n')

def person(hair_long):
    b = [(-.26, .66, -.15, .26, 1.32, .15, 'body', None), (-.22, 1.32, -.2, .22, 1.76, .2, 'head', 'face'),
         (-.2, 0, -.11, -.02, .68, .11, 'legs', None), (.02, 0, -.11, .2, .68, .11, 'legs', None),
         (-.39, .7, -.09, -.26, 1.3, .09, 'body', None), (.26, .7, -.09, .39, 1.3, .09, 'body', None),
         (-.23, 1.72, -.21, .23, 1.8, .21, 'legs', None)]
    if hair_long: b.append((-.24, 1.0, -.27, .24, 1.76, -.19, 'legs', None))
    return b

skin, hair = (214, 164, 128), (58, 40, 34)
def lips(c): return lambda d: d.line((21, 12, 26, 12), fill=c + (255,))
model('player_m', person(False)); model('player_f', person(True))
# the "legs" quadrant colours trousers and hair, so hair and clothes match
atlas('player_m', (52, 110, 168), skin, (50, 46, 58), extra=lips((130, 84, 70)))
atlas('player_f', (176, 66, 112), skin, (62, 40, 46), extra=lips((196, 70, 90)))
atlas('player_m_coat', (110, 74, 46), skin, (50, 46, 58), extra=lips((130, 84, 70)))
atlas('player_f_coat', (120, 62, 52), skin, (62, 40, 46), extra=lips((196, 70, 90)))
for name, body in (('mob_villager_doctor', (236, 238, 240)), ('mob_villager_officer', (168, 148, 98)), ('mob_thief', (38, 40, 46))):
    atlas(name, body, skin, hair, extra=lips((120, 70, 60)))
    model(name[4:], person(name == 'mob_villager_doctor'))
# red cross on the doctor, cap badge on the officer, mask on the thief
for name, box, colour in (('mob_villager_doctor', (6, 3, 9, 12), (200, 40, 40)), ('mob_villager_officer', (6, 2, 9, 4), (226, 186, 60)),
                          ('mob_thief', (17, 4, 30, 8), (20, 20, 24))):
    im = Image.open(T + 'af_' + name + '.png'); d = ImageDraw.Draw(im); d.rectangle(box, fill=colour + (255,))
    if 'doctor' in name: d.rectangle((3, 6, 12, 9), fill=colour + (255,))
    if 'thief' in name:
        for x in (19, 26): d.rectangle((x, 5, x + 1, 6), fill=(240, 240, 240, 255))
    im.save(T + 'af_' + name + '.png')

atlas('mob_zib', (90, 190, 110), (120, 220, 130), (60, 140, 90), (20, 20, 40))
model('zib', [(-.18, .28, -.13, .18, .72, .13, 'body', None), (-.3, .72, -.24, .3, 1.22, .24, 'head', 'face'),
              (-.14, 0, -.07, -.04, .3, .07, 'legs', None), (.04, 0, -.07, .14, .3, .07, 'legs', None),
              (-.22, 1.22, -.02, -.17, 1.45, .03, 'legs', None), (.17, 1.22, -.02, .22, 1.45, .03, 'legs', None)])
atlas('mob_watcher', (16, 14, 20), (20, 18, 26), (12, 10, 16), (255, 255, 255))
model('watcher', person(False))

def legs(dx, dz, w, h): return [(sx*dx-w, 0, sz*dz-w, sx*dx+w, h, sz*dz+w, 'legs', None) for sx in (-1, 1) for sz in (-1, 1)]
# male animals: horns on the woolly, a tall comb and tail on the clucker
model('woolly_m', [(-.33,.3,-.42,.33,.85,.32,'body',None), (-.2,.55,.3,.2,.98,.62,'head','face'),
                   (-.3,.86,.36,-.2,1.12,.46,'legs',None), (.2,.86,.36,.3,1.12,.46,'legs',None)] + legs(.2,.24,.09,.32))
model('clucker_m', [(-.18,.2,-.22,.18,.48,.16,'body',None), (-.12,.4,.1,.12,.68,.3,'head','face'), (-.1,0,-.04,-.05,.22,.02,'legs',None),
                    (.05,0,-.04,.1,.22,.02,'legs',None), (-.03,.68,.13,.03,.83,.27,'legs',None), (-.05,.36,-.36,.05,.7,-.22,'legs',None)])

def item(name, draw):
    im = Image.new('RGBA', (16, 16), (0, 0, 0, 0)); draw(ImageDraw.Draw(im)); im.save(T + 'af_' + name + '.png')
def flask(fill):
    def f(d):
        d.rectangle((6, 1, 9, 4), fill=(150, 110, 70, 255)); d.ellipse((3, 4, 12, 15), fill=(196, 214, 224, 255), outline=(30, 36, 48, 255))
        if fill: d.chord((4, 5, 11, 14), 0, 180, fill=(52, 130, 210, 255))
    return f
item('flask_empty', flask(False)); item('flask_full', flask(True))
item('coat', lambda d: (d.polygon([(4,2),(11,2),(15,7),(12,9),(12,14),(3,14),(3,9),(0,7)], fill=(110,74,46,255), outline=(30,20,14,255)),
                        d.line((7,3,7,13), fill=(226,206,170,255), width=2)))
item('sky_hook', lambda d: (d.line((2,14,10,6), fill=(96,70,44,255), width=2), d.arc((7,1,14,8), 180, 90, fill=(190,200,214,255), width=2)))
def drop(colour): return lambda d: d.polygon([(8,1),(13,9),(11,14),(5,14),(3,9)], fill=colour, outline=(20,30,50,255))
item('drop', drop((52,130,210,255))); item('drop_gone', drop((58,62,72,255)))
