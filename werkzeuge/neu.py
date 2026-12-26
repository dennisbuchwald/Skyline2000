"""The finer building set: blender -b --python neu.py -- OUT NAMES|all [SAMPLES] [SHARD SHARDS]
Runs the classic recipes with the finer parts, adds hand made buildings and a small scene to every place."""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from teile import *
from teile import ID, GROUND, SPOT, WORK
import kit, gebaeude as g, dichte, render, haus, tuerme
# --- rooftop and garden props -------------------------------------------
def ring3(m, cx, y, cz, R0, r0, sq=1, a0=0, a1=math.tau, n=30, k=10):
    v = [(cx+(R0+r0*math.cos(b))*math.cos(a), y+r0*sq*math.sin(b), cz+(R0+r0*math.cos(b))*math.sin(a)) for a in [a0+(a1-a0)*q/(n-1) for q in range(n)] for b in [math.tau*q/k for q in range(k)]]; add(m, v, [[q*k+e, q*k+(e+1)%k, (q+1)*k+(e+1)%k, (q+1)*k+e] for q in range(n-1) for e in range(k)])
def cup(x, y, z): cyl('weiss', x, y, z, .05, .11, .07, n=26); cyl('holz', x, y, z+.1, .064, .012, n=26); ring3('weiss', x+.075, y, z+.055, .03, .011); cyl('oran', x, y, z+.035, .0605, .03, .066, n=26); [ball('schaum', x+.02*math.sin(i*1.7), y, z+.15+i*.035, .022+.004*i, .8, 9, 6) for i in range(3)]
def cone(x, y, z): cyl('korn', x, y, z, .008, .13, .058, n=20); [beam('holz', (x+.01*math.cos(a), y+.01*math.sin(a), z+.01), (x+.057*math.cos(a+.9), y+.057*math.sin(a+.9), z+.125), .005) for a in [i*.785 for i in range(8)]]; ball('pin', x-.024, y-.01, z+.155, .044, 1, 14, 9); ball('mint', x+.03, y-.01, z+.158, .044, 1, 14, 9); ball('schaum', x+.002, y+.005, z+.205, .044, 1, 14, 9); ball('rot', x+.004, y-.004, z+.25, .014, 1, 8, 6)
def burger(x, y, z): cyl('korn', x, y, z, .075, .025, .08, n=26); cards('laub2', x, y, z+.034, .083, 60, .013, .12, -.6); cyl('holz', x, y, z+.036, .08, .022, n=26); cyl('sonne', x, y, z+.058, .084, .008, n=4); cyl('rot', x, y, z+.066, .076, .012, n=26); ball('korn', x, y, z+.076, .083, .75, 26, 8, half=True); [ball('schaum', x+.055*math.cos(i*2.4)*math.sqrt(i/16), y+.055*math.sin(i*2.4)*math.sqrt(i/16), z+.138-.026*i/16, .0055, .7, 5, 4) for i in range(16)]
def fish(x, y, z): ball('hblau', x, y, z+.06, .06, .62, 18, 10); add('hblau', [(x+.045,y,z+.06),(x+.12,y-.012,z+.115),(x+.12,y+.012,z+.01),(x+.095,y,z+.06)], [[0,1,3],[0,3,2]]); add('sonne', [(x-.02,y,z+.09),(x+.03,y,z+.135),(x+.035,y,z+.085)], [[0,1,2]]); ball('weiss', x-.033, y-.036, z+.072, .012, 1, 8, 6); ball('dunkel', x-.037, y-.047, z+.073, .006, 1, 6, 4); ball('rot', x-.055, y-.02, z+.05, .01, .6, 6, 4)
def swing(x, y, c='rot'): [beam('holz2', (a,y+b,.02), (a,y,.14), .009) for a in (x,x+.15) for b in (-.035,.035)]; beam('holz2', (x-.01,y,.14), (x+.16,y,.14), .01); [beam('eisen', (x+q,y,.14), (x+q,y-.025,.055), .003) for q in (.05,.1)]; box(c, x+.045, y-.035, .05, .06, .018, .005); mensch(x+.075, y-.027, A('sonne','pin','mint'), .054, .8)
def slide(x, y): [beam('rot', (x+a,y+b,.02), (x+a,y+b,.13), .009) for a in (0,.08) for b in (0,.08)]; box('sonne', x-.01, y-.01, .09, .1, .1, .008); add('hblau', [(x+.01,y-.01,.095),(x+.07,y-.01,.095),(x+.07,y-.16,.026),(x+.01,y-.16,.026)], [[0,1,2,3]]); mensch(x+.04, y+.04, 'mint', .098, .75)
def trampolin(x, y): cyl('hblau', x, y, .05, .08, .008, n=26); cyl('dunkel', x, y, .055, .066, .005, n=26); [beam('alu', (x+.076*math.cos(a), y+.076*math.sin(a), .015), (x+.076*math.cos(a), y+.076*math.sin(a), .15), .005) for a in [i*1.047 for i in range(6)]]; mensch(x, y, A('rot','pin','oran'), .095, .8)
def pool(x, y, w, d): box('platte', x-.022, y-.022, .004, w+.044, d+.044, .018); box('wass', x, y, .012, w, d, .0125); ring_ = (x+w*.3, y+d*.5); cyl('oran', *ring_, .024, .02, .008, n=14); cyl('wass', *ring_, .03, .01, .003, n=10); ball('haut', x+w*.68, y+d*.55, .028, .009, 1, 8, 5)
def grill(x, y): cyl('eisen', x, y, .02, .004, .035, n=6); ball('rot', x, y, .058, .02, .7, 10, 6); mensch(x, y+.04, 'weiss')
def playhouse(x, y): [beam('holz', (x+a,y+b,.01), (x+a,y+b,.1), .009) for a in (0,.1) for b in (0,.1)]; box('holz2', x-.01, y-.01, .1, .12, .12, .085); roof('rot', x-.01, y-.01, .185, .12, .12, .05, 1, .012, None, .008, False); window(L1(y-.01), x+.03, .125, .035, .035, sill=None, cur=0); add('hblau', [(x+.11,y+.02,.1),(x+.11,y+.07,.1),(x+.24,y+.07,.02),(x+.24,y+.02,.02)], [[0,1,2,3]])
def greenhouse(x, y): box('kante', x, y, .012, .15, .11, .02); kit.vault('glas', x, y, .032, .15, .11, .075, 0); [cards('laub2', x+.03*i+.02, y+.03, .04, .016, 6, .01) for i in range(4)]
def beds(x, y, n=3): [(box('holz2', x, y+i*.065, .012, .14, .045, .018), box('beet', x+.006, y+i*.065+.006, .012, .128, .033, .02), [(cards('laub2', x+.02+j*.025, y+i*.065+.022, .036, .012, 7, .008), ball(('rot','oran','sonne')[i%3], x+.02+j*.025, y+i*.065+.018, .043, .007, 1, 6, 4)) for j in range(5)]) for i in range(n)]
def fahne(x, y, c='rot', h=.36, z=.01): beam('alu', (x,y,z), (x,y,z+h), .007); ball('gold', x, y, z+h, .009, 1, 7, 5); add(c, [(x,y,z+h-.01),(x+.05,y-.012,z+h-.014),(x+.1,y,z+h-.008),(x+.1,y,z+h-.07),(x+.05,y-.012,z+h-.076),(x,y,z+h-.072)], [[0,1,4,5],[1,2,3,4]])
def fountain(x, y, r=.14): cyl('kante', x, y, .01, r, .035, n=30); cyl('wass', x, y, .03, r*.88, .017, n=30); cyl('kante', x, y, .04, r*.16, .07, r*.1, n=14); cyl('kante', x, y, .11, r*.16, .012, r*.42, n=20); cyl('wass', x, y, .12, r*.38, .004, n=20); [beam('schaum', (x+r*.36*math.cos(a), y+r*.36*math.sin(a), .118), (x+r*.6*math.cos(a), y+r*.6*math.sin(a), .05), .006) for a in [i*.785 for i in range(8)]]; [ball('schaum', x, y, .13+i*.013, .008-.001*i, 1.4, 6, 4) for i in range(5)]
def heli(x, y, z, c='rot'):
    ball(c, x, y, z+.055, .05, .8, 16, 10); ball('glas', x-.022, y-.008, z+.06, .037, .8, 12, 8); beam(c, (x+.03,y,z+.062), (x+.17,y,z+.078), .018); box(c, x+.155, y-.004, z+.07, .025, .008, .045); beam('eisen', (x,y,z+.09), (x,y,z+.112), .009); [beam('dunkel', (x-.15*math.cos(a),y-.15*math.sin(a),z+.112), (x+.15*math.cos(a),y+.15*math.sin(a),z+.112), .008) for a in (.5,2.07)]; [beam('alu', (x-.05,y+b,z+.006), (x+.05,y+b,z+.006), .007) for b in (-.032,.032)]; [beam('alu', (x+a,y+b,z+.006), (x+a,y+b*.6,z+.03), .005) for a in (-.025,.025) for b in (-.032,.032)]
