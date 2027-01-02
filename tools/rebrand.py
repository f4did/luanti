#!/usr/bin/env python3
"""Turn a clean Luanti 5.18.1 checkout into the AFCRAFT source tree.

usage: rebrand.py ENGINE_DIR

Visible names become AFCRAFT. Copyright lines, licence files and the licence
credit are kept, as the engine's LGPL-2.1-or-later licence requires.
"""
import pathlib, re, shutil, sys
from PIL import Image

REPO = pathlib.Path(__file__).resolve().parents[1]
E = pathlib.Path(sys.argv[1]).resolve()

def edit(path, *pairs, required=True):
    p = E / path
    s = p.read_text(encoding="utf-8")
    for old, new in pairs:
        if required and old not in s:
            sys.exit(f"rebrand: {old!r} not found in {path}")
        s = s.replace(old, new)
    p.write_text(s, encoding="utf-8")

NAMES = re.compile(r"(?<![A-Za-z_])(Luanti|Minetest)(?![A-Za-z_])(?! Game)")
KEEP = re.compile(r"Copyright|SPDX|\(C\)|https?://")

# translators add endings to the name ("Luantia"); drop those with the name
INFLECTED = re.compile(r"(?<![A-Za-z_])(Luanti|Minetest)[a-zäöõ]{0,4}(?![A-Za-z_])(?! Game)")

def rename_text(p):
    pattern = INFLECTED if p.suffix in (".po", ".xml") else NAMES
    out = []
    for line in p.read_text(encoding="utf-8").split("\n"):
        out.append(line if KEEP.search(line) else pattern.sub("AFCRAFT", line))
    p.write_text("\n".join(out), encoding="utf-8")

# program name
edit("src/CMakeLists.txt", ("project(luanti)", "project(afcraft)"))
edit("CMakeLists.txt", ("project(luanti)", "project(afcraft)"),
     ('set(PROJECT_NAME_CAPITALIZED "Luanti")', 'set(PROJECT_NAME_CAPITALIZED "AFCRAFT")'))
for d in (E / "po").iterdir():
    if (d / "luanti.po").exists():
        (d / "luanti.po").rename(d / "afcraft.po")
if (E / "po/luanti.pot").exists():
    (E / "po/luanti.pot").rename(E / "po/afcraft.pot")

# words shown to players
for p in [*E.glob("po/*/afcraft.po"), *E.glob("po/*.pot"), *E.glob("builtin/**/*.lua"),
          E / "builtin/settingtypes.txt", *E.glob("android/app/src/main/res/values*/strings.xml")]:
    rename_text(p)
edit("misc/luanti.exe.manifest", ('name="luanti"', 'name="afcraft"'))
edit("builtin/mainmenu/dlg_config_world.lua",
     ('"button[9,7;2.5,0.5;btn_config_world_cdb;" ..\n\t\tfgettext("Find More Mods") .. "]"', '""'), required=False)

# game and menu
shutil.copytree(REPO / "games/afcraft", E / "games/afcraft", dirs_exist_ok=True)
shutil.copytree(REPO / "menu", E / "builtin/mainmenu", dirs_exist_ok=True)

