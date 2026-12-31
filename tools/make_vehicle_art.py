# Vehicle models (boxes coloured from one palette), rail textures, map icon and map colours.
import os, math
from PIL import Image, ImageDraw
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/'
T, M = ROOT + 'textures/', ROOT + 'models/'
COL = {'red': (196,48,44), 'blue': (44,92,188), 'yellow': (236,192,40), 'green': (66,140,60), 'white': (232,234,236),
       'black': (34,36,42), 'grey': (128,134,144), 'glass': (150,206,232,120), 'orange': (226,120,34), 'purple': (128,70,168),
       'brown': (132,92,54), 'lamp': (255,240,170), 'olive': (108,112,62), 'silver': (188,194,204), 'cyan': (40,170,180), 'pink': (222,100,156)}
NAMES = list(COL)
pal = Image.new('RGBA', (64, 64))
for i, n in enumerate(NAMES):
    ImageDraw.Draw(pal).rectangle(((i%4)*16, (i//4)*16, (i%4)*16+15, (i//4)*16+15), fill=(COL[n]+(255,))[:4])
pal.save(T + 'af_palette.png')

def model(name, boxes):  # boxes in blocks, front = +z; written in tenths of a block
    V, VT, F = [], [], []
    for x0, y0, z0, x1, y1, z1, col in boxes:
        x0, y0, z0, x1, y1, z1 = [v*10 for v in (x0, y0, z0, x1, y1, z1)]
        i = NAMES.index(col); u, v = (i%4)*.25+.06, 1-(i//4)*.25-.19
        faces = [[(x1,y0,z1),(x0,y0,z1),(x0,y1,z1),(x1,y1,z1)], [(x0,y0,z0),(x1,y0,z0),(x1,y1,z0),(x0,y1,z0)],
                 [(x1,y0,z0),(x1,y0,z1),(x1,y1,z1),(x1,y1,z0)], [(x0,y0,z1),(x0,y0,z0),(x0,y1,z0),(x0,y1,z1)],
                 [(x0,y1,z0),(x1,y1,z0),(x1,y1,z1),(x0,y1,z1)], [(x0,y0,z1),(x1,y0,z1),(x1,y0,z0),(x0,y0,z0)]]
        for pts in faces:
            n = len(V); V += pts; VT += [(u,v),(u+.12,v),(u+.12,v+.12),(u,v+.12)]; F.append(range(n+1, n+5))
    with open(M + 'af_' + name + '.obj', 'w') as f:
        for p in V: f.write('v %.3f %.3f %.3f\n' % p)
        for p in VT: f.write('vt %.3f %.3f\n' % p)
        for q in F: f.write('f ' + ' '.join('%d/%d' % (i, i) for i in q) + '\n')

def wheels(w, zs, r=.25):
    out = []
    for z in zs:
        for x in (-w, w):
            out += [(x-.12, 0, z-r, x+.12, 2*r, z+r, 'black'), (x-.13, r-.08, z-.08, x+.13, r+.08, z+.08, 'silver')]
    return out
def lights(w, z0, z1, y):
    return [(-w, y, z1, -w+.2, y+.14, z1+.03, 'lamp'), (w-.2, y, z1, w, y+.14, z1+.03, 'lamp'),
            (-w, y, z0-.03, -w+.2, y+.14, z0, 'red'), (w-.2, y, z0-.03, w, y+.14, z0, 'red')]

def car(name, body, roof, extra=()):
    model(name, [(-.7,.22,-1.2,.7,.72,1.2,body), (-.62,.72,-.7,.62,1.18,.35,'glass'), (-.66,1.18,-.74,.66,1.3,.4,roof),
                 (-.66,.72,-.74,-.58,1.2,-.64,body), (.58,.72,-.74,.66,1.2,-.64,body)] + wheels(.68, (-.75,.75)) + lights(.66,-1.2,1.2,.45) + list(extra))
car('sedan', 'blue', 'blue')
car('taxi', 'yellow', 'yellow', [(-.22,1.3,-.3,.22,1.5,0,'white')])
car('police_car', 'white', 'black', [(-.4,1.3,-.3,0,1.45,-.05,'red'), (0,1.3,-.3,.4,1.45,-.05,'blue'), (-.71,.4,-.6,.71,.56,.6,'blue')])
model('sports_car', [(-.75,.2,-1.25,.75,.56,1.3,'red'), (-.6,.56,-.6,.6,.92,.25,'glass'), (-.62,.92,-.5,.62,1.0,.1,'black'),
    (-.7,.7,-1.25,.7,.78,-1.0,'black'), (-.6,.56,-1.2,-.5,.7,-1.05,'black'), (.5,.56,-1.2,.6,.7,-1.05,'black'), (-.12,.561,.3,.12,.57,1.3,'white')]
    + wheels(.74, (-.82,.85), .24) + lights(.72,-1.25,1.3,.34))
model('jeep', [(-.72,.4,-1.15,.72,.95,1.15,'olive'), (-.68,.95,.25,.68,1.4,.35,'glass'), (-.68,.95,-1.1,-.6,1.5,-1.0,'black'),
    (.6,.95,-1.1,.68,1.5,-1.0,'black'), (-.68,1.45,-1.1,.68,1.53,-.2,'brown'), (-.25,.6,-1.35,.25,1.1,-1.15,'black')]
    + wheels(.74, (-.75,.75), .34) + lights(.68,-1.15,1.15,.7))
model('truck', [(-.75,.45,-1.7,.75,.65,1.6,'black'), (-.75,.65,.5,.75,1.7,1.6,'orange'), (-.7,1.15,1.45,.7,1.55,1.63,'glass'),
    (-.76,.65,-1.7,-.66,1.25,.4,'brown'), (.66,.65,-1.7,.76,1.25,.4,'brown'), (-.66,.65,-1.7,.66,1.25,-1.6,'brown'), (-.66,.65,-1.6,.66,.75,.4,'brown')]
    + wheels(.76, (-1.2,-.5,1.05), .32) + lights(.72,-1.7,1.6,.75))
model('fire_truck', [(-.78,.4,-1.8,.78,1.3,1.0,'red'), (-.78,.4,1.0,.78,1.75,1.8,'red'), (-.72,1.15,1.65,.72,1.6,1.83,'glass'),
    (-.45,1.3,-1.7,-.35,1.55,.9,'silver'), (.35,1.3,-1.7,.45,1.55,.9,'silver')] + [(-.4,1.45,z,.4,1.52,z+.08,'silver') for z in (-1.5,-1.0,-.5,0,.5)]
    + [(-.3,1.75,1.2,.3,1.9,1.5,'blue'), (-.79,.7,-1.7,.79,.85,.9,'white')] + wheels(.78, (-1.25,-.55,1.2), .32) + lights(.72,-1.8,1.8,.55))
model('bus', [(-.8,.4,-2.2,.8,.95,2.2,'cyan'), (-.78,.95,-2.18,.78,1.55,2.18,'glass'), (-.8,1.55,-2.2,.8,1.95,2.2,'white')]
    + [(x-.04,.95,z-.05,x+.04,1.55,z+.05,'cyan') for x in (-.77,.77) for z in (-2.1,-1.2,-.3,.6,1.5,2.1)]
    + wheels(.8, (-1.5,1.5), .32) + lights(.76,-2.2,2.2,.55))
model('kart', [(-.45,.15,-.7,.45,.3,.75,'purple'), (-.25,.3,-.6,.25,.75,-.4,'black'), (-.04,.3,.25,.04,.6,.32,'silver'), (-.18,.56,.2,.18,.64,.3,'black')]
    + wheels(.55, (-.5,.55), .18))
model('boat', [(-.65,0,-1.1,.65,.18,1.0,'brown'), (-.8,.18,-1.1,-.65,.55,1.0,'brown'), (.65,.18,-1.1,.8,.55,1.0,'brown'), (-.65,.18,-1.25,.65,.55,-1.1,'brown'),
    (-.55,.1,1.0,.55,.55,1.25,'white'), (-.25,.15,1.25,.25,.55,1.55,'white'), (-.65,.18,-.6,.65,.28,-.35,'white')])
model('helicopter', [(-.7,.35,-.7,.7,1.5,.9,'green'), (-.6,.75,.9,.6,1.35,1.15,'glass'), (-.18,.85,-2.4,.18,1.15,-.7,'green'), (-.06,1.0,-2.55,.06,1.7,-2.25,'white'),
    (-.1,1.5,0,.1,1.8,.2,'grey'), (-2.2,1.8,0,2.2,1.86,.2,'black'), (-.1,1.8,-2.1,.1,1.86,2.3,'black'),
    (-.75,0,-.7,-.6,.1,1.0,'grey'), (.6,0,-.7,.75,.1,1.0,'grey'), (-.7,.1,-.4,-.62,.4,-.3,'grey'), (.62,.1,-.4,.7,.4,-.3,'grey'),
    (-.7,.1,.5,-.62,.4,.6,'grey'), (.62,.1,.5,.7,.4,.6,'grey')])
model('locomotive', [(-.5,.2,-.9,.5,.4,.9,'black'), (-.4,.4,-.1,.4,1.05,.85,'red'), (-.48,.4,-.9,.48,1.0,-.1,'red'),
    (-.48,1.0,-.9,-.4,1.55,-.82,'red'), (.4,1.0,-.9,.48,1.55,-.82,'red'), (-.48,1.0,-.18,-.4,1.55,-.1,'red'), (.4,1.0,-.18,.48,1.55,-.1,'red'),
    (-.52,1.55,-.95,.52,1.68,-.05,'black'), (-.12,1.05,.5,.12,1.5,.72,'black'), (-.16,.6,.85,.16,.85,.92,'lamp')] + wheels(.46, (-.55,0,.55), .2))
model('wagon', [(-.5,.2,-.72,.5,.45,.72,'brown'), (-.5,.45,-.72,-.42,.95,.72,'blue'), (.42,.45,-.72,.5,.95,.72,'blue'),
    (-.42,.45,-.72,.42,.95,-.64,'blue'), (-.42,.45,.64,.42,.95,.72,'blue')] + wheels(.46, (-.45,.45), .2))

# rails: straight, curve, junction, crossing
def rail(name, arms, curve=False):
    im = Image.new('RGBA', (16,16), (0,0,0,0)); d = ImageDraw.Draw(im)
    tie, steel = (112,82,52,255), (196,200,210,255)
    if curve:  # joins the south and east edges
        for k in (10, 40, 70):
            a = math.radians(180 + k); d.line((15+4*math.cos(a), 15+4*math.sin(a), 15+14*math.cos(a), 15+14*math.sin(a)), fill=tie, width=2)
        for r in (5, 11): d.arc((15-r, 15-r, 15+r, 15+r), 180, 270, fill=steel, width=2)
    else:
        if 'ns' in arms or arms == 'n':
            for y in (1,5,9,13): d.rectangle((2,y,13,y+1), fill=tie)
            for x in (4,10): d.rectangle((x,0,x+1,15), fill=steel)
        if 'e' in arms:
            for x in (9,13): d.rectangle((x,2,x+1,13), fill=tie)
            for y in (4,10): d.rectangle((5 if 'w' not in arms else 0,y,15,y+1), fill=steel)
        if 'w' in arms:
            for x in (1,5): d.rectangle((x,2,x+1,13), fill=tie)
            for y in (4,10): d.rectangle((0,y,10,y+1), fill=steel)
    im.save(T + 'af_' + name + '.png')
rail('rail', 'ns'); rail('rail_curve', '', True); rail('rail_t', 'nse'); rail('rail_x', 'nsew')

im = Image.new('RGBA', (16,16), (0,0,0,0)); d = ImageDraw.Draw(im)
d.polygon([(1,3),(5,1),(10,3),(14,1),(14,12),(10,14),(5,12),(1,14)], fill=(214,196,150,255), outline=(70,52,30,255))
d.line((5,2,5,12), fill=(70,52,30,255)); d.line((10,3,10,13), fill=(70,52,30,255)); d.ellipse((7,5,9,7), fill=(200,50,44,255))
im.save(T + 'af_map.png')

# one colour per block for the map, averaged from its own texture
import glob
with open(ROOT + 'map_colors.lua', 'w') as f:
    f.write('-- generated by tools/make_vehicle_art.py\nreturn {\n')
    for p in sorted(glob.glob(T + 'af_*.png')):
        px = [c for c in Image.open(p).convert('RGBA').getdata() if c[3] > 60]
        if px: f.write('\t[%r] = {%d, %d, %d},\n' % (os.path.basename(p), *[sum(c[i] for c in px)//len(px) for i in range(3)]))
    f.write('}\n')

# inventory icons: a small side view of each vehicle
def icon(name, body, kind='car'):
    im = Image.new('RGBA', (16,16), (0,0,0,0)); d = ImageDraw.Draw(im)
    c, k, g = COL[body]+(255,), COL['black']+(255,), COL['glass'][:3]+(255,)
    def wheel(x, y=12): d.ellipse((x-2, y-2, x+2, y+2), fill=k); d.point((x,y), fill=COL['silver']+(255,))
    if kind == 'boat':
        d.polygon([(1,8),(15,8),(12,13),(3,13)], fill=c); d.line((8,2,8,8), fill=k); d.polygon([(9,2),(13,7),(9,7)], fill=COL['white']+(255,))
    elif kind == 'heli':
        d.line((1,3,15,3), fill=k); d.line((9,3,9,6), fill=k); d.ellipse((6,5,14,12), fill=c); d.rectangle((11,6,13,9), fill=g)
        d.line((1,8,7,8), fill=c, width=2); d.line((1,6,1,10), fill=c); d.line((6,14,14,14), fill=k)
    elif kind == 'long':
        d.rectangle((1,4,14,11), fill=c)
        for x in (2,6,10): d.rectangle((x,5,x+2,7), fill=g)
        wheel(4); wheel(12)
    elif kind == 'truck':
        d.rectangle((1,5,8,11), fill=COL['brown']+(255,)); d.rectangle((9,3,14,11), fill=c); d.rectangle((11,4,13,6), fill=g); wheel(4); wheel(12)
    elif kind == 'train':
        d.rectangle((2,6,10,11), fill=c); d.rectangle((9,2,14,11), fill=c); d.rectangle((10,3,13,6), fill=g); d.rectangle((3,3,4,6), fill=k)
        wheel(4); wheel(8); wheel(12)
    else:
        d.rectangle((1,8,14,11), fill=c); d.polygon([(4,8),(6,4),(11,4),(13,8)], fill=c); d.polygon([(6,7),(7,5),(10,5),(11,7)], fill=g); wheel(4); wheel(12)
    im.save(T + 'af_icon_' + name + '.png')
for n, col, kd in (('sedan','blue','car'), ('sports_car','red','car'), ('taxi','yellow','car'), ('police_car','white','car'), ('jeep','olive','car'),
                   ('truck','orange','truck'), ('fire_truck','red','truck'), ('bus','cyan','long'), ('kart','purple','car'), ('boat','brown','boat'),
                   ('helicopter','green','heli'), ('train','red','train')):
    icon(n, col, kd)