def tent(x, y, c='rot', r=.11): [add([c,'weiss'][i%2], [(x,y,.2),(x+r*math.cos(i*.785),y+r*math.sin(i*.785),.1),(x+r*math.cos(i*.785+.785),y+r*math.sin(i*.785+.785),.1)], [[0,1,2]]) for i in range(8)]; [beam('weiss', (x+r*.95*math.cos(i*.785),y+r*.95*math.sin(i*.785),.01), (x+r*.95*math.cos(i*.785),y+r*.95*math.sin(i*.785),.1), .006) for i in range(8)]; fahne(x, y, c, .08, .195)
def bus(x, y, ax=0, c='sonne'):
    P_ = lambda a, b, z, w, d, h, m: box(m, *((x+a, y+b, z, w, d, h) if ax == 0 else (x+b, y+a, z, d, w, h))); P_(-.17,-.042,.03,.34,.084,.095,c); P_(-.16,-.043,.075,.31,.086,.032,'glas'); [P_(-.16+i*.052,-.044,.075,.006,.088,.032,c) for i in range(7)]; P_(-.165,-.038,.125,.33,.076,.008,'weiss'); [rad(*((x+a,y+b,.034) if ax == 0 else (x+b,y+a,.034)), .022, .014, 1 if ax == 0 else 0) for a in (-.11,.11) for b in (-.038,.038)]
