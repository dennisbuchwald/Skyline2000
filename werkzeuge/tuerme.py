"""Towers after London and Frankfurt: dark glass with bright mullions, stone and brick grids, steel braces, roof gardens. No mirrored sky."""
from teile import *
import teile, kit
def tower_materials():
	F = fine; G = lambda n, c, d: F(n, c, r=.12, m=.3, c2=d, scale=1.1, var=.05, bev=0, ao=.3)
	G('glasd', (.075,.115,.15), (.035,.06,.085)); G('glasn', (.1,.19,.27), (.05,.105,.16)); G('glasw', (.24,.36,.4), (.12,.2,.235)); G('glaso', (.12,.2,.17), (.055,.105,.09)); G('glasr', (.2,.15,.105), (.1,.07,.05))
	F('sandst', (.66,.53,.37), 'pave', .85, var=.08, scale=14); F('portl', (.74,.71,.64), 'pave', .85, var=.06, scale=14); F('granit', (.42,.2,.15), 'pave', .6, var=.08, scale=14); F('klinker', (.36,.12,.075), 'brick', .9, var=.16); F('klinkb', (.48,.33,.2), 'brick', .9, var=.16); F('bronze', (.2,.13,.08), r=.4, m=.5, var=.06); F('anthr', (.075,.08,.09), r=.5, var=.05)
GL = ('glasd','glasn','glasw','glaso','glasr')
def skin(x, y, z, w, d, h, gl='glasd', fr='dunkel', fh=.15, bay=.1, t=.012, fin=.02, lit=.035):
	"""curtain wall: a floor line, close mullions, blinds and a few lit rooms"""
	box(gl, x, y, z, w, d, h); n = max(1, round(h/fh)); e = h/n
	for i in range(n+1): box(fr, x-.01, y-.01, z+i*e-t/2, w+.02, d+.02, t)
	for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d)):
		k = max(2, round(l/bay)); b = l/k
		for i in range(k+1): wb(fr, q, a0+b*i-.004, z, .008, h, 0, fin)
		for f in range(n):
			for i in range(k):
				r = R.random()
				if r < .1: wb('vorh', q, a0+b*i+.006, z+(f+u(.45,.7))*e, b-.012, e*.3, 0, .002)
				elif r < .1+lit: wb('winlit', q, a0+b*i+.006, z+f*e+.01, b-.012, e-.02, 0, .002)
def grid(x, y, z, w, d, h, st='portl', gl='glasd', fh=.17, bay=.17, p=.36, s=.3, o=.032, lit=.05):
	"""stone frame with deep windows, as on the Opernturm: p share of a pier, s share of a floor band"""
	box(gl, x, y, z, w, d, h); n = max(1, round(h/fh)); e = h/n
	for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d)):
		k = max(2, round(l/bay)); b = l/k
		for i in range(k+1): c = b*p*(1 if 0 < i < k else .75); wb(st, q, min(max(a0+b*i-c/2, a0-o*.5), a0+l-c+o), z, c, h, 0, o)
		for f in range(n+1): wb(st, q, a0-.004, z+f*e-(e*s/2 if f else 0), l+.008, e*s/(1 if 0 < f < n else 2), 0, o*.9)
		for f in range(n):
			for i in range(k):
				r = R.random(); a = a0+b*i+b*p/2; ww = b*(1-p); wb('anthr', q, a+ww/2-.003, z+f*e, .006, e, 0, .008)
				if r < .22: wb('vorh', q, a, z+(f+.55)*e, ww, e*.32, 0, .003)
				elif r < .22+lit: wb('winlit', q, a, z+(f+s/2)*e, ww, e*(1-s), 0, .003)
def lobby(x, y, w, d, c='sonne', h=.2, st='anthr'):
	"""glass hall on the ground with columns and a canopy"""
	box('glasw', x+.05, y+.05, .02, w-.1, d-.1, h)
	for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d)):
		k = max(2, round(l/.24))
		for i in range(0 if q[0] == 'l' else 1, k+1): wb(st, q, min(max(a0+l*i/k-.018, a0), a0+l-.036), .02, .036, h, -.036, 0)
		wb('schau', q, a0+.06, .03, l-.12, h*.7, -.049, -.045); wb(c, q, a0+l*.36, .02+h*.62, l*.28, .016, -.01, .1)
	box(st, x, y, .02+h-.012, w, d, .024)
