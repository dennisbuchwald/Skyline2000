"""blender -b --python render.py -- SHARD SHARDS [ids]: renders sprites with soft contact shadows into assets/roh."""
import sys, os, json
sys.path.insert(0, os.path.dirname(__file__)); from kit import *; import kit, gebaeude as g, dichte
MAIN = __name__ == '__main__'; a = sys.argv[sys.argv.index('--')+1:] if MAIN else ['0', '1']; k, n = int(a[0]), int(a[1]); root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
out = os.environ.get('ROH', root+'/assets/roh'); os.makedirs(out, exist_ok=True)
def road(mask, rail=False):
    """mask bits: 1=+x 2=-x 4=+y 8=-y"""
    arms = [q for q in range(4) if mask >> q & 1]; box('sand' if rail else 'walk', 0, 0, -.01, 1, 1, .02)
    straight = mask in (3, 12, 1, 2, 4, 8); X = mask in (3, 1, 2)
    if rail:
        box('dirt', 0, 0, 0, 1, 1, .012); arms = arms or [0, 1]
        for q in arms:
            for s in range(5):
                t = .5+s*.1+.05
                p = (t, .22, .08, .56) if q == 0 else (1-t-.08+.03, .22, .06, .56) if q == 1 else (.22, t, .56, .06) if q == 2 else (.22, 1-t-.05, .56, .06)
                box('board', p[0], p[1], .01, p[2], p[3], .018)
            for o in (.33, .64):
                b = (.5, o, .5, .03) if q == 0 else (0, o, .5, .03) if q == 1 else (o, .5, .03, .5) if q == 2 else (o, 0, .03, .5)
                box('steel', b[0], b[1], .025, b[2], b[3], .025)
        return
    box('road', .13, .13, 0, .74, .74, .014)
    for q in arms: b = ((.5,.13,.5,.74),(0,.13,.5,.74),(.13,.5,.74,.5),(.13,0,.74,.5))[q]; box('road', b[0], b[1], 0, b[2], b[3], .0145+q*.0002)
    if straight:
        for s in range(3): box('yel', *( (.06+s*.34, .49, 0, .2, .022, .017) if X else (.49, .06+s*.34, 0, .022, .2, .017) ))
    elif len(arms) > 2:
        for q in arms:
            for s in range(6):
                t = .165+s*.115; box('line', *(((.88,t,0,.09,.06,.017),(.03,t,0,.09,.06,.017),(t,.88,0,.06,.09,.017),(t,.03,0,.06,.09,.017))[q]))
    for q in ((.06,.06),(.94,.94)) if straight else (): beam('dark', (q[0],q[1],0), (q[0],q[1],.38), .016); beam('dark', (q[0],q[1],.38), (q[0]+(0 if X else (.12 if q[0]<.5 else -.12)), q[1]+((.12 if q[0]<.5 else -.12) if X else 0), .4), .016)
jobs = [('b%d' % i, g.size(i), (lambda i=i: g.build(i))) for i in [13]+list(range(112, 256))]
def trees(c, v):
    R.seed(c*31+v)
    for _ in range(c): tree(u(.12,.88), u(.12,.88), u(1.15,1.7))
jobs += [('b%d' % i, dichte.size(i), (lambda i=i: dichte.build(i))) for i in range(320, 370)]
jobs += [('t%d_%d' % (c, v), 1, (lambda c=c, v=v: trees(c, v))) for c in range(1, 8) for v in range(4)]
jobs += [('r%d' % m, 1, (lambda m=m: road(m))) for m in range(16)]+[('s%d' % m, 1, (lambda m=m: road(m, True))) for m in range(16)]
def pole(ax):
    beam('board', (.5,.5,0), (.5,.5,.62), .035); beam('board', *(((.5,.34,.55),(.5,.66,.55)) if ax else ((.34,.5,.55),(.66,.5,.55))), .03)
    for o in (.36,.5,.64): cyl('white', *((.5,o) if ax else (o,.5)), .56, .014, .04, n=8)
