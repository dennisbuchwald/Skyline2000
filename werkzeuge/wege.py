"""Streets, bridges, trees and cars of the finer set. Straight streets come in four versions, *_f is the flat surface for slopes."""
from teile import *
import render
def road(m, kind='r', v=0, flat=False):
    """mask bits: 1=+x 2=-x 4=+y 8=-y"""
    arms = [q for q in range(4) if m >> q & 1]; X = m in (1,2,3); Y = m in (4,8,12); R.seed(m*13+v*7+(kind == 'a')*3); e = .13; Z = .0135
    box('kante', 0, 0, -.01, 1, 1, .012); box('asph', e, e, .002, 1-2*e, 1-2*e, Z-.002)
    for q in arms: p = ((1-e,e,e,1-2*e),(0,e,e,1-2*e),(e,1-e,1-2*e,e),(e,0,1-2*e,e))[q]; box('asph', p[0], p[1], .002, p[2], p[3], Z-.002)
    for sx in (0, 1):
        for sy in (0, 1):
            x, y = sx*(1-e), sy*(1-e); box('pfl', x, y, 0, e, e, .021); ax, ay = (0 if sx else 1) in arms, (2 if sy else 3) in arms
            if ay: box('kante', x+(e-.014)*(1-sx), y, 0, .014, e, .0235)
            if ax: box('kante', x, y+(e-.014)*(1-sy), 0, e, .014, .0236)
    for q in range(4):
        if q in arms: continue
        p = ((1-e,e,e,1-2*e),(0,e,e,1-2*e),(e,1-e,1-2*e,e),(e,0,1-2*e,e))[q]; box('pfl', p[0], p[1], 0, p[2], p[3], .021); k = ((1-e,e,.014,1-2*e),(e-.014,e,.014,1-2*e),(e,1-e,1-2*e,.014),(e,e-.014,1-2*e,.014))[q]; box('kante', k[0], k[1], 0, k[2], k[3], .0237)
    P_ = lambda a, b: (a, b) if X else (b, a)
    if X or Y:
        for s in range(3): x, y = P_(.075+s/3, .494); box('line', x, y, Z, *P_(.18, .012), .0012)
        if kind == 'a': [box('line', *P_(0, b), Z, *P_(1, .008), .0012) for b in (.165,.827)]
    elif len(arms) == 2:
        cx, cy = (1 if 0 in arms else 0), (1 if 2 in arms else 0); a0 = {(1,1): math.pi, (0,1): 1.5*math.pi, (0,0): 0, (1,0): .5*math.pi}[(cx,cy)]; [render.ring('line', cx, cy, .5, .012, a0+math.pi/2*(k+.2)/3, a0+math.pi/2*(k+.75)/3, .0012, Z, 5) for k in range(3)]
    elif len(arms) > 2:
        for q in arms:
            for s in range(7): t = .155+s*.1; box('line', *((.885,t),(.025,t),(t,.885),(t,.025))[q], Z, *((.09,.052) if q < 2 else (.052,.09)), .0012)
    if v % 2 == 0 and (X or Y): cyl('eisen', *P_(.62,.33), Z, .02, .0015, n=16)
    if flat: return
    def light(a, b, s):
        x, y = P_(a, b); q = P_(a, b+s*.13); beam('eisen', (x,y,.01), (x,y,.27), .011); cyl('eisen', x, y, .015, .014, .03, .009, n=8); beam('eisen', (x,y,.265), (*q,.285), .008); r = P_(a, b+s*.15); box('eisen', r[0]-.018, r[1]-.018, .28, .036, .036, .008); box('licht', r[0]-.012, r[1]-.012, .277, .024, .024, .004)
    pit = lambda x, y, s, k='oak': (box('beet', x-.03, y-.03, .012, .06, .06, .0125), box('kante', x-.036, y-.036, .01, .072, .072, .012), baum(x, y, s, k, .02))
    if X or Y:
        light(.5, .06, 1) if v % 2 == 0 else light(.5, .94, -1)
        if kind == 'a':
            for a in (.14,.86) if v % 2 else (.18,.82):
                for b in (.062,.938): pit(*P_(a, b), .7, A('oak','oak','slim') if v != 2 else 'herbst')
            if v == 1: bank(*P_(.4,.03), 0 if X else 1); mensch(*P_(.6,.05))
            else: mensch(*P_(u(.35,.65),.96)); v == 3 and hund(*P_(.6,.04))
        else:
            if v == 0: mensch(*P_(.2,.07)); mensch(*P_(.75,.95))
            if v == 1: x, y = P_(.22,.055); cyl('rot', x, y, .02, .012, .035, n=10); ball('rot', x, y, .057, .013, .8, 9, 6); mensch(*P_(.7,.06)); mensch(*P_(.76,.075), s=.75)
            if v == 2: x, y = P_(.8,.05); cyl('tuer1', x, y, .02, .016, .042, n=12); x, y = P_(.2,.045); [(box('ziegel2', x-.03, y-.03, .02, .06, .06, .03), busch(x, y, .034, A('pin','rot','sonne'), .04))]; mensch(*P_(.35,.96)); hund(*P_(.43,.95))
            if v == 3: x, y = P_(.25,.95); box('sonne', x-.022, y-.022, .02, .044, .044, .06); mensch(*P_(.4,.05)); mensch(*P_(.9,.94))
    elif len(arms) >= 2:
        lampe(.065, .935, .2); lampe(.935, .065, .2); mensch(.06, .08); mensch(.94, .9)
        if kind == 'a': pit(.06, .06, .55, 'slim'); pit(.94, .94, .55, 'slim')
    else: lampe(.07, .07, .2); mensch(.93, .1)
