"""Sky, sun and rounded frame for the icon: python3 app_icon_rahmen.py CITY.png OUT.png"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
S = 2048; A, E = 200, 1848 # the rounded tile leaves the margin that macOS expects
stops = [(0, (34, 22, 92)), (.38, (142, 38, 150)), (.66, (255, 92, 92)), (1, (255, 196, 84))]
y = (np.arange(S)-A)/(E-A); sky = np.stack([np.interp(y, [s[0] for s in stops], [s[1][k] for s in stops]) for k in range(3)], 1)
im = Image.fromarray(np.repeat(sky[:, None], S, 1).astype('uint8')).convert('RGBA')
cx, cy, r = 1024, 850, 590
glow = Image.new('RGBA', (S, S)); ImageDraw.Draw(glow).ellipse((cx-r-90, cy-r-90, cx+r+90, cy+r+90), fill=(255, 190, 90, 150)); im.alpha_composite(glow.filter(ImageFilter.GaussianBlur(110)))
disc = np.zeros((S, S, 4), 'uint8'); Y, X = np.mgrid[:S, :S]; k = np.clip((Y-(cy-r))/(2*r), 0, 1)[..., None]; disc[..., :3] = np.array([255, 232, 110])*(1-k)+np.array([255, 120, 70])*k
m = Image.new('L', (S, S)); d = ImageDraw.Draw(m); d.ellipse((cx-r, cy-r, cx+r, cy+r), fill=255); disc[..., 3] = np.array(m); im.alpha_composite(Image.fromarray(disc))
city = Image.open(sys.argv[1]).convert('RGBA'); w = 1760; city = city.resize((w, w), Image.LANCZOS); at = (1024-w//2, 1045-w//2)
sh = Image.new('RGBA', (S, S)); black = Image.new('RGBA', city.size, (40, 8, 50, 0)); black.putalpha(city.getchannel('A').point(lambda v: v*120//255)); sh.paste(black, (at[0], at[1]+40)); im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(45))); im.alpha_composite(city, at)
R, n = 400, 2.6 # corners flow into the sides
half = (E-A)/2; u = np.maximum(np.abs(X-S/2+.5)-(half-R), 0); v = np.maximum(np.abs(Y-S/2+.5)-(half-R), 0); far = R-(u**n+v**n)**(1/n); alpha = np.clip(far+.5, 0, 1)
rim = np.clip(1-far/10, 0, 1)*alpha*np.clip(1-Y/S*1.3, 0, 1)*.55; a = np.array(im).astype(float); a[..., :3] = a[..., :3]*(1-rim[..., None])+255*rim[..., None]; a[..., 3] = alpha*255
Image.fromarray(a.astype('uint8')).resize((1024, 1024), Image.LANCZOS).save(sys.argv[2])