def garden(x, y, z, w, d, n=5, wall='anthr', plant=False):
	"""green roof with trees, a deck, sun panels and a plant room"""
	flachdach(x, y, z, w, d, wall, 'gras', .05); Z = z+.008; k = min(w, d)
	if plant and k > .5: a = k*.3; box('anthr', x+w-a-.06, y+d-a-.06, Z, a, a, .11); klima(x+w-a, y+d-a, Z+.11, .07); klima(x+w-a+.12, y+d-a+.02, Z+.11, .06)
	box('holz2', x+.05, y+.05, Z, w*.42, d*.3, .01)
	for i in range(1+(k > .7)): X, Y = x+.12+i*.17, y+.12; tisch(X, Y, Z+.01); schirm(X, Y, A('weiss','sonne','mint'), Z+.01, .05)
	mensch(x+w*.44, y+.16, z=Z)
	for i in range(3): X = x+.06+i*(w-.16)/3; Y = y+d-.17; add('solar', [(X,Y,Z+.01),(X+w*.24,Y,Z+.01),(X+w*.24,Y+.1,Z+.06),(X,Y+.1,Z+.06)], [[0,1,2,3]]) if not plant or i < 2 else None
	for i in range(n+1): X, Y = x+w*(i+u(.3,.7))/(n+1), y+d*u(.42,.74); baum(X, Y, u(.5,.68), A('oak','oak','slim'), Z); [busch(x+w*u(.5,.93), y+d*u(.1,.35), .03, A(None,'weiss','pin'), Z) for _ in range(2)]
	[busch(x+w*(i+.5)/(2*n), y+.045, .024, A(None,None,'pin','sonne'), Z) for i in range(n, 2*n)]
def crown(x, y, z, w, d, h=.16, fr='anthr'): # open steel screen round the machines on the roof
	flachdach(x, y, z, w, d, fr, 'flach', .03); box('anthr', x+w*.25, y+d*.25, z, w*.5, d*.5, h*.6); [klima(x+w*a, y+d*b, z+.01, .08) for a, b in ((.08,.1),(.8,.12),(.1,.8))]
	for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d),(L1(y+d-.012),x,w),(R1(x+.012),y,d)):
		k = max(4, round(l/.05)); [wb(fr, q, a0+l*i/k-.004, z, .008, h, 0, .012) for i in range(k+1)]; wb(fr, q, a0, z+h, l, .014, -.002, .014)
def brace(q, a, l, z, h, n, m='weiss', t=.026, o=.03):
	"""cross braces over n bays"""
	for i in range(n):
		z0, z1 = z+h*i/n, z+h*(i+1)/n; P = lambda b, c: pt(q, b, o, c); beam(m, P(a, z0), P(a+l, z1), t); beam(m, P(a+l, z0), P(a, z1), t); wb(m, q, a, z1-t/2, l, t, o-.008, o+.012)
	for b in (a, a+l): beam(m, P(b, z), P(b, z+h), t)
def yard(n, m='walk', step=.36):
	lot(n, m); [(tree(.2+i*step, .09, .5), tree(n-.09, .2+i*step, .5)) for i in range(int((n-.2)/step))]
def terrace(x, y, z, w, d, n): [baum(x+w*(i+.5)/n, y+d/2, .42, A('oak','slim'), z) if i % 2 else busch(x+w*(i+.5)/n, y+d/2, .032, A(None,'pin','weiss'), z) for i in range(n)]
def balks(x, y, z, w, d, h, fh, c='anthr', every=2, bay=.34):
	"""single balconies with plants, moved by half a bay on every floor"""
	for f in range(1, round(h/fh)):
		for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d)):
			k = max(1, round(l/bay)); b = l/k
			for i in range(k):
				if (i+f) % every: continue
				a = a0+b*i+b*.12; zz = z+f*h/round(h/fh)-.012; wb(c, q, a, zz, b*.76, .014, 0, .08); wb('glasw', q, a, zz+.014, b*.76, .045, .074, .078); wb('alu', q, a, zz+.058, b*.76, .006, .072, .08)
				if R.random() < .45: p = pt(q, a+b*u(.15,.6), .045, zz+.014); busch(p[0], p[1], .018, A(None,'pin','rot','sonne'), p[2])
