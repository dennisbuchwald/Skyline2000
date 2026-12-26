"""Everything that moves through the streets, seen from all sides: blender -b --python leben.py -- OUT NAMES|all [SAMPLES] [SHARD SHARDS [new]]
Vehicles have 16 headings (NAME_0 to NAME_15), people 8 headings and 4 steps (mKIND_HEADING_STEP). Heading 0 looks along +a, then clockwise on the map."""
import sys, os, json, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from neu import *
import neu, zusatz, licht, fein, kit
licht.LAMP |= {'ruck', 'blaul'}
P = lambda a, q, z: (.5+a, .5+q, z)
def loft(m, st, r=.012, k=4):
	"""rounded hull along x; every station is (x, z0, z1, half width at the bottom, half width at the top)"""
	v = []; n = 2*(k+1)+2
	for x, z0, z1, w, t in st:
		e = min(r, (z1-z0)*.8, t*.8); ring = [(-w, z0)]+[(-t+e-e*math.cos(math.pi/2*i/k), z1-e+e*math.sin(math.pi/2*i/k)) for i in range(k+1)]; ring += [(-y, z) for y, z in ring[::-1]]; v += [P(x, y, z) for y, z in ring]
	add(m, v, [[j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i] for j in range(len(st)-1) for i in range(n)]+[list(range(n))[::-1], [(len(st)-1)*n+i for i in range(n)]])
def bx(m, a, q, z, l, w, h): box(m, .5+a, .5+q-w/2, z, l, w, h)
def reifen(xs, w, r=.0215, b=.018):
	for x in xs:
		for s in (-1, 1): p = P(x, s*w, r+.002); rad(*p, r, b, 1); rad(p[0], p[1]+s*.003, p[2], r*.56, b, 1, 'alu')
def lampen(f, b, w, z, h=.012):
	for s in (-1, 1): bx('licht', f-.006, s*w, z, .01, .021, h); bx('ruck', b-.004, s*w, z+.002, .01, .02, h)
	bx('weiss', b-.0045, 0, z-.006, .005, .026, .009); bx('dunkel', f-.001, 0, z-.004, .005, .045, .011)
def fenster(c, st, roof=True):
	"""glass house with a painted roof and pillars; st = (x at the foot, x at the top) of the rear and the front, widths"""
	(x0, t0), (x1, t1), z0, z1, w, t = st; loft('glas', [(x0, z0, z0+.004, w, w-.002), (t0, z0, z1, w, t), (t1, z0, z1, w, t), (x1, z0, z0+.004, w, w-.002)], .008)
	if not roof: return
	loft(c, [(t0-.004, z1-.006, z1+.003, t+.001, t-.004), (t0+.012, z1-.006, z1+.0075, t+.0015, t-.002), (t1-.012, z1-.006, z1+.0075, t+.0015, t-.002), (t1+.004, z1-.006, z1+.003, t+.001, t-.004)], .006)
	for s in (-1, 1): beam(c, P(x0+.004, s*(w-.001), z0), P(t0, s*t, z1), .007); beam(c, P(x1-.004, s*(w-.001), z0), P(t1, s*t, z1), .006); m = (t0+t1)/2-.006; beam(c, P(m, s*w, z0), P(m, s*t, z1), .006)
def karosse(c, l0, l1, w, z, nose, tail, h=.052):
	loft(c, [(-l0, .02, tail-.012, w*.8, w*.76), (-l0+.008, .015, tail, w*.95, w*.88), (-l0+.03, .014, h, w, w*.93), (0, .014, h+.001, w, w*.94), (l1-.045, .014, h, w, w*.93), (l1-.012, .014, nose, w*.95, w*.86), (l1, .018, nose-.013, w*.8, w*.72)], .011)
	loft('dunkel', [(-l0+.012, .009, .019, w*.97, w*.98), (l1-.014, .009, .019, w*.97, w*.98)], .003)
	for s in (-1, 1): bx(c, .036, s*(w+.006), h+.004, .012, .012, .009)