def pallet(x, y): box('holz2', x, y, .015, .08, .08, .012); [box(A('korn','holz2','hblau','rot'), x+.005+.037*i, y+.005+.037*j, .027, .034, .034, u(.03,.07)) for i in (0,1) for j in (0,1)]
def barrels(x, y): [cyl(A('rot','hblau','sonne','mint'), x+.032*i, y+.032*j, .015, .014, .042, n=12) for i in range(3) for j in range(2)]
def stapler(x, y): box('sonne', x-.03, y-.018, .03, .055, .036, .028); [beam('dunkel', (x+a,y+b,.055), (x+a,y+b,.1), .005) for a in (-.022,.015) for b in (-.015,.015)]; box('dunkel', x-.026, y-.019, .1, .046, .038, .005); beam('eisen', (x+.03,y,.02), (x+.03,y,.11), .01); box('eisen', x+.03, y-.014, .022, .04, .028, .004); [rad(x+a, y+b, .025, .012, .01, 1) for a in (-.02,.018) for b in (-.017,.017)]; box('holz2', x+.036, y-.02, .028, .035, .04, .035)
def tierchen(x, y, m, s=1, spots=None): ball(m, x, y, .045*s+.01, .022*s, .85, 10, 6); ball(m, x+.027*s, y-.008*s, .058*s+.01, .012*s, 1, 8, 5); [box('dunkel', x+a*s, y+b*s, .018, .007*s, .007*s, .02*s) for a in (-.013,.009) for b in (-.01,.006)]; spots and [ball(spots, x+u(-.012,.012)*s, y-.017*s, (.045+u(-.008,.01))*s+.01, .006*s, .8, 5, 4) for _ in range(3)]
# --- hand made families --------------------------------------------------
NR = [0]
def H1(wall, r, w=.5, d=.5, nf=2, ax=1, garage=False, pool_=False, wing=False, pool=None):
    """family house, every one with its own garden"""
    pool_ = pool_ or pool; k = ID[0]; wall = dict(white='weiss', mustard='gelb', cream='putz', sky='blau', teal='salbei').get(wall, wall); m = dict(tile=A('dachr','dachb'), slate='dachs').get(r, r); tr = A('tuer1','tuer2','tuer3'); sh = A('tuer1','tuer3','weiss',None) if wall != 'weiss' else A('tuer1','tuer3','tuer2'); grund(); x, y = .17, .28; h = .165*nf; F, G = L1(y), R1(x+w); w = min(w, .5)
    box('stein', x-.006, y-.006, .01, w+.012, d+.012, .05); box(wall, x, y, .05, w, d, h); top = .05+h; win = dict(shut=sh, fr='weiss' if wall != 'weiss' else A('weiss','dunkel'))
    for f in range(nf):
        z = .095+f*.165; row(G, y+.02, d-.04, z, .085, 3 if d > .44 else 2, .062, **win)
        if f: row(F, x+.01, w-.02, z, .085, 2, .064, flow=True, **win)
        else: door(F, x+w*.18, .056, c=tr, roof=A('dachs','weiss',m)); window(F, x+w*.56, z, .13, .09, bars=2, flow=True, fr=win['fr'])
    if ax: window(F, x+w/2-.028, top+.05, .056, .058, sill=None); roof(m, x, y, top, w, d, .23, 1, .05, wall); R.random() < .28 and solar(x, y, top, w, d, .23, 4, 2, 1)
    else: roof(m, x, y, top, w, d, .23, 0, .05, wall); window(G, y+d/2-.028, top+.05, .056, .058, sill=None); [dormer(L1(y+.05), x+q, top+.03, .11, .09, .14, wall, m) for q in ((.07,w-.18) if k % 2 else (w/2-.055,))]
    chim(x+w*.2, y+d*.62, top+.07, .2 if ax else .17); weg(x+w*.18+.037, .04, x+w*.18+.037, y-.04)
    if wing: X = x+w; box(wall, X, y+.14, .012, .19, .3, .19); roof(m, X-.02, y+.14, .2, .21, .3, .1, 0, .03, wall); window(L1(y+.14), X+.045, .07, .1, .085, bars=2, **{**win, 'shut': None}); window(R1(X+.19), y+.23, .07, .1, .085, **{**win, 'shut': None})
    if garage: X = .72; box(wall, X, .46, .012, .22, .3, .16); roof(m, X, .46, .17, .22, .3, .08, 1, .03, wall); wb('weiss', L1(.46), X+.03, .02, .16, .115, 0, .008); [wb('kante', L1(.46), X+.03, .02+i*.028, .16, .003, .008, .01) for i in range(1, 4)]; box('pfl', X+.02, .025, .003, .18, .435, .02); auto(X+.11, .24, 1)
    else: box('pfl', .79, .025, .003, .14, .36, .02); auto(.86, .2, 1)
    v = [lambda: hecke(.05, .05, x+w*.18-.06, .05), lambda: zaun(.045, .045, x+w*.18-.02, .045), lambda: zaun(.045, .045, x+w*.18-.02, .045, 'holz2'), lambda: blumen(.05, .05, .15, .05, 22)][k % 4]; v(); [lambda: hecke(x+w*.18+.13, .05, .7, .05), lambda: zaun(x+w*.18+.09, .045, .73, .045), lambda: zaun(x+w*.18+.09, .045, .73, .045, 'holz2'), lambda: blumen(.38, .05, .3, .05, 40)][k % 4]()
    back = [lambda: trampolin(.8, .56), lambda: swing(.76, .6), lambda: beds(.76, .5), lambda: greenhouse(.76, .54), lambda: playhouse(.72, .5), lambda: (grill(.8, .5), tisch(.84, .64), schirm(.84, .64, A('rot','sonne','hblau')))][k % 6] if not (garage or wing) else (lambda: None); back()
    if pool_: globals()['pool'](.12, .81, .34, .13); mensch(.52, .86, 'pin')
    else: baum(.12, .88, 1.05, A('pine','oak','slim')); leine(.3, .87, .6, .87) if k % 3 else None
    baum(.88, .88, 1.1, A('oak','oak','herbst')); busch(x+.02, y-.035, .032, A('pin','rot','weiss')); busch(x+w*.95, y-.035, .034, A('pin','sonne',None)); mensch(x+w*.72, .15, A('hblau','pin','sonne')); (hund(x+w*.72+.07, .14, A('holz2','weiss','holz')) if k % 2 else mensch(x+w*.72+.05, .17, A('mint','oran'), s=.72))
