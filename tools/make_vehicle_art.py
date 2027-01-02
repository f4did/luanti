# Vehicle models (boxes coloured from one palette), rail textures, map icon and map colours.
import os, math
from PIL import Image, ImageDraw
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/'
T, M = ROOT + 'textures/', ROOT + 'models/'
COL = {'red': (196,48,44), 'blue': (44,92,188), 'yellow': (236,192,40), 'green': (66,140,60), 'white': (232,234,236),
       'black': (34,36,42), 'grey': (128,134,144), 'glass': (150,206,232,120), 'orange': (226,120,34), 'purple': (128,70,168),
       'brown': (132,92,54), 'lamp': (255,240,170), 'olive': (108,112,62), 'silver': (188,194,204), 'cyan': (40,170,180), 'pink': (222,100,156),
       'navy': (22,40,104), 'scarlet': (214,24,30), 'gold': (222,176,60)}
NAMES = list(COL)
pal = Image.new('RGBA', (64, 128))  # four across, eight down
for i, n in enumerate(NAMES):
    ImageDraw.Draw(pal).rectangle(((i%4)*16, (i//4)*16, (i%4)*16+15, (i//4)*16+15), fill=(COL[n]+(255,))[:4])
pal.save(T + 'af_palette.png')

def model(name, boxes):  # boxes in blocks, front = +z; written in tenths of a block
    V, VT, F = [], [], []
    for x0, y0, z0, x1, y1, z1, col in boxes:
        x0, y0, z0, x1, y1, z1 = [v*10 for v in (x0, y0, z0, x1, y1, z1)]
        i = NAMES.index(col); u, v = (i%4)*.25+.06, 1-(i//4)*.125-.095
        faces = [[(x1,y0,z1),(x0,y0,z1),(x0,y1,z1),(x1,y1,z1)], [(x0,y0,z0),(x1,y0,z0),(x1,y1,z0),(x0,y1,z0)],
                 [(x1,y0,z0),(x1,y0,z1),(x1,y1,z1),(x1,y1,z0)], [(x0,y0,z1),(x0,y0,z0),(x0,y1,z0),(x0,y1,z1)],
                 [(x0,y1,z0),(x1,y1,z0),(x1,y1,z1),(x0,y1,z1)], [(x0,y0,z1),(x1,y0,z1),(x1,y0,z0),(x0,y0,z0)]]
        for pts in faces:
            n = len(V); V += pts; VT += [(u,v),(u+.12,v),(u+.12,v+.06),(u,v+.06)]; F.append(range(n+1, n+5))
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

def seat(x, z, y=.28, col='brown'):
    return [(x-.2,y,z-.2,x+.2,y+.13,z+.18,col), (x-.2,y+.13,z-.28,x+.2,y+.68,z-.18,col), (x-.1,y+.68,z-.27,x+.1,y+.84,z-.2,col)]
def helm(x, y, z, r=.17):
    return [(x-r,y+r-.04,z,x+r,y+r,z+.05,'black'), (x-r,y-r,z,x+r,y-r+.04,z+.05,'black'), (x-r,y-r,z,x-r+.04,y+r,z+.05,'black'),
            (x+r-.04,y-r,z,x+r,y+r,z+.05,'black'), (x-.04,y-.04,z,x+.04,y+.04,z+.08,'silver'), (x-.02,y-.02,z,x+.02,y+.02,z+.3,'black')]
def cabin(hw, z0, z1, body, roof=None, rows=(-.55,), waist=.72, top=1.35, floor=.22, posts=2):
    b = [(-hw,floor,z0,hw,floor+.08,z1,'black'), (-hw,floor,z0,-hw+.08,waist,z1,body), (hw-.08,floor,z0,hw,waist,z1,body),
         (-hw,floor,z0,hw,waist,z0+.08,body), (-hw,floor,z1-.08,hw,waist,z1,body),
         (-hw+.06,waist-.08,z1-.28,hw-.06,waist+.12,z1-.06,'black'), (-.1,waist+.12,z1-.22,.1,waist+.19,z1-.12,'silver')]
    b += helm(0, waist+.13, z1-.36, .13)
    b += seat(0, rows[0], floor+.08)
    for z in rows[1:]:
        b += seat(-hw*.5, z, floor+.08) + seat(hw*.5, z, floor+.08)
    for x in (-hw, hw-.06):
        b += [(x,waist,z1-.06,x+.06,top,z1,body)]
        for i in range(posts):
            z = z0 + (z1-z0-.5) * i / max(1, posts-1)
            b.append((x,waist,z,x+.06,top,z+.07,body))
    if roof:
        b += [(-hw-.02,top,z0-.02,hw+.02,top+.1,z1+.02,roof), (-.12,top-.04,-.12,.12,top,.12,'lamp')]
    return b
def car(name, body, roof, extra=(), rows=(-.15,-.8), top=1.45):
    model(name, cabin(.68, -1.15, .75, body, roof, rows, top=top, posts=3)
          + [(-.7,.22,.75,.7,.72,1.2,body), (-.7,.22,-1.2,.7,.72,-1.15,body)] + wheels(.68, (-.75,.75)) + lights(.66,-1.2,1.2,.45) + list(extra))
car('sedan', 'blue', 'blue')
car('taxi', 'yellow', 'yellow', [(-.22,1.55,-.3,.22,1.75,0,'white')])
car('police_car', 'white', 'black', [(-.4,1.55,-.3,0,1.7,-.05,'red'), (0,1.55,-.3,.4,1.7,-.05,'blue'), (-.71,.4,-.6,.71,.56,.6,'blue')])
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
def bus(name, low, high, z=2.2, extra=()):
    rows = [z-1.0] + [z-1.9-.7*i for i in range(int((2*z-2.2)/.7))]
    model(name, cabin(.8, -z, z, low, high, rows, waist=.95, top=1.9, floor=.35, posts=6)
          + wheels(.8, (-z+.7,z-.7), .32) + lights(.76,-z,z,.55) + list(extra))
bus('bus', 'cyan', 'white')
bus('school_bus', 'yellow', 'yellow', 2.2, [(-.81,.62,-2.2,.81,.72,2.2,'black'), (-.3,2.0,2.0,.3,2.15,2.2,'red')])
bus('double_decker', 'red', 'red', 2.4, [(-.8,2.0,-2.4,.8,2.4,2.4,'red'), (-.79,2.4,-2.38,.79,2.95,2.38,'glass'), (-.82,2.95,-2.42,.82,3.08,2.42,'red')]
    + [(x-.04,2.4,z-.05,x+.04,2.95,z+.05,'red') for x in (-.79,.79) for z in (-2.35,-1.4,-.45,.5,1.45,2.35)])
model('kart', [(-.45,.15,-.7,.45,.3,.75,'purple'), (-.25,.3,-.6,.25,.75,-.4,'black'), (-.04,.3,.25,.04,.6,.32,'silver'), (-.18,.56,.2,.18,.64,.3,'black')]
    + wheels(.55, (-.5,.55), .18))
model('boat', [(-.65,0,-1.1,.65,.18,1.0,'brown'), (-.8,.18,-1.1,-.65,.55,1.0,'brown'), (.65,.18,-1.1,.8,.55,1.0,'brown'), (-.65,.18,-1.25,.65,.55,-1.1,'brown'),
    (-.55,.1,1.0,.55,.55,1.25,'white'), (-.25,.15,1.25,.25,.55,1.55,'white'), (-.65,.18,-.6,.65,.28,-.35,'white')])
model('helicopter', [(-.7,.35,-.7,.7,.5,.9,'green'), (-.7,.5,-.7,.7,1.8,-.55,'green'), (-.7,.5,-.55,-.62,.8,.9,'green'), (.62,.5,-.55,.7,.8,.9,'green'),
    (-.62,.5,.8,.62,.75,1.15,'green'), (-.7,.8,.82,-.62,1.8,.9,'silver'), (.62,.8,.82,.7,1.8,.9,'silver'), (-.72,1.8,-.72,.72,1.92,.92,'green'), (-.18,.85,-2.4,.18,1.15,-.7,'green'), (-.06,1.0,-2.55,.06,1.7,-2.25,'white'),
    (-.1,1.92,0,.1,2.15,.2,'grey'), (-2.2,2.15,0,2.2,2.21,.2,'black'), (-.1,2.15,-2.1,.1,2.21,2.3,'black'),
    (-.75,0,-.7,-.6,.1,1.0,'grey'), (.6,0,-.7,.75,.1,1.0,'grey'), (-.7,.1,-.4,-.62,.4,-.3,'grey'), (.62,.1,-.4,.7,.4,-.3,'grey'),
    (-.7,.1,.5,-.62,.4,.6,'grey'), (.62,.1,.5,.7,.4,.6,'grey')])
model('locomotive', [(-.5,.2,-.9,.5,.4,.9,'black'), (-.4,.4,-.1,.4,1.05,.85,'red'), (-.48,.4,-.9,.48,1.0,-.1,'red'),
    (-.48,1.0,-.9,-.4,1.55,-.82,'red'), (.4,1.0,-.9,.48,1.55,-.82,'red'), (-.48,1.0,-.18,-.4,1.55,-.1,'red'), (.4,1.0,-.18,.48,1.55,-.1,'red'),
    (-.52,1.55,-.95,.52,1.68,-.05,'black'), (-.12,1.05,.5,.12,1.5,.72,'black'), (-.16,.6,.85,.16,.85,.92,'lamp')] + wheels(.46, (-.55,0,.55), .2))
model('wagon', [(-.5,.2,-.72,.5,.45,.72,'brown'), (-.5,.45,-.72,-.42,.95,.72,'blue'), (.42,.45,-.72,.5,.95,.72,'blue'),
    (-.42,.45,-.72,.42,.95,-.64,'blue'), (-.42,.45,.64,.42,.95,.72,'blue')] + wheels(.46, (-.45,.45), .2))

# planes (0.19): long fuselage, open cockpit in the middle, nose towards +z
def plane(name, body, wing, tail, hw, ln, span, top, extra=(), windows=False):
    b = [(-hw,.5,-ln*.62,hw,top,ln*.45,body), (-hw*.75,.6,ln*.45,hw*.75,top-.15,ln*.62,body), (-hw*.4,.72,ln*.62,hw*.4,top-.35,ln*.72,tail),
         (-span,.75,-.6,span,.9,.8,wing), (-span,.74,-.6,-span+.35,.91,.8,tail), (span-.35,.74,-.6,span,.91,.8,tail),
         (-.1,top,-ln*.62,.1,top+1.5,-ln*.62+.9,tail), (-span*.42,top-.3,-ln*.62,span*.42,top-.15,-ln*.62+.7,wing),
         (-hw*.8,top,.55,hw*.8,top+.35,.68,'glass'), (-hw*.8,top,-.75,hw*.8,top+.22,-.55,'black'),
         (-hw*.6,0,-.2,-hw*.4,.5,0,'grey'), (hw*.4,0,-.2,hw*.6,.5,0,'grey'), (-.07,0,ln*.45,.07,.6,ln*.45+.14,'grey')]
    b += [(x-.16,0,-.28,x+.16,.32,.08,'black') for x in (-hw*.5, hw*.5)] + [(-.16,0,ln*.45-.1,.16,.28,ln*.45+.24,'black')]
    if windows:
        z = -ln*.5
        while z < ln*.4:
            b += [(-hw-.02,top-.55,z,-hw,top-.25,z+.35,'glass'), (hw,top-.55,z,hw+.02,top-.25,z+.35,'glass')]; z += .7
        b += [(-hw-.01,.75,-ln*.6,hw+.01,.9,ln*.45,tail)]
    model(name, b + list(extra))
def prop(z, y=1.0, r=.75):
    return [(-r,y-.06,z,r,y+.06,z+.06,'black'), (-.06,y-r,z,.06,y+r,z+.06,'black'), (-.14,y-.14,z,.14,y+.14,z+.18,'silver')]
def engines(x, y=.35, z=-.4):
    return [(s*x-.3,y,z,s*x+.3,y+.5,z+1.3,'grey') for s in (-1,1)] + [(s*x-.22,y+.08,z+1.3,s*x+.22,y+.42,z+1.34,'black') for s in (-1,1)]
plane('prop_plane', 'red', 'white', 'red', .55, 3.4, 3.0, 1.5, prop(3.4*.72))
plane('biplane', 'yellow', 'yellow', 'brown', .5, 3.0, 2.7, 1.35, prop(3.0*.72, .95) + [(-2.7,2.15,-.2,2.7,2.28,.9,'yellow')]
      + [(x,.9,.1,x+.08,2.15,.18,'brown') for x in (-2.2,-1.0,.92,2.12)])
plane('private_jet', 'white', 'silver', 'blue', .65, 5.0, 3.4, 1.65, engines(1.0, 1.0, -2.4), windows=True)
plane('airliner', 'white', 'silver', 'blue', 1.1, 9.0, 7.0, 2.3, engines(2.6) + engines(4.4), windows=True)
plane('seaplane', 'orange', 'white', 'orange', .55, 3.4, 3.0, 1.5, prop(3.4*.72) + [(s*.9-.25,-.15,-1.6,s*.9+.25,.2,2.0,'silver') for s in (-1,1)]
      + [(s*.8-.05,.15,z,s*.8+.05,.75,z+.1,'grey') for s in (-1,1) for z in (-.8,.9)])
model('fighter_jet', [(-.45,.5,-2.8,.45,1.3,1.6,'grey'), (-.3,.6,1.6,.3,1.15,2.8,'grey'), (-.15,.7,2.8,.15,1.0,3.6,'black'),
    (-2.6,.7,-2.2,2.6,.82,-1.2,'grey'), (-1.8,.72,-1.2,1.8,.83,-.4,'grey'), (-1.0,.74,-.4,1.0,.84,.4,'grey'),
    (-.36,1.3,.55,.36,1.65,.68,'glass'), (-.6,1.2,-2.8,-.46,2.6,-2.0,'olive'), (.46,1.2,-2.8,.6,2.6,-2.0,'olive'),
    (-.3,.65,-3.0,.3,1.1,-2.8,'orange'), (-2.6,.55,-2.0,-2.45,.72,-.9,'red'), (2.45,.55,-2.0,2.6,.72,-.9,'red')] + wheels(.4, (-1.2,), .2) + wheels(.02, (1.6,), .2))
model('rocket_plane', [(-.5,.5,-2.6,.5,1.5,1.4,'silver'), (-.36,.65,1.4,.36,1.35,2.4,'red'), (-.18,.8,2.4,.18,1.2,3.1,'red'),
    (-2.2,.75,-2.6,2.2,.9,-1.4,'red'), (-1.2,.76,-1.4,1.2,.9,-.6,'red'), (-.1,1.5,-2.6,.1,2.8,-1.6,'red'),
    (-.38,1.5,.55,.38,1.85,.68,'glass'), (-.42,.6,-3.0,.42,1.4,-2.6,'black'), (-.3,.72,-3.5,.3,1.28,-3.0,'orange'), (-.16,.84,-4.0,.16,1.16,-3.5,'yellow'),
    (-.51,.85,-2.4,.51,1.0,1.2,'blue')] + wheels(.45, (-1.4,1.0), .22))
model('paper_plane', [(-2.4,.6,-2.2,2.4,.72,-1.4,'white'), (-1.9,.6,-1.4,1.9,.72,-.6,'white'), (-1.4,.6,-.6,1.4,.72,.2,'white'),
    (-.9,.6,.2,.9,.72,1.0,'white'), (-.5,.6,1.0,.5,.72,1.8,'white'), (-.18,.6,1.8,.18,.72,2.6,'white'), (-.08,0,-2.0,.08,.6,1.6,'silver'),
    (-2.4,.72,-2.2,-2.3,1.1,-1.5,'silver'), (2.3,.72,-2.2,2.4,1.1,-1.5,'silver'), (-.05,.72,.4,.05,.74,2.2,'silver')])
def ring(r, y0, y1, col, w=.18):
    return [(-r,y0,r-w,r,y1,r,col), (-r,y0,-r,r,y1,-r+w,col), (-r,y0,-r,-r+w,y1,r,col), (r-w,y0,-r,r,y1,r,col)]
balloon = ring(.8, .1, .9, 'brown') + [(-.8,0,-.8,.8,.12,.8,'brown')] + [(x,.9,z,x+.08,3.2,z+.08,'brown') for x in (-.76,.68) for z in (-.76,.68)]
for i, (r, col) in enumerate(((1.0,'red'), (1.7,'orange'), (2.2,'yellow'), (2.4,'green'), (2.2,'cyan'), (1.7,'blue'), (1.0,'purple'))):
    balloon += ring(r, 3.2+i*.6, 3.8+i*.6, col, .25)
model('balloon', balloon + [(-1.0,7.4,-1.0,1.0,7.6,1.0,'purple'), (-.16,1.9,-.16,.16,2.3,.16,'orange')])
model('ufo', [(-2.0,.6,-1.2,2.0,.95,1.2,'silver'), (-1.2,.6,-2.0,1.2,.95,2.0,'silver'), (-1.6,.55,-1.6,1.6,.9,1.6,'silver'),
    (-1.0,.25,-1.0,1.0,.6,1.0,'grey'), (-.4,0,-.4,.4,.25,.4,'cyan')] + ring(.9, .95, 1.4, 'glass', .1)
    + [(x-.12,.7,z-.12,x+.12,.86,z+.12,c) for (x,z,c) in ((2.0,0,'green'),(-2.0,0,'green'),(0,2.0,'pink'),(0,-2.0,'pink'),(1.5,1.5,'yellow'),(-1.5,-1.5,'yellow'),(1.5,-1.5,'yellow'),(-1.5,1.5,'yellow'))])

# the lift cabin (0.19): stands in the shaft and really moves
liftcar = [(-.48,0,-.48,.48,.08,.48,'grey'), (-.5,2.25,-.5,.5,2.38,.5,'grey'), (-.2,2.2,-.2,.2,2.25,.2,'lamp')]
liftcar += [(x,0,z,x+.07,2.3,z+.07,'silver') for x in (-.49,.42) for z in (-.49,.42)]
liftcar += [(-.48,.08,-.48,-.45,.9,.42,'silver'), (.45,.08,-.48,.48,.9,.42,'silver'), (-.42,.08,-.48,.42,.9,-.45,'silver'),
          (-.48,.9,-.42,-.47,2.25,.42,'glass'), (.47,.9,-.42,.48,2.25,.42,'glass'), (-.42,.9,-.48,.42,2.25,-.47,'glass'),
          (.38,1.0,-.44,.41,1.25,-.34,'black'), (.37,1.16,-.42,.38,1.2,-.36,'yellow'), (.37,1.06,-.42,.38,1.1,-.36,'yellow')]
model('lift_car', liftcar)
model('lift_car_shut', liftcar + [(-.42,.08,.44,-.01,2.25,.47,'glass'), (.01,.08,.44,.42,2.25,.47,'glass'),
    (-.02,.08,.45,.02,2.25,.48,'silver'), (-.42,1.05,.47,.42,1.1,.49,'silver')])

# 0.20: many more vehicles, all with seats and controls you can see
def bike(name, col, r, extra=()):
    model(name, wheels(.0, (-.62,.62), r) + [(-.08,r,-.6,.08,r+.14,.55,col), (-.15,r+.2,-.42,.15,r+.3,.02,'black'),
        (-.04,r,.5,.04,.95,.58,'silver'), (-.34,.92,.48,.34,.99,.56,'black'), (-.07,.78,.56,.07,.9,.64,'lamp'), (-.06,r+.14,-.4,.06,r+.2,0,col)] + list(extra))
bike('bicycle', 'green', .3)
bike('motorbike', 'red', .3, [(-.18,.38,-.25,.18,.62,.3,'black'), (-.17,.56,.05,.17,.76,.38,'red'), (.18,.2,-.75,.26,.3,0,'silver')])
bike('scooter', 'cyan', .22, [(-.2,.22,.25,.2,.86,.46,'cyan'), (-.2,.22,-.7,.2,.5,-.2,'cyan'), (-.18,.14,-.2,.18,.22,.3,'black')])
model('auto_rickshaw', cabin(.6, -.9, .45, 'yellow', 'yellow', (-.05,-.62), waist=.62, top=1.45)
    + [(-.3,.22,.45,.3,.85,.8,'green'), (-.61,.22,-.9,.61,.36,.45,'green'), (-.12,.65,.79,.12,.8,.82,'lamp')]
    + wheels(.62, (-.6,), .24) + wheels(.0, (.78,), .24))
model('convertible', cabin(.7, -1.1, .55, 'pink', None, (-.15,-.75)) + [(-.72,.22,.55,.72,.72,1.3,'pink'), (-.72,.22,-1.3,.72,.72,-1.1,'pink'),
    (-.66,.72,.5,.66,.98,.54,'glass'), (-.7,.98,.49,.7,1.03,.56,'silver')] + wheels(.72, (-.8,.85)) + lights(.68,-1.3,1.3,.45))
model('supercar', cabin(.72, -.75, .45, 'orange', None, (-.2,), waist=.56) + [(-.76,.16,.45,.76,.46,1.4,'orange'), (-.76,.16,-1.35,.76,.62,-.75,'orange'),
    (-.78,.9,-1.38,.78,.97,-1.1,'black'), (-.6,.62,-1.3,-.5,.9,-1.15,'black'), (.5,.62,-1.3,.6,.9,-1.15,'black'), (-.66,.56,.4,.66,.78,.44,'glass'),
    (-.2,.461,.5,.2,.47,1.4,'black')] + wheels(.76, (-.85,.95), .24) + lights(.72,-1.35,1.4,.3))
car('limousine', 'black', 'black', rows=(.0,-.75), top=1.5)
model('limousine', cabin(.72, -2.2, .9, 'black', 'black', (.3,-.5,-1.2,-1.85), top=1.5, posts=5)
    + [(-.74,.22,.9,.74,.72,1.9,'black'), (-.74,.22,-2.4,.74,.72,-2.2,'black'), (-.75,.5,-2.4,.75,.56,1.9,'silver')] + wheels(.74, (-1.7,1.4), .3) + lights(.7,-2.4,1.9,.4))
def van(name, col, trim, extra=()):
    model(name, cabin(.75, -1.5, .85, col, col, (.25,-.6,-1.2), waist=.85, top=1.75, floor=.3, posts=4)
          + [(-.76,.3,.85,.76,.85,1.45,col), (-.765,.66,-1.5,.765,.8,1.45,trim)] + wheels(.76, (-1.0,.95), .3) + lights(.72,-1.5,1.45,.5) + list(extra))
van('van', 'silver', 'blue')
van('ambulance', 'white', 'red', [(-.4,1.85,.2,0,2.02,.5,'red'), (0,1.85,.2,.4,2.02,.5,'blue'), (.751,1.0,-.9,.77,1.6,-.7,'red'), (.751,1.2,-1.1,.77,1.4,-.5,'red'),
    (-.77,1.0,-.9,-.751,1.6,-.7,'red'), (-.77,1.2,-1.1,-.751,1.4,-.5,'red')])
van('ice_cream_van', 'pink', 'white', [(-.2,1.85,-.9,.2,2.15,-.5,'brown'), (-.28,2.15,-.98,.28,2.55,-.42,'white'), (-.18,2.55,-.88,.18,2.8,-.52,'pink')])
model('tractor', [(-.4,.55,-.5,.4,.75,.4,'red'), (-.35,.55,.4,.35,1.05,1.3,'red'), (-.3,1.05,1.0,-.18,1.7,1.12,'black'), (-.55,.75,-.9,-.4,1.1,-.1,'red'),
    (.4,.75,-.9,.55,1.1,-.1,'red'), (-.3,.75,.35,.3,1.0,.42,'black'), (-.06,.9,.2,.06,1.25,.28,'black')] + seat(0,-.35,.75,'black') + helm(0,1.25,.2)
    + wheels(.66, (-.55,), .52) + wheels(.52, (1.0,), .3))
model('garbage_truck', cabin(.78, .55, 1.7, 'green', 'green', (.9,), waist=1.0, top=1.9, floor=.45) + [(-.82,.5,-1.8,.82,1.9,.45,'green'),
    (-.84,.9,-1.8,.84,1.05,.45,'yellow'), (-.5,1.9,-1.5,.5,2.0,-.2,'black')] + wheels(.8, (-1.25,-.55,1.15), .32) + lights(.74,-1.8,1.7,.6))
model('racing_car', [(-.28,.16,-1.0,.28,.48,.8,'blue'), (-.16,.16,.8,.16,.38,1.5,'blue'), (-.75,.14,1.4,.75,.2,1.65,'white'), (-.7,.7,-1.35,.7,.78,-1.05,'white'),
    (-.5,.2,-1.25,-.42,.7,-1.15,'black'), (.42,.2,-1.25,.5,.7,-1.15,'black'), (-.28,.48,-1.0,.28,.72,-.62,'blue')] + seat(0,-.2,.2,'black') + helm(0,.62,.22,.12)
    + wheels(.62, (-.85,.95), .28))
model('monster_truck', cabin(.75, -.7, .5, 'purple', 'purple', (-.2,), waist=1.55, top=2.25, floor=1.0) + [(-.75,1.0,.5,.75,1.5,1.35,'purple'),
    (-.75,1.0,-1.35,.75,1.4,-.7,'purple'), (-.5,.6,-1.0,.5,1.0,1.0,'black')] + wheels(1.0, (-.95,.95), .62) + lights(.7,-1.35,1.35,1.2))
def boat(name, hull, trim, hw, z0, z1, extra=()):
    model(name, [(-hw,0,z0,hw,.28,z1,hull), (-hw*.65,.04,z1,hw*.65,.28,z1+.5,hull), (-hw*.3,.08,z1+.5,hw*.3,.28,z1+.9,hull),
        (-hw,.28,z0,-hw+.1,.5,z1,trim), (hw-.1,.28,z0,hw,.5,z1,trim), (-hw,.28,z0,hw,.5,z0+.1,trim), (-hw*.5,.28,z1-.1,hw*.5,.55,z1,trim),
        (-.2,.3,z0-.3,.2,.62,z0,'black')] + seat(0,-.2,.22,'white') + helm(0,.74,.3) + [(-.18,.28,.32,.18,.7,.45,trim)] + list(extra))
boat('speedboat', 'white', 'red', .7, -1.4, .9, [(-.5,.55,.85,.5,.9,.89,'glass')] + seat(-.35,-.9,.22,'white') + seat(.35,-.9,.22,'white'))
boat('jet_ski', 'yellow', 'black', .35, -.8, .5)
boat('yacht', 'white', 'blue', 1.3, -3.0, 2.2, [(-1.0,.5,-2.7,1.0,.58,-1.2,'brown'), (-1.0,1.9,-2.7,1.0,2.0,-.6,'white')]
    + [(x,.5,z,x+.08,1.9,z+.08,'silver') for x in (-1.0,.92) for z in (-2.7,-.7)] + seat(-.6,-2.0,.28,'white') + seat(.6,-2.0,.28,'white')
    + [(-.9,.5,1.2,.9,.62,2.0,'silver'), (-.05,2.0,-1.6,.05,2.8,-1.5,'silver'), (-.05,2.5,-2.1,.05,2.8,-1.6,'red')])
plane('cargo_plane', 'olive', 'grey', 'olive', 1.3, 8.0, 7.5, 2.5, engines(2.8) + engines(5.0), windows=True)
plane('supersonic', 'white', 'white', 'red', .55, 9.0, 3.0, 1.6, engines(1.2, .35, -4.5) + [(-2.2,.76,-4.4,2.2,.88,-2.0,'white'), (-1.4,.76,-2.0,1.4,.88,-.6,'white')], windows=True)
plane('glider', 'white', 'cyan', 'red', .36, 3.2, 5.5, 1.15)
plane('stunt_plane', 'purple', 'yellow', 'pink', .45, 2.6, 2.4, 1.3, prop(2.6*.72) + [(-2.0,1.8,-.3,2.0,1.9,.7,'yellow'), (-1.4,.9,0,-1.32,1.8,.08,'black'), (1.32,.9,0,1.4,1.8,.08,'black')])
model('rescue_helicopter', [(-.7,.35,-.7,.7,.5,.9,'red'), (-.7,.5,-.7,.7,1.8,-.55,'red'), (-.7,.5,-.55,-.62,.8,.9,'white'), (.62,.5,-.55,.7,.8,.9,'white'),
    (-.62,.5,.8,.62,.75,1.15,'red'), (-.7,.8,.82,-.62,1.8,.9,'silver'), (.62,.8,.82,.7,1.8,.9,'silver'), (-.72,1.8,-.72,.72,1.92,.92,'white'),
    (-.18,.8,-2.6,.18,1.15,-.7,'red'), (-.06,1.15,-2.6,.06,1.8,-2.3,'white'), (-.1,1.92,0,.1,2.15,.2,'grey'), (-2.4,2.15,0,2.4,2.21,.2,'black'),
    (-.1,2.15,-2.3,.1,2.21,2.5,'black'), (-.75,0,-.8,-.65,.1,1.1,'black'), (.65,0,-.8,.75,.1,1.1,'black'), (-.72,.1,-.2,-.66,.4,-.1,'black'), (.66,.1,-.2,.72,.4,-.1,'black')]
    + seat(0,0,.5,'black') + helm(0,1.0,.55))
def hull(col, y, hw, z0, z1): return [(-hw,y,z0,hw,y+.5,z1,col), (-hw*.75,y+.5,z0+.4,hw*.75,y+.85,z1-.4,col), (-hw*.75,y-.35,z0+.4,hw*.75,y,z1-.4,col)]
model('airship', hull('silver', 4.2, 1.6, -3.6, 3.6) + [(-1.0,4.4,3.6,1.0,4.9,4.4,'silver'), (-.08,3.9,-4.6,.08,5.9,-3.4,'red'), (-1.8,4.4,-4.6,1.8,4.55,-3.4,'red'),
    (-1.61,4.35,-2.0,1.61,4.55,2.0,'blue')] + [(x,1.2,z,x+.06,3.9,z+.06,'black') for x in (-.7,.64) for z in (-1.0,.9)]
    + cabin(.75, -1.1, 1.0, 'brown', None, (-.1,-.7), waist=.65, top=1.2, floor=0))

# AFCRAFT's own performance cars (0.21)
def calipers(w, zs, r, col='scarlet'):
    return [(x-.135,r-.02,z+.09,x+.135,r+.15,z+.19,col) for z in zs for x in (-w,w)]
def grand(name, body, roof, rows, z0=-1.25, nose=1.75, top=1.38, extra=()):
    model(name, cabin(.72, z0, .6, body, roof, rows, waist=.72, top=top, posts=3) + [
        (-.76,.2,.6,.76,.66,nose,body), (-.76,.2,z0-.55,.76,.76,z0,body),
        (-.46,.66,.75,-.22,.71,nose-.2,'black'), (.22,.66,.75,.46,.71,nose-.2,'black'),
        (-.42,.24,nose,.42,.46,nose+.025,'black'), (-.8,.1,nose-.25,.8,.2,nose+.1,'black'),
        (-.81,.14,-.5,-.75,.26,.6,'black'), (.75,.14,-.5,.81,.26,.6,'black'), (-.72,.76,z0-.55,.72,.84,z0-.35,'black'),
        (-.5,.22,z0-.58,-.3,.34,z0-.55,'silver'), (.3,.22,z0-.58,.5,.34,z0-.55,'silver'),
        (-.68,.5,nose,-.3,.55,nose+.035,'white'), (.3,.5,nose,.68,.55,nose+.035,'white'),
        (-.68,.55,nose,-.6,.62,nose+.035,'white'), (.6,.55,nose,.68,.62,nose+.035,'white'),
        (-.7,.52,z0-.58,-.25,.6,z0-.55,'red'), (.25,.52,z0-.58,.7,.6,z0-.55,'red')]
        # closed back half: rear quarters, rear window and a sloping boot, so it reads as a saloon
        + [(x,.72,z0,x+.07,top,z0+.5,body) for x in (-.725,.655)] + [(-.655,.72,z0,.655,top,z0+.06,'black'),
           (-.66,.76,z0-.22,.66,1.02,z0,'black'), (-.72,.76,z0-.4,.72,.9,z0-.22,body)]
        + wheels(.78, (z0+.1, 1.1), .33) + calipers(.78, (z0+.1, 1.1), .33) + list(extra))
grand('sultan', 'navy', 'black', (-.15,-.8))
grand('sultan_coupe', 'black', 'navy', (-.25,), z0=-1.0)
def wedge(name, body, roof, trim, extra=()):
    model(name, cabin(.72, -.7, .45, body, roof, (-.2,), waist=.56, top=1.12, posts=2) + [
        (-.76,.16,.45,.76,.5,1.0,body), (-.72,.16,1.0,.72,.4,1.45,body), (-.6,.16,1.45,.6,.28,1.7,body),
        (-.76,.16,-1.45,.76,.68,-.7,body), (-.5,.68,-1.25,.5,.72,-.75,'black'), (-.78,.1,1.4,.78,.16,1.75,trim),
        (-.81,.2,-.7,-.72,.5,-.3,'black'), (.72,.2,-.7,.81,.5,-.3,'black'), (-.74,.68,-1.48,.74,.76,-1.32,trim),
        (-.66,.4,1.42,-.34,.45,1.47,'white'), (.34,.4,1.42,.66,.45,1.47,'white'),
        (-.66,.5,-1.47,-.2,.56,-1.45,'red'), (.2,.5,-1.47,.66,.56,-1.45,'red')]
        # buttresses and a sloping engine cover behind the seat
        + ([(x,.56,-.7,x+.09,1.12,-.48,body) for x in (-.73,.64)] + [(-.62,.68,-.86,.62,1.0,-.7,'black'), (-.68,.68,-1.05,.68,.86,-.86,body)] if roof else [])
        + wheels(.78, (-.95,1.0), .31) + calipers(.78, (-.95,1.0), .31, 'gold') + list(extra))
wedge('rosso', 'scarlet', 'black', 'black')
wedge('rosso_spider', 'scarlet', None, 'black', [(-.5,.68,-.75,-.14,.98,-.62,'scarlet'), (.14,.68,-.75,.5,.98,-.62,'scarlet')])
wedge('toofan', 'gold', 'black', 'black', [(-.82,1.0,-1.5,.82,1.07,-1.2,'black'), (-.55,.68,-1.4,-.48,1.0,-1.3,'black'), (.48,.68,-1.4,.55,1.0,-1.3,'black'),
    (-.12,.501,.6,.12,.52,1.0,'black')])
model('nawab', cabin(.78, -1.35, .8, 'black', 'black', (-.05,-.8), waist=1.0, top=1.85, floor=.4, posts=4) + [
    (-.82,.4,.8,.82,1.0,1.55,'black'), (-.82,.4,-1.7,.82,1.0,-1.35,'black'), (-.6,.55,1.55,.6,.85,1.575,'silver'),
    (-.86,.35,-1.2,-.78,.46,.9,'silver'), (.78,.35,-1.2,.86,.46,.9,'silver'), (-.7,1.95,-1.1,.7,2.0,.5,'silver')]
    + wheels(.82, (-1.15,1.05), .36) + calipers(.82, (-1.15,1.05), .36) + lights(.78,-1.7,1.55,.82))

def dragon(name, wing_y):
    b = [(-.6,.6,-1.1,.6,1.5,1.0,'green'), (-.45,.5,-.9,.45,.6,.8,'gold'), (-.3,1.2,1.0,.3,1.8,1.6,'green'), (-.28,1.6,1.4,.28,2.3,1.9,'green'),
        (-.38,2.0,1.7,.38,2.55,2.5,'green'), (-.26,2.0,2.5,.26,2.3,3.0,'green'), (-.26,1.92,2.4,.26,2.0,2.95,'gold'),
        (-.39,2.3,2.15,-.24,2.45,2.35,'scarlet'), (.24,2.3,2.15,.39,2.45,2.35,'scarlet'),
        (-.32,2.55,1.75,-.2,2.95,1.9,'gold'), (.2,2.55,1.75,.32,2.95,1.9,'gold'),
        (-.4,.8,-2.0,.4,1.3,-1.1,'green'), (-.26,.9,-2.8,.26,1.2,-2.0,'green'), (-.14,.95,-3.5,.14,1.15,-2.8,'green'), (-.4,.98,-3.9,.4,1.1,-3.45,'scarlet')]
    b += [(-.08,1.5,z,.08,1.72,z+.2,'gold') for z in (-1.0,-.6,.55)]
    b += [(s*.62-.16,0,z,s*.62+.16,.9,z+.35,'green') for s in (-1,1) for z in (-.9,.5)]
    for s in (-1, 1):  # wings in three steps, lifted towards the tip on the up beat
        for i, (x0, x1, z0, z1) in enumerate(((.6,1.5,-.7,.8), (1.5,2.4,-.9,.6), (2.4,3.3,-1.1,.2))):
            y = 1.25 + wing_y*(i+1)
            a, c = sorted((s*x0, s*x1))
            b += [(a,y,z0,c,y+.08,z1,'purple'), (a,y+.02,z1,c,y+.16,z1+.14,'green')]
    model(name, b)
dragon('dragon', -.18); dragon('dragon_up', .4)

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
    elif kind == 'bike':
        wheel(3, 11); wheel(12, 11); d.line((3,11,7,7), fill=c, width=2); d.line((7,7,12,11), fill=c, width=2); d.line((12,11,11,5), fill=k); d.line((9,5,13,5), fill=k); d.line((5,6,8,6), fill=k)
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
    elif kind == 'plane':
        d.rectangle((1,7,13,10), fill=c); d.polygon([(13,7),(15,9),(13,10)], fill=c); d.polygon([(1,7),(1,2),(5,7)], fill=c)
        d.polygon([(6,9),(10,9),(7,14),(5,14)], fill=COL['silver']+(255,)); d.rectangle((9,7,11,8), fill=g)
    elif kind == 'dragon':
        d.polygon([(2,7),(5,2),(9,8)], fill=COL['purple']+(255,)); d.ellipse((3,7,11,12), fill=c); d.line((10,9,13,5), fill=c, width=3)
        d.rectangle((12,3,15,6), fill=c); d.point((13,4), fill=COL['scarlet']+(255,)); d.line((4,10,1,13), fill=c, width=2); d.line((6,12,6,14), fill=c); d.line((9,12,9,14), fill=c)
    elif kind == 'balloon':
        d.ellipse((3,0,13,10), fill=c); d.rectangle((6,0,9,10), fill=COL['yellow']+(255,)); d.line((5,9,6,12), fill=k); d.line((11,9,10,12), fill=k); d.rectangle((6,12,10,15), fill=COL['brown']+(255,))
    elif kind == 'ufo':
        d.ellipse((5,3,11,9), fill=g); d.ellipse((1,6,15,12), fill=c)
        for x in (3,7,11): d.point((x,10), fill=COL['yellow']+(255,))
    else:
        d.rectangle((1,8,14,11), fill=c); d.polygon([(4,8),(6,4),(11,4),(13,8)], fill=c); d.polygon([(6,7),(7,5),(10,5),(11,7)], fill=g); wheel(4); wheel(12)
    im.save(T + 'af_icon_' + name + '.png')
for n, col, kd in (('sedan','blue','car'), ('sports_car','red','car'), ('taxi','yellow','car'), ('police_car','white','car'), ('jeep','olive','car'),
                   ('truck','orange','truck'), ('fire_truck','red','truck'), ('bus','cyan','long'), ('kart','purple','car'), ('boat','brown','boat'),
                   ('helicopter','green','heli'), ('train','red','train'),
                   ('prop_plane','red','plane'), ('biplane','yellow','plane'), ('private_jet','white','plane'), ('airliner','blue','plane'),
                   ('fighter_jet','grey','plane'), ('seaplane','orange','plane'), ('rocket_plane','silver','plane'), ('paper_plane','white','plane'),
                   ('balloon','red','balloon'), ('ufo','silver','ufo'),
                   ('bicycle','green','bike'), ('motorbike','red','bike'), ('scooter','cyan','bike'), ('auto_rickshaw','yellow','car'), ('convertible','pink','car'),
                   ('supercar','orange','car'), ('limousine','black','long'), ('van','silver','long'), ('ambulance','white','long'), ('ice_cream_van','pink','long'),
                   ('school_bus','yellow','long'), ('double_decker','red','long'), ('tractor','red','truck'), ('garbage_truck','green','truck'), ('racing_car','blue','car'),
                   ('monster_truck','purple','truck'), ('speedboat','white','boat'), ('jet_ski','yellow','boat'), ('yacht','blue','boat'), ('cargo_plane','olive','plane'),
                   ('supersonic','white','plane'), ('glider','cyan','plane'), ('stunt_plane','purple','plane'), ('rescue_helicopter','red','heli'), ('airship','silver','balloon'), ('sultan','navy','car'), ('sultan_coupe','black','car'),
                   ('rosso','scarlet','car'), ('rosso_spider','scarlet','car'), ('toofan','gold','car'), ('nawab','black','car'), ('dragon','green','dragon')):
    icon(n, col, kd)