def wedge(): # leaning glass front between two steel frames, services at the back
	yard(2); x, y, w, d, H = .3, .3, 1.4, 1.35, 4.5; n = 28; e = (H-.24)/n; lobby(x, y, w, d, 'sonne', .22)
	for f in range(n):
		t = f/n; y0 = y+t*(d-.34); z = .24+f*e; box('glasd', x, y0, z, w, y+d-y0, e-.012); box('weiss' if f % 7 == 0 else 'dunkel', x-.006, y0-.02, z+e-.014, w+.016, y+d-y0+.026, .014)
		k = 14; [wb('dunkel', L1(y0), x+w*i/k-.003, z, .006, e, 0, .012) for i in range(k+1)]; [wb('winlit' if R.random() < .3 else 'vorh', L1(y0), x+w*i/k+.006, z+.01, w/k-.012, e*.5, 0, .002) for i in range(k) if R.random() < .1]
		j = max(2, round((y+d-y0)/.11)); [wb('dunkel', R1(x+w), y0+(y+d-y0)*i/j-.003, z, .006, e, 0, .014) for i in range(j+1)]; [wb('winlit', R1(x+w), y0+(y+d-y0)*i/j+.006, z+.01, (y+d-y0)/j-.012, e*.8, 0, .002) for i in range(j) if R.random() < .05]
	lean = lambda a, t: (x+a*w, y-.03+t*(d-.34), .24+t*(H-.24))
	for a in (0, 1/3, 2/3, 1): beam('weiss', lean(a, 0), lean(a, 1), .03)
	for i in range(4):
		for a in range(3): p, q = i/4, (i+1)/4; beam('weiss', lean((a+(i+a) % 2)/3, p), lean((a+1-(i+a) % 2)/3, q), .024)
	for i in range(4): # the side
		z0, z1 = .24+(H-.24)*i/4, .24+(H-.24)*(i+1)/4; ya, yb = y+i/4*(d-.34), y+(i+1)/4*(d-.34); X = x+w+.025; beam('weiss', (X, ya, z0), (X, y+d, z1), .024); beam('weiss', (X, y+d, z0), (X, yb, z1), .024); beam('weiss', (X, yb, z1), (X, y+d, z1), .026)
	beam('weiss', (x+w+.025, y+d, .24), (x+w+.025, y+d, H), .03); crown(x, y+d-.34, H, w, .34, .14)
def spire(): # four leaning planes of glass that do not quite meet
	yard(3); H = 7.3; a, b = .5, 2.5; n = 46; box('portl', .5, .5, .02, 2, 2, .03); lobby(.52, .52, 1.96, 1.96, 'weiss', .22)
	for f in range(n):
		t0, t1 = .03+f/n*.93, .03+(f+1)/n*.93; r0, r1 = 1-t0*.955, 1-t1*.955; z0, z1 = t0*H, t1*H; gl = 'glasw' if f % 9 != 8 else 'glasd'
		v = [(1.5+sx*r, 1.5+sy*r, z) for z, r in ((z0, r0), (z1, r1)) for sx, sy in ((-1,-1),(1,-1),(1,1),(-1,1))]; add(gl, v, CF); box('weiss', 1.5-r1-.006, 1.5-r1-.006, z1-.006, 2*r1+.012, 2*r1+.012, .009)
		k = max(2, round(2*r0/.13)); [(add('winlit' if R.random() < .3 else 'vorh', [(1.5-r0+2*r0*(i+.1)/k, 1.5-r0-.003, z0+.01), (1.5-r0+2*r0*(i+.9)/k, 1.5-r0-.003, z0+.01), (1.5-r1+2*r1*(i+.9)/k, 1.5-r1-.003-(r0-r1)*.4, z0+(z1-z0)*.6), (1.5-r1+2*r1*(i+.1)/k, 1.5-r1-.003-(r0-r1)*.4, z0+(z1-z0)*.6)], [[0,1,2,3]])) for i in range(k) if R.random() < .06]
	for i in range(1, 9):
		s = -1+i/4.5
		if abs(s) < .96: beam('alu', (1.5+s, .5-.004, .06), (1.5+s*.08, 1.415, H*.96), .012); beam('alu', (2.504, 1.5+s, .06), (1.585, 1.5+s*.08, H*.96), .012)
	for sx, sy, e in ((-1,-1,.0),(1,-1,.22),(1,1,-.14),(-1,1,.1)): beam('weiss', (1.5+sx*1.0, 1.5+sy*1.0, .03), (1.5+sx*.05, 1.5+sy*.05, H+e), .028)
	for e, s in ((0,-1),(.2,1)): add('glasw', [(1.5-.09, 1.5+s*.07, H*.94), (1.5+.09, 1.5+s*.07, H*.94), (1.5+.02, 1.5+s*.03, H+.05+e), (1.5-.03, 1.5+s*.03, H-.05+e)], [[0,1,2,3]])