def ROW(cols_, roofs):
    grund(); n = len(cols_); w = .86/n; y, d = .3, .44
    for i, c in enumerate(cols_):
        c = dict(cream='putz', teal='salbei', mustard='gelb', sky='blau', brick='ziegel', brick2='ziegel2').get(c, c); r = dict(slate='dachs', tile='dachr')[roofs[i % len(roofs)]]; x = .07+i*w; h = .4+.03*(i % 2); F = L1(y); z = h+.012; t = ('tuer2','tuer1','tuer3')[(i+ID[0]) % 3]; box(c, x, y, .012, w, d, h); box('stein', x, y-.005, .01, w, .01, .045); roof(r, x, y, z, w, d, .17, 1, .014, c); chim(x+.03, y+.24, z+.04, .16)
        door(F, x+w-.1, .055, .07, .13, t, 2, 'weiss'); window(F, x+.045, .085, .09, .095, flow=i != 1); [window(F, x+q, .26, .062, .1, shut='weiss' if i == 0 else None, flow=i == 2) for q in (.045,.175)]; window(F, x+w/2-.026, z+.045, .052, .055, sill=None); wb('weiss', F, x, .225, w, .012, 0, .012); weg(x+w-.065, .03, x+w-.065, .24, .055); hecke(x+.02, .05, x+w-.12, .05, .035, .03); zaun(x+w-.008, .045, x+w-.008, .26, 'eisen')
        [lambda: (tisch(x+.09, .15), schirm(x+.09, .15, 'rot')), lambda: blumen(x+.03, .1, .12, .12, 30), lambda: (busch(x+.06, .13, .04, 'rot'), mensch(x+.13, .15))][(i+ID[0]) % 3]()
    row(R1(.07+n*w), y, d, .085, .1, 2, .065); row(R1(.07+n*w), y, d, .26, .1, 2, .065); leine(.15, .87, .45, .87); baum(.6, .88, .85, 'oak'); baum(.84, .89, .95, 'herbst'); busch(.965, .5, .02)
def SHOP(wall, c, h=.24, hi=0, sign=None):
    k = ID[0]
    if k == 126: haus.b126(); return
    wall = dict(brick2='ziegel2', brick='ziegel', cream='putz', white='weiss').get(wall, wall); grund(1, 'pfl'); x, y, w, d = .11, .28, .76, .58; H = .24+hi; box(wall, x, y, .012, w, d, H); box('stein', x-.006, y-.006, .01, w+.012, d+.012, .04); shopfront(x, y, .012, w, d, .21, c)
    if hi: [row(q, a+.02, l-.04, .3, .11, n, .075, shut=None, flow=True) for q, a, l, n in ((L1(y),x,w,4),(R1(x+w),y,d,3))]
    for q, a, l in ((L1(y),x,w),(R1(x+w),y,d)): wb('weiss', q, a-.01, H-.004, l+.02, .016, 0, .024)
    z = H+.014; flachdach(x, y, z, w, d, 'weiss' if wall != 'weiss' else 'kante'); klima(.66, .7, z+.01, .09); klima(.52, .74, z+.01, .06); cyl('alu', .2, .74, z, .02, .06, n=12); prop = {125: burger, 127: cone, 130: cup}.get(k, fish); prop(.42, .42, z+.012)
    for a in (.2,.7): tisch(a, .1); schirm(a, .1, A('rot','mint','sonne','hblau'))
    mensch(.38, .1); mensch(.45, .13); mensch(.56, .08, s=.75); mensch(.92, .5); lampe(.05, .05); baum(.94, .1, .7, 'slim'); [(cyl('ziegel2', q, .235, .02, .02, .03, .024, n=10), busch(q, .235, .028, 'pin', .04)) for q in (.13,.85)]; [(beam('eisen', (.9,.66+i*.045,.02), (.9,.66+i*.045,.05), .006), rad(.92, .67+i*.045, .036, .017, .003, 0), rad(.92+.0, .705+i*.045, .036, .017, .003, 0)) for i in range(2)]
