"""Packs the finer pictures (assets/neu, 256 px per cell) into a second atlas: python3 werkzeuge/packen_neu.py [OUT] [zusatz]
The classic atlas stays as it is, the game can switch between the two.
With "zusatz" it packs assets/zusatz instead: the pictures that both sets share."""
import json, glob, os, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageEnhance
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); out_dir = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else 'spiel'; F = 2; SET = sys.argv[2] if len(sys.argv) > 2 else 'neu'
def one(f):
    im = Image.open(f[:-4]+'png').convert('RGBA'); a = im.getchannel('A').point(lambda q: 0 if q < 10 else q); im = ImageEnhance.Color(im.convert('RGB')).enhance(1.22); im.putalpha(a); bb = a.getbbox() or (0, 0, 1, 1)
    solid = a.point(lambda q: 255 if q > 190 else 0).getbbox() or bb # without the shadow, for the buttons
    return os.path.basename(f)[:-5], im.crop(bb), bb, [solid[0]-bb[0], solid[1]-bb[1], solid[2]-solid[0], solid[3]-solid[1]], json.load(open(f))
with ThreadPoolExecutor(8) as p: S = sorted(p.map(one, glob.glob(f'assets/{SET}/*.json')), key=lambda q: -q[1].height)
W, G = 10240 if SET == 'neu' else 6144, 12; U = 4; sky = [G]*(W//U); out = {}; place = [] # the skyline: lowest free line for every 4 pixels of width
for n, im, bb, solid, v in S:
    k = -(-(im.width+G)//U); best = min((max(sky[a:a+k]), a) for a in range(G//U, W//U-k+1, 2)); y, x = best[0], best[1]*U; sky[best[1]:best[1]+k] = [y+im.height+G]*k
    out[n] = dict(r=[x, y, im.width, im.height], o=[bb[0]/F-v['cx'], bb[1]/F-v['cy']], s=v['s'], e=v['e'], b=solid); place.append((im, x, y))
H = (max(sky)+7)//8*8; assert H <= 16383, H
A = Image.new('RGBA', (W, H)); [A.paste(im, (x, y)) for im, x, y in place]; A.save(f'{out_dir}/grafik/atlas_{SET}.webp', quality=92, alpha_quality=100, method=4)
json.dump(out, open(f'{out_dir}/daten/atlas_{SET}.json', 'w'), separators=(',', ':'))
old = json.load(open('spiel/daten/atlas.json')); print(len(out), 'sprites', A.size, os.path.getsize(f'{out_dir}/grafik/atlas_{SET}.webp')>>20, 'MB, missing', sorted(set(old)-set(out)) if SET == 'neu' else '-')
