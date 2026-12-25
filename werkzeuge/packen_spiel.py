"""Builds the sprite atlas and the test map (the game draws its terrain itself, see spiel/boden.gd) for the Godot project: python3 werkzeuge/packen_spiel.py flusstal"""
import json, glob, os, sys, shutil
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageEnhance
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); city = sys.argv[1]; out_dir = os.path.abspath(sys.argv[2]) if len(sys.argv) > 2 else 'spiel'
meta = {}; [meta.update(json.load(open(f))) for f in sorted(glob.glob('assets/roh/meta*.json'), key=lambda f: ('x' in os.path.basename(f), f))]
def one(n):
    im = Image.open(f'assets/roh/{n}.png').convert('RGBA'); a = im.getchannel('A').point(lambda q: 0 if q < 10 else q); bb = a.getbbox() or (0, 0, 1, 1)
    im = ImageEnhance.Contrast(ImageEnhance.Color(im.convert('RGB')).enhance(1.18)).enhance(1.07); im.putalpha(a); return n, im.crop(bb), bb
with ThreadPoolExecutor(8) as p: S = sorted(p.map(one, meta), key=lambda q: -q[1].height)
W, P = 4096, 12; x = y = P; row = 0; out = {}; place = []
for n, im, bb in S:
    if x+im.width+P > W: x = P; y += row+P; row = 0
    v = meta[n]; iw, ih = Image.open(f'assets/roh/{n}.png').size
    if (iw, ih) != (v['w'], v['h']): v['cx'], v['cy'] = iw/2, ih-v['s']*32-20 # picture is newer than its notes
    out[n] = dict(r=[x, y, im.width, im.height], o=[bb[0]-v['cx'], bb[1]-v['cy']], s=v['s'], e=v['e']); place.append((im, x, y)); x += im.width+P; row = max(row, im.height)
A = Image.new('RGBA', (W, (y+row+P+7)//8*8)); [A.paste(im, (x, y)) for im, x, y in place]; A.save(f'{out_dir}/grafik/atlas.png', compress_level=3)
json.dump(out, open(f'{out_dir}/daten/atlas.json', 'w'), separators=(',', ':')); shutil.copy(f'assets/karten/{city}.json', f'{out_dir}/daten/karte.json')
print(len(out), 'sprites', A.size)