def cone_(): # round tower with dark spirals
	yard(3); H = 5.5; n = 34; m = 36; P = [(.24+(H-.24)*k/n, .8*(.8+.32*math.sin(math.pi*min(1, k/n*1.02)*.92))*(1 if k < 22 else math.sqrt(max(.006, 1-((k-22)/12.2)**2)))) for k in range(n+1)]
	pt_ = lambda k, i: (1.5+P[k][1]*math.cos(math.tau*i/m), 1.5+P[k][1]*math.sin(math.tau*i/m), P[k][0]); cyl('glasw', 1.5, 1.5, .02, P[0][1]*.9, .22, n=m); [beam('weiss', (1.5+.67*math.cos(i*math.tau/18), 1.5+.67*math.sin(i*math.tau/18), .02), (1.5+.64*math.cos((i+(.5 if i % 2 else -.5))*math.tau/18), 1.5+.64*math.sin((i+(.5 if i % 2 else -.5))*math.tau/18), .26), .022) for i in range(18)]
	for k in range(n):
		for i in range(m): add('glasd' if (i-k) % 6 < 2 else 'glasw' if k < n-3 else 'glasn', [pt_(k, i), pt_(k, i+1), pt_(k+1, i+1), pt_(k+1, i)], [[0,1,2,3]])
	kit.ball('glasd', 1.5, 1.5, P[-1][0]-.01, P[-1][1]*1.02, .5)
	for k in range(n):
		for i in range(m):
			for s in (1, -1):
				if (i-k*s) % 6 == 0: beam('weiss', pt_(k, i), pt_(k+1, i+s), .017)
		cyl('alu', 1.5, 1.5, P[k][0]-.004, P[k][1]*1.004, .008, n=m)
def skygarden(): # wider at the top, vertical fins, a garden under a curved roof
	yard(3); n = 25; e = .17; lobby(.8, .98, 1.4, 1.04, 'sonne', .22); W = lambda t: 1.42+.62*t**1.7; Z = .24+n*e; D = lambda t: W(t)*.74
	for f in range(n):
		w, d = W(f/n), D(f/n); x, y, z = 1.5-w/2, 1.5-d/2, .24+f*e; box('glasn', x, y, z, w, d, e-.014); box('portl', x-.012, y-.012, z+e-.02, w+.024, d+.024, .02); [wb(A('winlit','vorh','vorh'), L1(y), x+w*i/14+.01, z+.01, w/14-.02, e*.5, 0, .002) for i in range(14) if R.random() < .14]
	for q in range(17):
		for f in range(n): t0, t1 = f/n, (f+1)/n; s = q/16-.5; beam('portl', (1.5+s*W(t0), 1.5-D(t0)/2-.018, .24+f*e), (1.5+s*W(t1), 1.5-D(t1)/2-.018, .24+(f+1)*e), .014); q < 13 and beam('portl', (1.5+W(t0)/2+.018, 1.5+(q/12-.5)*D(t0), .24+f*e), (1.5+W(t1)/2+.018, 1.5+(q/12-.5)*D(t1), .24+(f+1)*e), .014)
	w, d = W(1), D(1); x, y = 1.5-w/2, 1.5-d/2; box('gras', x, y, Z, w, d, .02); [baum(x+w*u(.1,.9), y+d*u(.12,.4), u(.45,.62), A('oak','slim'), Z+.02) for _ in range(9)]; [mensch(x+w*u(.1,.9), y+d*u(.1,.3), z=Z+.02) for _ in range(6)]
	k = 14; arc = lambda i: (y+.02+(d-.04)*i/k, Z+.12+.38*math.sin(math.pi*(.12+.8*i/k))) # louvred roof that falls to the front
	for i in range(5, k): (a, za), (b, zb) = arc(i), arc(i+1); add('anthr' if i % 2 else 'alu', [(x+.02,a,za),(x+w-.02,a,za),(x+w-.02,b,zb),(x+.02,b,zb)], [[0,1,2,3]])
	for j in range(9): X = x+.02+(w-.04)*j/8; [beam('weiss', (X, *arc(i)), (X, *arc(i+1)), .016) for i in range(k)]; beam('weiss', (X, y+.02, Z), (X, *arc(0)), .016)
	for i in range(0, k+1, 2): beam('weiss', (x+.02, *arc(i)), (x+w-.02, *arc(i)), .012)