def klein(c): karosse(c, .092, .1, .05, 0, .046, .05); fenster(c, ((-.09, -.074), (.058, .022), .05, .092, .046, .037)); reifen((-.06, .062), .046); lampen(.098, -.09, .034, .034)
def limo(c): karosse(c, .12, .118, .052, 0, .046, .049); fenster(c, ((-.088, -.054), (.058, .02), .05, .088, .048, .038)); reifen((-.074, .074), .048); lampen(.116, -.118, .036, .032)
def kombi(c): karosse(c, .12, .118, .052, 0, .046, .05); fenster(c, ((-.118, -.106), (.058, .02), .05, .09, .048, .039)); reifen((-.074, .074), .048); lampen(.116, -.118, .036, .032); [beam('alu', P(-.09, s*.032, .099), P(.0, s*.032, .099), .005) for s in (-1, 1)]
def suv(c): karosse(c, .112, .114, .056, 0, .058, .062, .064); fenster(c, ((-.11, -.098), (.062, .034), .062, .106, .052, .044)); reifen((-.07, .072), .051, .025, .021); lampen(.112, -.11, .039, .042)
def bulli(c): loft(c, [(-.115, .018, .1, .05, .046), (-.108, .014, .112, .055, .049), (.03, .014, .114, .055, .049), (.062, .014, .11, .055, .047), (.1, .014, .062, .053, .046), (.112, .018, .05, .046, .04)], .014); loft('glas', [(-.05, .066, .098, .0565, .0515), (.05, .066, .098, .0565, .0515)], .002); loft('glas', [(.058, .066, .107, .05, .044), (.0985, .062, .066, .049, .046)], .004); bx(c, .008, 0, .06, .008, .1135, .045); reifen((-.072, .072), .05, .023); lampen(.11, -.113, .04, .036)
def pickup(c): karosse(c, .125, .12, .055, 0, .056, .058, .06); fenster(c, ((-.03, -.018), (.066, .036), .058, .1, .051, .043)); bx('dunkel', -.112, 0, .0605, .074, .088, .002); reifen((-.076, .078), .05, .025, .021); lampen(.118, -.123, .039, .038); [bx('holz2', -.1+i*.028, .01*(-1)**i, .062, .024, .04, .016) for i in range(2)]
def sport(c): karosse(c, .112, .118, .054, 0, .036, .046, .043); fenster(c, ((-.082, -.034), (.05, .004), .041, .074, .048, .034)); reifen((-.07, .074), .05, .022, .02); lampen(.116, -.11, .038, .026, .009); bx(c, -.112, 0, .056, .016, .096, .005)
def cabrio(c): karosse(c, .108, .112, .051, 0, .042, .046, .047); bx('dunkel', -.055, 0, .044, .078, .078, .0055); loft('glas', [(.02, .046, .078, .044, .038), (.024, .046, .078, .044, .038)], .004); [(bx('holz2', a, s*.02, .046, .016, .026, .024)) for a in (-.045, -.006) for s in (-1, 1)]; [kopf(a, s*.02, .062, h) for a, s, h in ((.0, -1, 'korn'), (.0, 1, 'stamm'))]; reifen((-.066, .07), .047); lampen(.11, -.106, .035, .03)
def kaefer(c):
	loft(c, [(-.1, .018, .03, .03, .024), (-.088, .014, .052, .04, .03), (-.05, .014, .064, .046, .036), (.04, .014, .058, .046, .036), (.08, .014, .046, .04, .028), (.098, .018, .03, .028, .02)], .022); fenster(c, ((-.076, -.04), (.05, .016), .052, .093, .041, .03)); [ball(c, *P(x, s*.041, .026), .03, .8, 14, 8) for x in (-.06, .062) for s in (-1, 1)]; reifen((-.06, .062), .046); lampen(.094, -.096, .028, .034)