def PETROL():
    grund(1, 'asph'); box('weiss', .4, .56, .012, .5, .33, .2); shopfront(.4, .56, .012, .5, .33, .2, 'rot'); flachdach(.4, .56, .214, .5, .33, 'rot'); klima(.7, .72, .225, .08); [box('alu', a, b, .012, .026, .026, .28) for a in (.16,.66) for b in (.17,.38)]; box('weiss', .07, .1, .285, .7, .38, .045); box('rot', .064, .094, .3, .712, .392, .018); box('sonne', .062, .092, .318, .716, .396, .006); [box('licht', .16+i*.15, .16, .282, .08, .03, .004) for i in range(4)]
    for a in (.3,.5): box('kante', a-.03, .2, .012, .08, .16, .012); [(box(A('rot','weiss'), a, b, .024, .032, .045, .075), box('glas', a+.001, b-.002, .07, .03, .003, .02), beam('gummi', (a+.032,b+.02,.08), (a+.045,b+.03,.04), .005)) for b in (.215,.3)]
    auto(.2, .27, 1, 'rot'); auto(.42, .27, 1, 'mint'); auto(.88, .3, 1, 'hblau', True); beam('alu', (.08,.86,.01), (.08,.86,.42), .02); box('rot', .02, .84, .38, .13, .035, .13); fish_ = None; box('weiss', .03, .836, .4, .11, .004, .035); [box('sonne', .04+i*.03, .834, .405, .02, .004, .024) for i in range(3)]; mensch(.36, .16, 'oran'); mensch(.6, .5, 'sonne'); hund(.65, .5); baum(.2, .9, .9, 'oak'); blumen(.04, .72, .1, .08, 14); [box('weiss', .86, .06+i*.12, .0195, .1, .008, .001) for i in range(4)]
for q in ('H1','ROW','SHOP','PETROL'): setattr(g, q, globals()[q])
def big(s, x, y, f, *q, z=.02, **k):
    """runs f and enlarges what it built around (x, y, z)"""
    keep = {m: len(v) for m, (v, _) in B.items()}; f(*q, **k)
    for m, (v, _) in B.items(): o = keep.get(m, 0); v[o:] = [(x+(a-x)*s, y+(b-y)*s, z+(c-z)*s) for a, b, c in v[o:]]
def airfield(c): grund(1, 'asph'); box('line', .49, .03, .0195, .012, .94, .001); plane(.5, .5, c=c); stapler(.85, .2); box('sonne', .1, .12, .03, .07, .035, .025); box('holz2', .19, .125, .03, .05, .03, .03); [mensch(*p, 'oran', h='sonne') for p in ((.78,.15),(.14,.2),(.7,.85))]
# --- small scenes for the big places --------------------------------------
def crowd(k_, r=.03, **k):
    for _ in range(k_):
        p = free(r, **k); p and (mensch(*p), SPOT.append((p[0]-.02, p[1]-.02, p[0]+.02, p[1]+.02, 0)))
def put(f, r, **k):
    p = free(r, **k)
    if p: SPOT.append((p[0]-r, p[1]-r, p[0]+r, p[1]+r, 0)); f(*p)
    return p
def kicker(): # football players and fans
    for i in range(22): mensch(1.4+u(0,1.2), 1.3+u(0,1.4), 'rot' if i % 2 else 'hblau', .055, 1.5)
    for a in range(420): t = u(0, math.tau); k = R.randrange(6); r0 = 1.09+k*.1; mensch(2+r0*math.cos(t), 2+r0*.92*math.sin(t), A('rot','rot','hblau','weiss','sonne'), .125+k*.085, 1.35)
    [(beam('weiss', (a,b,.05), (a,b,.13), .01), beam('weiss', (a+.24,b,.05), (a+.24,b,.13), .01), beam('weiss', (a,b,.13), (a+.24,b,.13), .01)) for a, b in ((1.88,1.22),(1.88,2.78))]; ball('weiss', 2.1, 2.05, .068, .011, 1, 8, 6); [bus(a, .14, 0, c) for a, c in ((.9,'rot'),(1.5,'hblau'))]; crowd(26, n=4)
def zoo():
    [big(1.7, x, y, f, x, y) for x, y, f in ((2.78,.62,elephant),(3.25,1.05,giraffe),(3.0,1.28,giraffe),(2.45,2.75,lambda x, y: tierchen(x, y, 'holz')),(2.4,3.2,lambda x, y: tierchen(x, y, 'holz')),(3.45,2.5,lambda x, y: tierchen(x, y, 'holz2')))]
    for _ in range(12): X, Y = .95+u(-.35,.35), .95+u(-.35,.35); big(1.7, X, Y, flamingo, X, Y)
    [schirm(a, b, c, r=.09) for a, b, c in ((1.75,.5,'rot'),(2.2,2.3,'sonne'))]; crowd(60, n=4)