def pyramid(): # bank tower in steel with a steel pyramid
	yard(3); grid(.45, .45, .02, 2.1, 2.1, .52, 'portl', 'glasd', .26, .26); garden(.45, .45, .54, 2.1, 2.1, 6); x, w, H = .72, 1.56, 5.0
	grid(x, x, .55, w, w, H, 'dachz', 'glasd', .17, .135, .34, .34, .022, .06); [box('glasd', *q, .55, .07, .07, H) for q in ((x-.01,x-.03),(x+w-.055,x-.03),(x+w-.04,x+w-.06))]; z = .55+H; box('alu', x-.03, x-.03, z, w+.06, w+.06, .07); z += .07; h = .78; k = 9
	for i in range(k): # stepped seams
		a, b = i/k, (i+1)/k; r0, r1 = w/2*(1-a), w/2*(1-b)+.004; add('dachz', [(1.5+sx*r, 1.5+sy*r, zz) for zz, r in ((z+h*a, r0), (z+h*b, r1)) for sx, sy in ((-1,-1),(1,-1),(1,1),(-1,1))], CF); box('alu', 1.5-r1-.01, 1.5-r1-.01, z+h*b-.006, 2*r1+.02, 2*r1+.02, .01)
	for sx, sy in ((-1,-1),(1,-1),(1,1)): beam('alu', (1.5+sx*w/2, 1.5+sy*w/2, z), (1.5, 1.5, z+h), .024)
	ball('licht', 1.5, 1.5, z+h+.02, .03, 1, 12, 8)
def trio(): # dark, stone and brick tower on one base
	yard(3); grid(.4, .4, .02, 2.2, 2.2, .46, 'portl', 'glasd', .23, .25, .3); garden(.4, .4, .48, 2.2, 2.2, 7)
	skin(.52, 1.55, .49, .92, .92, 5.1, 'glasd', 'weiss', .16, .115, .01, .022); brace(R1(1.44), 1.55, .92, .49, 5.1, 4); garden(.52, 1.55, 5.59, .92, .92, 4)
	grid(1.6, 1.42, .49, .84, .98, 4.0, 'sandst', 'glasd', .17, .17); garden(1.6, 1.42, 4.49, .84, .98, 4, 'sandst')
	grid(.62, .52, .49, .95, .72, 2.5, 'klinker', 'glasd', .18, .19, .42, .36); garden(.62, .52, 2.99, .95, .72, 4, 'klinker')
def b339(): # brick homes in two steps with balconies
	yard(2, 'lawn'); H, h = 3.7, 2.7; grid(.35, .78, .02, 1.25, .9, H, 'klinker', 'glasn', .18, .21, .46, .4, .026, .09); balks(.35, .78, .02, 1.25, .9, H, .18, 'anthr'); garden(.35, .78, H+.02, 1.25, .9, 5, 'klinker', True); grid(.62, .3, .02, .98, .48, h, 'klinkb', 'glasn', .18, .2, .44, .4, .026, .09); balks(.62, .3, .02, .98, .48, h, .18, 'anthr'); garden(.62, .3, h+.02, .98, .48, 3, 'klinkb'); rim(2, .33, .7)