jobs += [('p0', 1, lambda: pole(0)), ('p1', 1, lambda: pole(1))]
def bridge(X):
    b = lambda m, x, y, z, w, d, h: box(m, *((x, y, z, w, d, h) if X else (y, x, z, d, w, h)))
    b('conc', 0, .04, -.07, 1, .92, .07); b('road', 0, .13, 0, 1, .74, .014)
    for s in range(3): b('yel', .06+s*.34, .49, 0, .2, .022, .017)
    for y in (.04, .92): b('white', 0, y, 0, 1, .04, .03); b('steel', 0, y+.01, .11, 1, .018, .02); [b('steel', .1+s*.2, y+.01, .03, .02, .018, .09) for s in range(5)]
    b('conc', .4, .1, -.3, .2, .8, .24)
def avenue(m):
    road(m); R.seed(m)
    for x, y in ((.07,.07),(.93,.07),(.07,.93),(.93,.93)): tree(x, y, .95)
    if m in (3, 1, 2): [tree(.5, y, .95) for y in (.07, .93)]
    if m in (12, 4, 8): [tree(x, .5, .95) for x in (.07, .93)]
def ext(i):
    g.build(i)
    if i == 210: box('blue', 2.05, .25, .02, .7, .6, .5); rf(2.05, .25, .52, .7, .6, 'grey', 2)
    else: box('brick2', 2.95, 2.85, .02, .8, .8, .7); rf(2.95, 2.85, .72, .8, .8, 'grey', 2); stack(3.35, 2.6, 1.7, .08)
jobs += [('br0', 1, lambda: bridge(True)), ('br1', 1, lambda: bridge(False))]+[('a%d' % m, 1, (lambda m=m: avenue(m))) for m in range(16)]+[('u%d' % i, g.size(i), (lambda i=i: ext(i))) for i in (201, 207, 210)]
CC = ['red','blue','yellow','white','dark']
jobs += [('c%d_%d' % (ax, i), 1, (lambda ax=ax, c=c: car(.5, .5, ax, c, 0))) for ax in (0, 1) for i, c in enumerate(CC)]
def place(i, x, y):
    keep = dict(B); B.clear(); em = len(kit.EM); g.build(i); part = {m: ([(p[0]+x, p[1]+y, p[2]+.016) for p in v], f) for m, (v, f) in B.items()}; B.clear(); B.update(keep)
    kit.EM[em:] = [(q[0]+x, q[1]+y, *q[2:]) for q in kit.EM[em:]]
    for m, (v, f) in part.items(): add(m, v, f)
def harbor():
    lot(4, 'conc'); place(240, 0, 0); place(242, 2, 0); [place(224, x, 3) for x in (0, 1.5, 3)]; R.seed(4)
    for k in range(11):
        for h in range(R.choice([1, 2, 2, 3])): box(R.choice(['red','blue','green','orange','white','teal']), .15+k*.34, 2.25, .02+h*.13, .28, .5, .12)
def airport():
    lot(6, 'lot'); [place(221, x, 5) for x in range(6)]; [place(230, x, 3.4) for x in (.3, 1.7, 3.1)]; place(225, 5, 3); place(246, 4, 1); place(238, 0, 0)
    box('white', 2.1, .3, .02, 1.8, .9, .5); box('glassb', 2.08, 1.18, .1, 1.84, .04, .34); rf(2.1, .3, .52, 1.8, .9, 'blue', 5); box('white', .3, 2.3, .02, 3.6, .4, .3); box('glassb', .3, 2.69, .08, 3.6, .03, .16); box('white', 2.8, 1.2, .1, .3, 1.1, .2)
def metro():
    lot(1); box('dark', .28, .3, .02, .44, .42, .01); [box('conc', .28, .3+k*.07, .02, .44, .07, .12-k*.02) for k in range(6)]; box('glassb', .24, .26, .02, .03, .5, .28); box('glassb', .73, .26, .02, .03, .5, .28); box('blue', .2, .22, .3, .6, .6, .04); beam('steel', (.12,.85,0), (.12,.85,.5), .03); box('blue', .05, .83, .42, .15, .04, .15); tree(.86, .86, .7)
def crossing(X):
    road(3 if X else 12)
    for o in (.33, .64): box('steel', *((o, 0, .012, .03, 1, .014) if X else (0, o, .012, 1, .03, .014)))
    for x, y in ((.07,.07),(.93,.93)): beam('white', (x,y,0), (x,y,.3), .025); beam('red', (x-.05,y,.24), (x+.05,y,.32), .02); beam('red', (x+.05,y,.24), (x-.05,y,.32), .02)
