# All the people: players and townsfolk, with rounder faces and clearly different bodies.
# Run after make_art.py and make_special_art.py, then make_anim.py.
import os, random
from PIL import Image, ImageDraw
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/'
TILES = ['face', 'hair', 'skin', 'shirt', 'front', 'legs', 'shoes', 'hat', 'skirt', 'side']

def speck(c, seed, var=4):
    r = random.Random(seed); im = Image.new('RGBA', (16, 16))
    for y in range(16):
        for x in range(16):
            d = r.randint(-var, var)
            im.putpixel((x, y), tuple(max(0, min(255, v + d)) for v in c) + (255,))
    return im
def sh(c, k): return tuple(max(0, min(255, int(v * k))) for v in c)

def skin_image(female, p):
    skin, hair = p.get('skin', (242, 196, 160)), p['hair']
    tiles = {'skin': speck(skin, 1), 'hair': speck(hair, 2, 8), 'shirt': speck(p['shirt'], 3), 'legs': speck(p['legs'], 5),
             'shoes': speck(p.get('shoes', (60, 44, 40)), 6), 'hat': speck(p.get('hat', hair), 7), 'skirt': speck(p.get('skirt', p['shirt']), 8)}
    face = speck(skin, 9); d = ImageDraw.Draw(face)
    d.rectangle((0, 0, 15, 2), fill=hair + (255,))
    for x in (0, 1, 2, 6, 7, 13, 14, 15): d.point((x, 3), fill=hair + (255,))
    d.rectangle((0, 3, 0, 9 if female else 5), fill=hair + (255,)); d.rectangle((15, 3, 15, 9 if female else 5), fill=hair + (255,))
    for x in (3, 10):  # big shiny eyes
        d.rectangle((x, 7, x + 2, 10), fill=(44, 34, 52, 255)); d.point((x, 7), fill=(255, 255, 255, 255))
        d.point((x + 1, 8), fill=(255, 255, 255, 255)); d.line((x, 10, x + 2, 10), fill=p.get('eye', (96, 80, 150)) + (255,))
        if female: d.line((x - 1, 6, x + 2, 6), fill=(70, 40, 50, 255)); d.point((x - 1 if x == 3 else x + 3, 7), fill=(70, 40, 50, 255))
        else: d.line((x, 5, x + 2, 5), fill=sh(hair, 0.9) + (255,))
    for x in (1, 12): d.rectangle((x, 11, x + 2, 11), fill=(244, 138, 140, 255))
    mouth = (214, 66, 104, 255) if female else (156, 82, 66, 255)
    d.line((6, 12, 9, 12), fill=mouth); d.point((5, 11), fill=mouth); d.point((10, 11), fill=mouth)
    if p.get('glasses'):
        for x in (2, 9): d.rectangle((x, 6, x + 4, 11), outline=(50, 50, 60, 255))
        d.line((7, 8, 8, 8), fill=(50, 50, 60, 255))
    if p.get('moustache'): d.rectangle((4, 11, 11, 11), fill=sh(hair, 0.8) + (255,))
    tiles['face'] = face
    side = speck(skin, 10); d = ImageDraw.Draw(side)
    d.rectangle((0, 0, 15, 5), fill=hair + (255,)); d.rectangle((0 if female else 9, 6, 15, 15 if female else 8), fill=hair + (255,))
    tiles['side'] = side
    front = speck(p['shirt'], 11); d = ImageDraw.Draw(front)
    d.polygon([(5, 0), (10, 0), (8, 3), (7, 3)], fill=skin + (255,))
    mark = p.get('mark')
    if mark == 'tie': d.polygon([(7, 3), (8, 3), (9, 11), (7, 13), (6, 11)], fill=(190, 40, 60, 255))
    elif mark == 'badge': d.polygon([(10, 4), (13, 4), (13, 7), (11, 9), (10, 7)], fill=(255, 214, 70, 255)); d.line((0, 13, 15, 13), fill=(30, 30, 40, 255), width=2); d.rectangle((7, 12, 8, 14), fill=(255, 214, 70, 255))
    elif mark == 'cross': d.rectangle((10, 4, 11, 9), fill=(220, 40, 50, 255)); d.rectangle((8, 6, 13, 7), fill=(220, 40, 50, 255))
    elif mark == 'apron': d.rectangle((3, 5, 12, 15), fill=(248, 246, 240, 255)); d.line((3, 5, 5, 0), fill=(248, 246, 240, 255)); d.line((12, 5, 10, 0), fill=(248, 246, 240, 255)); d.rectangle((6, 9, 9, 11), outline=(190, 186, 176, 255))
    elif mark == 'stripes': d.rectangle((0, 8, 15, 9), fill=(255, 226, 90, 255)); d.rectangle((0, 12, 15, 13), fill=(255, 226, 90, 255))
    elif mark == 'zip': d.line((7, 3, 7, 15), fill=sh(p['shirt'], 0.6) + (255,), width=2)
    elif female: d.line((4, 2, 7, 5), fill=(255, 255, 255, 255)); d.line((11, 2, 8, 5), fill=(255, 255, 255, 255)); d.point([(8, 8), (8, 11)], fill=(255, 255, 255, 255))
    else: d.line((8, 3, 8, 15), fill=sh(p['shirt'], 0.72) + (255,)); d.point([(9, 6), (9, 10)], fill=(255, 255, 255, 255)); d.rectangle((2, 6, 5, 8), outline=sh(p['shirt'], 0.72) + (255,))
    tiles['front'] = front
    atlas = Image.new('RGBA', (64, 64), (0, 0, 0, 0))
    for i, n in enumerate(TILES): atlas.paste(tiles[n], ((i % 4) * 16, (i // 4) * 16))
    return atlas

def boxes(female, p):
    B = []  # (x0, y0, z0, x1, y1, z1, tile for all faces, {face: tile})
    def box(x0, y0, z0, x1, y1, z1, t, faces=None): B.append((x0, y0, z0, x1, y1, z1, t, faces or {}))
    # head
    box(-.26, 1.30, -.22, .26, 1.80, .23, 'hair', {'+z': 'face', '+x': 'side', '-x': 'side', '-y': 'skin'})
    w = .235 if female else .25
    box(-w, .68, -.14, w, 1.30, .14, 'shirt', {'+z': 'front'})
    for s in (-1, 1):  # legs, then shoes
        x0, x1 = sorted((s * .03, s * (.18 if female else .21)))
        box(x0, 0, -.10, x1, .68, .10, 'skin' if female and p.get('skirt') else 'legs')
        box(x0 - .006, 0, -.105, x1 + .006, .11, .14, 'shoes')
        a0, a1 = sorted((s * .25, s * (.34 if female else .40)))
        box(a0, .80, -.085, a1, 1.29, .085, 'shirt')
        box(a0 + .005, .68, -.08, a1 - .005, .80, .08, 'skin')
    if female:
        if p.get('skirt'):
            box(-.245, .60, -.16, .245, .82, .16, 'skirt'); box(-.30, .40, -.19, .30, .62, .19, 'skirt')
        box(-.28, .98, -.27, .28, 1.78, -.19, 'hair')                       # long hair behind
        for x0, x1 in ((-.29, -.235), (.235, .29)): box(x0 if x0 < 0 else .22, 1.10, -.19, x1 if x1 > .25 else -.22, 1.66, .06, 'hair')
        if not p.get('cap'):
            box(.10, 1.76, .02, .20, 1.87, .12, 'hat'); box(.22, 1.76, .02, .32, 1.87, .12, 'hat'); box(.18, 1.77, .04, .24, 1.83, .10, 'hat')  # bow
    else:
        box(-.27, 1.72, -.23, .27, 1.84, .24, 'hair'); box(-.08, 1.80, .14, .22, 1.89, .26, 'hair')  # fringe tuft
    cap = p.get('cap')
    if cap == 'peak':
        box(-.28, 1.74, -.24, .28, 1.90, .25, 'hat'); box(-.22, 1.74, .25, .22, 1.79, .38, 'hat')
    elif cap == 'crown':
        box(-.28, 1.78, -.24, .28, 1.90, .25, 'hat')
        for x in (-.26, -.05, .16):
            for z in (-.22, .13): box(x, 1.90, z, x + .10, 2.02, z + .10, 'hat')
    elif cap == 'chef':
        box(-.24, 1.80, -.2, .24, 1.96, .2, 'hat'); box(-.30, 1.96, -.24, .30, 2.12, .24, 'hat')
    elif cap == 'helmet':
        box(-.30, 1.70, -.26, .30, 1.92, .27, 'hat'); box(-.34, 1.68, -.30, .34, 1.74, .34, 'hat')
    elif cap == 'straw':
        box(-.42, 1.76, -.38, .42, 1.82, .40, 'hat'); box(-.25, 1.82, -.21, .25, 1.96, .22, 'hat')
    return B

def write(name, B):
    V, VT, F = [], [], []
    for x0, y0, z0, x1, y1, z1, tile, over in B:
        faces = {'+z': [(x1,y0,z1),(x0,y0,z1),(x0,y1,z1),(x1,y1,z1)], '-z': [(x0,y0,z0),(x1,y0,z0),(x1,y1,z0),(x0,y1,z0)],
                 '+x': [(x1,y0,z0),(x1,y0,z1),(x1,y1,z1),(x1,y1,z0)], '-x': [(x0,y0,z1),(x0,y0,z0),(x0,y1,z0),(x0,y1,z1)],
                 '+y': [(x0,y1,z0),(x1,y1,z0),(x1,y1,z1),(x0,y1,z1)], '-y': [(x0,y0,z1),(x1,y0,z1),(x1,y0,z0),(x0,y0,z0)]}
        for k, pts in faces.items():
            i = TILES.index(over.get(k, tile))
            u0, v0 = (i % 4) / 4 + .002, 1 - (i // 4 + 1) / 4 + .002
            uv = [(u0, v0), (u0 + .246, v0), (u0 + .246, v0 + .246), (u0, v0 + .246)]
            n = len(V); V += pts; VT += uv; F.append([n + 1, n + 2, n + 3, n + 4])
    with open(ROOT + 'models/af_' + name + '.obj', 'w') as f:
        for p in V: f.write('v %.3f %.3f %.3f\n' % p)
        for p in VT: f.write('vt %.4f %.4f\n' % p)
        for q in F: f.write('f ' + ' '.join('%d/%d' % (i, i) for i in q) + '\n')

def person(female, **p):
    return female, p
BROWN, BLACK, AUBURN, BLOND, GREY = (92, 58, 40), (40, 34, 46), (138, 66, 48), (214, 168, 84), (170, 168, 176)
WHITE = (236, 236, 240)
PEOPLE = {
    'pilot': person(False, hair=BROWN, shirt=(244, 246, 250), legs=(30, 40, 74), hat=(30, 40, 74), cap='peak', mark='tie', shoes=(20, 18, 24)),
    'air_hostess': person(True, hair=BLACK, shirt=(188, 36, 66), legs=(72, 30, 50), skirt=(150, 30, 60), hat=(188, 36, 66), cap='peak', mark='badge'),
    'steward': person(False, hair=BLACK, shirt=(188, 36, 66), legs=(40, 30, 40), mark='tie'),
    'ground_crew': person(False, hair=BROWN, shirt=(244, 196, 40), legs=(52, 60, 80), hat=(244, 128, 30), cap='helmet', mark='stripes'),
    'astronaut': person(False, hair=BLOND, shirt=WHITE, legs=(214, 216, 224), hat=WHITE, cap='helmet', mark='badge', shoes=(130, 132, 144)),
    'scientist': person(True, hair=AUBURN, shirt=(244, 246, 250), legs=(80, 90, 120), mark='zip', glasses=True),
    'engineer': person(False, hair=BLACK, shirt=(70, 130, 180), legs=(60, 66, 90), hat=(250, 210, 60), cap='helmet', mark='stripes'),
    'painter': person(True, hair=BLOND, shirt=(120, 190, 160), legs=(90, 80, 120), hat=(190, 60, 90), cap='peak', mark='apron'),
    'singer': person(True, hair=AUBURN, shirt=(230, 70, 160), legs=(60, 40, 80), skirt=(120, 60, 170)),
    'gardener': person(False, hair=GREY, shirt=(104, 150, 70), legs=(110, 86, 60), hat=(232, 196, 100), cap='straw', mark='apron'),
    'grandma': person(True, hair=GREY, shirt=(150, 110, 170), legs=(96, 70, 110), skirt=(120, 84, 140), glasses=True),
    'grandpa': person(False, hair=GREY, shirt=(214, 196, 160), legs=(120, 104, 90), mark='zip', glasses=True, moustache=True),
    'boy': person(False, hair=BROWN, shirt=(236, 110, 60), legs=(60, 90, 160), hat=(60, 140, 220), cap='peak', mark='zip'),
    'girl': person(True, hair=BROWN, shirt=(250, 150, 190), legs=(120, 90, 150), skirt=(240, 100, 150), hat=(255, 220, 90)),
    'clown': person(False, hair=(230, 70, 40), shirt=(250, 210, 60), legs=(70, 170, 120), hat=(90, 80, 200), cap='chef', mark='stripes', shoes=(220, 40, 40)),
    'ninja': person(False, hair=BLACK, shirt=(34, 34, 46), legs=(26, 26, 36), hat=(34, 34, 46), cap='helmet', mark='stripes', shoes=(20, 20, 28)),
    'guard': person(False, hair=BLACK, shirt=(150, 156, 172), legs=(96, 40, 52), hat=(178, 184, 200), cap='helmet', mark='stripes', shoes=(40, 34, 40)),
    'king': person(False, hair=GREY, shirt=(176, 34, 62), legs=(72, 30, 86), hat=(255, 204, 52), cap='crown', mark='badge', moustache=True, shoes=(120, 80, 30)),
    'queen': person(True, hair=AUBURN, shirt=(120, 52, 160), legs=(110, 40, 120), skirt=(168, 44, 110), hat=(255, 208, 60), cap='crown'),
    'butler': person(False, hair=BROWN, shirt=(40, 40, 50), legs=(34, 34, 42), mark='tie', shoes=(20, 18, 20)),
    'farmer': person(False, hair=BROWN, shirt=(96, 160, 70), legs=(70, 96, 140), hat=(232, 196, 100), cap='straw'),
    'mason': person(False, hair=BLACK, shirt=(132, 134, 148), legs=(78, 70, 66), hat=(238, 160, 40), cap='helmet', moustache=True),
    'trader': person(True, hair=AUBURN, shirt=(140, 84, 180), legs=(70, 60, 90), skirt=(104, 60, 140), hat=(255, 200, 70)),
    'doctor': person(True, hair=BLACK, shirt=(244, 246, 250), legs=(70, 110, 150), mark='cross', glasses=True, hat=(90, 200, 220)),
    'officer': person(False, hair=BLACK, shirt=(58, 66, 92), legs=(44, 48, 66), mark='tie', glasses=True, shoes=(30, 24, 24)),
    'police': person(False, hair=BROWN, shirt=(176, 146, 92), legs=(160, 132, 82), hat=(140, 112, 66), cap='peak', mark='badge', moustache=True, shoes=(34, 26, 24)),
    'policewoman': person(True, hair=BLACK, shirt=(176, 146, 92), legs=(160, 132, 82), hat=(140, 112, 66), cap='peak', mark='badge'),
    'firefighter': person(False, hair=BLOND, shirt=(206, 58, 46), legs=(70, 62, 66), hat=(226, 62, 44), cap='helmet', mark='stripes'),
    'nurse': person(True, hair=BROWN, shirt=(140, 214, 222), legs=(240, 244, 248), skirt=(116, 190, 204), hat=(250, 250, 252), mark='cross'),
    'teacher': person(True, hair=BROWN, shirt=(240, 172, 92), legs=(96, 70, 90), skirt=(150, 80, 96), hat=(230, 90, 120), glasses=True),
    'chef': person(False, hair=BLACK, shirt=(244, 244, 240), legs=(60, 60, 72), hat=(252, 252, 250), cap='chef', mark='apron', moustache=True),
    'shopkeeper': person(True, hair=BLOND, shirt=(80, 176, 150), legs=(72, 80, 104), mark='apron', hat=(255, 130, 150)),
    'librarian': person(False, hair=GREY, shirt=(120, 92, 150), legs=(80, 68, 70), mark='tie', glasses=True),
    'banker': person(False, hair=BLACK, shirt=(46, 52, 70), legs=(40, 44, 58), mark='tie', shoes=(24, 20, 20)),
    'petkeeper': person(True, hair=AUBURN, shirt=(250, 190, 80), legs=(84, 120, 170), mark='apron', hat=(120, 200, 110)),
    'worker': person(False, hair=BLACK, shirt=(244, 128, 30), legs=(52, 72, 116), hat=(252, 206, 40), cap='helmet', mark='stripes', moustache=True),
    'man': person(False, hair=BROWN, shirt=(70, 130, 200), legs=(58, 64, 90), mark='zip'),
    'woman': person(True, hair=BLACK, shirt=(236, 100, 140), legs=(90, 70, 110), skirt=(130, 90, 180), hat=(255, 220, 90)),
}

for job, (female, p) in PEOPLE.items():
    write('villager_' + job, boxes(female, p))
    skin_image(female, p).save(ROOT + 'textures/af_mob_villager_%s.png' % job)
PLAYERS = {
    'm': (False, dict(hair=(58, 44, 52), shirt=(58, 132, 214), legs=(56, 62, 92), mark='zip', shoes=(232, 232, 238)),
                 dict(shirt=(122, 82, 52))),
    'f': (True, dict(hair=(112, 62, 46), shirt=(236, 96, 142), legs=(96, 70, 120), skirt=(140, 92, 190), hat=(255, 214, 80), shoes=(196, 60, 100)),
                dict(shirt=(132, 66, 60))),
}
for g, (female, p, coat) in PLAYERS.items():
    write('player_' + g, boxes(female, p))
    skin_image(female, p).save(ROOT + 'textures/af_player_%s.png' % g)
    skin_image(female, dict(p, mark='zip', **coat)).save(ROOT + 'textures/af_player_%s_coat.png' % g)