def b340(): # round tower, glass behind sweeping balconies full of plants
	yard(2); n = 20; e = .185; cyl('glasd', 1, 1, .02, .56, e, n=48); [beam('portl', (1+.66*math.cos(i*.524), 1+.66*math.sin(i*.524), .02), (1+.66*math.cos(i*.524), 1+.66*math.sin(i*.524), .02+e), .045) for i in range(12)]
	for f in range(1, n):
		z = .02+f*e; g_ = f % 5 == 0; r = .6; cyl('glasn', 1, 1, z, r, e, n=48); cyl('portl', 1, 1, z-.012, r+.12, .026, n=48)
		for i in range(48): a = i*math.tau/48; c, s = math.cos(a), math.sin(a); i % 2 or beam('anthr', (1+r*1.004*c, 1+r*1.004*s, z), (1+r*1.004*c, 1+r*1.004*s, z+e), .008); c2, s2 = math.cos(a+math.tau/48), math.sin(a+math.tau/48); q = r+.112; add('glasw', [(1+q*c, 1+q*s, z+.014), (1+q*c2, 1+q*s2, z+.014), (1+q*c2, 1+q*s2, z+.055), (1+q*c, 1+q*s, z+.055)], [[0,1,2,3]]); beam('weiss', (1+q*c, 1+q*s, z+.057), (1+q*c2, 1+q*s2, z+.057), .007)
		for i in range(16): # a wall between two homes, blinds, light and flower pots
			a = i*math.tau/16+f*.13; c, s = math.cos(a), math.sin(a); R.random() < .35 and beam('portl', (1+r*c, 1+r*s, z+e/2), (1+(r+.1)*c, 1+(r+.1)*s, z+e/2), .02)
			b = a+.14; R.random() < (.95 if g_ else .4) and busch(1+(r+.07)*math.cos(b), 1+(r+.07)*math.sin(b), .03 if g_ else .022, A(None,None,'pin','rot','sonne'), z+.014)
			b = a+.05; b2 = b+.1; R.random() < .3 and add(A('winlit','vorh','vorh'), [(1+r*1.006*math.cos(b), 1+r*1.006*math.sin(b), z+.02), (1+r*1.006*math.cos(b2), 1+r*1.006*math.sin(b2), z+.02), (1+r*1.006*math.cos(b2), 1+r*1.006*math.sin(b2), z+e-.03), (1+r*1.006*math.cos(b), 1+r*1.006*math.sin(b), z+e-.03)], [[0,1,2,3]])
	z = .02+n*e; cyl('portl', 1, 1, z-.012, .74, .05, n=48); cyl('gras', 1, 1, z+.03, .69, .012, n=48); [baum(1+.46*math.cos(a), 1+.46*math.sin(a), .6, A('oak','slim'), z+.04) for a in (0,.7,1.4,2.3,4.1,5.2)]; [busch(1+.6*math.cos(a*.4), 1+.6*math.sin(a*.4), .028, A(None,'pin','weiss'), z+.04) for a in range(16)]; cyl('anthr', 1.12, 1.15, z+.04, .2, .13, n=24); cyl('holz2', .82, .72, z+.04, .17, .008, n=20); tisch(.82, .7, z+.05); schirm(.82, .7, 'weiss', z+.05, .06)
def b341(): # sandstone steps full of terraces
	yard(2); z = .02
	for x, y, w, d, h in ((.3,.3,1.4,1.4,1.4),(.45,.52,1.2,1.13,1.25),(.6,.76,1.0,.84,1.1)):
		grid(x, y, z, w, d, h, 'sandst', 'glasn', .176, .19, .42, .36, .028, .08); balks(x, y, z, w, d, h, .176, 'anthr', 3, .24); z += h; garden(x, y, z, w, d, 4, 'sandst', x > .55); terrace(x+.05, y+.02, z+.01, w-.1, .1, 7); z += .005
def b342(): # two slim towers, dark glass and stone
	yard(3, 'lawn'); skin(.45, 1.6, .02, .95, .95, 5.2, 'glasd', 'weiss', .17, .135, .012, .024); balks(.45, 1.6, .02, .95, .95, 5.2, .17, 'weiss', 3, .32); garden(.45, 1.6, 5.22, .95, .95, 5, 'weiss', True); grid(1.55, .5, .02, .95, .95, 4.2, 'portl', 'glasn', .175, .19, .36, .3, .03, .08); balks(1.55, .5, .02, .95, .95, 4.2, .175, 'anthr', 3, .32); garden(1.55, .5, 4.22, .95, .95, 5, 'portl'); rim(3, .36, .9); box('platte', .378, .428, .004, .844, .544, .018); box('wass', .4, .45, .012, .8, .5, .0125); [mensch(.4+u(0,.8), .38) for _ in range(3)]
def b343(): # homes stacked like boxes, every block moved
	yard(3, 'lawn'); grid(.5, .5, .02, 2, 2, .4, 'portl', 'glasd', .2, .22); garden(.5, .5, .42, 2, 2, 7); z = .43; n = 9
	for k in range(n):
		ox, oy = ((0,0),(.12,-.06),(-.08,.1),(.06,.08),(-.1,-.1))[k % 5]; s = 1.34; x, y = 1.5-s/2+ox, 1.5-s/2+oy; h = .56; m = ('weiss','portl')[k % 2]; skin(x, y, z, s, s, h-.02, 'glasn', m, h/3, .15, .02, .02, .07); balks(x, y, z, s, s, h, h/3, m, 2, .33); box(m, x-.03, y-.03, z+h-.03, s+.06, s+.06, .03); z += h; terrace(x+.06, y+.0, z, s-.12, .08, 6) if k < n-1 else garden(x, y, z, s, s, 6, m, True)