def kopf(a, q, z, h): p = P(a, q, z); add_ = p; ball('haut', *p[:2], z+.02, .0115, 1, 10, 7); ball(h, p[0]-.002, p[1], z+.024, .0118, .85, 10, 6); cyl('hblau' if h == 'korn' else 'weiss', *p[:2], z-.012, .013, .024, .009, n=10)
def taxi(): limo('taxi'); bx('dunkel', -.02, 0, .095, .014, .034, .003); bx('licht', -.02, 0, .098, .014, .032, .012); [bx('dunkel', -.05+i*.02, s*.0525, .034, .01, .002, .006) for i in range(6) for s in (-1, 1)]
def blaulicht(x, z, w=.05): bx('weiss', x, 0, z, .016, w, .004); [bx('blaul', x, s*w*.32, z+.004, .016, w*.32, .011) for s in (-1, 1)]
def polizei(): kombi('lack_w'); [bx('hblau', -.07, s*.0522, .03, .12, .002, .012) for s in (-1, 1)]; bx('hblau', .06, 0, .0535, .04, .07, .0015); blaulicht(-.022, .096)
def rettung(): bulli('lack_w'); loft('lack_w', [(-.112, .1, .128, .052, .048), (.03, .1, .128, .052, .048)], .01); [(bx('rot', -.1, s*.0555, .04, .18, .002, .014), bx('rot', -.072, s*.053, .1, .008, .002, .024), bx('rot', -.08, s*.053, .108, .024, .002, .008)) for s in (-1, 1)]; blaulicht(.03, .114, .07); blaulicht(-.105, .128, .07)
def feuerwehr():
	loft('lack_r', [(.09, .02, .125, .058, .052), (.1, .018, .13, .06, .054), (.17, .018, .128, .06, .052), (.18, .022, .075, .058, .052)], .012); loft('glas', [(.115, .08, .112, .0612, .0565), (.16, .08, .112, .0612, .0565)], .002); loft('glas', [(.165, .078, .12, .053, .047), (.1795, .076, .08, .053, .05)], .004)
	loft('lack_r', [(-.17, .02, .122, .06, .058), (.085, .02, .122, .06, .058)], .006); [bx('alu', -.155+i*.058, s*.0605, .045, .05, .003, .062) for i in range(4) for s in (-1, 1)]; [bx('weiss', -.17, s*.0608, .032, .26, .002, .008) for s in (-1, 1)]
	bx('dunkel', -.16, 0, .122, .24, .1, .004); [beam('alu', P(-.19, s*.02, .137), P(.13, s*.02, .15), .007) for s in (-1, 1)]; [beam('alu', P(-.18+i*.026, -.02, .137+i*.001), P(-.18+i*.026, .02, .137+i*.001), .004) for i in range(12)]; blaulicht(.12, .13, .08); reifen((-.115, .125), .054, .03, .022); lampen(.18, -.17, .044, .034)
def eis(): bulli('mint'); loft('weiss', [(-.112, .098, .134, .052, .046), (.03, .098, .134, .052, .046)], .01); [bx('weiss', -.09, -.057, .066, .08, .004, .034), bx('dunkel', -.084, -.0595, .07, .068, .003, .026)]; big(.62, .46, .5, neu.cone, .46, .5, .13, z=.13); [bx(('rot', 'weiss')[i % 2], -.09+i*.013, -.066, .102, .013, .024, .004) for i in range(6)]
def post(): bulli('sonne'); [bx('dunkel', -.09, s*.0562, .05, .05, .002, .012) for s in (-1, 1)]
def motorrad(c, h):
	[rad(*P(a, 0, .024), .022, .012, 1) for a in (-.04, .042)]; loft(c, [(-.05, .034, .046, .006, .005), (-.01, .026, .05, .011, .009), (.03, .036, .058, .01, .007)], .006); beam('alu', P(.04, 0, .026), P(.026, 0, .07), .006); beam('dunkel', P(.026, -.02, .07), P(.026, .02, .07), .005); bx('licht', .038, 0, .05, .006, .012, .01); bx('ruck', -.056, 0, .044, .006, .01, .006); cyl('dunkel', *P(-.012, 0, 0)[:2], .046, .013, .03, .011, n=10); ball(h, *P(-.008, 0, .088), .0135, 1, 10, 7); [beam('dunkel', P(-.01, s*.01, .066), P(.024, s*.018, .068), .006) for s in (-1, 1)]
