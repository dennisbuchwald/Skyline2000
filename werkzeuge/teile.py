"""Finer versions of all parts from kit.py. They replace the classic ones, so every recipe in gebaeude.py, dichte.py and render.py gets the new look."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fein import *
import fein, kit, gebaeude as g, dichte, render, haus
L1 = lambda y: ('l', y)
R1 = lambda x: ('r', x)
WORK = (*range(132,140), *range(158,166), *range(188,194), *range(201,208), 216, 220, 224, 240, 241, 242, 244, 246, 249, 250, 366, 367, 369)
ID = [0]; GROUND = ['gras']; SPOT = []; add0 = kit.add
def add(m, v, f):
    add0(m, v, f)
    if v and m not in ('gras','pfl','kies','platte','kante','walk','lawn'):
        xs, ys, zs = zip(*v); (max(zs) > .045 or m in ('water','wass','asph','road','lot','line')) and SPOT.append((min(xs), min(ys), max(xs), max(ys), min(zs)))
def free(r, x0=.06, y0=.06, x1=None, y1=None, tries=60, n=1):
    """a random spot on the ground with room for radius r"""
    for _ in range(tries):
        x, y = u(x0+r, (x1 or n-.06)-r), u(y0+r, (y1 or n-.06)-r)
        if all(x+r < a or x-r > c or y+r < b or y-r > d or z > .3 for a, b, c, d, z in SPOT): return x, y
def materials2():
    """the classic material names, now with texture"""
    F = fine; T = lambda *q, **k: [F(n, c, kind, **k) for n, c, kind in q]
    T(('brick',(.47,.15,.085),'brick'),('brick2',(.6,.27,.14),'brick'),('brown',(.3,.15,.09),'brick'),('stone',(.58,.52,.42),'brick'), r=.9, var=.15)
    T(('white',(.9,.88,.83),''),('cream',(.86,.74,.53),''),('beige',(.74,.58,.38),''),('pink',(.78,.38,.3),''),('mustard',(.86,.56,.17),''), r=.8, var=.05)
    T(('sky',(.28,.5,.66),'siding'),('teal',(.13,.44,.41),'siding'), r=.75, var=.05)
    T(('conc',(.62,.6,.55),''),('grey',(.4,.41,.42),''),('roofg',(.42,.41,.39),''), r=.9, var=.13, scale=24); F('dark', (.09,.1,.115), r=.5, ao=.2)
    T(('steel',(.62,.66,.7),'metal'),('metal',(.5,.53,.56),'metal'),('rust',(.42,.18,.08),'metal'),('blueroof',(.13,.34,.54),'metal'),('redroof',(.6,.1,.065),'metal'),('rgreen',(.12,.36,.24),'metal'),('copper',(.24,.54,.45),'metal'), r=.45, m=.25, var=.1)
    F('slate', (.17,.2,.26), 'slate', .6, var=.2, scale=20); F('tile', (.66,.2,.075), 'roof', .8, var=.2, scale=20); F('board', (.45,.27,.13), 'planks', .8, var=.2)
    F('lawn', (.15,.33,.045), 'grass', .95, var=.22, scale=16, c2=(.09,.24,.03), bev=0); F('dirt', (.4,.3,.2), r=.95, var=.16, scale=70, bev=0); F('burnt', (.15,.13,.115), r=.95, var=.4, scale=20); F('sand', (.76,.62,.38), r=.95, var=.15, scale=60, bev=0)
    F('walk', (.62,.57,.5), 'pave', .85, var=.08); T(('road',(.105,.108,.118),''),('lot',(.15,.152,.16),''), r=.92, var=.14, scale=45, bev=0); F('line', (.9,.89,.85), r=.7, var=.05, bev=0, ao=0); F('yel', (.95,.62,.08), r=.7, var=.05, bev=0, ao=0)
    F('water', (.09,.46,.62), r=.05, m=.1, c2=(.04,.3,.5), scale=9, bev=0, ao=.2); G = lambda n, c, d: F(n, c, r=.06, m=.5, c2=d, scale=2.4, bev=0, ao=.25)
    G('glass', (.2,.42,.62), (.035,.13,.27)); G('glass2', (.36,.62,.7), (.08,.25,.33)); G('glassb', (.16,.42,.75), (.02,.13,.36)); G('glassg', (.24,.56,.46), (.04,.22,.18)); F('win', (.3,.5,.62), r=.07, m=.35, c2=(.035,.09,.15), scale=5, bev=0, ao=.3)
    F('trunk', (.23,.13,.07), r=.9, var=.25, scale=40); F('gold', (.92,.62,.16), r=.3, m=.7, var=.05); F('red', (.74,.06,.035), r=.35, var=.03); F('blue', (.05,.22,.6), r=.35, var=.03); F('yellow', (.95,.62,.06), r=.4, var=.03); F('orange', (.88,.32,.05), r=.4, var=.03); F('green', (.09,.45,.15), r=.5, var=.04)
    F('schaum', (.93,.97,1), r=.6, bev=0, ao=0); F('grau', (.45,.46,.5), r=.8, var=.08)
CAR = dict(red='rot', blue='hblau', yellow='sonne', white='weiss', dark='dunkel', steel='alu')
def car(x, y, ax, c=None, z=.022): auto(x, y, ax, CAR.get(c, c), z=max(.014, z-.006))
def tree(x, y, s=1, z=0, kind=None):
    if s < .5 and not kind: busch(x, y, .05*s+.012, A(None,'pin','weiss','rot'), max(z, .02)); return
    kind = kind or (A('slim','oak','oak') if s < .7 else A('oak','oak','oak','oak','pine','pine','slim','herbst')); baum(x, y, s*(.92 if s > .7 else 1.1), kind, max(z, .02))
def lot(n, m='walk'):
    GROUND[0] = dict(lawn='gras', walk='pfl').get(m, m)
    if m == 'lawn': grund(n)
    elif m == 'walk': grund(n, 'pfl')
    else: box('kante', 0, 0, -.01, n, n, .026); box(m, .025, .025, 0, n-.05, n-.05, .02); m == 'lot' and [box('grau', u(.1,n-.2), u(.1,n-.2), .0195, u(.03,.1), u(.03,.1), .0008) for _ in range(3*n*n)]
    SPOT.clear()
def rim(n, ds=.27, s=.7, skip=()):
    k = int(n/ds)
    for i in range(k):
        q = (i+.5)*n/k
        if 'b' not in skip: tree(q+u(-.03,.03), n-.1, s*u(.9,1.15))
        if 'l' not in skip and q < n-.2: tree(.1, q+u(-.03,.03), s*u(.9,1.15))
def fence(n, m='grey', h=.07): m = dict(grey='eisen').get(m, m); zaun(.05, .05, n-.05, .05, m, h, .05); zaun(n-.05, .05, n-.05, n-.05, m, h, .05)
def fac(x, y, z, w, d, h, wall, nf=None, bay=.19, win='win', fx=.55, fz=.58, sill='white', band=None, lit=.03):
    box(wall, x, y, z, w, d, h); nf = nf or max(1, round(h/.17)); fh = h/nf; F, G = L1(y), R1(x+w); low = z < .06; home = h < .6 and fx < .56 and win == 'win'
    shut = A(None,'tuer1','tuer3','weiss','salbei') if home else None; fr = 'weiss' if wall not in ('white','steel') or R.random() < .5 else 'dunkel'; col = 'burnt' if wall == 'burnt' else None
    if col: fr = 'dunkel'; shut = None
    if low and h > .25: box('stein' if not col else 'burnt', x-.007, y-.007, .012, w+.014, d+.014, .035)
    if not col and h > .3: box(band or ('weiss' if wall != 'white' else 'kante'), x-.014, y-.014, z+h-.022, w+.028, d+.028, .018)
    balk = h > .9 and fx > .5 and wall in ('cream','brick2','brown','white','brick') and low
    for q, a0, l in ((F,x,w),(G,y,d)):
        n = max(1, round(l/bay)); b = l/n; cols = [i for i in range(n) if balk and (i*7+n) % 3 == 0]
        if fx > .5 and h > .5 and not col: [wb(band or 'kante', q, a0+b*i-.006, z, .012, h, 0, .008) for i in range(0, n+1)]
        for f in range(nf):
            zz = z+f*fh+fh*(1-fz)/2; hh = fh*fz
            if band: wb(band, q, a0-.006, z+f*fh-.008, l+.012, .016, 0, .013)
            for i in range(n):
                ww = b*fx; a = a0+b*(i+.5)-ww/2
                if col:
                    wb('dunkel', q, a, zz, ww, hh, 0, .003); R.random() < .6 and [wb('board', q, a-.01, zz+hh*e, ww+.02, .014, .003, .01) for e in (.2,.6)]; continue
                glass = 'winlit' if R.random() < lit else 'glas' if win == 'win' else win
                window(q, a, zz, ww, hh, fr, shut=shut if ww < b*.52 else None, flow=home and R.random() < .3, bars=2 if ww > .13 else 1, cross=0 if fx > .6 else 1, sill='kante' if sill else None, cur=.45, g=glass, t=.009 if ww < .08 else .012)
                if i in cols and f:
                    wb('kante', q, a-.03, z+f*fh-.006, ww+.06, .012, 0, .075); wb('glass2', q, a-.03, z+f*fh+.006, ww+.06, .045, .069, .073); wb('eisen', q, a-.03, z+f*fh+.05, ww+.06, .006, .067, .075)
                    if R.random() < .4: cards('laub1', *pt(q, a+u(0,ww), .05, z+f*fh+.05), .018, 18, .009); ball(A('rot','pin','sonne'), *pt(q, a+ww*.5, .062, z+f*fh+.056), .009, 1, 6, 4)
def curtain(x, y, z, w, d, h, gl='glass', fr='white', fh=.13, bay=.15, t=.012):
    box(gl, x, y, z, w, d, h); n = max(1, round(h/fh)); e = h/n; fr = dict(white='weiss', steel='alu', dark='dunkel').get(fr, fr)
    for i in range(n+1): box(fr, x-.012, y-.012, z+i*e-t*.6, w+.024, d+.024, t*1.2)
    for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d)):
        k = max(2, round(l/bay*1.8)); b = l/k
        for i in range(k+1): wb('alu' if fr != 'dunkel' else 'dunkel', q, a0+b*i-.0025, z, .005, h, 0, .017)
        for f in range(n):
            for i in range(k):
                r = R.random()
                if r < .13: wb('vorh', q, a0+b*i+.003, z+(f+u(.35,.6))*e, b-.006, e*.4, 0, .002)
                elif r < .16: wb('winlit', q, a0+b*i+.003, z+f*e+.008, b-.006, e-.016, 0, .002)
    for a in (-.013, w-.011):
        for c in (-.013, d-.011): box(fr, x+a, y+c, z, .024, .024, h)
    if z < .06 and w > .5 and h > .5:
        for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d)): wb('schau', q, a0+.02, z, l-.04, .13, .003, .02); [wb('dunkel', q, a0+.02+(l-.04)*j/6-.003, z, .006, .13, .02, .024) for j in range(7)]; wb(A('oran','sonne','mint','weiss'), q, a0+l*.35, z+.125, l*.3, .014, .02, .09)
def rf(x, y, z, w, d, wall='conc', n=4, pad=False):
    big = w*d > .55 and wall != 'burnt'; green = big and R.random() < .45 and not pad and ID[0] not in WORK; m = dict(roofg='weiss', white='weiss', grey='kante', conc='kante').get(wall, wall); flachdach(x, y, z, w, d, m, 'gras' if green else 'burnt' if wall == 'burnt' else A('kies2','flach'), .042)
    if pad:
        r = min(w, d)*.36; X, Y = x+w/2, y+d/2; cyl('asph', X, Y, z+.008, r, .03, n=36); cyl('line', X, Y, z+.036, r*.88, .004, n=36); cyl('asph', X, Y, z+.0385, r*.78, .004, n=36); [box('line', X+a*r, Y+b*r, z+.041, c*r, e*r, .003) for a, b, c, e in ((-.3,-.3,.12,.6),(.18,-.3,.12,.6),(-.2,-.06,.4,.12))]; [ball('licht', X+r*math.cos(i*.785), Y+r*math.sin(i*.785), z+.045, .009, 1, 7, 5) for i in range(8)]; return
    if wall == 'burnt': [box(A('board','grau','dunkel'), u(x+.05,x+w-.15), u(y+.05,y+d-.15), z, u(.05,.13), u(.03,.08), u(.02,.06)) for _ in range(n*2)]; return
    if min(w, d) < .2: return
    k = max(2, int(w/.19)); j = max(2, int(d/.19)); cells = [(a, b) for a in range(k) for b in range(j)]; R.shuffle(cells); cw, cd = (w-.06)/k, (d-.06)/j; s = min(cw, cd)
    for i, (a, b) in enumerate(cells[:max(n, int(k*j*(.55 if big else .5)))]):
        X, Y = x+.03+a*cw, y+.03+b*cd; r = R.random(); Z = z+.008
        if green and r < .45: baum(X+cw/2, Y+cd/2, .5, A('oak','oak','slim'), Z)
        elif green and r < .6: box('holz2', X, Y, Z, cw, cd, .01); tisch(X+cw/2, Y+cd/2, Z+.01); schirm(X+cw/2, Y+cd/2, A('rot','mint','sonne','hblau'), Z+.01, .05)
        elif green and r < .7: mensch(X+cw/2, Y+cd/2, z=Z)
        elif r < .3: klima(X+.01, Y+.01, Z, s*.62)
        elif r < .42: box('kante', X, Y, Z, cw*.75, cd*.7, .1); box('tuer1', X+cw*.2, Y-.003, Z, .045, .006, .075)
        elif r < .55: cyl('alu', X+s/2, Y+s/2, Z, s*.16, .055, n=12); cyl('dunkel', X+s/2, Y+s/2, Z+.055, s*.2, .012, n=12)
        elif r < .8: add('solar', [(X,Y,Z+.01),(X+cw*.86,Y,Z+.01),(X+cw*.86,Y+cd*.7,Z+.06),(X,Y+cd*.7,Z+.06)], [[0,1,2,3]]); [beam('alu', (X+cw*.86*q,Y,Z+.012), (X+cw*.86*q,Y+cd*.7,Z+.062), .005) for q in (0,.5,1)]
        elif r < .87: schuessel(X+s/2, Y+s/2, Z)
        elif r < .94: box('glas', X+.02, Y+.02, Z, cw*.6, cd*.6, .02); box('weiss', X+.012, Y+.012, Z, cw*.6+.016, cd*.6+.016, .012)
def gable(m, x, y, z, w, d, h, ax=1, o=.035, wall=None): roof(m, x, y, z, w, d, h, ax, o, wall, .018)
def hip(m, x, y, z, w, d, h, o=.035):
    box('weiss', x-o, y-o, z-.014, w+2*o, d+2*o, .016); k = min(w, d)/2+o; x0, y0, x1, y1 = x-o, y-o, x+w+o, y+d+o; p, q = ((x0+k,(y0+y1)/2,z+h),(x1-k,(y0+y1)/2,z+h)) if w >= d else (((x0+x1)/2,y0+k,z+h),((x0+x1)/2,y1-k,z+h)); c = [(x0,y0,z),(x1,y0,z),(x1,y1,z),(x0,y1,z)]
    add(m, c+[p,q], [[0,1,5,4],[1,2,5],[2,3,4,5],[3,0,4],[0,3,2,1]] if w >= d else [[0,1,4],[1,2,5,4],[2,3,5],[3,0,4,5],[0,3,2,1]])
    e = [(c[0],p),(c[1],q),(c[2],q),(c[3],p),(p,q)] if w >= d else [(c[0],p),(c[1],p),(c[2],q),(c[3],q),(p,q)]; [beam(m, (a[0],a[1],a[2]+.004), (b[0],b[1],b[2]+.004), .018) for a, b in e if a != b]; beam('alu', (x0,y0,z+.004), (x1,y0,z+.004), .014); beam('alu', (x1,y0,z+.004), (x1,y1,z+.004), .014)
def awn(x, y, z, w, c='red', dp=.12): markise(L1(y), x, z+.02, w, dict(red='rot',blue='hblau',yellow='sonne',orange='oran',green='tuer1').get(c, c), dp*.8, .035)
def shopfront(x, y, z, w, d, h=.2, c='red', frame='white'):
    c = dict(red='rot', blue='hblau', yellow='sonne', orange='oran', green='tuer1', teal='tuer1').get(c, c); f = 'tuer1' if c != 'tuer1' else 'dunkel'; k = min(h*.72, .15)
    for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d)):
        n = max(2, round((l-.04)/.24)); b = (l-.04)/n; dr = n//2 if q[0] == 'l' else -1
        for i in range(n):
            a = a0+.02+b*i
            if i == dr: door(q, a+b/2-.04, .02, .08, k-.01, A('tuer1','tuer2','tuer3'), 1, lamp=False); continue
            wb('schau', q, a+.012, z+.03, b-.024, k-.03, .008, .012); [wb(A('korn','oran','holz2','sonne','rot','mint','hblau','pin'), q, a+.03+j*.036, z+.035, .024, u(.015,.045), .012, .016) for j in range(max(1, int((b-.05)/.036)))]
            [wb(f, q, *e, .008, .022) for e in ((a+.004,z+.02,b-.008,.012),(a+.004,z+k-.004,b-.008,.012),(a+.004,z+.02,.011,k-.02),(a+b-.015,z+.02,.011,k-.02),(a+b/2-.003,z+.02,.006,k-.02))]
        wb(f, q, a0+.02, z+k+.01, l-.04, .036, .004, .016); [wb('licht', q, a0+l*.3+i*.04, z+k+.018, .022, .02, .016, .019) for i in range(max(2, int(l*.4/.04)))]; markise(q, a0+.02, z+k+.012, l-.04, c, .095 if q[0] == 'l' else .06, .036)
def stack(x, y, h, r=.05, c='brick2', z=0, smoke=True):
    cyl(c, x, y, z, r*1.3, h, r, n=26); [cyl(m, x, y, z+h*q, r*1.09+.001, h*.045, r*1.07, n=26) for m, q in (('weiss',.8),('rot',.845),('weiss',.89))]; [cyl('kante', x, y, z+h*q, r*(1.32-.3*q), .008, n=26) for q in (.2,.4,.6)]; cyl('kante', x, y, z+h-.02, r*1.15, .028, n=26); cyl('dunkel', x, y, z+h+.008, r*.82, .003, n=20)
    [beam('eisen', (x+r*1.12, y-r*.75, z+.1+i*.03), (x+r*1.32, y-r*.45, z+.1+i*.03), .004) for i in range(int((h*.72)/.03))]
    if smoke: kit.EM.append((x, y, z+h))
def tank(x, y, r, h, m='white'):
    m = dict(white='weiss', steel='alu').get(m, m); cyl(m, x, y, .01, r, h, n=36); [cyl('kante', x, y, h*q, r*1.012, .007, n=36) for q in (.02,.25,.5,.75,.98)]; cyl(m, x, y, h+.01, r, r*.22, r*.12, n=36); cyl('alu', x, y, h+r*.22, r*.12, .02, n=12)
    [beam('eisen', (x+r*math.cos(a), y+r*math.sin(a), h+.01), (x+r*math.cos(a), y+r*math.sin(a), h+.05), .004) for a in [i*.4 for i in range(16)]]; [cyl('eisen', x, y, h+.045, r*1.0, .004, r*1.0, n=2) for _ in ()]
    for i in range(int(h/.02)): t = -1.5+i*.02/max(h,.01)*1.6; beam('eisen', (x+r*math.cos(t), y+r*math.sin(t), .02+i*.02), (x+(r+.03)*math.cos(t), y+(r+.03)*math.sin(t), .02+i*.02), .007)
def sphere_tank(x, y, r, m='sky'):
    for i in range(10): a = math.tau*i/10; beam('weiss', (x+r*.92*math.cos(a), y+r*.92*math.sin(a), 0), (x+r*.92*math.cos(a), y+r*.92*math.sin(a), r*1.25), .018)
    ball('weiss' if m == 'sky' else m, x, y, r*1.25, r, 1, 36, 18); cyl('hblau', x, y, r*1.2, r*1.012, .035, n=36); cyl('alu', x, y, r*2.23, r*.22, .03, n=16); [beam('eisen', (x+r*1.02*math.cos(-1.2+i*.05), y+r*1.02*math.sin(-1.2+i*.05), i*r*.1), (x+r*1.14*math.cos(-1.2+i*.05), y+r*1.14*math.sin(-1.2+i*.05), i*r*.1), .008) for i in range(13)]
def hall(x, y, z, w, d):
    """windows and a roller gate for a plain hall whose roof starts at z"""
    for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d)):
        n = max(2, round(l/.2)); b = l/n; gate = n//2 if q[0] == 'l' else -1; h = min(.3, z*.55)
        wb('kante', q, a0, .012, l, .03, 0, .008); wb('kante', q, a0, z-.022, l, .02, 0, .012)
        for i in range(n):
            wb('kante', q, a0+b*i-.006, .012, .012, z-.02, 0, .012); a = a0+b*i
            if i == gate: wb('dachz', q, a+.02, .02, b-.04, min(.19, z*.7), 0, .01); [wb('sonne', q, a+e, .02, .01, min(.19, z*.7), .01, .014) for e in (.014, b-.024)]; continue
            window(q, a+b*.2, z*.3, b*.6, h, 'weiss', bars=2, cross=2, cur=0, t=.009)
def saw(x, y, z, w, d, n, m='steel'):
    hall(x, y, z, w, d); s = d/n
    for i in range(n):
        a = y+i*s; add(m, [(x-.01,a,z),(x+w+.01,a,z),(x+w+.01,a+s,z),(x-.01,a+s,z),(x+w+.01,a+s*.95,z+s*.55),(x-.01,a+s*.95,z+s*.55)], [[0,1,4,5],[1,2,4],[0,5,3],[2,3,5,4]]); P = lambda q, t, o=.004: (q, a+s*.95*t, z+s*.55*t+o)
        add('glas', [P(x+.04,.22),P(x+w-.04,.22),P(x+w-.04,.75),P(x+.04,.75)], [[0,1,2,3]]); k = max(2, round(w/.09)); [beam('weiss', P(x+.04+(w-.08)*j/k,.2), P(x+.04+(w-.08)*j/k,.77), .008) for j in range(k+1)]; [beam('weiss', P(x+.035,t), P(x+w-.035,t), .01) for t in (.2,.48,.77)]
def vault(m, x, y, z, w, d, h, ax=0, n=20):
    kit_vault(m, x, y, z, w, d, h, ax, n); L_ = w if ax == 0 else d; k = max(2, round(L_/.16)); c = 'weiss' if 'gla' in m else 'alu'
    for i in range(k+1): q = i*L_/k; kit_vault(c, *((x+q-.005, y-.004, z, .01, d+.008, h+.005) if ax == 0 else (x-.004, y+q-.005, z, w+.008, .01, h+.005)), ax, n)
kit_vault = kit.vault
def mansard(x, y, z, w, d, m='slate', h=.17, bay=.2, k=None):
    e = .075; h = max(h, .155); m = dict(slate='dachs', tile='dachr', copper='dachg').get(m, m); rib = 'kupfer' if m != 'dachr' else 'dachr'; add(m, [(x-.02,y-.02,z),(x+w+.02,y-.02,z),(x+w+.02,y+d+.02,z),(x-.02,y+d+.02,z),(x+e,y+e,z+h),(x+w-e,y+e,z+h),(x+w-e,y+d-e,z+h),(x+e,y+d-e,z+h)], CF); box('flach', x+e, y+e, z+h, w-2*e, d-2*e, .012)
    [beam(rib, p, q, .015) for p, q in (((x+e,y+e,z+h+.008),(x+w-e,y+e,z+h+.008)),((x+w-e,y+e,z+h+.008),(x+w-e,y+d-e,z+h+.008)),((x+w+.02,y-.02,z),(x+w-e,y+e,z+h)),((x-.02,y-.02,z),(x+e,y+e,z+h)),((x+w+.02,y+d+.02,z),(x+w-e,y+d-e,z+h)))]
    for q, a0, l, F in ((0,x,w,L1(y+.012)),(1,y,d,R1(x+w-.012))): n = max(1, round(l/.24)); [dormer(F, a0+l*(i+.5)/n-.047, z+.012, .094, .085, .12, 'weiss', m if m == 'dachr' else 'kupfer') for i in range(n)]
    for _ in range(max(1, round(w*d*3))): chim(u(x+.12,x+w-.2), u(y+.12,y+d-.2), z+h, .08)
    if w*d > .5: X, Y = x+w*.55, y+d*.4; box('holz2', X-.08, Y-.08, z+h+.01, .17, .16, .01); tisch(X, Y, z+h+.02); schirm(X, Y, A('rot','sonne','mint'), z+h+.02, .05)
def alt(x, y, w, d, nf, wall, m='slate', shop=None, base='stone', bal=True, fh=.165):
    """old town house: stone base, framed windows, iron balconies, cornice, mansard roof"""
    wall = dict(cream='putz', white='weiss', pink='rosa', mustard='gelb').get(wall, wall); x += u(0,.003); y += u(0,.003); fh += u(0,.002); h = nf*fh; F, G = L1(y), R1(x+w); box('stein', x-.008, y-.008, .012, w+.016, d+.016, .2); box(wall, x, y, .2, w, d, h); rail = A('eisen','eisen','weiss'); fl = R.randrange(nf); sh = A(None,None,'tuer1','tuer3')
    for q, a0, l in ((F,x,w),(G,y,d)):
        n = max(1, round(l/.155)); b = l/n; mid = {n//2} if n % 2 else {n//2-1, n//2}
        for f in range(nf):
            z = .2+f*fh
            for i in range(n):
                a = a0+b*(i+.5)-.03; window(q, a, z+.035, .06, .1, fr='weiss' if wall != 'weiss' else 'kante', shut=sh if b > .15 else None, sill='weiss', t=.012, flow=f == fl); wb('weiss' if wall != 'weiss' else 'kante', q, a-.018, z+.152, .096, .009, 0, .024)
            if bal and f and q[0] == 'l' or bal and f % 2:
                a = a0+b*min(mid); k = b*len(mid); wb('kante', q, a, z, k, .012, 0, .07); [wb(rail, q, a+j*k/9-.002, z+.012, .004, .045, .064, .068) for j in range(10)]; wb(rail, q, a, z+.055, k, .006, .062, .07); wb(rail, q, a, z+.055, .005, .006, 0, .07); wb(rail, q, a+k-.005, z+.055, .005, .006, 0, .07); p = pt(q, a+k*u(.2,.8), .04, z+.012); busch(p[0], p[1], .017, A('rot','pin','weiss'), p[2])
        if not shop:
            for i in range(n):
                a = a0+b*(i+.5)-.035
                if q[0] == 'l' and i == n//2: door((q[0], q[1]-.008), a, .02, .075, .145, A('tuer1','tuer2','tuer3'), 1); wb('stein', q, a-.02, .185, .115, .012, .008, .05)
                else: window(('l',y-.008) if q[0] == 'l' else ('r',x+w+.008), a, .07, .07, .1, t=.01)
    if shop: shopfront(x-.0, y-.0, .02, w, d, .2, shop)
    for z, o, t in ((.2,.026,.016),(.2+h-.004,.045,.02),(.2+h-.026,.026,.022)): box('weiss', x-o, y-o, z, w+2*o, d+2*o, t)
    [wb('weiss', q, a+j*l/round(l/.045)-.006, .2+h-.04, .012, .036, 0, .028) for q, a, l in ((F,x,w),(G,y,d)) for j in range(round(l/.045)+1)]; mansard(x, y, .216+h, w, d, m); return .22+h
def ribs(x, y, z, w, d, h, c='white', bay=.15, t=.018): [wb(dict(white='weiss').get(c, c), q, a0+i*l/round(l/bay)-t/2, z, t, h, 0, .034) for q, a0, l in ((L1(y),x,w),(R1(x+w),y,d)) for i in range(round(l/bay)+1)]
def balconies(x, y, z, w, d, h, c='white', fh=.17):
    n = round(h/fh); c = dict(white='weiss', conc='kante').get(c, c)
    for f in range(1, n):
        q = z+f*h/n; box(c, x-.02, y-.075, q, w+.095, .08, .018); box(c, x+w-.01, y-.075, q, .085, d+.095, .018)
        for F, a0, l in ((L1(y),x,w+.07),(R1(x+w),y-.07,d+.09)):
            wb('glass2', F, a0-.02, q+.018, l+.02, .042, .066, .07); wb('alu', F, a0-.02, q+.058, l+.02, .006, .063, .073); [wb('kante', F, a0+l*i/3, q, .008, h/n, 0, .066) for i in (1,2)]
            for _ in range(2):
                p = pt(F, a0+u(.05,l-.08), .045, q+.018); r = R.random()
                if r < .5: busch(p[0], p[1], .018, A(None,'pin','rot','sonne'), p[2])
                elif r < .62: mensch(p[0], p[1], z=p[2])
                elif r < .72: schirm(p[0], p[1], A('rot','sonne','hblau'), p[2], .035)
def cols(x, y, w, h, k, m='white', z=.02):
    for i in range(k): X = x+i*w/(k-1); cyl('weiss', X, y, z, .027, h, .022, n=16); cyl('weiss', X, y, z, .036, .018, n=16); box('weiss', X-.032, y-.032, z+h-.02, .064, .064, .02)
    box('weiss', x-.06, y-.07, z+h, w+.12, .16, .05); box('kante', x-.07, y-.08, z+h+.05, w+.14, .18, .012); [box('platte', x-.08-.02*i, y-.1-.03*i, 0, w+.16+.04*i, .2, .045-.012*i) for i in range(3)]
BLK = ('red','blue','green','orange','teal')
fluke = kit.random.Random(5)
def box(m, x, y, z, w, d, h):
    """the classic box; thin ground plates never share a height, containers get ribs, buses and trucks get wheels"""
    if max(w, d) < .99: x += fluke.uniform(0, .0014); y += fluke.uniform(0, .0014); h += fluke.uniform(0, .0014)
    kbox(m, x, y, z, w, d, h)
    if m in (*BLK, 'white') and .23 < w < .3 and .09 < h < .14 and d < .16: # container
        [wb(m, L1(y), x+.012+i*(w-.03)/8, z+.008, .012, h-.016, 0, .006) for i in range(9)]; [wb(m, R1(x+w), y+.012+i*(d-.03)/3, z+.008, .014, h-.016, 0, .006) for i in range(4)]; wb('alu', R1(x+w), y+d*.48, z+.01, .005, h-.02, .006, .012)
    if abs(w-.42) < .001 and .1399 < h < .1416: [rad(x+a, y+b, .034, .024, .014, 1) for a in (.08,.34) for b in (.002,.118)]; kbox('weiss', x+.01, y+.006, z+h, w-.02, d-.012, .006) # bus
    if m == 'red' and abs(d-.4) < .001 and .1299 < h < .1316: [rad(x+a, y+b, .034, .024, .014, 0) for a in (.002,.158) for b in (.08,.31)]; [beam('alu', (x+.035,y+.08+i*.04,z+h+.032), (x+.125,y+.08+i*.04,z+h+.032), .007) for i in range(7)]; [beam('alu', (x+a,y+.05,z+h+.032), (x+a,y+.36,z+h+.032), .009) for a in (.035,.125)]; kbox('hblau', x+.03, y+.01, z+h, .1, .025, .014)
kbox = kit.box
def ball(m, x, y, z, r, sq=1, n=20, k=10, j=0, half=False):
    kball(m, x, y, z, r, sq, n, k, j, half)
    if m == 'glass2' and half: # dome of glass gets a frame
        P_ = lambda a, b: (x+r*1.006*math.cos(b)*math.cos(a), y+r*1.006*math.cos(b)*math.sin(a), z+r*1.006*sq*math.sin(b))
        for i in range(12): [beam('weiss', P_(i*math.pi/6, q*.2618), P_(i*math.pi/6, (q+1)*.2618), .012) for q in range(6)]
        for q in (1,2,3,4): [beam('weiss', P_(i*math.pi/12, q*.314), P_((i+1)*math.pi/12, q*.314), .01) for i in range(24)]
kball = kit.ball
def beam(m, p, q, t=.02): e = fluke.uniform(0, .0014) if m == 'walk' else 0; kbeam(m, (p[0],p[1],p[2]+e), (q[0],q[1],q[2]+e), t)
kbeam = kit.beam
PATCH = {k: v for k, v in globals().items() if k in 'car tree lot rim fence fac curtain rf gable hip awn shopfront stack tank sphere_tank saw vault mansard alt ribs balconies cols'.split()}
for m_ in (g, dichte, render): m_.box = box; m_.ball = ball; m_.beam = beam
for m_ in (kit, g, dichte, render): [setattr(m_, k, v) for k, v in PATCH.items() if hasattr(m_, k)]
for m_ in (kit, g, dichte, render, fein, haus): m_.add = add
def grund(n=1, m='gras'): GROUND[0] = m; grund0(n, m)
grund0 = fein.grund; haus.grund = grund