def b155(): # three office blocks
	yard(2); skin(.3, .95, .02, .8, .8, 1.75, 'glasd', 'weiss', .16, .12); garden(.3, .95, 1.77, .8, .8, 3); grid(1.0, .45, .02, .75, .95, 1.2, 'portl', 'glasd', .17, .17); garden(1.0, .45, 1.22, .75, .95, 3, 'portl'); grid(.25, .3, .02, .75, .65, .82, 'klinker', 'glasd', .2, .19, .4, .34); garden(.25, .3, .84, .75, .65, 3, 'klinker')
def b157(): yard(2); grid(.25, .25, .02, 1.5, 1.5, 1.9, 'sandst', 'glasd', .173, .188, .34, .28); garden(.25, .25, 1.92, 1.5, 1.5, 5, 'sandst'); shopfront(.25, .25, .02, 1.5, 1.5, .22, 'green'); skin(.55, .62, 1.93, 1.0, .95, .5, 'glasd', 'weiss', .16, .12); garden(.55, .62, 2.43, 1.0, .95, 4, 'weiss', True)
def b183(): yard(3); lobby(.45, .45, 2.1, 2.1, 'sonne', .24); skin(.45, .45, .27, 2.1, 2.1, 2.4, 'glasn', 'weiss', .165, .13, .014, .026); [(wb('weiss', q, .45+i*.7-.02, .02, .04, 2.66, .0, .05)) for q in (L1(.45), R1(2.55)) for i in range(4)]; garden(.45, .45, 2.67, 2.1, 2.1, 9, 'weiss'); skin(.95, 1.05, 2.68, 1.25, 1.2, .35, 'glasd', 'weiss', .175, .13); crown(.95, 1.05, 3.03, 1.25, 1.2, .14)
def b187(): yard(3); grid(.45, 1.35, .02, 1.25, 1.2, 3.9, 'granit', 'glasd', .17, .16, .4, .34, .03); crown(.45, 1.35, 3.92, 1.25, 1.2, .18); skin(1.5, .5, .02, 1.05, 1.15, 2.5, 'glasd', 'weiss', .16, .12); brace(L1(.5), 1.5, 1.05, .02, 2.5, 3); garden(1.5, .5, 2.52, 1.05, 1.15, 5); grid(.4, .55, .02, 1.1, .8, .75, 'portl', 'glasd', .185, .19); garden(.4, .55, .77, 1.1, .8, 4, 'portl')
def slim_(k):
	lot(1); w = .7; a = .15
	if k == 353: lobby(a, a, w, w, 'sonne', .2); skin(a, a, .23, w, w, 2.1, 'glasd', 'weiss', .15, .115); brace(R1(a+w), a, w, .23, 2.1, 2, 'weiss', .02); garden(a, a, 2.33, w, w, 3)
	elif k == 355: lobby(a, a, w, w, 'weiss', .2); skin(a, a, .23, w, w, 2.4, 'glasn', 'dunkel', .15, .1); crown(a, a, 2.63, w, w, .16); cyl('alu', .5, .5, 2.73, .014, .5, .004)
	elif k == 356: grid(a, a, .02, w, w, 1.65, 'klinker', 'glasd', .183, .17, .42, .36); garden(a, a, 1.67, w, w, 4, 'klinker')
	elif k == 335: grid(a, a, .02, w, w, 1.8, 'sandst', 'glasn', .18, .17, .42, .36, .03, .08); balks(a, a, .02, w, w, 1.8, .18, 'anthr', 2, .23); garden(a, a, 1.82, w, w, 4, 'sandst')
	elif k == 332: grid(a, a, .02, w, w, 2.0, 'portl', 'glasn', .182, .17, .36, .32, .028, .08); balks(a, a, .02, w, w, 2.0, .182, 'weiss', 2, .23); garden(a, a, 2.02, w, w, 4, 'portl')
	[tree(q, .06, .4) for q in (.12, .5, .88)]; [tree(.94, q, .4) for q in (.3, .7)]