# icons and logo
icon = Image.open(REPO / "games/afcraft/menu/icon.png").convert("RGBA")
big = icon.resize((256, 256), Image.LANCZOS)
big.save(E / "misc/luanti-icon.ico", sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
icon.resize((128, 128), Image.LANCZOS).save(E / "misc/luanti-xorg-icon-128.png")
shutil.copy(REPO / "tools/art/wordmark.png", E / "textures/base/pack/logo.png")  # name only inside the app

# Android: package, library, data folder, labels, icon
java = E / "android/app/src/main/java"
(java / "org/afcraft").mkdir(parents=True, exist_ok=True)
shutil.move(java / "net/minetest/minetest", java / "org/afcraft/game")
(java / "org/afcraft/game/LuantiDocumentsProvider.java").rename(java / "org/afcraft/game/AfcraftDocumentsProvider.java")
for p in [*E.glob("android/**/*.java"), *E.glob("android/**/*.xml"), *E.glob("android/**/*.gradle"), *E.glob("android/**/*.pro"),
          *E.glob("src/**/*.cpp"), *E.glob("src/**/*.h")]:
    s = p.read_text(encoding="utf-8", errors="surrogateescape")
    t = (s.replace("net.minetest.minetest", "org.afcraft.game").replace("net/minetest/minetest", "org/afcraft/game")
          .replace("net_minetest_minetest", "org_afcraft_game").replace("LuantiDocumentsProvider", "AfcraftDocumentsProvider"))
    if t != s:
        p.write_text(t, encoding="utf-8", errors="surrogateescape")
edit("android/settings.gradle", ('"Luanti"', '"AFCRAFT"'))
edit("android/app/build.gradle", ("luanti.mo", "afcraft.mo"), ("luanti.po", "afcraft.po"), required=False)
edit("android/app/build.gradle",
     ("versionCode versionMajor * 1000000 + versionMinor * 10000 + versionPatch * 100 + versionBuild",
      "versionCode 5180219"))
edit("android/app/src/main/java/org/afcraft/game/GameActivity.java",
     ('"/libluanti.so"', '"/libafcraft.so"'), ('"luanti"', '"afcraft"'))
edit("android/app/build.gradle",
     ('versionName "${versionMajor}.${versionMinor}.${versionPatch}"', 'versionName "0.24"'),
     ('from "${projRoot}/textures/base/pack" into "${assetsFolder}/textures/base/pack"\n\t\t}',
      'from "${projRoot}/textures/base/pack" into "${assetsFolder}/textures/base/pack"\n\t\t}\n'
      '\t\tcopy {\n\t\t\tfrom "${projRoot}/games/afcraft" into "${assetsFolder}/games/afcraft"\n\t\t}'))
# keep existing worlds: move the old data folder to its new name once
utils = "android/app/src/main/java/org/afcraft/game/Utils.java"
edit(utils, ('return createDirs(extDir, "Minetest");',
     'File old = new File(extDir, "Minetest");\n'
     '\t\tFile now = new File(extDir, "AFCRAFT");\n'
     '\t\tif (old.isDirectory() && !now.exists() && !old.renameTo(now))\n'
     '\t\t\treturn old; // never lose worlds if the move fails\n'
     '\t\treturn createDirs(extDir, "AFCRAFT");'))
edit("android/app/src/main/res/xml/filepaths.xml",
     ('<external-files-path path="Minetest/" name="minetest" />',
      '<external-files-path path="AFCRAFT/" name="afcraft" />\n\t<external-files-path path="Minetest/" name="afcraft_old" />'))
res = E / "android/app/src/main/res"
for p in res.glob("mipmap*/ic_launcher*.png"):
    size = Image.open(p).size
    icon.resize(size, Image.LANCZOS).save(p)

with open(E / "CMakeLists.txt", "a", encoding="utf-8") as f:
    f.write('\ninstall(DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/games/afcraft" DESTINATION "${SHAREDIR}/games/" COMPONENT "Runtime")\n'
            'install(FILES "AFCRAFT-NOTICE.txt" "COPYING.LESSER" "LICENSE.txt" DESTINATION "${DOCDIR}" COMPONENT "Docs")\n')

(E / "AFCRAFT-NOTICE.txt").write_text(
    "AFCRAFT is built on a modified copy of the Luanti engine, version 5.18.1\n"
    "(https://github.com/luanti-org/luanti), LGPL-2.1-or-later. See COPYING.LESSER\n"
    "and LICENSE.txt. The changes are made by tools/rebrand.py in the AFCRAFT source.\n")

left = [str(p.relative_to(E)) for p in E.glob("android/**/strings.xml") if NAMES.search(p.read_text())]
if left:
    sys.exit(f"rebrand: names left in {left}")
print("rebrand: done")