def umzug(): zusatz.lorry(True, 'mint', ''); [box('holz2', .3+i*.03, .47, .18, .026, .05, .02) for i in (0, 2)]
def feuer_(f): return f
CARS = [lambda: klein('lack_r'), lambda: klein('lack_m'), lambda: limo('lack_b'), lambda: limo('lack_s'), lambda: kombi('lack_w'), lambda: suv('lack_d'), lambda: suv('lack_g'), lambda: kombi('lack_c'), lambda: bulli('lack_w'), lambda: pickup('lack_o'), lambda: sport('lack_r'), taxi, lambda: kaefer('lack_h'), lambda: limo('lack_v'), lambda: suv('lack_w'), lambda: klein('lack_y'), lambda: cabrio('lack_b'), lambda: bulli('lack_b')]
MORE = dict(lk0=lambda: zusatz.lorry(True, 'rot', ''), lk1=lambda: zusatz.lorry(True, 'hblau', ''), lk2=lambda: zusatz.lorry(True, 'laub1', ''), mu=lambda: zusatz.waste_truck(True, ''), bu=lambda: zusatz.coach(True, 'weiss', 'hblau'), sb=lambda: zusatz.coach(True, 'sonne', 'dunkel'), tr=lambda: zusatz.tram(True), bk0=lambda: zusatz.bike(True, 0, ''), bk1=lambda: zusatz.bike(True, 1, ''), bk2=lambda: zusatz.bike(True, 2, ''), mo0=lambda: motorrad('rot', 'weiss'), mo1=lambda: motorrad('dunkel', 'sonne'), pol=polizei, ret=rettung, feu=feuerwehr, eis=eis, post=post, umz=umzug)
# --- people ----------------------------------------------------------------
#        coat, trousers, hair, extra
FOLK = [('hblau','dunkel','stamm',''), ('rot','hblau','korn','rock'), ('sonne','holz','dunkel',''), ('weiss','dunkel','stamm','tasche'), ('mint','weiss','korn','rock'), ('pin','dunkel','dunkel',''), ('oran','hblau','stamm','rucksack'), ('lila','dunkel','grau','rock'), ('dunkel','dunkel','dunkel','tasche'), ('laub1','holz2','weiss','hut'), ('weiss','hblau','korn','hut'), ('hblau','holz2','oran','rucksack'),
	('rot','hblau','korn','kind'), ('sonne','laub1','stamm','kind'), ('pin','weiss','dunkel','kind'), ('dunkel','hblau','stamm','schirm_rot'), ('mint','dunkel','korn','schirm_hblau'), ('weiss','dunkel','dunkel','schirm_sonne')]
def geher(k, step):
	coat, leg, hair, ex = FOLK[k]; s = .78 if ex == 'kind' else 1.12; w = math.sin(step*math.pi/2)*.016*s; up = abs(math.cos(step*math.pi/2))*.0025*s; q = .0065*s; Z = lambda z: z*s+up
	for sd in (-1, 1): beam(leg, P(0, sd*q, Z(.036)), P(sd*w, sd*q, .004), .0105*s); bx('dunkel', sd*w-.005*s, sd*q, .001, .016*s, .009*s, .006*s); beam(coat, P(0, sd*.0145*s, Z(.061)), P(-sd*w*.8, sd*.0175*s, Z(.037)), .0075*s); ball('haut', *P(-sd*w*.8, sd*.0175*s, Z(.035)), .0045*s, 1, 6, 4)
	x, y, _ = P(0, 0, 0); cyl(coat, x, y, Z(.034), .0135*s, .031*s, .0105*s, n=12)
	if ex == 'rock': cyl(coat, x, y, Z(.02), .0185*s, .018*s, .0125*s, n=12)
	ball('haut', x+.001, y, Z(.0775), .0115*s, 1, 10, 7); ball(hair, x-.002, y, Z(.0805), .0121*s, .86, 10, 6)
	if ex == 'tasche': bx('holz', -.012*s-w*.8, .024*s, Z(.02), .02*s, .006*s, .014*s)
	if ex == 'rucksack': bx('rot' if coat != 'rot' else 'sonne', -.024*s, 0, Z(.042), .012*s, .018*s, .02*s)
	if ex == 'hut': cyl('holz2', x, y, Z(.086), .0165*s, .003*s, n=12); cyl('holz2', x, y, Z(.087), .0105*s, .009*s, .009*s, n=12)
	if ex.startswith('schirm'): c = ex[7:]; beam('alu', P(.006, .012, Z(.05)), P(.006, .008, .118), .004); [add((c, 'weiss')[i % 2] if c != 'sonne' else c, [P(.006, .008, .128), P(.006+.04*math.cos(i*.785), .008+.04*math.sin(i*.785), .108), P(.006+.04*math.cos(i*.785+.785), .008+.04*math.sin(i*.785+.785), .108)], [[0,1,2]]) for i in range(8)]
def dackel(c, step):
	w = math.sin(step*math.pi/2)*.006; ball(c, *P(0, 0, .022), .012, .85, 10, 6); ball(c, *P(.014, 0, .023), .0105, .85, 10, 6); ball(c, *P(-.013, 0, .022), .0105, .85, 10, 6); ball(c, *P(.027, 0, .035), .0095, 1, 9, 6); bx('dunkel', .035, 0, .032, .005, .005, .005); beam(c, P(-.022, 0, .026), P(-.034, 0, .04), .004); [beam(c, P(a, s*.007, .018), P(a+w*s*(1 if a > 0 else -1), s*.007, .001), .0055) for a in (.014, -.014) for s in (-1, 1)]