def b395(): # red granite with a glass bay and a copper pyramid
	yard(2); x, w, H = .38, 1.24, 3.3; grid(.28, .28, .02, 1.44, 1.44, .5, 'granit', 'glasd', .25, .24, .34); garden(.28, .28, .52, 1.44, 1.44, 5, 'granit'); grid(x, x, .53, w, w, H, 'granit', 'glasd', .165, .155, .42, .36); z = .53+H
	for q in (L1(x), R1(x+w)): wb('glasd', q, x+w/2-.16, .53, .32, H+.1, 0, .05); [wb('weiss', q, x+w/2-.16+i*.08-.004, .53, .008, H+.1, .04, .062) for i in range(5)]; [wb('weiss', q, x+w/2-.16, .53+i*.165, .32, .009, .04, .058) for i in range(21)]
	box('granit', x-.03, x-.03, z, w+.06, w+.06, .06); grid(x+.14, x+.14, z+.06, w-.28, w-.28, .34, 'granit', 'glasd', .17, .16, .42, .3); z += .4; a = w/2-.1; h = .66
	for i in range(7): r0, r1 = a*(1-i/7), a*(1-(i+1)/7)+.004; add('dachg', [(1+sx*r, 1+sy*r, zz) for zz, r in ((z+h*i/7, r0), (z+h*(i+1)/7, r1)) for sx, sy in ((-1,-1),(1,-1),(1,1),(-1,1))], CF); box('kupfer', 1-r1-.008, 1-r1-.008, z+h*(i+1)/7-.005, 2*r1+.016, 2*r1+.016, .009)
	[beam('kupfer', (1+sx*a, 1+sy*a, z), (1, 1, z+h), .02) for sx, sy in ((-1,-1),(1,-1),(1,1))]; ball('licht', 1, 1, z+h+.015, .022, 1, 10, 7)
def b396(): # three glass slabs that climb like stairs, a brace on the tall one
	yard(2); lobby(.28, .32, 1.44, 1.36, 'weiss', .22)
	for k, (x, w, h, gl, m) in enumerate(((.28, .46, 2.0, 'glasd', 'weiss'), (.76, .46, 2.9, 'glasn', 'weiss'), (1.24, .48, 3.9, 'glasd', 'weiss'))): skin(x, .32, .25, w, 1.36, h, gl, m, .155, .115, .011, .022); garden(x, .32, .25+h, w, 1.36, 4, 'weiss', k == 2)
	brace(R1(1.72), .32, 1.36, .25, 3.9, 3)
def b397(): # two stone slabs with a dark glass joint
	yard(2); grid(.3, 1.02, .02, 1.4, .66, 3.6, 'portl', 'glasd', .171, .17, .38, .3); garden(.3, 1.02, 3.62, 1.4, .66, 6, 'portl', True); skin(.42, .9, .02, 1.2, .14, 3.3, 'glasd', 'dunkel', .17, .1); grid(.3, .3, .02, 1.4, .6, 2.7, 'sandst', 'glasd', .17, .17, .38, .3); garden(.3, .3, 2.72, 1.4, .6, 6, 'sandst'); shopfront(.3, .3, .02, 1.4, .6, .2, 'teal')
NEW = {395: b395, 396: b396, 397: b397}
TOWERS = {**NEW, 357: wedge, 360: spire, 361: cone_, 362: skygarden, 363: pyramid, 364: trio, 339: b339, 340: b340, 341: b341, 342: b342, 343: b343, 155: b155, 157: b157, 183: b183, 187: b187, **{k: (lambda k=k: slim_(k)) for k in (332, 335, 353, 355, 356)}}
CALM = (175, 177, 179, 333, 334, 336, 337, 338, 344, 349, 350, 352, 354) # classic shapes that only lose the mirrored sky
def calm():
	for a, b in (('glassb', 'glasn'), ('glassg', 'glaso'), ('glass', 'glasd')):
		if a in kit.B: v, f = kit.B.pop(a); kit.add(b, v, f)
	if ID[0] == 349: # the bank gets floors behind its tall windows
		for q, a, l in ((L1(.185), .2, 1.6), (R1(1.855), .27, 1.5)): [wb('anthr', q, a, .28+j*.2-.008, l, .016, 0, .006) for j in range(1, 4)]; [wb('anthr', q, a+l*i/24-.003, .28, .006, .8, 0, .005) for i in range(25)]