def street(m, kind, v=0, flat=False):
    """The two later kinds: 'wo' is a quiet paved lane with trees and parked cars, 'ha' a main street with four lanes"""
    arms = [q for q in range(4) if m >> q & 1]; X = m in (1,2,3); Y = m in (4,8,12); R.seed(m*17+v*5+(kind == 'ha')*3); wide = kind == 'ha'; e = .07 if wide else .2; Z = .0135; top = 'asph' if wide else 'wohn'
    box('kante', 0, 0, -.01, 1, 1, .012); box(top, e, e, .002, 1-2*e, 1-2*e, Z-.002); A4 = lambda e: ((1-e,e,e,1-2*e),(0,e,e,1-2*e),(e,1-e,1-2*e,e),(e,0,1-2*e,e))
    for q in arms: p = A4(e)[q]; box(top, p[0], p[1], .002, p[2], p[3], Z-.002)
    for sx in (0, 1):
        for sy in (0, 1):
            x, y = sx*(1-e), sy*(1-e); box('pfl', x, y, 0, e, e, .021); ax, ay = (0 if sx else 1) in arms, (2 if sy else 3) in arms
            if ay: box('kante', x+(e-.014)*(1-sx), y, 0, .014, e, .0235)
            if ax: box('kante', x, y+(e-.014)*(1-sy), 0, e, .014, .0236)
    for q in range(4):
        if q in arms: continue
        p = A4(e)[q]; box('pfl', p[0], p[1], 0, p[2], p[3], .021); k = ((1-e,e,.014,1-2*e),(e-.014,e,.014,1-2*e),(e,1-e,1-2*e,.014),(e,e-.014,1-2*e,.014))[q]; box('kante', k[0], k[1], 0, k[2], k[3], .0237)
    P_ = lambda a, b: (a, b) if X else (b, a); straight = X or Y
    if wide:
        if straight: [box('line', *P_(0, b), Z, *P_(1, .009), .0012) for b in (.479,.512)]; [box('line', *P_(.09+s*.333, b), Z, *P_(.16, .01), .0012) for s in range(3) for b in (.28,.71)]
        elif len(arms) == 2:
            cx, cy = (1 if 0 in arms else 0), (1 if 2 in arms else 0); a0 = {(1,1): math.pi, (0,1): 1.5*math.pi, (0,0): 0, (1,0): .5*math.pi}[(cx,cy)]
            for r in (.483,.517): render.ring('line', cx, cy, r, .009, a0, a0+math.pi/2, .0012, Z, 14)
            [render.ring('line', cx, cy, r, .01, a0+math.pi/2*(k+.25)/3, a0+math.pi/2*(k+.75)/3, .0012, Z, 5) for k in range(3) for r in (.285,.715)]
        elif len(arms) > 2:
            for q in arms:
                for s in range(9): t = .098+s*.0925; box('line', *((.9,t),(.02,t),(t,.9),(t,.02))[q], Z, *((.08,.046) if q < 2 else (.046,.08)), .0012)
    else:
        for q in arms: # a pale gutter on both sides of every arm
            for b in (.2,.788): box('platte', *((.8,b),(0,b),(b,.8),(b,0))[q], Z-.001, *((.2,.012) if q < 2 else (.012,.2)), .0012)
        if straight: [box('platte', *P_(.2, b), Z-.001, *P_(.6, .012), .0012) for b in (.2,.788)]
        elif len(arms) > 2: cyl('platte', .5, .5, Z-.001, .16, .0016, n=30); cyl('wohn', .5, .5, Z, .135, .0016, n=30)
    if flat: return
    pit = lambda x, y, s, k='oak': (box('beet', x-.035, y-.035, .012, .07, .07, .0125), box('kante', x-.042, y-.042, .01, .084, .084, .012), baum(x, y, s, k, .02))
    if wide:
        if straight:
            for b, s in ((.035, 1), (.965, -1)):
                x, y = P_(.25 if s > 0 else .75, b); q = P_(.25 if s > 0 else .75, b+s*.2); beam('eisen', (x,y,.01), (x,y,.36), .013); beam('eisen', (x,y,.355), (*q,.375), .009); box('eisen', q[0]-.022, q[1]-.022, .368, .044, .044, .01); box('licht', q[0]-.015, q[1]-.015, .364, .03, .03, .004)
            if v == 1: mensch(*P_(.6,.035)); mensch(*P_(.15,.965))
            if v == 2: x, y = P_(.6,.035); box('hblau', x-.016, y-.016, .02, .032, .032, .12)
            if v == 3: mensch(*P_(.8,.035)); mensch(*P_(.4,.965)); hund(*P_(.46,.965))
        elif len(arms) > 2: [(beam('eisen', (x,y,.01), (x,y,.2), .011), box('dunkel', x-.014, y-.014, .17, .028, .028, .07), ball('rot', x+.008, y-.012, .225, .009, 1, 7, 5), ball('laub2', x+.008, y-.012, .185, .009, 1, 7, 5)) for x, y in ((.035,.035),(.965,.965),(.965,.035),(.035,.965))]
        elif arms: lampe(.035, .035, .24)
        return
    if straight:
        far, near = (.9, .1) if v % 2 == 0 else (.1, .9)
        pit(*P_(.2, far), .85, A('oak','slim','herbst')); pit(*P_(.8, far), .8, 'oak'); lampe(*P_(.5, far), .17); auto(*P_(.3 if v < 2 else .68, near), 0 if X else 1, A('hblau','rot','weiss','mint','sonne')); busch(*P_(.8 if v < 2 else .2, near), .035, A('pin','rot','sonne','weiss')); mensch(*P_(.62 if v < 2 else .35, near-.03))
        if v == 1: bank(*P_(.36, .06), 0 if X else 1)
        if v == 2: x, y = P_(.5, .15); beam('alu', (x,y,.01), (x,y,.15), .007); box('hblau', x-.022, y-.005, .125, .044, .01, .05)
        if v == 3: mensch(*P_(.45, .92), s=.75); hund(*P_(.52, .93))
    else:
        for x, y in ((.09,.91),(.91,.09)): pit(x, y, .8, A('oak','slim'))
        busch(.1, .1, .035, 'pin'); busch(.9, .9, .035, 'sonne'); mensch(.16, .06)