def elephant(x, y): ball('grau', x, y, .1, .06, .85, 16, 10); ball('grau', x+.07, y-.01, .125, .036, 1, 12, 8); [box('grau', x+a, y+b, .02, .026, .026, .07) for a in (-.045,.02) for b in (-.035,.01)]; beam('grau', (x+.1,y-.015,.12), (x+.12,y-.02,.045), .014); [ball('grau', x+.06, y+b, .13, .028, 1.1, 8, 6) for b in (-.035,.03)]
def giraffe(X, Y): ball('korn', X, Y, .13, .03, .8, 12, 7); beam('korn', (X+.02,Y,.14), (X+.05,Y,.27), .016); ball('korn', X+.058, Y, .275, .013, .8, 8, 5); [beam('korn', (X+a,Y+b,.02), (X+a,Y+b,.12), .008) for a in (-.018,.015) for b in (-.012,.012)]; [ball('holz', X+u(-.02,.02), Y-.024, .13+u(-.015,.015), .006, .8, 5, 4) for _ in range(6)]
def flamingo(X, Y): beam('pin', (X,Y,.03), (X,Y,.075), .004); ball('pin', X, Y, .085, .016, .8, 9, 6); beam('pin', (X+.01,Y,.09), (X+.022,Y,.12), .006); ball('pin', X+.024, Y, .121, .006, 1, 6, 4)
def dino(x, y, z=.02): ball('laub1', x, y, z+.12, .055, .9, 14, 9); [beam('laub1', (x-.03-i*.03,y,z+.11-i*.014), (x-.07-i*.03,y,z+.1-i*.016), .05-i*.011) for i in range(4)]; beam('laub1', (x+.03,y,z+.14), (x+.075,y,z+.22), .034); box('laub1', x+.05, y-.02, z+.21, .075, .04, .035); box('weiss', x+.085, y-.021, z+.208, .038, .042, .006); [box('laub1', x+a, y+b, z, .028, .026, .08) for a, b in ((-.02,-.04),(.0,.015))]; ball('sonne', x+.075, y-.021, z+.236, .005, 1, 5, 4)
def rink(x, y): box('platte', x, y, .005, .42, .27, .016); [box('weiss', *q, .003) for q in ((x+.02,y+.02,.02,.38,.006),(x+.02,y+.244,.02,.38,.006),(x+.02,y+.02,.02,.006,.23),(x+.394,y+.02,.02,.006,.23),(x+.207,y+.02,.02,.006,.23))]; [(beam('alu', (a,y+.135,.02), (a,y+.135,.16), .008), box('weiss', a-.004, y+.105, .14, .008, .06, .04), cyl('rot', a+s*.02, y+.135, .145, .017, .004, n=12)) for a, s in ((x+.012,1),(x+.408,-1))]; [mensch(x+u(.06,.36), y+u(.05,.22), A('rot','hblau')) for _ in range(6)]; ball('oran', x+.2, y+.12, .06, .01, 1, 8, 6)
EXTRA = {
    140: lambda: (put(trampolin, .09, n=2), put(grill, .06, n=2)), 141: lambda: (put(swing, .1, n=2), crowd(7, n=2)), 144: lambda: (put(slide, .1, n=2), crowd(8, n=2)), 145: lambda: (pool(.55, .34, .5, .27), [schirm(a, .24, 'sonne') for a in (.5,.8,1.05)], crowd(6, n=2)),
    148: lambda: crowd(12, n=2), 149: lambda: crowd(14, n=2), 151: lambda: crowd(12, n=2),
    208: lambda: (fahne(1.1, .42, 'rot', .5), fahne(1.9, .42, 'hblau', .5), fountain(.75, .4), crowd(20, n=3)), 209: lambda: (big(2, 1.45, 1.75, heli, 1.45, 1.75, 1.43, 'rot', z=1.43), auto(2.1, .5, 0, 'weiss', True), auto(1.4, .3, 0, 'weiss', True), crowd(14, n=3)), 210: lambda: (big(1.7, 1.5, 1.65, heli, 1.5, 1.65, 1.38, 'hblau', z=1.38), fahne(.35, .5, 'hblau', .5), crowd(14, n=3)), 211: lambda: ([mensch(.7+i*.5, .22, 'oran', h='sonne') for i in range(4)], hund(1.6, .18, 'weiss'), crowd(6, n=3)),
    212: lambda: (big(1.8, .6, .24, dino, .6, .24), fahne(2.4, .3, 'oran', .45), bus(1.5, .14, 0, 'sonne'), crowd(20, n=3)), 213: lambda: ([(ball('holz2', a, b, .035, .035, .4, 12, 5), mensch(a, b, z=.035, s=.8)) for a, b in ((1.4,1.4),(1.8,1.7),(1.65,1.2))], [ball('weiss', 1.6+u(-.4,.4), 1.5+u(-.4,.4), .034, .014, .7, 8, 5) for _ in range(6)], put(tent, .12, n=3), put(tent, .12, n=3), put(slide, .12, n=3), crowd(30, n=3)),
    214: lambda: (rink(1.5, .35), bus(.7, .14, 0), put(slide, .12, n=3), fahne(1.35, .5, 'mint', .4), crowd(22, n=3)), 215: kicker, 216: lambda: ([mensch(u(.4,3.5), u(.35,.6), 'oran') for _ in range(16)], [mensch(a, b, 'hblau', .56) for a, b in ((.2,.12),(3.7,.12))]), 217: lambda: (fountain(2, .9, .26), crowd(44, n=4), [put(lambda x, y: schirm(x, y, A('rot','sonne','hblau')), .07, n=4) for _ in range(5)]), 218: zoo,
    219: lambda: crowd(5, n=1), 235: lambda: (put(slide, .12, n=2), crowd(5, n=2)), 236: lambda: crowd(12, n=2), 237: lambda: crowd(12, n=2), 243: lambda: (fahne(.75, .5, 'rot', .4), auto(.6, .25, 0, 'dunkel'), crowd(5, n=2)), 245: lambda: crowd(12, n=2), 247: lambda: (mensch(.98, .42, 'dunkel'), mensch(1.03, .42, 'weiss', h='weiss'), [mensch(.9+(i%2)*.2, .12+i*.04) for i in range(8)], crowd(8, n=2)),
    248: lambda: [mensch(*p, z=.066) for p in ((.65,.6),(.66,1.6),(1.1,1.5),(2.4,1.0),(2.4,2.1),(1.9,1.5),(1.5,.5))]}