SILK = [('rot', 'schaum', 'sonne'), ('hblau', 'schaum', 'mint'), ('mint', 'schaum', 'oran')]
def ballon(k):
	"""hot air balloon: a smooth hull of 24 gores with a coloured band, ropes, burner and a basket with two people"""
	a, b, c = SILK[k]; Z = .44; pr = [(.055, 0), (.1, .05), (.16, .12), (.23, .21), (.29, .31), (.325, .42), (.33, .52), (.305, .62), (.25, .71), (.17, .78), (.08, .82), (0, .832)]; n = 48; w = lambda r, i: r*(1+.018*abs(math.sin(math.pi*i/2)))
	for i in range(n):
		m = a if i//2 % 2 else b
		for j in range(len(pr)-1): (r0, z0), (r1, z1) = pr[j], pr[j+1]; t0, t1 = i*math.tau/n, (i+1)*math.tau/n; add(c if j == 5 else a if j > 8 or j < 1 else m, [(.5+w(r0,i)*math.cos(t0), .5+w(r0,i)*math.sin(t0), Z+z0), (.5+w(r0,i+1)*math.cos(t1), .5+w(r0,i+1)*math.sin(t1), Z+z0), (.5+w(r1,i+1)*math.cos(t1), .5+w(r1,i+1)*math.sin(t1), Z+z1), (.5+w(r1,i)*math.cos(t0), .5+w(r1,i)*math.sin(t0), Z+z1)], [[0,1,2,3]])
	for x, y in ((-1,-1),(1,-1),(1,1),(-1,1)): beam('holz', (.5+x*.036, .5+y*.036, .3), (.5+x*.05, .5+y*.05, Z+.03), .005)
	box('holz2', .457, .457, .225, .086, .086, .068); box('holz', .452, .452, .288, .096, .096, .01); box('holz', .454, .454, .222, .092, .092, .008); box('alu', .487, .487, .37, .026, .026, .02); ball('licht', .5, .5, .405, .012, 1.8, 8, 6); mensch(.48, .485, 'hblau', .245); mensch(.522, .515, 'sonne', .245)
	[ball('holz2', .5+x, .5+y, .25, .013, 1.4, 7, 5) for x, y in ((.05,-.02),(-.02,-.05),(.05,.03))]
def moewe(k):
	"""gull with a two part wing, k is the beat"""
	f = (-.45, -.15, .15, .45, .7)[k]; z = .1; ball('schaum', .5, .5, z, .016, .8, 12, 8); ball('schaum', .515, .5, z, .0125, .8, 10, 7); ball('schaum', .482, .5, z, .0115, .7, 10, 7); ball('schaum', .529, .5, z+.003, .0088, 1, 10, 7); add('oran', [(.535,.497,z+.003),(.535,.503,z+.003),(.545,.5,z+.0005)], [[0,1,2]]); add('schaum', [(.478,.496,z),(.478,.504,z),(.458,.51,z),(.458,.49,z)], [[0,1,2,3]])
	for s in (-1, 1):
		y1, z1 = .042*math.cos(f), z+.004+.042*math.sin(f); y2, z2 = y1+.05*math.cos(f*.35-.25), z1+.05*math.sin(f*.35-.25); y3, z3 = y2+.02*math.cos(f*.35-.3), z2+.02*math.sin(f*.35-.3); Y = lambda q: .5+s*q
		for m, q in (('grau', [(.514,Y(.008),z+.006),(.52,Y(y1),z1),(.492,Y(y1),z1),(.49,Y(.008),z+.005)]), ('grau', [(.52,Y(y1),z1),(.506,Y(y2),z2),(.488,Y(y2),z2),(.492,Y(y1),z1)]), ('dunkel', [(.506,Y(y2),z2),(.488,Y(y3),z3),(.482,Y(y3*.97),z3),(.488,Y(y2),z2)])): add(m, q, [[0,1,2,3] if s > 0 else [3,2,1,0]])
