# The app icon is the owner's artwork (art/app_icon.png), whole: no crop, border or redraw.
# Inside the app only the AFCRAFT name is shown (art/wordmark.png).
import os
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

Image.open(ROOT + '/tools/art/app_icon.png').convert('RGB').resize((512, 512), Image.LANCZOS).save(
    ROOT + '/games/afcraft/menu/icon.png')
name = Image.open(ROOT + '/menu/afcraft/logo.png').convert('RGBA')
k = 384 // name.width if name.width <= 384 else 0
name = name.resize((name.width * k, name.height * k) if k else (384, round(384 * name.height / name.width)), Image.NEAREST)
mark = Image.new('RGBA', (384, 384), (0, 0, 0, 0))
mark.alpha_composite(name, ((384 - name.width) // 2, (384 - name.height) // 2))
mark.save(ROOT + '/tools/art/wordmark.png')
