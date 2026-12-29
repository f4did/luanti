import random, numpy as np, subprocess, wave, sys
import os
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw
T=ROOT+'/games/afcraft/mods/afcraft/textures/'; S=ROOT+'/games/afcraft/mods/afcraft/sounds/'
def noise(base,var=14,seed=0,a=255):
    r=random.Random(seed); im=Image.new('RGBA',(16,16))
    for y in range(16):
        for x in range(16):
            d=r.randint(-var,var); im.putpixel((x,y),tuple(max(0,min(255,c+d)) for c in base)+(a,))
    return im
def save(n,im): im.save(T+'af_'+n+'.png')
grass=(92,160,62); dirt=(128,90,58); stone=(125,127,132); sand=(218,200,142); wood=(172,128,76); bark=(96,70,44); snow=(232,240,246)
save('grass_top',noise(grass,16,1)); save('dirt',noise(dirt,14,2)); save('stone',noise(stone,9,3))
save('sand',noise(sand,9,4)); save('gravel',noise((130,122,114),34,5)); save('snow',noise(snow,6,6))
for n,top,s in (('grass_side',grass,7),('snow_side',snow,8)):
    im=noise(dirt,14,2); cap=noise(top,12,s); r=random.Random(s)
    for x in range(16):
        for y in range(3+r.randint(0,2)): im.putpixel((x,y),cap.getpixel((x,y)))
    save(n,im)
def lines(im,rows,cols,color):
    d=ImageDraw.Draw(im)
    for y in rows: d.line((0,y,15,y),fill=color)
    for x,y0,y1 in cols: d.line((x,y0,x,y1),fill=color)
    return im
save('cobblestone',lines(noise(stone,26,9),[0,5,10],[(4,0,5),(11,5,10),(6,10,15),(13,0,5),(1,5,10)],(82,84,90,255)))
save('stone_brick',lines(noise(stone,8,10),[0,8],[(0,0,8),(8,8,15)],(80,82,88,255)))
save('brick',lines(noise((168,82,62),10,11),[3,7,11,15],[(3,0,3),(11,4,7),(3,8,11),(11,12,15)],(205,190,170,255)))
for n,c,s in (('coal_ore',(38,38,42),12),('iron_ore',(214,160,122),13),('crystal_ore',(90,232,226),14)):
    im=noise(stone,9,3); r=random.Random(s)
    for _ in range(6):
        x,y=r.randint(1,12),r.randint(1,12)
        for dx,dy in ((0,0),(1,0),(0,1),(1,1),(2,1)): im.putpixel((x+dx,y+dy),c+(255,))
    save(n,im)
im=noise(bark,8,15); r=random.Random(15)
for x in range(0,16,3): ImageDraw.Draw(im).line((x,0,x,15),fill=(70,50,32,255))
save('log_side',im)
im=noise(wood,7,16); d=ImageDraw.Draw(im)
for k,c in ((0,bark),(3,(138,100,60)),(6,(138,100,60))): d.rectangle((k,k,15-k,15-k),outline=c+(255,))
save('log_top',im)
save('oak_planks',lines(noise(wood,9,17),[3,7,11,15],[(5,0,3),(12,4,7),(3,8,11),(9,12,15)],(116,82,48,255)))
im=noise((58,128,48),26,18); r=random.Random(18)
for _ in range(46): im.putpixel((r.randrange(16),r.randrange(16)),(0,0,0,0))
save('oak_leaves',im)
im=Image.new('RGBA',(16,16),(0,0,0,0)); d=ImageDraw.Draw(im); d.rectangle((0,0,15,15),outline=(190,226,235,255))
d.line((3,6,6,3),fill=(235,250,255,255)); d.line((4,10,10,4),fill=(235,250,255,200)); save('glass',im)
im=noise((250,214,120),14,19); d=ImageDraw.Draw(im); d.rectangle((0,0,15,15),outline=(120,86,40,255)); d.rectangle((5,5,10,10),fill=(255,244,190,255)); save('lamp',im)
for n,s in (('cactus_top',20),('cactus_side',21)):
    im=noise((52,128,74),9,s); d=ImageDraw.Draw(im)
    if n.endswith('side'):
        for x in (2,7,12):
            d.line((x,0,x,15),fill=(36,94,54,255))
            for y in range(2,16,5): im.putpixel((x+1,y),(220,230,180,255))
    else: d.rectangle((2,2,13,13),outline=(36,94,54,255))
    save(n,im)