def bags(): # rubbish that nobody has collected
    for x, y, r in ((.42,.45,.062),(.53,.42,.055),(.48,.53,.066),(.6,.5,.05),(.36,.55,.046)): ball('dunkel', x, y, .012+r*.62, r, .82, 14, 9); beam('dunkel', (x,y,r*1.3), (x+.008,y-.006,r*1.3+.028), .013)
    box('holz2', .55, .57, .012, .085, .07, .07); box('kante', .56, .58, .083, .065, .05, .02); ball('sonne', .44, .37, .024, .017, .8, 8, 6); ball('rot', .56, .35, .022, .014, .8, 8, 6); box('weiss', .36, .4, .012, .035, .045, .006)
STREETS = [(k+'%d' % m, 1, (lambda m=m, k=k: street(m, k))) for k in ('wo','ha') for m in range(16)]+[(k+'%d_%d' % (m, v), 1, (lambda m=m, k=k, v=v: street(m, k, v))) for k in ('wo','ha') for m in (3, 12) for v in (1, 2, 3)]+[(k+'%d_f' % m, 1, (lambda m=m, k=k: street(m, k, 0, True))) for k in ('wo','ha') for m in range(16)]
def bridge(X):
    b = lambda m, x, y, z, w, d, h: box(m, *((x, y, z, w, d, h) if X else (y, x, z, d, w, h)))
    b('kante', 0, .03, -.07, 1, .94, .06); b('asph', 0, .13, -.01, 1, .74, .0235); [b('pfl', 0, y, -.01, 1, .1, .031) for y in (.03,.87)]; [b('line', .075+s/3, .494, .0135, .18, .012, .0012) for s in range(3)]
    for y in (.035, .945):
        b('weiss', 0, y, .02, 1, .02, .022); b('eisen', 0, y+.004, .1, 1, .012, .012); [b('eisen', .05+s*.1, y+.006, .04, .008, .008, .062) for s in range(10)]; b('stein', .45, y-.005, .02, .06, .035, .12); b('kante', .44, y-.01, .14, .08, .045, .012); p = (.48, y+.01) if X else (y+.01, .48); ball('licht', *p, .165, .017, 1, 10, 7)
    b('stein', .4, .1, -.3, .2, .8, .24)