def railbridge(X):
    b = lambda m, x, y, z, w, d, h: box(m, *((x, y, z, w, d, h) if X else (y, x, z, d, w, h)))
    b('conc', 0, .15, -.07, 1, .7, .07); [b('board', .05+s*.1, .22, 0, .06, .56, .018) for s in range(10)]; [b('steel', 0, o, .018, 1, .03, .025) for o in (.33, .64)]
    for y in (.15, .81): b('rust', 0, y, .3, 1, .04, .04); b('rust', 0, y, 0, 1, .04, .05); [b('rust', s*.25, y, .04, .035, .04, .27) for s in range(4)]
    b('conc', .4, .2, -.3, .2, .6, .24)
def wagon(X, loco):
    b = lambda m, x, y, z, w, d, h: box(m, *((x, y, z, w, d, h) if X else (y, x, z, d, w, h)))
    b('dark', .16, .4, .03, .68, .2, .05); b('red' if loco else 'white', .14, .37, .08, .72, .26, .17); b('win', .2, .365, .15, .6, .27, .06); b('grey', .18, .4, .25, .64, .2, .02)
    if loco: b('white', .13, .372, .1, .74, .256, .03)
def rubble(v):
    R.seed(v); box('dirt', .03, .03, -.01, .94, .94, .018)
    for _ in range(26): w = u(.05,.17); box(R.choice(['conc','brick','grey','burnt','board','brown']), u(.08,.75), u(.08,.75), 0, w, u(.05,.16), u(.03,.13))
    for _ in range(3): beam('rust', (u(.2,.8),u(.2,.8),0), (u(.2,.8),u(.2,.8),u(.1,.25)), .02)
jobs += [('b300', 4, harbor), ('b301', 6, airport), ('b302', 1, metro), ('x0', 1, lambda: crossing(True)), ('x1', 1, lambda: crossing(False)), ('sb0', 1, lambda: railbridge(True)), ('sb1', 1, lambda: railbridge(False))]
jobs += [(f'z{q}_{ax}', 1, (lambda ax=ax, q=q: wagon(ax == 0, q == 0))) for q in (0, 1) for ax in (0, 1)]+[('q%d' % v, 1, (lambda v=v: rubble(v))) for v in (1, 2, 3, 4)]
def ring(m, cx, cy, r, w, a0, a1, h=.016, z=0, n=10):
    P = [(cx+q*math.cos(a0+(a1-a0)*i/n), cy+q*math.sin(a0+(a1-a0)*i/n)) for q in (r-w/2, r+w/2) for i in range(n+1)]; v = [(x, y, z+h) for x, y in P]+[(x, y, z) for x, y in P]; k = 2*n+2
    add(m, v, [[i, i+n+1, i+n+2, i+1] for i in range(n)]+[[i, i+1, i+k+1, i+k] for i in range(n)]+[[i+n+1, i+n+1+k, i+n+2+k, i+n+2] for i in range(n)])
def deck(m):
    """motorway surface, one 2 x 2 block, same mask bits as road(); railings are drawn by the game"""
    box('road', 0, 0, 0, 2, 2, .014); arms = [q for q in range(4) if m >> q & 1]; X = m in (0, 1, 2, 3)
    if m in (0, 1, 2, 3, 4, 8, 12):
        b = lambda t, x, y, w, d, h: box(t, *((x, y, 0, w, d, h) if X else (y, x, 0, d, w, h)))
        for y in (.13, 1.845): b('line', 0, y, 2, .025, .017)
        for y in (.53, 1.45): [b('line', .1+s*.5, y, .28, .022, .017) for s in range(4)]
        for y in (.88, 1.1): b('yel', 0, y, 2, .02, .017)
        b('conc', 0, .955, 2, .09, .07)
    elif len(arms) == 2: # bend around the corner between both arms
        cx, cy = (2 if m & 1 else 0), (2 if m & 4 else 0); a0 = {(2, 2): math.pi, (0, 2): 1.5*math.pi, (0, 0): 0, (2, 0): .5*math.pi}[(cx, cy)]; q = math.pi/2
        for r in (.14, 1.86): ring('line', cx, cy, r, .025, a0, a0+q, .017)
        for r in (.54, 1.46): [ring('line', cx, cy, r, .022, a0+q*(k+.2)/5, a0+q*(k+.75)/5, .017, n=3) for k in range(5)]
        for r in (.89, 1.11): ring('yel', cx, cy, r, .02, a0, a0+q, .017)
        ring('conc', cx, cy, 1, .09, a0, a0+q, .07, n=16)
    else:
        for q, p in enumerate(((1.845,0,.025,2),(.13,0,.025,2),(0,1.845,2,.025),(0,.13,2,.025))):
            if q not in arms: box('line', p[0], p[1], 0, p[2], p[3], .017)
        for q in arms:
            for o in (.5, 1.5): box('line', *(((1.72,o,0,.22,.022,.017),(.06,o,0,.22,.022,.017),(o,1.72,0,.022,.22,.017),(o,.06,0,.022,.22,.017))[q]))