save('water',noise((44,108,196),10,22,170)); save('river_water',noise((52,134,200),10,23,160))
def blank(): im=Image.new('RGBA',(16,16),(0,0,0,0)); return im,ImageDraw.Draw(im)
for n,c,s in (('red_flower',(214,52,58),24),('yellow_flower',(240,206,52),25)):
    im,d=blank(); d.line((8,8,8,15),fill=(60,132,48,255)); d.line((8,12,11,10),fill=(60,132,48,255)); d.ellipse((5,3,11,9),fill=c+(255,)); d.rectangle((7,5,9,7),fill=(255,240,180,255)); save(n,im)
im,d=blank(); r=random.Random(26)
for x in range(1,16,2): d.line((x,15,x+r.randint(-2,2),r.randint(5,10)),fill=(78,148,56,255))
save('tall_grass',im)
im,d=blank(); d.line((4,13,12,3),fill=wood+(255,),width=2); save('stick',im)
for n,c in (('coal',(40,40,46)),('raw_iron',(214,160,122)),('crystal',(90,232,226))):
    im,d=blank(); d.polygon([(8,2),(13,7),(11,13),(4,12),(2,6)],fill=c+(255,),outline=(20,20,24,255)); d.line((6,5,8,4),fill=(255,255,255,200)); save(n,im)
for kind,mat in (('wood',wood),('stone',stone)):
    for t in ('pickaxe','axe','shovel'):
        if kind=='stone' and t!='pickaxe': continue
        im,d=blank(); d.line((3,14,11,5),fill=bark+(255,),width=2)
        if t=='pickaxe': d.line((4,3,9,2),fill=mat+(255,),width=2); d.line((9,2,13,6),fill=mat+(255,),width=2); d.line((13,6,13,11),fill=mat+(255,),width=2)
        elif t=='axe': d.polygon([(8,2),(14,6),(12,10),(10,6),(7,5)],fill=mat+(255,))
        else: d.ellipse((9,1,15,7),fill=mat+(255,))
        save(kind+'_'+t,im)
