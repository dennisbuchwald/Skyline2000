"""The app icon, three towers from the game before a blue sky: python3 werkzeuge/app_icon.py [OUT.png]. Needs the rendered buildings in assets/."""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
home = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(home, 'spiel/grafik/app.png')
S = 2048; A, E = 200, 1848 # the rounded tile leaves the margin that macOS expects
Y, X = np.mgrid[:S, :S]
t = np.clip((Y-A)/(E-A), 0, 1)[..., None]; im = Image.fromarray((np.array((70, 160, 235))*(1-t)+np.array((190, 228, 250))*t).astype('uint8')).convert('RGBA')
city = Image.open(os.path.join(home, 'assets/neu15/b364.png')).convert('RGBA'); city = city.crop(city.getbbox()); h = 1950; city = city.resize((int(city.width*h/city.height), h), Image.LANCZOS); at = (S//2-city.width//2, 300)
shade = Image.new('RGBA', city.size, (10, 50, 90, 0)); shade.putalpha(city.getchannel('A').point(lambda v: v*110//255)); layer = Image.new('RGBA', (S, S)); layer.paste(shade, (at[0]+50, at[1]+40)); im.alpha_composite(layer.filter(ImageFilter.GaussianBlur(50)))
layer = Image.new('RGBA', (S, S)); layer.paste(city, at); im.alpha_composite(layer)
R, n = 400, 2.6; half = (E-A)/2 # corners flow into the sides
u = np.maximum(np.abs(X-S/2+.5)-(half-R), 0); v = np.maximum(np.abs(Y-S/2+.5)-(half-R), 0); a = np.array(im); a[..., 3] = (np.clip(R-(u**n+v**n)**(1/n)+.5, 0, 1)*255).astype('uint8')
Image.fromarray(a).resize((1024, 1024), Image.LANCZOS).save(out)
