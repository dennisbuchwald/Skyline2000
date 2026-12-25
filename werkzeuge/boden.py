"""Ground noise and small terrain icons for the game: python3 werkzeuge/boden.py OUTDIR (…/spiel/grafik)"""
import sys, numpy as np
from PIL import Image, ImageDraw
out = sys.argv[1]; S = 512; rng = np.random.default_rng(5)
def fbm(lo, hi, p): # seamless noise from a band of the spectrum, spread evenly over 0..1
    f = np.hypot(*np.meshgrid(np.fft.fftfreq(S)*S, np.fft.fftfreq(S)*S)); a = np.where((f >= lo) & (f <= hi), 1/np.maximum(f, 1)**p, 0)
    x = np.fft.ifft2(a*np.exp(2j*np.pi*rng.random((S, S)))).real; x = (x-x.mean())/x.std(); return np.clip(.5+x*.2, 0, 1)
Image.fromarray((np.stack([fbm(3, 60, 1.7), fbm(14, 256, 1.15), fbm(8, 256, 1.3)], -1)*255).astype(np.uint8)).save(f'{out}/rauschen.png')
def icon(name, H, water=(), up=None):
    k = 4; im = Image.new('RGBA', (96*k, 64*k)); d = ImageDraw.Draw(im); n = len(H)-1; t = 14*k
    P = lambda a, b, h: (48*k+(a-b)*t, 16*k+(a+b)*t/2-h*11*k)
    for a, b in sorted(((a, b) for a in range(n) for b in range(n)), key=sum):
        q = [H[a][b], H[a+1][b], H[a+1][b+1], H[a][b+1]]; ga, gb = (q[1]+q[2]-q[0]-q[3])/2, (q[2]+q[3]-q[0]-q[1])/2; l = 1+.2*ga-.2*gb; c = (88, 150, 200) if (a, b) in water else (178, 122, 86) if max(q) > min(q) else (112, 160, 72)
        d.polygon([P(a, b, q[0]), P(a+1, b, q[1]), P(a+1, b+1, q[2]), P(a, b+1, q[3])], fill=tuple(int(min(255, v*l)) for v in c), outline=(60, 90, 45, 90))
    for e in range(n):
        d.polygon([P(e, n, H[e][n]), P(e+1, n, H[e+1][n]), P(e+1, n, -1), P(e, n, -1)], fill=(188, 163, 138)); d.polygon([P(n, e, H[n][e]), P(n, e+1, H[n][e+1]), P(n, e+1, -1), P(n, e, -1)], fill=(122, 108, 92))
    if up is not None:
        x, y = 48*k, (26 if up else 24)*k; s = -1 if up else 1; d.polygon([(x-3*k, y-s*9*k), (x+3*k, y-s*9*k), (x+3*k, y), (x+8*k, y), (x, y+s*9*k), (x-8*k, y), (x-3*k, y)], fill=(255, 255, 255, 235))
    im.resize((96, 64), Image.LANCZOS).save(f'{out}/i_{name}.png')
F = [[0]*4 for _ in range(4)]; hill = [[0, 0, 0, 0], [0, 1, 1, 0], [0, 1, 1, 0], [0, 0, 0, 0]]; pit = [[-v for v in r] for r in hill]
icon('land', [[1, 1, 1, 0], [1, 1, 1, 0], [1, 1, 0, 0], [0, 0, 0, 0]], [(2, 2)]); icon('raise', hill, up=True); icon('lower', pit, up=False); icon('level', F); icon('water', F, [(1, 1), (0, 1), (1, 0), (1, 2), (2, 1)]); icon('dry', F, [(0, 1), (0, 2), (0, 0)])