def ruin(n, h):
    """an empty house: faded walls, boarded windows, a broken corner, ivy and a wild garden"""
    grund(n, 'dirt'); GROUND[0] = 'pfl'; k = ID[0]; wall = ('cream','brick','brown','brick2')[k%4]; x0, y0, w = .3, .36, n-.72; nf = max(2, round(h/.2)); fh = h/nf; cut = w*.36
    for q, (x, y, a, b, m) in enumerate(((x0+w-cut, y0, cut, cut, nf-1), (x0, y0+cut, w, w-cut, nf), (x0, y0, w-cut, cut, nf))): box(wall, x, y, .01, a, b, m*fh)
    flat = (nf-1)*fh+.01
    for q, a0, l, m0 in ((L1(y0), x0, w, nf), (R1(x0+w), y0, w, nf)):
        c = max(3, round(l/.24)); b = l/c
        for f in range(nf):
            for i in range(c):
                a = a0+b*i+b*.24; ww = b*.52
                if f == nf-1 and (a+ww > a0+l-cut if q[0] == 'l' else a < a0+cut): continue
                z = .01+f*fh+fh*.26; hh = fh*.5; wb('kante', q, a-.012, z-.014, ww+.024, .014, 0, .014); wb('dunkel', q, a, z, ww, hh, 0, .003); t = R.random()
                if t < .3: wb('holz', q, a-.012, z-.006, ww+.024, hh+.01, .003, .011)
                elif t < .75: [wb('holz2', q, a-.014, z+hh*e, ww+.028, .02, .003, .011) for e in (.12,.42,.72)]
                else: wb('glas', q, a+ww*.1, z+hh*.1, ww*.34, hh*.8, .003, .005)
    [box('roofg', *b_) for b_ in ((x0-.012, y0+cut-.012, nf*fh+.01, w+.024, w-cut+.024, .022), (x0-.012, y0-.012, nf*fh+.01, w-cut+.012, cut, .022))]
    [box(wall, x0+w-cut+u(.02,cut-.07), y0+u(.02,cut-.07), flat, u(.03,.08), u(.03,.08), u(.02,.09)) for _ in range(9*n)]; [beam('holz2', (x0+w-cut+u(0,cut*.7), y0+u(0,cut*.6), flat+.02), (x0+w-u(0,cut*.4), y0+u(.05,cut), flat+u(.05,.16)), .013) for _ in range(5)]
    [cards('laub1', x0+w*e+u(-.05,.05), y0-.004, .03+j*.075, .055, 30, .02, .9, -.2) for e in (.16,) for j in range(int(min(h, 1.1)/.075))]; [cards('laub2', x0+w*.93+u(-.05,.05), y0-.004, .03+j*.07, .05, 26, .018, .9, -.2) for j in range(int(h*.5/.07))]
    [busch(u(x0+.1, x0+w-.1), u(y0+cut+.1, y0+w-.1), .035, None, nf*fh+.03) for _ in range(3*n)]
    for _ in range(9*n):
        a = u(.08, n-.08); e = u(.06, .28); x, y = (a, e) if R.random() < .5 else (n-e, a); t = R.random()
        if t < .5: busch(x, y, u(.025, .05))
        elif t < .7: cards('laub2', x, y, .03, .03, 18, .016)
        else: [box(A(wall,'kante'), x+u(-.03,.03), y+u(-.03,.03), .012, u(.02,.045), u(.02,.045), u(.012,.03)) for _ in range(3)]
    baum(n-.17, n-.2, .9, 'herbst'); baum(.15, n-.3, .8, 'oak')
def parkplatz(): # car park with a green strip in the middle
    lot(2, 'lot'); [(box('line', .17+i*.13, y+.05, .01, .008, .2, .018), i < 13 and R.random() < .75 and g.car(.17+i*.13+.065, y+.15, 1)) for y in (.05, .56, 1.13, 1.64) for i in range(14)]
    box('kante', .1, 1.0, .01, 1.8, .13, .03); box('gras', .115, 1.015, .012, 1.77, .1, .032); [baum(x, 1.065, .62, 'oak' if i % 2 else 'slim', .04) for i, x in enumerate((.3,.7,1.1,1.5,1.75))]; [busch(x, 1.065, .03, A(None,'pin','weiss'), .04) for x in (.2,.5,.9,1.3,1.62)]
