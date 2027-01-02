#!/usr/bin/env python3
"""Puts the AFCRAFT icon into a ready-built Windows program, in place of the icon it came with.
Usage: patch_exe_icon.py AFCRAFT.exe   (needs pefile and Pillow)"""
import os, sys, struct, pefile
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
art = Image.open(ROOT + '/tools/art/app_icon.png').convert('RGBA')
path = sys.argv[1]
pe = pefile.PE(path)
data = bytearray(open(path, 'rb').read())
done = 0
for kind in pe.DIRECTORY_ENTRY_RESOURCE.entries:
    if kind.id != 3: continue
    for entry in kind.directory.entries:
        for lang in entry.directory.entries:
            at = pe.get_offset_from_rva(lang.data.struct.OffsetToData)
            size = lang.data.struct.Size
            head, w, h2, planes, bits = struct.unpack_from('<IiiHH', data, at)
            mask = (w + 31) // 32 * 4 * w
            assert head == 40 and bits == 32 and h2 == 2 * w and size == 40 + w * w * 4 + mask, 'unexpected icon format'
            px = art.resize((w, w), Image.LANCZOS).transpose(Image.FLIP_TOP_BOTTOM).tobytes('raw', 'BGRA')
            data[at + 40:at + size] = px + bytes(mask)
            done += 1
assert done, 'no icon found'
pe.close()
open(path, 'wb').write(data)
print('icons replaced:', done)
