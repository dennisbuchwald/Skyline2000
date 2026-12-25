"""Packs the pictures of one set into an atlas: python3 werkzeuge/packen_neu.py OUT SET
SET is neu (256 px per cell), alt (the classic look, 128 px), zusatz (shared by both) or leben (vehicles and people).
Beside atlas_SET.webp it writes atlas_SET_d.webp (red height, green lights, blue snow and sun) and hoehe_SET.png (heights from above)."""
import json, glob, os, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageEnhance, ImageFilter
Image.MAX_IMAGE_PIXELS = None
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); out_dir = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else 'spiel'; SET = sys.argv[2] if len(sys.argv) > 2 else 'neu'
DIR = dict(neu='neu15', alt='roh15', zusatz='zusatz15', leben='leben')[SET]; F = dict(neu=2, alt=1, zusatz=2, leben=4)[SET]; W = dict(neu=10240, alt=4096, zusatz=6144, leben=4096)[SET]; SOFT = SET == 'leben'
if SET == 'alt': META = {}; [META.update(json.load(open(f))) for f in sorted(glob.glob(f'assets/{DIR}/meta*.json'))]
else: META = {os.path.basename(f)[:-5]: json.load(open(f)) for f in glob.glob(f'assets/{DIR}/*.json')}
OLD = ('c0_', 'c1_', 'lk', 'mu', 'bu', 'sb_', 'tr', 'bk') if SET != 'leben' else ()
def one(n):
	f = f'assets/{DIR}/{n}'; im = Image.open(f+'.png').convert('RGBA'); a = im.getchannel('A').point(lambda q: 0 if q < 10 else q)
	if SOFT: a = a.point(lambda q: q if q > 235 else int(q*.72)) # the little shadow under wheels and feet
	im = ImageEnhance.Color(im.convert('RGB')).enhance(1.18 if SET == 'alt' else 1.22); im = ImageEnhance.Contrast(im).enhance(1.07) if SET == 'alt' else im; im.putalpha(a); bb = a.getbbox() or (0, 0, 1, 1)
	d = Image.open(f+'_d.png').convert('RGBA'); wide = d.convert('RGB').filter(ImageFilter.MaxFilter(5)); wide.paste(d.convert('RGB'), (0, 0), d.getchannel('A').point(lambda q: 255 if q > 60 else 0)); d = wide
	if SOFT: r, g, b = d.split(); d = Image.merge('RGB', (r, g, b.point(lambda q: min(q, 95))))
	solid = a.point(lambda q: 255 if q > 190 else 0).getbbox() or bb # without the shadow, for the buttons
	h = Image.open(f+'_h.png').convert('RGBA') if os.path.exists(f+'_h.png') else None
	if h: h = Image.composite(h.convert('RGB'), Image.new('RGB', h.size), h.getchannel('A')).getchannel('R')
	return n, im.crop(bb), bb, [solid[0]-bb[0], solid[1]-bb[1], solid[2]-solid[0], solid[3]-solid[1]], META[n], d.crop(bb), h
with ThreadPoolExecutor(8) as p: S = sorted(p.map(one, [n for n in META if not n.startswith(OLD)]), key=lambda q: -q[1].height)
G = 12 if SET != 'leben' else 8; U = 4; sky = [G]*(W//U); out = {}; place = []; tops = []; hx = hy = row = 0 # the skyline: lowest free line for every 4 pixels of width
for n, im, bb, solid, v, d, h in S:
	k = -(-(im.width+G)//U); best = min((max(sky[a:a+k]), a) for a in range(G//U, W//U-k+1, 2)); y, x = best[0], best[1]*U; sky[best[1]:best[1]+k] = [y+im.height+G]*k
	out[n] = dict(r=[x, y, im.width, im.height], o=[round(bb[0]/F-v['cx'], 2), round(bb[1]/F-v['cy'], 2)], s=v['s'], e=v['e'], b=solid); place.append((im, d, x, y))
for n, im, bb, solid, v, d, h in sorted(S, key=lambda q: -(q[6].height if q[6] else 0)):
	if not h: continue
	if hx+h.width > 1024: hx = 0; hy += row; row = 0
	out[n]['h'] = [hx, hy]; tops.append((h, hx, hy)); hx += h.width; row = max(row, h.height)
H = (max(sky)+7)//8*8; assert H <= 16383, H
for kind in ('', '_d'):
	A = Image.new('RGBA', (W, H)) if not kind else Image.new('RGB', (W, H)); [A.paste(q[1] if kind else q[0], q[2:]) for q in place]
	if kind and SET in ('neu', 'zusatz'): A = A.resize((W//2, H//2), Image.NEAREST) # half as fine is enough for the lights
	A.save(f'{out_dir}/grafik/atlas_{SET}{kind}.webp', **(dict(lossless=True, exact=True, method=2) if kind else dict(quality=92, alpha_quality=100, method=2))) # light data must stay exact
if tops: A = Image.new('L', (1024, max(256, hy+row))); [A.paste(h, (x, y)) for h, x, y in tops]; A.save(f'{out_dir}/grafik/hoehe_{SET}.png')
json.dump(out, open(f'{out_dir}/daten/atlas_{SET}.json', 'w'), separators=(',', ':'))
print(len(out), 'sprites', (W, H), [os.path.getsize(f'{out_dir}/grafik/atlas_{SET}{k}.webp')>>10 for k in ('', '_d')], 'KB, missing', sorted(set(json.load(open('spiel/daten/atlas_alt.json')))-set(out)) if SET in ('neu', 'alt') else '-')