def bridge_icon(ramp):
    if ramp: add('road', [(0,.55,.0),(2,.55,.75),(2,1.45,.75),(0,1.45,.0)], [[0,1,2,3]]); add('conc', [(0,.55,0),(2,.55,0),(2,.55,.75)], [[0,1,2]]); add('conc', [(2,.55,0),(2,1.45,0),(2,1.45,.75),(2,.55,.75)], [[0,1,2,3]]); [add('line', [(x,.98,x*.375+.01),(x+.25,.98,x*.375+.104),(x+.25,1.03,x*.375+.104),(x,1.03,x*.375+.01)], [[0,1,2,3]]) for x in (.3, .8, 1.3)]; return
    deck(3); keep = dict(B); B.clear()
    for m, (v, f) in keep.items(): add(m, [(x, y, z+.5) for x, y, z in v], f)
    box('conc', 0, 0, .42, 2, 2, .08)
    for y in (0, 1.95): box('white', 0, y, .5, 2, .05, .1)
    for x in (.35, 1.45): box('conc', x, .15, 0, .2, .2, .42); box('conc', x, 1.6, 0, .2, .2, .42)
jobs += [('h%d' % m, 2, (lambda m=m: deck(m))) for m in range(16)]+[('hi', 2, lambda: bridge_icon(False)), ('hr', 2, lambda: bridge_icon(True))]
if len(a) > 2: jobs = [j for j in jobs if j[0] in a[2].split(',')]
if MAIN:
	jobs = jobs[k::n]; sc = scene(36); meta = {}; sc.render.film_transparent = True
	import licht
	for name, s, f in jobs:
		kit.EM.clear(); f(); zs = max([p[2] for v, _ in B.values() for p in v] or [0]); obs = flush(sc)
		w = int(s*128+zs*150+60)//2*2; hh = int(s*64+zs*(PX*.867)+zs*40+60)//2*2
		aim(sc, (s/2+zs*.0, s/2, 0), w, hh); cx, cy = w/2, hh-s*32-20		  # screen pos of footprint center
		r = max(w, hh); sc.camera.data.shift_x = 0; sc.camera.data.shift_y = (cy-hh/2)/r
		sc.render.filepath = f'{out}/{name}.png'; os.environ.get('DATEN') or bpy.ops.render.render(write_still=True)
		os.environ.get('BILD') or licht.extra(sc, obs, f'{out}/{name}', s)
		dw = lambda p: [round(((p[0]-s/2)+(p[1]-s/2))*64, 1), round(((p[0]-s/2)-(p[1]-s/2))*32-p[2]*PX*.866, 1)]
		meta[name] = dict(s=s, w=w, h=hh, cx=cx, cy=cy, e=[dw(p) for p in kit.EM])
		for o in obs: bpy.data.objects.remove(o)
		for m in list(bpy.data.meshes):
			if m.users == 0: bpy.data.meshes.remove(m)
	# a partial run merges into its own file, so earlier partial runs stay valid
	mf = f'{out}/meta{k}{"x" if len(a) > 2 else ""}.json'
	if len(a) > 2 and os.path.exists(mf): meta = {**json.load(open(mf)), **meta}
	json.dump(meta, open(mf, 'w'))