save('hand',noise((196,148,112),8,27))
bar=Image.new('RGBA',(8*24+8,32),(20,24,30,150)); d=ImageDraw.Draw(bar)
for i in range(8): d.rectangle((5+i*24,5,26+i*24,26),outline=(150,160,175,200))
bar.save(T+'af_hotbar.png')
im=Image.new('RGBA',(32,32),(0,0,0,0)); ImageDraw.Draw(im).rectangle((2,2,29,29),outline=(255,208,80,255),width=3); im.save(T+'af_hotbar_selected.png')
# sounds: filtered noise bursts
def snd(n,dur,smooth,decay,tone=0,seed=0):
    rng=np.random.default_rng(seed); N=int(44100*dur); t=np.arange(N)/44100
    x=np.convolve(rng.uniform(-1,1,N),np.ones(smooth)/smooth,'same')
    if tone: x=0.4*x+0.6*np.sin(2*np.pi*tone*t)
    x*=np.exp(-t*decay); x=(x/np.abs(x).max()*0.7*32767).astype('<i2')
    w=wave.open('/tmp/s.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(44100); w.writeframes(x.tobytes()); w.close()
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/s.wav','-c:a','libvorbis',S+n+'.ogg'],check=True)
snd('af_stone',.16,4,32,seed=1); snd('af_soil',.18,22,26,seed=2); snd('af_wood',.15,12,30,170,3); snd('af_leaves',.2,2,20,seed=4)
snd('af_sand',.2,9,20,seed=5); snd('af_glass',.3,2,14,2100,6); snd('af_place',.12,16,40,110,7)
# menu art
M=ROOT+'/games/afcraft/menu/'
FONT={'A':["01110","10001","11111","10001","10001"],'F':["11111","10000","11110","10000","10000"],'C':["01111","10000","10000","10000","01111"],
'R':["11110","10001","11110","10010","10001"],'T':["11111","00100","00100","00100","00100"]}
def title(scale,word='AFCRAFT'):
    im=Image.new('RGBA',((len(word)*6-1)*scale+scale,6*scale),(0,0,0,0)); d=ImageDraw.Draw(im)
    for i,ch in enumerate(word):
        for y,row in enumerate(FONT[ch]):
            for x,b in enumerate(row):
                if b=='1':
                    X,Y=(i*6+x)*scale,y*scale
                    d.rectangle((X+scale//2,Y+scale//2,X+scale*3//2-1,Y+scale*3//2-1),fill=(30,36,48,255))
                    d.rectangle((X,Y,X+scale-1,Y+scale-1),fill=(255,208-y*20,80,255))
    return im
title(12).save(M+'header.png')
icon=Image.new('RGBA',(16,16)); icon.paste(noise(dirt,14,2),(0,0)); icon.paste(Image.open(T+'af_grass_side.png'),(0,0))
d=ImageDraw.Draw(icon)
for y,row in enumerate(FONT['A']):
    for x,b in enumerate(row):
        if b=='1': d.rectangle((3+x*2,5+y*2,4+x*2,6+y*2),fill=(255,214,90,255))
icon.resize((192,192),Image.NEAREST).save(M+'icon.png')

# ---------------- milestone 1.5 art ----------------
def hexc(h): return tuple(int(h[i:i+2],16) for i in (1,3,5))
def speck(base,var,seed,dots=None,n=0):
    im=noise(base,var,seed); r=random.Random(seed+999)
    for _ in range(n): im.putpixel((r.randrange(16),r.randrange(16)),dots+(255,))
    return im
def frame(im,c):
    ImageDraw.Draw(im).rectangle((0,0,15,15),outline=c+(255,)); return im
stones={'granite':((158,108,96),18,(90,70,70),40),'marble':((222,222,226),7,(160,164,176),22),'basalt':((70,72,80),10,(40,42,50),34),
 'slate':((94,104,118),7,(64,72,86),20),'limestone':((200,190,160),9,(168,156,128),30)}
for i,(n,(c,v,dot,k)) in enumerate(stones.items()):
    save(n,speck(c,v,100+i,dot,k)); p=frame(noise(c,4,200+i),tuple(max(0,x-40) for x in c)); save('polished_'+n,p)
save('sandstone',lines(noise((212,192,134),7,120),[4,11],[],(180,158,104,255)))
im=noise(stone,26,9); lines(im,[0,5,10],[(4,0,5),(11,5,10),(6,10,15),(13,0,5),(1,5,10)],(82,84,90,255)); r=random.Random(121)
for _ in range(70): im.putpixel((r.randrange(16),r.randrange(16)),(78,128,54,255))
save('mossy_cobblestone',im)
save('terracotta',lines(noise((170,96,66),6,122),[7],[],(150,82,56,255)))
save('nightstone',speck((36,28,52),8,123,(110,80,170),16))
save('iron_block',frame(noise((206,208,214),5,124),(130,134,142)))
save('crystal_block',lines(frame(noise((110,222,218),14,125),(50,150,160)),[],[(5,2,9),(10,6,13)],(220,255,255,255)))
save('ice',lines(noise((168,208,242),8,126,215),[5],[(9,5,12)],(228,244,255,230)))
save('clay',noise((156,160,174),8,127)); save('moss',noise((74,118,48),22,128)); save('farmland',lines(noise((104,70,44),10,129),[2,6,10,14],[],(74,48,30,255)))
for wid,plank,barkc,seed in (('birch',(214,194,146),(222,222,214),130),('pine',(134,98,62),(74,52,36),140)):
    im=noise(barkc,7,seed); d=ImageDraw.Draw(im); r=random.Random(seed)
    for _ in range(9):
        x,y=r.randrange(14),r.randrange(16); d.line((x,y,x+2,y),fill=(60,56,52,255) if wid=='birch' else (52,36,24,255))
    save(wid+'_log_side',im)
    im=noise(plank,6,seed+1); d=ImageDraw.Draw(im)
    for k,c in ((0,barkc),(3,tuple(x-28 for x in plank)),(6,tuple(x-28 for x in plank))): d.rectangle((k,k,15-k,15-k),outline=c+(255,))
    save(wid+'_log_top',im)
    save(wid+'_planks',lines(noise(plank,8,seed+2),[3,7,11,15],[(5,0,3),(12,4,7),(3,8,11),(9,12,15)],tuple(x-46 for x in plank)+(255,)))
for wid,c,seed in (('birch',(104,160,72),131),('pine',(38,92,60),141)):
    im=noise(c,22,seed); r=random.Random(seed)
    for _ in range(46): im.putpixel((r.randrange(16),r.randrange(16)),(0,0,0,0))
    save(wid+'_leaves',im)
for wid,c in (('oak',(70,144,52)),('birch',(120,176,80)),('pine',(40,104,66))):
    im,d=blank(); d.line((7,9,7,15),fill=bark+(255,),width=2)
    d.ellipse((3,2,12,10),fill=c+(255,)); d.point([(5,4),(9,5),(7,7)],fill=(200,230,150,255)); save(wid+'_sapling',im)
COL={'white':'#ecebe6','grey':'#8b8e93','black':'#27282d','red':'#b83a35','orange':'#de7a28','yellow':'#e8c334','green':'#4f9138',
 'cyan':'#2a9aa3','blue':'#3457b0','purple':'#7b45a8','pink':'#dc7ca0','brown':'#7d5232'}
for i,(n,h) in enumerate(COL.items()):
    c=hexc(h); im=noise(c,7,300+i)
    for y in range(0,16,4):
        for x in range((y//4)%2*2,16,4):
            p=im.getpixel((x,y)); im.putpixel((x,y),tuple(min(255,v+22) for v in p[:3])+(255,))
    save('fabric_'+n,im); save('concrete_'+n,noise(c,3,320+i))
    g=Image.new('RGBA',(16,16),c+(120,)); frame(g,c); ImageDraw.Draw(g).line((3,6,6,3),fill=(255,255,255,170)); save('glass_'+n,g)
    im,d=blank(); d.polygon([(3,12),(8,4),(13,12)],fill=c+(255,),outline=(20,20,24,255)); d.line((3,13,13,13),fill=c+(255,)); save('dye_'+n,im)
im,d=blank(); d.rectangle((7,7,8,15),fill=bark+(255,)); d.rectangle((6,3,9,7),fill=(255,170,40,255)); d.rectangle((7,4,8,6),fill=(255,240,150,255)); save('torch',im)
im,d=blank(); d.line((3,0,3,15),fill=bark+(255,),width=2); d.line((11,0,11,15),fill=bark+(255,),width=2)
for y in (2,6,10,14): d.line((3,y,12,y),fill=wood+(255,),width=2)
save('ladder',im)
im=Image.open(T+'af_oak_planks.png').copy(); d=ImageDraw.Draw(im); r=random.Random(400)
for y0 in (1,9):
    d.rectangle((1,y0,14,y0+5),fill=(58,40,26,255)); x=1
    while x<14:
        w=r.choice((1,2)); d.rectangle((x,y0+r.randint(0,1),x+w-1,y0+5),fill=r.choice([(176,58,52),(58,104,170),(72,138,72),(206,170,66),(120,72,150)])+(255,)); x+=w+0
save('bookshelf',im)
for wid in ('oak','birch','pine'):
    base=Image.open(T+'af_%s_planks.png'%wid).convert('RGBA'); edge=(70,48,30)
    top=frame(base.copy(),edge); d=ImageDraw.Draw(top)
    for bx in ((3,3,6,9),(9,3,12,9)): d.rectangle(bx,fill=(0,0,0,0),outline=edge+(255,))
    bot=frame(base.copy(),edge); d=ImageDraw.Draw(bot); d.rectangle((3,5,12,12),outline=edge+(255,)); d.rectangle((12,0,13,1),fill=(230,200,90,255))
    save('door_%s_top'%wid,top); save('door_%s_bottom'%wid,bot)
    it=Image.new('RGBA',(16,16),(0,0,0,0)); it.paste(top.resize((8,8),Image.NEAREST),(4,0)); it.paste(bot.resize((8,8),Image.NEAREST),(4,8)); save('door_%s_item'%wid,it)
c=frame(noise((158,110,60),7,410),(70,46,26)); save('chest_top',c.copy())
s=c.copy(); ImageDraw.Draw(s).line((0,5,15,5),fill=(70,46,26,255)); save('chest_side',s)
f=s.copy(); ImageDraw.Draw(f).rectangle((7,4,8,8),fill=(230,200,90,255)); save('chest_front',f)
im,d=blank(); d.rectangle((1,2,14,10),fill=wood+(255,),outline=bark+(255,)); d.line((3,5,12,5),fill=bark+(255,)); d.line((3,7,10,7),fill=bark+(255,)); d.rectangle((7,11,8,15),fill=bark+(255,)); save('sign',im)
b=noise((176,52,56),7,420); d=ImageDraw.Draw(b); d.rectangle((1,0,14,4),fill=(236,234,228,255)); save('bed_top',b)
b=noise((176,52,56),7,421); ImageDraw.Draw(b).rectangle((0,11,15,15),fill=wood+(255,)); save('bed_side',b)
fs=lines(noise((108,110,116),10,430),[0,8],[(0,0,8),(8,8,15)],(72,74,80,255)); save('furnace_side',fs); save('furnace_top',frame(noise((108,110,116),8,431),(72,74,80)))
for n,c in (('furnace_front',(30,30,34)),('furnace_front_lit',(255,150,40))):
    im=fs.copy(); d=ImageDraw.Draw(im); d.rectangle((3,7,12,13),fill=c+(255,),outline=(50,50,56,255))
    if 'lit' in n: d.rectangle((5,10,10,12),fill=(255,230,120,255))
    d.rectangle((4,2,11,4),fill=(50,50,56,255)); save(n,im)
for s,h in enumerate((4,7,11,14),1):
    im,d=blank()
    for x in (2,5,8,11,14):
        d.line((x,15,x,16-h),fill=((90,160,60) if s<4 else (196,164,60))+(255,))
        if s>=3: d.rectangle((x-1,16-h,x,16-h+2),fill=((150,180,70) if s==3 else (232,200,80))+(255,))
    save('wheat_%d'%s,im)
def blob(n,c,pts):
    im,d=blank(); d.polygon(pts,fill=c+(255,),outline=(28,24,24,255)); d.line((5,6,7,5),fill=(255,255,255,180)); save(n,im); return im
im,d=blank()
for x,y in ((4,5),(10,4),(7,9),(12,11),(3,12)): d.ellipse((x-1,y-1,x+1,y+1),fill=(196,176,90,255),outline=(96,80,40,255))
save('seeds',im)
im,d=blank()
for x in (5,8,11):
    d.line((x,15,8,8),fill=(196,164,60,255)); d.ellipse((x-2,2,x+1,9),fill=(232,200,80,255),outline=(130,100,30,255))
save('wheat',im)
a=blob('apple',(206,48,44),[(3,6),(6,4),(8,5),(10,4),(13,6),(12,12),(9,14),(7,14),(4,12)]); ImageDraw.Draw(a).line((8,5,9,2),fill=bark+(255,)); save('apple',a)
blob('bread',(198,142,70),[(2,8),(5,5),(11,5),(14,8),(13,11),(3,11)]); blob('raw_meat',(206,92,104),[(3,5),(10,3),(13,7),(11,12),(5,13),(2,9)])
blob('cooked_meat',(138,80,44),[(3,5),(10,3),(13,7),(11,12),(5,13),(2,9)]); blob('egg',(238,228,206),[(8,3),(11,6),(12,10),(10,13),(6,13),(4,10),(5,6)])
blob('baked_egg',(236,196,110),[(8,3),(11,6),(12,10),(10,13),(6,13),(4,10),(5,6)]); blob('iron_ingot',(214,216,222),[(2,10),(5,6),(14,6),(11,10)])
blob('charcoal',(58,48,44),[(8,2),(13,7),(11,13),(4,12),(2,6)])
for kind,mat in (('iron',(214,216,222)),('crystal',(90,232,226)),('wood',wood),('stone',stone)):
    for t in ('pickaxe','axe','shovel','sword','hoe'):
        if t=='hoe' and kind not in ('wood','iron'): continue
        if kind in ('wood','stone') and t in ('pickaxe','axe','shovel'): continue
        im,d=blank(); h=bark+(255,); m=mat+(255,)
        if t=='sword': d.line((5,10,13,2),fill=m,width=3); d.line((3,8,8,13),fill=h,width=2); d.line((2,14,5,11),fill=h,width=2)
        else:
            d.line((3,14,11,5),fill=h,width=2)
            if t=='pickaxe': d.line((4,3,9,2),fill=m,width=2); d.line((9,2,13,6),fill=m,width=2); d.line((13,6,13,11),fill=m,width=2)
            elif t=='axe': d.polygon([(8,2),(14,6),(12,10),(10,6),(7,5)],fill=m)
            elif t=='shovel': d.ellipse((9,1,15,7),fill=m)
            else: d.line((6,3,12,3),fill=m,width=3); d.line((12,3,12,7),fill=m,width=2)
        save(kind+'_'+t,im)
for n,c in (('food',(196,128,60)),('food_gone',(60,56,56))):
    im,d=blank(); d.ellipse((2,2,11,11),fill=c+(255,),outline=(20,14,10,255)); d.line((9,9,13,13),fill=(232,226,210,255) if n=='food' else c+(255,),width=2); save(n,im)
# UI panel and buttons
def nine(n,fill,edge,hi,size=32):
    im=Image.new('RGBA',(size,size),(0,0,0,0)); d=ImageDraw.Draw(im)
    d.rounded_rectangle((0,0,size-1,size-1),radius=5,fill=fill,outline=edge,width=2); d.line((5,3,size-6,3),fill=hi)
    im.save(T+n+'.png')
nine('af_panel',(20,25,36,235),(255,200,72,255),(70,82,110,255),48)
nine('af_btn',(52,64,92,255),(16,20,30,255),(96,112,150,255)); nine('af_btn_hover',(74,92,130,255),(255,200,72,255),(130,150,190,255)); nine('af_btn_press',(38,46,68,255),(255,200,72,255),(52,64,92,255))
# creature atlases: 4 quadrants = body, face, head, legs
def atlas(n,body,head,leg,eye,extra):
    im=Image.new('RGBA',(32,32))
    for (ox,oy),c,s in (((0,0),body,500),((16,0),head,501),((0,16),head,502),((16,16),leg,503)): im.paste(noise(c,9,s),(ox,oy))
    d=ImageDraw.Draw(im)
    for x in (19,26): d.rectangle((x,5,x+2,7),fill=eye+(255,))
    extra(d); im.save(T+'af_mob_'+n+'.png')
atlas('woolly',(230,228,220),(196,170,150),(120,100,90),(30,30,34),lambda d:d.rectangle((22,10,25,12),fill=(150,110,100,255)))
atlas('clucker',(236,232,220),(236,232,220),(230,160,40),(30,30,34),lambda d:(d.rectangle((21,9,26,12),fill=(232,156,36,255)),d.rectangle((22,0,25,3),fill=(200,50,46,255))))
atlas('gloom',(48,40,66),(60,50,84),(34,28,48),(150,255,210),lambda d:d.line((20,12,27,12),fill=(20,16,30,255)))
# creature models made of boxes (node units, front = +Z)
MD=ROOT+'/games/afcraft/mods/afcraft/models/'
def model(name,boxes):
    V=[];VT=[];F=[]
    Q={'body':(0,0),'face':(1,0),'head':(0,1),'legs':(1,1)}
    for (x0,y0,z0,x1,y1,z1,tex,front) in boxes:
        faces={'+z':[(x1,y0,z1),(x0,y0,z1),(x0,y1,z1),(x1,y1,z1)],'-z':[(x0,y0,z0),(x1,y0,z0),(x1,y1,z0),(x0,y1,z0)],
               '+x':[(x1,y0,z0),(x1,y0,z1),(x1,y1,z1),(x1,y1,z0)],'-x':[(x0,y0,z1),(x0,y0,z0),(x0,y1,z0),(x0,y1,z1)],
               '+y':[(x0,y1,z0),(x1,y1,z0),(x1,y1,z1),(x0,y1,z1)],'-y':[(x0,y0,z1),(x1,y0,z1),(x1,y0,z0),(x0,y0,z0)]}
        for k,pts in faces.items():
            t=front if (k=='+z' and front) else tex
            qx,qy=Q[t]; u0,v0=qx*.5+.01,(1-qy)*.5+.01; uv=[(u0,v0),(u0+.48,v0),(u0+.48,v0+.48),(u0,v0+.48)]
            n=len(V); V+=pts; VT+=uv; F.append([n+1,n+2,n+3,n+4])
    with open(MD+'af_'+name+'.obj','w') as f:
        for p in V: f.write('v %.3f %.3f %.3f\n'%p)
        for p in VT: f.write('vt %.3f %.3f\n'%p)
        for q in F: f.write('f '+' '.join('%d/%d'%(i,i) for i in q)+'\n')
def legs(dx,dz,w,h,tex='legs'): return [(sx*dx-w,0,sz*dz-w,sx*dx+w,h,sz*dz+w,tex,None) for sx in (-1,1) for sz in (-1,1)]
model('woolly',[(-.33,.3,-.42,.33,.85,.32,'body',None),(-.2,.55,.3,.2,.98,.62,'head','face')]+legs(.2,.24,.09,.32))
model('clucker',[(-.18,.2,-.22,.18,.48,.16,'body',None),(-.12,.4,.1,.12,.68,.3,'head','face'),(-.1,0,-.04,-.05,.22,.02,'legs',None),(.05,0,-.04,.1,.22,.02,'legs',None)])
model('gloom',[(-.26,.6,-.18,.26,1.15,.18,'body',None),(-.24,1.15,-.22,.24,1.58,.22,'head','face'),(-.22,0,-.1,-.04,.62,.1,'legs',None),(.04,0,-.1,.22,.62,.1,'legs',None),(-.4,.55,-.08,-.26,1.1,.08,'legs',None),(.26,.55,-.08,.4,1.1,.08,'legs',None)])
snd('af_eat',.22,6,14,seed=8); snd('af_woolly',.35,10,7,260,9); snd('af_clucker',.18,4,16,900,10); snd('af_gloom',.45,20,6,90,11)

# ---------------- main menu art ----------------
MA=ROOT+'/menu/afcraft/'
def nine2(n,fill,edge,hi,size=40):
    im=Image.new('RGBA',(size,size),(0,0,0,0)); d=ImageDraw.Draw(im)
    d.rounded_rectangle((0,0,size-1,size-1),radius=8,fill=fill,outline=edge,width=3); d.line((8,4,size-9,4),fill=hi,width=2)
    im.save(MA+n+'.png')
nine2('panel',(16,21,32,225),(96,112,150,255),(56,68,96,255),64)
nine2('btn',(40,50,74,240),(120,138,180,255),(78,94,130,255)); nine2('btn_hover',(62,78,114,250),(255,204,80,255),(110,130,176,255)); nine2('btn_press',(30,38,58,255),(255,204,80,255),(40,50,74,255))
nine2('gold',(226,152,30,255),(255,226,140,255),(255,208,100,255)); nine2('gold_hover',(244,172,46,255),(255,250,220,255),(255,226,140,255)); nine2('gold_press',(190,122,20,255),(255,226,140,255),(226,152,30,255))
# blocky logo
GL={'A':["01110","10001","10001","11111","10001","10001","10001"],'F':["11111","10000","10000","11110","10000","10000","10000"],
 'C':["01111","10000","10000","10000","10000","10000","01111"],'R':["11110","10001","10001","11110","10100","10010","10001"],
 'T':["11111","00100","00100","00100","00100","00100","00100"]}
S=22; W=(7*5+6)*S+40; H=7*S+50; logo=Image.new('RGBA',(W,H),(0,0,0,0)); d=ImageDraw.Draw(logo); r=random.Random(5)
cells=[(20+(i*6+x)*S,16+y*S,y) for i,ch in enumerate('AFCRAFT') for y,row in enumerate(GL[ch]) for x,v in enumerate(row) if v=='1']
for x,y,row in cells: d.rectangle((x-6,y-6,x+S+5,y+S+5),fill=(14,18,28,255))
for x,y,row in cells: d.rectangle((x+6,y+10,x+S+5,y+S+11),fill=(14,18,28,255))
for x,y,row in cells:
    base=(112,190,70) if row<2 else (224,150,44) if row<5 else (184,104,36); j=r.randint(-12,12)
    c=tuple(max(0,min(255,v+j)) for v in base)
    d.rectangle((x,y,x+S-1,y+S-1),fill=c+(255,)); d.line((x,y,x+S-1,y),fill=tuple(min(255,v+50) for v in c)+(255,),width=3); d.line((x,y+S-2,x+S-1,y+S-2),fill=tuple(int(v*.7) for v in c)+(255,),width=2)
logo.save(MA+'logo.png')

# builder wand
im,d=blank(); d.line((3,13,10,6),fill=(120,80,48,255),width=2); d.rectangle((9,2,13,6),fill=(90,232,226,255),outline=(30,90,100,255)); d.point([(6,3),(14,9),(12,1)],fill=(255,240,160,255)); save('wand',im)

# villagers
def villager(job,robe,hat):
    atlas('villager_'+job,robe,(214,164,128),(96,72,56),(40,30,30),lambda d:(d.rectangle((16,0,31,3),fill=hat+(255,)),d.rectangle((22,9,25,11),fill=(176,122,96,255)),d.line((21,13,26,13),fill=(120,70,60,255))))
    model('villager_'+job,[(-.28,.55,-.18,.28,1.2,.18,'body',None),(-.23,1.2,-.22,.23,1.68,.22,'head','face'),(-.2,0,-.1,-.03,.56,.1,'legs',None),(.03,0,-.1,.2,.56,.1,'legs',None),(-.4,.62,-.09,-.28,1.16,.09,'body',None),(.28,.62,-.09,.4,1.16,.09,'body',None)])
villager('farmer',(92,134,68),(214,180,90)); villager('mason',(128,128,136),(150,84,60)); villager('trader',(112,72,150),(226,176,60))
