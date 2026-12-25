"""Generates our own 128x128 map: python3 werkzeuge/karte.py NAME SEED -> assets/karten/NAME.json"""
import sys, os, json, numpy as np
name, seed = sys.argv[1], int(sys.argv[2]); N = 128; rng = np.random.default_rng(seed); W = 4
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def noise(cells):
    g = rng.random((cells+2, cells+2)); q = np.arange(N)/N*cells; i = q.astype(int); f = q-i; f = f*f*(3-2*f)
    return (g[np.ix_(i,i)]*np.outer(1-f,1-f)+g[np.ix_(i+1,i)]*np.outer(f,1-f)+g[np.ix_(i,i+1)]*np.outer(1-f,f)+g[np.ix_(i+1,i+1)]*np.outer(f,f))
A, B = np.meshgrid(np.arange(N), np.arange(N), indexing='ij')
n = noise(4)*.6+noise(9)*.3+noise(20)*.1
# river from the back edge to a bay in front, hills far from it
mid = 80+16*np.sin(A/21+.6)+6*np.sin(A/8.5); dist = np.abs(B-mid); width = 2.6+np.clip((A-92)/36, 0, 1)**2*42
wet = dist < width+(n-.5)*3
h = np.clip((n-.5)*13+np.clip((dist-26)/16, 0, 2.4)*1.5-np.clip((A-70)/40, 0, 1)*1.2, 0, 5)
h = np.where(dist < width+7, 0, h); H = (W+np.floor(h)).astype(int); H[wet] = W
def neigh(m, f):
    p = np.pad(m, 1, 'edge'); return f(np.stack([p[1+i:N+1+i, 1+j:N+1+j] for i in (-1,0,1) for j in (-1,0,1)]), axis=0)
for _ in range(8): H = np.minimum(H, neigh(H, np.min)+1)
for _ in range(3): H = np.where(neigh(H, np.min) < H, H, H); H = neigh(neigh(H, np.min), np.max)
H[wet] = W
for _ in range(8): H = np.minimum(H, neigh(H, np.min)+1)
H[wet] = W; slope = (neigh(H, np.max) > H) & ~wet
T = noise(13)*.65+noise(30)*.35; trees = np.where((T > .56) & ~wet, np.clip(((T-.56)*26).astype(int)+1, 1, 7), 0); trees[(rng.random((N, N)) < .025) & ~wet & (trees == 0)] = 1
d = dict(LAND=H.tolist(), WATER=(wet*W).tolist(), XTER=np.where(wet, 16, np.where(slope, 1, 0)).tolist(), BAUM=trees.tolist())
os.makedirs(f'{root}/assets/karten', exist_ok=True); json.dump(d, open(f'{root}/assets/karten/{name}.json', 'w'), separators=(',', ':'))
print('water %.0f%% slope %.0f%% flat %.0f%% trees %.0f%%' % (wet.mean()*100, slope.mean()*100, (~wet & ~slope).mean()*100, (trees > 0).mean()*100), np.bincount(H.ravel()))
from PIL import Image
im = np.zeros((N, N, 3), np.uint8); im[...] = (110,150,70); im[...] = im+((H-W)*14)[..., None]; im[slope] = (130,90,60); im[trees > 0] = (40,95,45); im[wet] = (40,100,170)
Image.fromarray(im.transpose(1,0,2)).resize((640,640), 0).save(sys.argv[3])