OWN = {**{170+i: (lambda h=h: ruin(2, h)) for i, h in enumerate((.6,.9,1.2,1.7))}, 196: lambda: ruin(3, 1.5), 197: lambda: ruin(3, 2.1), 238: parkplatz, 239: parkplatz, 230: lambda: airfield('hblau'), 231: lambda: airfield('rot'), 13: haus.b13, 112: haus.b112, 116: haus.b116, 120: haus.b120, 129: haus.b129, 146: haus.b146, 321: haus.b321, 365: haus.b365, 368: haus.b368}
OWN.update(tuerme.TOWERS)
def life(i, n):
    """fills free ground: people, bushes, flower beds, benches, lamps, work things"""
    if i in range(166,170) or i in (194,195): [put(lambda x, y: mensch(x, y, 'oran', h='sonne'), .04, n=n) for _ in range(3*n)]; put(pallet, .07, n=n); return
    if i in (*range(170,174),196,197,221,222,223,225,226,200,230,231,248): return
    gr = GROUND[0]
    if i in WORK:
        [put(A(pallet, barrels, stapler), .07, n=n) for _ in range(2*n)]; [put(lambda x, y: mensch(x, y, A('oran','sonne','hblau'), h='sonne'), .035, n=n) for _ in range(3*n)]; n > 1 and [put(lambda x, y: auto(x, y, 0, None, True), .12, n=n) for _ in range(n)]
        if gr != 'gras': [put(lambda x, y: baum(x, y, .75, 'oak'), .07, n=n, y0=n-.3) for _ in range(n)]
        return
    if i in OWN and i not in tuerme.TOWERS: return
    if gr == 'gras': [put(lambda x, y: busch(x, y, u(.025,.04), A(None,'pin','weiss','rot','sonne')), .045, n=n) for _ in range(3*n*n)]; [put(lambda x, y: blumen(x-.06, y-.03, .12, .06, 18), .07, n=n) for _ in range(n)]
    if gr == 'pfl':
        [put(lambda x, y: (box('kante', x-.035, y-.035, .01, .07, .07, .035), busch(x, y, .035, A('pin','rot','weiss'), .04)), .05, n=n) for _ in range(n+1)]
        if n > 1: [put(lambda x, y: (tisch(x, y), schirm(x, y, A('rot','sonne','hblau','mint'))), .07, n=n) for _ in range(n)]
    n > 1 and [(put(lambda x, y: bank(x-.05, y), .06, n=n), put(lambda x, y: lampe(x, y), .035, n=n)) for _ in range(n)]
    if i not in range(112,124): crowd({1: 3, 2: 7, 3: 13, 4: 20}[n], n=n)
def make(i):
    ID[0] = i; GROUND[0] = 'pfl'; SPOT.clear(); R.seed(i*77+5)
    n = 2 if i in tuerme.NEW else dichte.size(i) if i >= 320 else g.size(i)
    if i in OWN: OWN[i]()
    elif i >= 320: dichte.build(i)
    else: g.build(i)
    if i in tuerme.CALM: tuerme.calm()
    if i in EXTRA: EXTRA[i]()
    life(i, n)
from wege import WEGE, plane
def jobs():
    J = [('b%d' % i, (dichte.size(i) if i >= 320 else g.size(i)), (lambda i=i: make(i))) for i in (13, *range(112,256), *range(320,370))]+[('b%d' % i, 2, (lambda i=i: make(i))) for i in tuerme.NEW]; have = {j[0] for j in J} | {w[0] for w in WEGE}
    return J+WEGE+[j for j in render.jobs if j[0] not in have]
def soft(sc): # a little less contrast than up to 0.14: the shade is lit by the sky
    s = bpy.data.objects['sun'].data; s.energy = 4.4; s.angle = .09; next(q for q in sc.world.node_tree.nodes if q.type == 'BACKGROUND').inputs[1].default_value = 1.12
def main(jobs):
    a = sys.argv[sys.argv.index('--')+1:]; out = a[0]; os.makedirs(out, exist_ok=True); J = jobs(); k, n = (int(a[3]), int(a[4])) if len(a) > 4 else (0, 1)
    if a[1] != 'all': want = a[1].split(','); J = [j for j in J if j[0] in want or any(w.endswith('*') and j[0].startswith(w[:-1]) for w in want)]
    if len(a) > 5: J = [j for j in J if not os.path.exists(f'{out}/{j[0]}.json')]
    sc = scene2(int(a[2]) if len(a) > 2 else 64); materials2(); tuerme.tower_materials(); soft(sc); cat = None
    import time, licht
    for name, s, f in J[k::n]:
        t = time.time(); kit.EM.clear(); SPOT.clear(); R.seed(sum(map(ord, name))*7)
        try: f()
        except Exception as e: import traceback; traceback.print_exc(); print('FAILED', name, e); B.clear(); continue
        zs = max([p[2] for v, _ in B.values() for p in v] or [0]); obs = flush2(sc); w = int(s*128+zs*150+60)//2*2; hh = int(s*64+zs*(PX*.867)+zs*40+60)//2*2; aim(sc, (s/2, s/2, 0), w, hh); cx, cy = w/2, hh-s*32-20; sc.camera.data.shift_x = 0; sc.camera.data.shift_y = (cy-hh/2)/max(w, hh)
        sc.render.filepath = f'{out}/{name}.png'; os.environ.get('DATEN') or bpy.ops.render.render(write_still=True); os.environ.get('BILD') or licht.extra(sc, obs, f'{out}/{name}', s); dw = lambda p: [round(((p[0]-s/2)+(p[1]-s/2))*64, 1), round(((p[0]-s/2)-(p[1]-s/2))*32-p[2]*PX*.866, 1)]
        json.dump(dict(s=s, w=w, h=hh, cx=cx, cy=cy, e=[dw(p) for p in kit.EM]), open(f'{out}/{name}.json', 'w')); print('DONE', name, round(time.time()-t, 1), 's', flush=True)
        for o in obs: bpy.data.objects.remove(o)
        for m in list(bpy.data.meshes):
            if m.users == 0: bpy.data.meshes.remove(m)
if __name__ == '__main__': main(jobs)
