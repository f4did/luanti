import re, zipfile, pathlib, shutil, io
from PIL import Image
root = pathlib.Path('apk'); game = pathlib.Path('/home/claude/afcraft/games/afcraft')
NEW = 'org.afcraft.game'
m = (root/'AndroidManifest.xml').read_text()
m = m.replace('package="net.minetest.minetest"', f'package="{NEW}"')
for suf in ('DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION',): m = m.replace('net.minetest.minetest.'+suf, NEW+'.'+suf)
m = re.sub(r'android:authorities="net\.minetest\.minetest\.', f'android:authorities="{NEW}.', m)
(root/'AndroidManifest.xml').write_text(m)
for f in root.glob('smali*/**/*.smali'):
    s = f.read_text(); t = s
    for suf in ('fileprovider', 'documents'):
        t = t.replace(f'"net.minetest.minetest.{suf}"', f'"{NEW}.{suf}"')
    if t != s: f.write_text(t); print('patched', f)
x = root/'res/values/strings.xml'; x.write_text(x.read_text().replace('<string name="label">Luanti</string>', '<string name="label">AFCRAFT</string>'))
Image.open(game/'menu/icon.png').save(root/'res/mipmap/ic_launcher.png')
menu = pathlib.Path('/home/claude/afcraft/menu')
overlay = {'builtin/mainmenu/' + p.relative_to(menu).as_posix(): p for p in menu.rglob('*') if p.is_file()}
overlay.update({'games/afcraft/' + p.relative_to(game).as_posix(): p for p in game.rglob('*') if p.is_file()})
src = root/'assets/assets.zip'; tmp = root/'assets/new.zip'
with zipfile.ZipFile(src) as zi, zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED) as zo:
    have = set(zi.namelist())
    for i in zi.infolist():
        if i.filename not in overlay and i.filename != 'builtin/mainmenu/afcraft/background.png': zo.writestr(i, zi.read(i))
    for name, p in sorted(overlay.items()):
        for d in reversed(pathlib.PurePosixPath(name).parents):
            if str(d) != '.' and str(d)+'/' not in have:
                have.add(str(d)+'/'); zo.writestr(zipfile.ZipInfo(str(d)+'/'), b'')
        zo.write(p, name)
tmp.replace(src)

# a higher version code makes the app unpack the new game files over the old ones
OLD, NEWCODE = 5180117, 5180118
n = 0
for f in root.glob('smali*/net/minetest/minetest/*.smali'):
    s = f.read_text(); n += s.count(hex(OLD)); f.write_text(s.replace(hex(OLD), hex(NEWCODE)))
assert n == 4, n
y = root/'apktool.yml'; t = y.read_text(); assert str(OLD) in t; y.write_text(t.replace(str(OLD), str(NEWCODE)))

# start-up splash: dark screen with the AFCRAFT logo
logo = Image.open(menu/'afcraft/logo.png')
word = logo.resize((420, round(420 * logo.height / logo.width)), Image.LANCZOS).convert('RGBA')
emblem = Image.open(menu/'afcraft/emblem.png').convert('RGBA').resize((180, 180), Image.LANCZOS)
splash = Image.new('RGBA', (420, 196 + word.height), (0, 0, 0, 0))
splash.alpha_composite(emblem, (120, 0)); splash.alpha_composite(word, (0, 196))
splash.save(root/'res/drawable/background.png')
(root/'res/drawable/bg.xml').write_text("""<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
  <item><shape><solid android:color="#101623"/></shape></item>
  <item><bitmap android:src="@drawable/background" android:gravity="center"/></item>
</layer-list>
""")