def spin(turns): # clockwise on the map is clockwise from above
	a = -turns*math.tau; c, s = math.cos(a), math.sin(a)
	for m, (v, f) in list(B.items()): B[m] = ([(.5+(x-.5)*c-(y-.5)*s, .5+(x-.5)*s+(y-.5)*c, z) for x, y, z in v], f)
def jobs():
	J = [('c%d_%d' % (i, h), f, h/16) for i, f in enumerate(CARS) for h in range(16)]+[('%s_%d' % (n, h), f, h/16) for n, f in MORE.items() for h in range(16)]
	J += [('m%d_%d_%d' % (k, h, s), (lambda k=k, s=s: geher(k, s)), h/8) for k in range(len(FOLK)) for h in range(8) for s in range(4)]+[('hu%d_%d_%d' % (k, h, s), (lambda c=c, s=s: dackel(c, s)), h/8) for k, c in enumerate(('holz','weiss')) for h in range(8) for s in range(4)]
	J += [('ba%d' % k, (lambda k=k: ballon(k)), 0) for k in range(3)]+[('mw%d_%d' % (h, k), (lambda k=k: moewe(k)), h/4+1/8) for h in range(4) for k in range(5)]
	return J
def main():
	a = sys.argv[sys.argv.index('--')+1:]; out = a[0]; os.makedirs(out, exist_ok=True); J = jobs(); k, n = (int(a[3]), int(a[4])) if len(a) > 4 else (0, 1)
	if a[1] != 'all': want = a[1].split(','); J = [j for j in J if j[0] in want or any(w.endswith('*') and j[0].startswith(w[:-1]) for w in want)]
	J = J[k::n]
	if len(a) > 5: J = [j for j in J if not os.path.exists(f'{out}/{j[0]}.json')]
	sc = scene2(int(a[2]) if len(a) > 2 else 48); neu.materials2(); neu.soft(sc); F = fein.fine
	for m, c in dict(r=(.66,.035,.025), m=(.25,.62,.5), b=(.03,.13,.42), s=(.5,.53,.56), w=(.86,.85,.82), d=(.05,.055,.065), g=(.05,.17,.1), c=(.76,.62,.4), o=(.85,.27,.04), h=(.24,.52,.72), v=(.26,.03,.05), y=(.92,.62,.07)).items(): F('lack_'+m, c, r=.28, var=.01, ao=.25, bev=.003)
	F('tram', (.75,.06,.05), r=.35, var=.02); F('taxi', (.95,.66,.1), r=.3, var=.01, ao=.25, bev=.003); F('ruck', (.8,.02,.01), r=.3, ao=0, bev=0); F('blaul', (.05,.2,.95), r=.2, ao=0, bev=0)
	bpy.ops.mesh.primitive_plane_add(size=60); cat = bpy.context.object; cat.is_shadow_catcher = True; cat.location.z = 0; sc.render.resolution_percentage = 400
	for name, f, turn in J:
		R.seed(sum(map(ord, name.split('_')[0]))*7); kit.EM.clear(); f(); spin(turn); vs = [p for v, _ in B.values() for p in v]
		X = [((x-.5)+(y-.5))*64 for x, y, z in vs]; Y = [((x-.5)-(y-.5))*32-z*PX*.866 for x, y, z in vs]; far = max(p[2] for p in vs)*80
		x0, x1, y0, y1 = min(X)-4, max(X)+4+far*.8, min(Y)-4, max(Y)+5; w = 2*math.ceil(max(-x0, x1)); hh = 2*math.ceil(max(-y0, y1)); obs = flush2(sc)
		for o in obs: o.data.materials[0] = M[o.name.split('.')[0]]
		aim(sc, (.5, .5, 0), w, hh); sc.camera.data.shift_x = sc.camera.data.shift_y = 0
		cat.hide_render = name[:2] in ('ba', 'mw') # they fly
		sc.render.filepath = f'{out}/{name}.png'; os.environ.get('DATEN') or bpy.ops.render.render(write_still=True); cat.hide_render = True; os.environ.get('BILD') or licht.extra(sc, obs, f'{out}/{name}', 1, False); cat.hide_render = False
		json.dump(dict(s=1, w=w, h=hh, cx=w/2, cy=hh/2, e=[]), open(f'{out}/{name}.json', 'w')); print('DONE', name, flush=True)
		for o in obs: bpy.data.objects.remove(o)
		for m in list(bpy.data.meshes):
			if m.users == 0: bpy.data.meshes.remove(m)
if __name__ == '__main__': main()