def trees(c, v):
    R.seed(c*31+v); P_ = []
    for _ in range(c):
        q = max(((u(.13,.87), u(.13,.87)) for _ in range(14)), key=lambda q: min([math.hypot(q[0]-a, q[1]-b) for a, b in P_] or [1])); P_.append(q)
    mood = v if c > 2 else 9
    for x, y in P_: baum(x, y, u(1.05,1.55), A('pine','pine','pine','oak') if mood == 1 else A('oak','oak','slim','herbst') if mood == 2 else A('oak','oak','oak','pine'), 0)
    for _ in range(3): busch(u(.1,.9), u(.1,.9), u(.025,.04), A(None,None,'weiss','pin'), 0)
    if v == 3 and c < 5: ball('grau', u(.2,.8), u(.1,.3), .012, .032, .7, 7, 5)
def cars(ax, i, back):
    auto(.5, .5, ax, ('rot','hblau','sonne','weiss','mint')[i], i == 3, 0)
    if i == 2: box('dunkel', .488, .488, .09, .024, .024, .012); box('weiss', .491, .487, .093, .018, .026, .006)
    if back:
        for m, (v, f) in list(B.items()): B[m] = ([(1-x, 1-y, z) for x, y, z in v], f)
def plane(x, y, z=.02, c='hblau', s=1.):
    """airliner, nose to -y"""
    Q = lambda a, b, h: (x+a*s, y+b*s, z+h*s); prof = [(-.42,.006,.075),(-.4,.026,.076),(-.35,.042,.08),(-.28,.05,.082),(.16,.05,.082),(.3,.034,.092),(.42,.01,.105)]; n = 18
    v = [Q(r*math.cos(math.tau*i/n), b, h+r*math.sin(math.tau*i/n)) for b, r, h in prof for i in range(n)]; add('weiss', v, [[k*n+i, k*n+(i+1)%n, (k+1)*n+(i+1)%n, (k+1)*n+i] for k in range(len(prof)-1) for i in range(n)])
    for sg in (-1, 1):
        for m, dz in (('weiss',0),): add(m, [Q(*p) for h in (.062,.072) for p in ((sg*.03,-.13,h),(sg*.42,.12,h+.012),(sg*.42,.17,h+.012),(sg*.03,.07,h))], CF)
        add(c, [Q(*p) for h in (.105,.112) for p in ((sg*.01,.3,h),(sg*.16,.38,h+.006),(sg*.16,.42,h+.006),(sg*.01,.39,h))], CF); add(c, [Q(sg*.42+a, b, h) for a in (-.003,.003) for b, h in ((.12,.075),(.17,.075),(.19,.115),(.16,.115))], CF)
        p = Q(sg*.16,-.09,.045); rad(*p, .023*s, .09*s, 1, c); q = Q(sg*.16,-.137,.045); rad(*q, .017*s, .004*s, 1, 'dunkel'); beam('dunkel', Q(sg*.035,.03,0), Q(sg*.035,.03,.06), .012*s)
        [add('glas', [Q(sg*.0505, b, .088), Q(sg*.0505, b+.012, .088), Q(sg*.0495, b+.012, .102), Q(sg*.0495, b, .102)], [[0,1,2,3]]) for b in [-.26+i*.026 for i in range(16)]]
    beam('dunkel', Q(0,-.3,0), Q(0,-.3,.05), .01*s); add('glas', [Q(-.03,-.375,.093), Q(.03,-.375,.093), Q(.03,-.345,.113), Q(-.03,-.345,.113)], [[0,1,2,3]]); add(c, [Q(a, b, h) for a in (-.005,.005) for b, h in ((.24,.12),(.4,.115),(.45,.235),(.38,.235))], CF)
WEGE = [(k+'%d' % m, 1, (lambda m=m, k=k: road(m, k))) for k in 'ra' for m in range(16)]+[(k+'%d_%d' % (m, v), 1, (lambda m=m, k=k, v=v: road(m, k, v))) for k in 'ra' for m in (3, 12) for v in (1, 2, 3)]+[(k+'%d_f' % m, 1, (lambda m=m, k=k: road(m, k, 0, True))) for k in 'ra' for m in range(16)]
WEGE += [('br0', 1, lambda: bridge(True)), ('br1', 1, lambda: bridge(False))]+[('t%d_%d' % (c, v), 1, (lambda c=c, v=v: trees(c, v))) for c in range(1, 8) for v in range(4)]
WEGE += [('c%d_%d%s' % (ax, i, b), 1, (lambda ax=ax, i=i, b=b: cars(ax, i, bool(b)))) for ax in (0, 1) for i in range(5) for b in ('', '_b')]
