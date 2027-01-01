# Touch controls drawn by the game (0.19). The engine's own button pictures are
# replaced with empty ones so that only what AFCRAFT draws is seen.
import os
from PIL import Image, ImageDraw
A = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/games/afcraft/mods/afcraft/'
T = A + 'textures/'
for n in ('jump_btn', 'down', 'aux1_btn', 'overflow_btn', 'joystick_off', 'joystick_bg', 'joystick_center', 'zoom'):
    Image.new('RGBA', (8, 8), (0, 0, 0, 0)).save(T + n + '.png')
W = (255, 255, 255, 190)
def btn(name, draw, back=(20, 24, 40, 90)):
    im = Image.new('RGBA', (256, 256)); d = ImageDraw.Draw(im)
    if back: d.ellipse((12, 12, 244, 244), fill=back, outline=(255, 255, 255, 110), width=8)
    draw(d); im.resize((128, 128), Image.LANCZOS).save(T + 'af_touch_' + name + '.png')
btn('up', lambda d: d.polygon([(128, 60), (196, 148), (154, 148), (154, 196), (102, 196), (102, 148), (60, 148)], fill=W))
btn('down', lambda d: d.polygon([(128, 196), (196, 108), (154, 108), (154, 60), (102, 60), (102, 108), (60, 108)], fill=W))
def run(d):
    for y in (66, 130): d.line([(72, y + 48), (128, y), (184, y + 48)], fill=W, width=24, joint='curve')
btn('run', run)
def menu(d):
    for x in (76, 128, 180): d.ellipse((x - 18, 110, x + 18, 146), fill=W)
btn('menu', menu)
def leave(d):  # a door with an arrow going out
    d.rounded_rectangle((62, 54, 142, 202), 10, outline=W, width=16)
    d.line([(108, 128), (204, 128)], fill=(255, 196, 70, 230), width=22)
    d.polygon([(180, 90), (228, 128), (180, 166)], fill=(255, 196, 70, 230))
btn('exit', leave)
btn('stick', lambda d: d.ellipse((92, 92, 164, 164), outline=(255, 255, 255, 60), width=6), (20, 24, 40, 60))
btn('knob', lambda d: d.ellipse((24, 24, 232, 232), fill=(255, 255, 255, 120), outline=(255, 255, 255, 190), width=16), None)
