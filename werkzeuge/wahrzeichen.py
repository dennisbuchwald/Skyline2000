"""European landmarks, b260 to b278 in the shared set: BILD=1 (or DATEN=1) blender -b --python wahrzeichen.py -- OUT all SAMPLES SHARD SHARDS"""
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from neu import *
import neu, tuerme
from tuerme import skin, grid
C, S, T, P = math.cos, math.sin, math.tau, math.pi
def mats():
    F = fine; F('rosa', (.86,.52,.5), r=.85, var=.05, scale=18); F('lade', (.5,.62,.72), r=.6, var=.05); F('schieferd', (.1,.085,.085), 'pave', .8, var=.25, scale=22); F('magno', (.95,.55,.68), r=.7, var=.1); F('bruch', (.42,.36,.28), r=.95, var=.35, scale=16); F('mrot', (.82,.025,.014), r=.4); F('mpink', (1.0,.045,.16), r=.4); F('mmag', (1.0,.08,.72), r=.4); F('mvio', (.21,.095,1.0), r=.4); F('mblau', (0,.445,1.0), r=.4); F('domstein', (.2,.185,.165), r=.92, var=.3, scale=14); F('blei', (.25,.3,.29), r=.55, var=.16, scale=12); F('eiffel', (.3,.17,.085), r=.6, var=.06, bev=0, ao=.5); F('chrom', (.72,.75,.78), r=.16, m=.85, var=.02, bev=0, ao=.3); F('travert', (.68,.54,.36), 'pave', .9, var=.16, scale=10); F('marmor', (.84,.81,.73), r=.6, var=.05, ao=.6)
    F('sandhell', (.72,.6,.42), 'pave', .85, var=.1, scale=16); F('fels', (.36,.34,.3), r=.95, var=.35, scale=6); F('schloss', (.82,.8,.74), r=.8, var=.06); F('blauschiefer', (.12,.17,.26), r=.7, var=.2, scale=18); F('patina', (.2,.46,.38), r=.6, var=.15); F('folie', (.86,.88,.9), r=.35, var=.03, bev=0, ao=.4); F('tief', (.05,.045,.04), r=.9)
def warp(f, t): # build something, then move its points
    old = {m: len(v) for m, (v, _) in B.items()}; f()
    for m, (v, _) in B.items(): k = old.get(m, 0); v[k:] = [t(*p) for p in v[k:]]
def arch(m, f, a, w, z, h, n=7): # round arch as a flat shape; f(along, height) gives the point
    add(m, [f(a-w/2, z), f(a+w/2, z)]+[f(a+w/2*C(P*i/n), z+h-w/2+w/2*S(P*i/n)) for i in range(n+1)], [list(range(n+3))])
def tube(m, x, y, prof, n=28, a0=0, a1=T, ry=1): # turned body from (radius, height) pairs
    full = a1-a0 > 6.2; k = n if full else n+1; v = [(x+r*C(a0+(a1-a0)*i/n), y+ry*r*S(a0+(a1-a0)*i/n), z) for r, z in prof for i in range(k)]
    add(m, v, [[j*k+i, j*k+(i+1)%k, (j+1)*k+(i+1)%k, (j+1)*k+i] for j in range(len(prof)-1) for i in range(n)])
def leute(n, k, x0=.12, y0=.12, x1=None, y1=.5):
    for _ in range(k): mensch(u(x0, x1 or n-.12), u(y0, y1))
def rot2(f, x, y, a): warp(f, lambda X, Y, Z: (x+(X-x)*C(a)-(Y-y)*S(a), y+(X-x)*S(a)+(Y-y)*C(a), Z))
def spitz(m, x, y, z, r, h, n=20): cyl(m, x, y, z, r, h, .004, n)
def rahmen(n, step=.42, k=.75): [(baum(.2+i*step, n-.14, k, A('oak','slim')), baum(.14, .3+i*step, k, A('oak','slim'))) for i in range(int((n-.3)/step))]

def windmuehle():
    grund(2); box('wass', .02, .2, .012, 1.96, .3, .014); [box('kante', .02, y, .008, 1.96, .03, .03) for y in (.18, .5)]; x, y = .82, 1.0
    cyl('ziegel', x, y, .01, .33, .34, .29, 8); cyl('weiss', x, y, .33, .3, .025, .3, 8); cyl('holz2', x, y, .35, .45, .022, .45, 24); [beam('holz2', (x+.43*C(T*i/16), y+.43*S(T*i/16), .37), (x+.43*C(T*i/16), y+.43*S(T*i/16), .45), .01) for i in range(16)]; [beam('holz2', (x+.43*C(T*i/16), y+.43*S(T*i/16), .45), (x+.43*C(T*i/16+T/16), y+.43*S(T*i/16+T/16), .45), .012) for i in range(16)]
    [beam('holz2', (x+.42*C(T*i/8), y+.42*S(T*i/8), .355), (x+.3*C(T*i/8), y+.3*S(T*i/8), .18), .014) for i in range(8)]; cyl('korn', x, y, .37, .275, .62, .19, 8); cyl('weiss', x, y, .98, .2, .025, .2, 16); ball('dachs', x, y, 1.0, .205, .95, 20, 10, half=True)
    for z, w in ((.12,.07),(.5,.055),(.72,.05)): q = y-.33+z*.1; box('weiss', x-w/2-.01, q-.012, z-.01, w+.02, .03, .1); box('glas', x-w/2, q-.018, z, w, .03, .08)
    box('tuer1', x+.27, y-.05, .02, .06, .1, .17); cy = y-.36; beam('holz', (x,y,1.08), (x,cy-.02,1.08), .05); ball('rot', x, cy-.03, 1.08, .035)
    for i in range(4):
        a = .42+i*P/2; D = (C(a), S(a)); N = (-S(a), C(a)); p = lambda r, s: (x+D[0]*r+N[0]*s, cy, 1.08+D[1]*r+N[1]*s); beam('weiss', p(0,0), p(.78,0), .024); [beam('holz2', p(r*.066+.14,0), p(r*.066+.14,.14), .008) for r in range(10)]; beam('holz2', p(.14,.14), p(.74,.14), .009); beam('holz2', p(.14,.07), p(.74,.07), .007)
        add('creme' if 'creme' in kit.M else 'weiss', [p(.16,.005), p(.72,.005), p(.72,.135), p(.16,.135)], [[0,1,2,3]])
    for j, c in enumerate(('rot','sonne','pin','oran','lila','weiss')): # tulips
        yy = .62+j*.1; [(ball(c, 1.36+i*.036+u(-.008,.008), yy+u(-.01,.01), .055, .014, 1.1, 6, 4)) for i in range(16)]; box('laub1', 1.34, yy-.02, .012, .58, .04, .028)
    box('ziegel2', .2, 1.45, .01, .44, .3, .16); roof('dachr', .2, 1.45, .17, .44, .3, .14, 0, .03, 'ziegel2'); window(L1(1.45), .3, .06, .07, .07); door(L1(1.45), .45, .02, h=.12); weg(.5, .54, .72, .68); box('holz2', 1.1, .14, .035, .09, .42, .014); rad(.95, .59, .04, .03, .01, 1); mensch(1.0, .6, 'rot'); mensch(.6, .58, 'hblau'); hund(.7, .6)
    [baum(*q) for q in ((.18,1.2,.8,'oak'),(.9,1.8,.95,'oak'),(1.25,1.82,.8,'slim'),(1.8,1.78,.9,'oak'))]; [tierchen(u(1.0,1.8), u(1.35,1.65), 'weiss', 1, None) for _ in range(5)]
def brandenburg():
    n = 3; grund(n, 'pfl'); m = 'sandhell'; x, y, w, d = .42, 1.25, 2.16, .62; box('kante', x-.08, y-.08, .008, w+.16, d+.16, .035); H = .95
    for i in range(6):
        X = x+.1+i*(w-.2)/5
        for Y in (y+.07, y+d-.07): cyl(m, X, Y, .04, .085, .04, .075, 20); cyl(m, X, Y, .08, .066, H-.15, .055, 20); [beam('kante', (X+.066*C(T*j/12), Y+.066*S(T*j/12), .1), (X+.055*C(T*j/12), Y+.055*S(T*j/12), H-.08), .006) for j in range(12)]; cyl(m, X, Y, H-.07, .06, .03, .08, 20); box(m, X-.085, Y-.085, H-.04, .17, .17, .03)
        box(m, X-.035, y+.13, .04, .07, d-.26, H-.05)
    box(m, x-.02, y-.03, H-.01, w+.04, d+.06, .1); [box('kante', x+i*w/24, y-.036, H+.02, .035, .01, .055) for i in range(24)]; [box('kante', x+w+.026, y+i*d/7, H+.02, .01, .035, .055) for i in range(7)]; box(m, x-.06, y-.07, H+.09, w+.12, d+.14, .035)
    box(m, x+.08, y+.04, H+.12, w-.16, d-.08, .17); box('kante', x+.05, y+.01, H+.285, w-.1, d-.02, .025); [box('kante', x+.75, y+.02, H+.14, .66, .02, .13)]; Z = H+.31; k = x+w/2; box(m, k-.24, y+.06, Z, .48, .42, .1); Z += .1
    for i in range(4): # four horses, a wagon and the goddess
        X = k-.18+i*.12; ball('patina', X, y+.13, Z+.14, .05, .75, 12, 7); [beam('patina', (X+a, y+.13+b, Z+.13), (X+a, y+.12+b, Z), .015) for a in (-.02,.02) for b in (-.045,.05)]; beam('patina', (X, y+.09, Z+.15), (X, y+.045, Z+.235), .034); ball('patina', X, y+.025, Z+.235, .025, .8, 8, 5)
    box('patina', k-.09, y+.25, Z+.06, .18, .13, .09); [ring3('patina', k+a, y+.24, Z+.06, .055, .009) for a in (-.11,.11)]; cyl('patina', k, y+.31, Z+.14, .035, .15, .02, 10); ball('patina', k, y+.31, Z+.32, .024); [add('patina', [(k,y+.33,Z+.27),(k+s*.13,y+.35,Z+.33),(k+s*.1,y+.35,Z+.2)], [[0,1,2]]) for s in (-1,1)]; beam('patina', (k+.05,y+.28,Z+.15), (k+.05,y+.28,Z+.46), .01); ring3('gold', k+.05, y+.28, Z+.44, .028, .006)
    for X in (.1, n-.38): box(m, X, y+.05, .01, .28, 1.0, .42); roof('dachs', X, y+.05, .43, .28, 1.0, .1, 1, .03, m); [cyl(m, X+.03+i*.074, y-.02, .02, .022, .4, .019, 12) for i in range(4)]
    leute(n, 34, .15, .15, 2.85, 1.05); [(bank(.5+i*.62, .95), lampe(.35+i*.76, .3)) for i in range(4)]; [blumen(.55+i*1.1, .12, .75, .14, 60) for i in range(2)]; auto(2.4, .5, 0, 'sonne'); [baum(.3+i*.48, 2.75, .95, 'oak') for i in range(6)]; [baum(.2, 2.35, .85, 'slim'), baum(2.8, 2.4, .85, 'slim')]; [fahne(.9+i*.6, 2.2, c, .5) for i, c in enumerate(('hblau','rot','sonne'))]
def bigben():
    n = 2; grund(n); box('pfl', .05, .05, .006, 1.9, .62, .012); m = 'sandst'; x, y, w = 1.18, .5, .42; H = 2.0
    def palace(X, Y, W, D, h):
        box(m, X, Y, .01, W, D, h); roof('dachs', X+.02, Y+.02, h, W-.04, D-.04, .13, 1 if D > W else 0, .01, m)
        for q, a0, l in ((L1(Y), X, W), (R1(X+W), Y, D)):
            k = round(l/.13)
            for i in range(k+1): wb(m, q, a0+l*i/k-.013+(.0015 if q[0]=='r' else 0), .01, .026, h+.05, 0, .025); wb('gold', q, a0+l*i/k-.007, h+.06, .014, .03, 0, .015)
            for i in range(k):
                for f in range(3): z = .06+f*(h-.06)/3; arch('glasd', lambda a, zz, q=q: pt(q, a, .004, zz), a0+l*(i+.5)/k, .06, z, (h-.06)/3*.78)
            for f in range(4): wb('sandhell', q, a0, .04+f*(h-.06)/3, l, .012, 0, .02)
    palace(.12, .72, 1.06, .4, .52); palace(1.18, .9, .4, .95, .52); palace(.12, 1.1, .34, .72, .52)
    for X, Y in ((.12,.72),(.65,.72),(1.58,1.4),(1.58,1.85)): cyl(m, X, Y, .01, .05, .72, .05, 8); spitz('dachs', X, Y, .73, .06, .16, 8); ball('gold', X, Y, .9, .01)
    box(m, x, y, .01, w, w, H); F, G = L1(y), R1(x+w)
    for q, a0 in ((F, x), (G, y)):
        for i in range(8): wb('sandhell', q, a0+i*(w-.02)/7+(.001 if q is G else -.001), .012, .02, H-.034, 0, .02 if q is G else .0215)
        for f in range(9):
            wb('sandhell', q, a0-(.003 if q is F else 0), .1+f*.21, w+.003, .025, 0, .026 if q is F else .0275)
            for i in range(7): wb('tief', q, a0+.028+i*(w-.02)/7, .15+f*.21, .016, .13, 0, .004)
        c = a0+w/2
    e = .035; box(m, x-e, y-e, H, w+2*e, w+2*e, .5); [box(m, X-.035, Y-.035, H-.05, .07, .07, .66) for X in (x-e, x+w+e) for Y in (y-e, y+w+e)]; [spitz('gold', X, Y, H+.61, .035, .1, 4) for X in (x-e, x+w+e) for Y in (y-e, y+w+e)]
    for q, a0 in ((L1(y-e), x), (R1(x+w+e), y)):
        c = a0+w/2; z = H+.25; disc = lambda r, o, k=36: [pt(q, c+r*C(T*i/k), o, z+r*S(T*i/k)) for i in range(k)]; add('gold', disc(.2,.012), [list(range(36))]); add('dunkel', disc(.185,.016), [list(range(36))]); add('licht', disc(.17,.02), [list(range(36))])
        [beam('dunkel', pt(q, c+.135*C(T*i/12), .024, z+.135*S(T*i/12)), pt(q, c+.16*C(T*i/12), .024, z+.16*S(T*i/12)), .012) for i in range(12)]; beam('dunkel', pt(q,c,.028,z), pt(q,c+.02,.028,z+.145), .014); beam('dunkel', pt(q,c,.028,z), pt(q,c-.085,.028,z+.05), .018); wb('gold', q, a0-.02, H+.01, w+.04, .02, 0, .012); wb('gold', q, a0-.02, H+.47, w+.04, .02, 0, .012)
    z = H+.5; box('tief', x+.03, y+.03, z, w-.06, w-.06, .2); [(box(m, x+i*(w-.03)/6, y, z, .03, .03, .2), box(m, x+w-.03, y+i*(w-.03)/6, z, .03, .03, .2)) for i in range(7)]; box(m, x-.02, y-.02, z+.2, w+.04, w+.04, .035); z += .235
    taper('dachs', x-.01, y-.01, z, w+.02, w+.02, .3, .5); [box('gold', x+.09+i*.1, y+.06, z+.07, .035, .03, .06) for i in range(3)]; [box('gold', x+w-.09, y+.09+i*.1, z+.07, .03, .035, .06) for i in range(3)]; q = w*.5; a = x+w/4-.005; b = y+w/4-.005; box('gold', a, b, z+.3, q+.01, q+.01, .02); [(box('gold', a+i*q/4, b, z+.32, .02, .02, .1), box('gold', a+q-.01, b+i*q/4, z+.32, .02, .02, .1)) for i in range(5)]; box('dunkel', a+.03, b+.03, z+.32, q-.05, q-.05, .1); taper('dachs', a-.01, b-.01, z+.42, q+.03, q+.03, .42, .04); beam('gold', (x+w/2,y+w/2,z+.82), (x+w/2,y+w/2,z+1.0), .014); ball('gold', x+w/2, y+w/2, z+.92, .024)
    neu.bus(.55, .24, 0, 'rot'); auto(1.45, .22, 0, 'dunkel'); [lampe(.2+i*.4, .46) for i in range(5)]; leute(n, 12, .1, .38, 1.1, .64); [baum(*q) for q in ((.75,1.45,1,'oak'),(.95,1.75,.95,'oak'),(.65,1.8,.85,'slim'),(1.8,1.2,.8,'slim'),(1.82,1.6,.85,'oak'),(1.8,.75,.6,'slim'))]; [busch(u(.55,1.1), u(1.2,1.9), .04, A(None,'rot')) for _ in range(8)]
def eiffel():
    n = 4; grund(n); m = 'eiffel'; c = 2.0; box('sand2', .06, 1.55, .012, 3.88, .9, .013); box('sand2', 1.55, .06, .012, .9, 3.88, .014); L = [(0,1.28,.5),(.3,1.1,.45),(.6,.94,.4),(.9,.8,.36),(1.2,.66,.31),(1.5,.54,.27),(1.8,.45,.23)]
    for sx in (-1, 1):
        for sy in (-1, 1):
            box('stein', c+sx*1.03-.32, c+sy*1.03-.32, .01, .64, .64, .06); cor = lambda k: [(c+sx*(L[k][1]-a*L[k][2]), c+sy*(L[k][1]-b*L[k][2]), .06+L[k][0]) for a, b in ((0,0),(1,0),(1,1),(0,1))]
            for k in range(len(L)-1):
                p, q = cor(k), cor(k+1)
                for i in range(4):
                    j = (i+1) % 4; beam(m, p[i], q[i], .042); beam(m, q[i], q[j], .024); M1 = [tuple((p[s][e]+q[s][e])/2 for e in range(3)) for s in (i, j)]; beam(m, M1[0], M1[1], .014)
                    for (a0, a1), (b0, b1) in (((p[i],p[j]),(M1[0],M1[1])), ((M1[0],M1[1]),(q[i],q[j]))): beam(m, a0, b1, .016); beam(m, a1, b0, .016)
    for z, r, t in ((.92,.86,.09),(1.86,.47,.07)): # platforms with rails and pavilions
        for a in range(4):
            x0, y0, w, d = ((c-r,c-r,2*r,.3*r+.1),(c-r,c+r-.3*r-.1,2*r,.3*r+.1),(c-r,c-r,.3*r+.1,2*r),(c+r-.3*r-.1,c-r,.3*r+.1,2*r))[a]; box(m, x0, y0, z+a*.002, w, d, t)
        box(m, c-r-.03, c-r-.03, z+t*.6, 2*r+.06, .04, .03); box(m, c+r-.01, c-r-.03, z+t*.6, .04, 2*r+.06, .03); k = round(r*2/.07); [(beam('gold' if i % 3 == 0 else m, (c-r+i*2*r/k, c-r-.02, z+t), (c-r+i*2*r/k, c-r-.02, z+t+.06), .009), beam(m, (c+r+.02, c-r+i*2*r/k, z+t), (c+r+.02, c-r+i*2*r/k, z+t+.06), .009)) for i in range(k+1)]; beam(m, (c-r-.02,c-r-.02,z+t+.06), (c+r+.02,c-r-.02,z+t+.06), .012); beam(m, (c+r+.02,c-r-.02,z+t+.06), (c+r+.02,c+r+.02,z+t+.06), .012)
        box('glasd', c-r*.62, c-r*.88, z+t, r*1.24, r*.2, .09); box('glasd', c+r*.68, c-r*.62, z+t, r*.2, r*1.24, .09)
    for s in range(4): # the big arches between the feet
        f = (lambda a, z, o: (c+a, c-1.17+z*.42+o, z), lambda a, z, o: (c+1.17-z*.42-o, c+a, z), lambda a, z, o: (c+a, c+1.17-z*.42-o, z), lambda a, z, o: (c-1.17+z*.42+o, c+a, z))[s]; k = 18
        for i in range(k):
            t0, t1 = P*i/k, P*(i+1)/k; o = [f(.78*C(t), .2+.68*S(t), 0) for t in (t0, t1)]; q = [f(.7*C(t), .2+.6*S(t), 0) for t in (t0, t1)]; beam(m, *o, .026); beam(m, *q, .026); beam(m, o[0], q[1], .013); beam(m, o[1], q[0], .013)
    hw = lambda z: .045+.36*((4.6-z)/(4.6-1.9))**1.75; N = 17; Zs = [1.9+2.7*(1-(1-i/N)**1.12) for i in range(N+1)] # upper part in one piece
    for z0, z1 in zip(Zs, Zs[1:]):
        a, b = hw(z0), hw(z1); p = [(c+sx*a, c+sy*a, z0) for sx, sy in ((-1,-1),(1,-1),(1,1),(-1,1))]; q = [(c+sx*b, c+sy*b, z1) for sx, sy in ((-1,-1),(1,-1),(1,1),(-1,1))]; t = .018+.02*a/.4
        for i in range(4): j = (i+1) % 4; beam(m, p[i], q[i], t*1.35); beam(m, q[i], q[j], t*.7); beam(m, p[i], q[j], t*.62); beam(m, p[j], q[i], t*.62)
        a > .14 and [beam(m, (c+sx*a*.33, c-a, z0), (c+sx*b*.33, c-b, z1), t*.7) or beam(m, (c+a, c+sx*a*.33, z0), (c+b, c+sx*b*.33, z1), t*.7) for sx in (-1, 1)]
    box(m, c-.13, c-.13, 4.55, .26, .26, .05); box('glasd', c-.09, c-.09, 4.6, .18, .18, .08); box(m, c-.11, c-.11, 4.68, .22, .22, .02); ball(m, c, c, 4.7, .075, 1, 14, 7, half=True); beam(m, (c,c,4.75), (c,c,5.15), .025); ball('licht', c, c, 5.16, .02)
    for a, b in ((.35,.35),(2.65,.35),(2.65,2.65),(.35,2.65)): box('laub1', a, b, .012, 1.0, 1.0, .01); [blumen(a+.1+i*.45, b+.06, .35, .09, 22) for i in range(2)]
    for i in range(9): [baum(.2+i*.15, y, .8, 'slim') for y in (3.85,)]; baum(3.88-i*.15, 3.86, .8, 'oak')
    for i in range(7): baum(.14, .4+i*.17, .7, 'slim') if i % 2 else 0; baum(.15, 2.65+i*.17, .75, 'oak') if i % 2 else 0
    [leute(n, 16, .2, 1.6, 3.8, 2.4), leute(n, 14, 1.6, .15, 2.4, 1.4)]; stand(1.3, .5, 'rot') if 'stand' in globals() else tent(1.3, .6, 'rot'); neu.bus(3.2, .16, 0, 'hblau'); neu.bus(2.6, .16, 0, 'weiss')
def neuschwanstein():
    n = 4; grund(n); R.seed(12); cx, cy = 2.05, 2.15; Z = .95
    for r, z, x, y in ((1.62,0,0,0),(1.45,.12,.05,.05),(1.3,.2,-.3,.1),(1.25,.22,.35,-.05)): tube('fels', cx+x, cy+y, [(r*1.0,z-.1),(r*.93,z+.22),(r*.86,z+.42),(r*.8,Z-.16+z*.1),(r*.7,Z-.03+z*.1),(0,Z-.02+z*.1)], 13+int(r*4), u(0,.3), T+u(0,.3), .84)
    for _ in range(46): a = u(0,T); r = u(1.05,1.55); ball('fels', cx+r*C(a), cy+r*.84*S(a), max(0,(1.62-r)*1.5)+u(-.05,.05), u(.1,.24), u(.7,1.3), 7, 5, .28)
    s = 'schloss'; d = 'blauschiefer'
    def turm(x, y, r, h, z=Z-.1, k=2.6, zin=True): cyl(s, x, y, z, r, h, r, 20); zin and (cyl(s, x, y, z+h-.03, r, .05, r*1.25, 20), cyl(s, x, y, z+h+.02, r*1.25, .07, r*1.25, 20), [box('tief', x+r*1.25*C(a)-.008, y+r*1.25*S(a)-.008, z+h+.045, .016, .016, .03) for a in [T*i/12 for i in range(12)]]); spitz(d, x, y, z+h+(.09 if zin else 0), r*(1.2 if zin else 1.15), r*k, 20); beam('gold', (x,y,z+h+r*k+.05), (x,y,z+h+r*k+.16), .009); [box('tief', x+r*C(a)-.012, y+r*S(a)-.012, z+h*q, .024, .024, .055) for a in (-1.57,-.8,0) for q in (.35,.6,.82) if h*q > .3]
    def haus(x, y, w, dd, h, ax, nf, z=Z-.1, rh=.3):
        box(s, x, y, z, w, dd, h); roof(d, x, y, z+h, w, dd, rh, ax, .03, s, gut=False)
        for q, a0, l in ((L1(y), x, w), (R1(x+w), y, dd)):
            k = max(2, round(l/.17))
            for f in range(nf): [(arch('tief', lambda a, zz, q=q: pt(q, a, .005, zz), a0+l*(i+.5)/k+e, .034, z+.16+f*(h-.14)/nf, (h-.14)/nf*.58)) for i in range(k) for e in (-.022, .022)]
            wb('kante', q, a0, z+h-.03, l, .025, 0, .015)
    haus(1.0, 1.75, 1.2, .62, 1.05, 0, 4); haus(2.2, 1.95, .75, .36, .62, 0, 2, rh=.18); haus(1.95, 2.5, 1.0, .3, .5, 0, 2, rh=.16)
    turm(1.03, 1.77, .1, 1.25); turm(1.03, 2.35, .1, 1.3); turm(2.2, 1.76, .085, 1.2); turm(2.24, 2.42, .16, 1.75, k=2.9); turm(2.24+.13, 2.42-.13, .05, 1.95, k=3.4, zin=False); turm(1.6, 2.4, .08, 1.45); turm(2.95, 2.0, .09, .8); box(s, 2.75, 2.45, Z-.1, .24, .24, 1.0); box(s, 2.72, 2.42, Z+.88, .3, .3, .07); taper(d, 2.74, 2.44, Z+.95, .26, .26, .3, .05)
    box('klinker', 3.02, 1.75, Z-.3, .4, .5, .62); roof(d, 3.02, 1.75, Z+.32, .4, .5, .18, 1, .02, 'klinker', gut=False); arch('tief', lambda a, z: pt(R1(3.42), a, .006, z), 2.0, .17, Z-.28, .3); [warp(lambda y=y: (cyl('klinker', 3.42, y, Z-.35, .075, .78, .075, 16), spitz(d, 3.42, y, Z+.43, .095, .2, 16)), lambda *p: p) for y in (1.75, 2.25)]
    box(s, 1.0, 1.55, Z-.25, 2.0, .22, .27); [box(s, 1.0+i*.1, 1.55, Z+.02, .05, .03, .035) for i in range(20)]; W = [(3.46,2.0,Z-.27),(3.62,1.9,.58),(3.72,1.65,.48),(3.7,1.35,.37),(3.55,1.08,.27),(3.4,.85,.17),(3.38,.6,.08),(3.5,.35,.025)]
    for i, (a, b) in enumerate(zip(W, W[1:])): # the drive up to the gate, on a wall of stone
        q = lambda p, o: (Vector((p[0], p[1], 0))+Vector((-(b[1]-a[1]), b[0]-a[0], 0)).normalized()*o); v = [q(a,-.11), q(a,.11), q(b,.11), q(b,-.11)]; z = (a[2], a[2], b[2], b[2]); add('sand2', [(c.x,c.y,h+.004) for c, h in zip(v, z)], [[0,1,2,3]]); add('stein', [(c.x,c.y,0) for c in v]+[(c.x,c.y,h) for c, h in zip(v, z)], CF); cyl('stein', b[0], b[1], 0, .11, b[2]-.001, .11, 14); cyl('sand2', b[0], b[1], b[2], .11, .003, .11, 14)
    for _ in range(60):
        a = u(0,T); r = u(1.3,1.95); x, y = cx+r*C(a), cy+r*.95*S(a)
        if .12 < x < 3.88 and .12 < y < 3.88 and not (x > 3.1 and y < 2.4): baum(x, y, u(.7,1.15), 'pine', max(0, (1.55-r)*1.3))
    [baum(u(.15,3.4), u(.12,.4), u(.7,1), A('pine','oak','herbst'), .01) for _ in range(12)]; [baum(.15, u(.4,3.8), u(.8,1.1), 'pine', .01) for _ in range(8)]; [baum(u(.3,3.8), 3.85, u(.8,1.1), 'pine', .01) for _ in range(8)]; neu.bus(3.0, .2, 0, 'sonne'); leute(n, 8, 3.2, .3, 3.8, .7)
def kolosseum():
    n = 4; grund(n, 'pfl'); m = 'travert'; x, y, ry = 2.0, 2.05, .86; A0, A1 = math.radians(95), math.radians(318); K = 48
    def wall(R0, R1_, z0, h, a0, a1, lev, top=False):
        k = max(2, round((a1-a0)/T*K)); tube(m, x, y, [(R1_,z0),(R0,z0),(R0,z0+h),(R1_,z0+h),(R1_,z0)], k, a0, a1, ry); f = lambda r: (lambda a, z: (x+r*C(a), y+ry*r*S(a), z)); e = h/lev; st = (a1-a0)/k
        for l in range(lev):
            zz = z0+l*e
            for i in range(k):
                a = a0+(i+.5)*st; attic = top and l == lev-1
                if attic: i % 2 and arch('tief', f(R0+.006), a, st*.3, zz+e*.3, e*.4, 2)
                else: arch('tief', f(R0+.006), a, st*.62, zz+.03, e*.72)
                b = a0+i*st; p = f(R0+.012); beam(m, p(b, zz+.004), p(b, zz+e-.02), .03)
            tube(m, x, y, [(R0,zz+e-.045),(R0+.03,zz+e-.03),(R0+.03,zz+e),(R0,zz+e)], k, a0, a1, ry)
    wall(1.68, 1.52, .02, 1.24, A0, A1, 4, True); wall(1.45, 1.3, .02, .72, 0, T, 2)
    for i in range(6): a = A1+i*math.radians(3.2); h = 1.24-(i+1)*.18; tube(m, x, y, [(1.52,.02),(1.68,.02),(1.68,.02+h),(1.52,.02+h)], 1, a, a+math.radians(3.2), ry); add(m, [(x+r*C(q), y+ry*r*S(q), z) for q in (a+math.radians(3.2),) for r, z in ((1.52,.02),(1.68,.02),(1.68,.02+h),(1.52,.02+h))], [[0,1,2,3]])
    add(m, [(x+r*C(A0), y+ry*r*S(A0), z) for r, z in ((1.52,.02),(1.68,.02),(1.68,1.26),(1.52,1.26))], [[0,1,2,3]])
    for i in range(9): r = 1.3-i*.075; tube('stein' if i % 3 == 2 else m, x, y, [(r,.7-i*.066),(r-.075,.7-i*.066),(r-.075,.7-(i+1)*.066)], 48, 0, T, ry)
    [beam('stein', (x+1.29*C(a), y+ry*1.29*S(a), .71), (x+.65*C(a), y+ry*.65*S(a), .13), .03) for a in [T*i/16 for i in range(16)]]; tube('sand2', x, y, [(.63,.09),(0,.09)], 40, 0, T, ry); add('sand2', [(x+.62*C(a), y+ry*.62*S(a), .13) for a in [P*.75+P*i/14 for i in range(15)]], [list(range(15))])
    for i in range(7): t = -.42+i*.14; l = math.sqrt(max(0,.36-t*t)); beam(m, (x+t+.1, y-l*ry*.6, .12), (x+t+.1, y+l*ry*.8, .12), .035)
    leute(n, 40, .15, .1, 3.8, .45); [leute(n, 14, 3.6, .3, 3.9, 3.0)]; [baum(q, .16, .95, 'pine' if i % 3 == 0 else 'slim') for i, q in enumerate((.3,.62,3.0,3.75))]; [baum(3.84, q, .9, 'slim') for q in (.7,2.4,3.3,3.8)]; [baum(u(.15,.5), 3.4+i*.18, .9, 'oak') for i in range(3)]; [baum(.4+i*.4, 3.88, .85, 'oak') for i in range(8)]
    for i in range(4): cyl('marmor', .35+i*.13, .78-i*.12, .015, .03, u(.12,.34), .026, 12)
    neu.bus(2.2, .13, 0, 'weiss'); [lampe(.8+i*.75, .4) for i in range(4)]
def pisa():
    n = 2; grund(n); box('pfl', .06, .06, .006, 1.88, .4, .012); x, y = 1.25, .82; m = 'marmor'
    def turm():
        cyl(m, x, y, .0, .36, .05, .36, 36); cyl(m, x, y, .04, .3, .36, .3, 36)
        for i in range(15): a = T*i/15; q = lambda r, z, b=a: (x+r*C(b), y+r*S(b), z); beam(m, q(.31,.05), q(.31,.33), .034); arch('stein', lambda s, z: (x+.304*C(s), y+.304*S(s), z), a+T/30, .24, .07, .27)
        tube(m, x, y, [(.3,.37),(.345,.385),(.345,.415),(0,.415)], 36); z = .415
        for f in range(6):
            cyl(m, x, y, z, .235, .24, .235, 32); cyl(m, x, y, z, .325, .014, .325, 36)
            for i in range(26): a = T*i/26; p = lambda r, zz, b: (x+r*C(b), y+r*S(b), zz); beam(m, p(.305,z+.01,a), p(.305,z+.165,a), .019); [beam(m, p(.305,z+.165+.035*S(P*j/3),a+T/26*j/3), p(.305,z+.165+.035*S(P*(j+1)/3),a+T/26*(j+1)/3), .016) for j in range(3)]
            tube(m, x, y, [(.235,z+.198),(.32,z+.198),(.335,z+.22),(.335,z+.24),(0,z+.24)], 36); tube('tief', x, y, [(.238,z+.04),(.238,z+.13)], 30); z += .24
        cyl(m, x, y, z, .22, .22, .22, 28); [arch('tief', lambda s, zz: (x+.224*C(s), y+.224*S(s), zz), T*i/8, .34, z+.03, .15) for i in range(8)]; tube(m, x, y, [(.22,z+.2),(.25,z+.22),(.25,z+.25),(0,z+.25)], 28); [beam('eisen', (x+.24*C(T*i/18),y+.24*S(T*i/18),z+.25), (x+.24*C(T*i/18),y+.24*S(T*i/18),z+.31), .007) for i in range(18)]; fahne(x, y, 'rot', .28, z+.25)
    warp(turm, lambda X, Y, Z: (X+(Z)*.105, Y-Z*.012, Z-(X-x)*.09+.03)); box('marmor', .1, .75, .01, .5, 1.1, .5); roof('dachs', .1, .75, .51, .5, 1.1, .2, 1, .03, 'marmor'); [box('glasn', .1+i*.12+.04, .744, .06, .05, .01, .16) for i in range(4)]
    for f in range(3): [beam('marmor', (.12+i*.066, .73, .25+f*.09), (.12+i*.066, .73, .33+f*.09), .014) for i in range(8)]; box('marmor', .1, .71, .33+f*.09, .5, .05, .014)
    [wb('stein', R1(.6), .75, z, 1.1, .02, 0, .006) for z in (.12,.22,.32,.42)]; [arch('tief', lambda a, z: pt(R1(.6), a, .008, z), .9+i*.2, .07, .16, .2) for i in range(5)]
    leute(n, 14, .15, .1, 1.85, .4); mensch(1.0, .42, 'rot'); mensch(.86, .2, 'hblau'); [baum(*q) for q in ((1.8,1.8,.9,'slim'),(1.5,1.85,.85,'slim'),(1.2,1.82,.9,'slim'),(.85,1.85,.9,'slim'),(1.85,1.4,.8,'slim'))]; [busch(u(.75,1.85), u(1.25,1.65), .035, A(None,'pin','weiss')) for _ in range(9)]; weg(1.2, .4, 1.22, .46)
def sagrada():
    n = 3; grund(n, 'pfl'); m = 'sandhell'; R.seed(5)
    def spire(x, y, r, h, top='gold'):
        tube(m, x, y, [(r,.0),(r*.98,h*.45),(r*.84,h*.7),(r*.55,h*.88),(r*.22,h*.97),(.012,h)], 18)
        for k in range(int(h*.5/.075)):
            z = h*.42+k*.075; q = z/h; rr = r*(.985 if q < .45 else .98-(q-.45)*.56 if q < .7 else .84-(q-.7)*1.6 if q < .88 else 0)
            if rr > r*.4: [box('tief', x+(rr-.006)*C(a)-.008, y+(rr-.006)*S(a)-.008, z, .016, .016, .04) for a in [T*(i+k%2*.5)/9 for i in range(9)]]
        cyl(top, x, y, h-.05, .025, .05, .03, 8); ball('rot', x, y, h+.02, .02); ball('weiss', x, y, h+.05, .022); beam('gold', (x,y,h+.06), (x,y,h+.12), .01); beam('gold', (x-.025,y,h+.095), (x+.025,y,h+.095), .009)
    box(m, .55, 1.05, .01, 1.9, .62, .9); roof('dachs', .55, 1.05, .9, 1.9, .62, .2, 0, .02, m); box(m, 1.1, .75, .01, .72, 1.5, .95); roof('dachs', 1.1, .75, .95, .72, 1.5, .22, 1, .02, m); box(m, .5, .85, .01, 1.95, 1.05, .45)
    for q, a0, l, k, z in ((L1(.85),.5,.6,4,.08),(L1(.85),1.82,.6,4,.08),(R1(2.45),.85,1.05,6,.08),(R1(2.45),1.07,.58,4,.52),(L1(1.05),.56,.5,4,.52),(L1(1.05),1.86,.55,4,.52)): [(arch('glasn', lambda a, zz, q=q: pt(q, a, .006, zz), a0+l*(i+.5)/k, l/k*.55, z, .3), wb(m, q, a0+l*i/k-.012, z-.07, .024, .42, 0, .04), (lambda p: spitz(m, p[0], p[1], p[2], .02, .1, 6))(pt(q, a0+l*i/k, .02, z+.34))) for i in range(k)]
    F = L1(.72); box(m, 1.02, .72, .01, .88, .1, .72) # the front with three porches
    for a, w, h in ((1.18,.19,.36),(1.46,.25,.5),(1.74,.19,.36)): arch('tief', lambda b, z: pt(F, b, .02, z), a, w*.7, .03, h*.8); [beam(m, pt(F, a-w/2, .1, .02), pt(F, a, .1, h+.18), .035), beam(m, pt(F, a+w/2, .1, .02), pt(F, a, .1, h+.18), .035)]; [ball(m, *pt(F, a+u(-.4,.4)*w*(1-j/9), .07, .3*h+h*j/9), .022, 1, 7, 5) for j in range(9)]
    [spire(1.1+i*.24, .8, .095, 1.95+(.25 if i in (1,2) else 0)) for i in range(4)]; [spire(1.1+i*.24, 2.15, .09, 1.8) for i in range(4)]; [spire(2.45, 1.05+i*.21, .08, 1.65) for i in range(4)]
    for dx, dy in ((-.24,-.2),(.24,-.2),(-.24,.2),(.24,.2)): spire(1.46+dx, 1.38+dy, .105, 2.45, 'weiss')
    spire(1.46, 1.38, .2, 2.95, 'weiss'); beam('weiss', (1.46,1.38,2.95), (1.46,1.38,3.25), .05); beam('weiss', (1.36,1.38,3.12), (1.56,1.38,3.12), .045); spire(.72, 1.38, .13, 2.1, 'sonne')
    crane(2.62, 2.3, 2.5, 1.5); leute(n, 26, .15, .12, 2.85, .5); [baum(.25+i*.36, .16, .7, 'oak') for i in range(2)]; [baum(2.2+i*.3, .2, .75, 'oak') for i in range(3)]; [baum(.2, .6+i*.4, .85, 'oak') for i in range(6)]; [baum(.55+i*.4, 2.8, .9, 'oak') for i in range(6)]; [(blumen(.35+i*2.0, .55, .4, .12, 30)) for i in range(2)]; neu.bus(1.45, .16, 0, 'rot'); [lampe(.8+i*.45, .42) for i in range(4)]
def atomium():
    n = 3; grund(n); cx, cy = 1.5, 1.5; r = .27; e = .6; ax = Vector((0,0,1)); q = Vector((1,1,1)).rotation_difference(ax); spin = __import__('mathutils').Matrix.Rotation(.35, 3, 'Z'); z0 = e*math.sqrt(3)+r+.08
    V = {(a,b,c): spin @ (q @ Vector((a*e,b*e,c*e)))+Vector((cx,cy,z0)) for a in (-1,1) for b in (-1,1) for c in (-1,1)}; M_ = Vector((cx,cy,z0))
    for k, p in V.items():
        beam('alu', M_, p, .1)
        for i in range(3):
            if k[i] < 0: o = list(k); o[i] = 1; beam('alu', p, V[tuple(o)], .1)
    for p in [*V.values(), M_]: ball('chrom', *p, r, 1, 36, 20); [tube('alu', p[0], p[1], [((r+.003)*C(t-.015),p[2]+(r+.003)*S(t-.015)),((r+.003)*C(t+.015),p[2]+(r+.003)*S(t+.015))], 36) for t in (-.6,0,.6)]; [box('glasd', p[0]+(r+.001)*C(a)*.985-.018, p[1]+(r+.001)*S(a)*.985-.018, p[2]+.03, .036, .036, .035) for a in [T*i/14 for i in range(14)]]
    for k, p in V.items(): # three legs under the lower ring
        if sum(k) == -1: g = Vector((cx+(p.x-cx)*1.25, cy+(p.y-cy)*1.25, .02)); [beam('alu', p, g+Vector((s*.1,-s*.05,0)), .035) for s in (-1,1)]; cyl('kante', g.x, g.y, .01, .16, .05, .14, 18)
    cyl('platte', cx, cy, .012, 1.12, .016, 1.12, 48); cyl('glasd', cx, cy, .02, .42, .16, .42, 36); cyl('weiss', cx, cy, .18, .5, .03, .47, 36); leute(n, 30, .5, .3, 2.6, .75); [baum(.2+i*.33, 2.8, .95, A('oak','slim')) for i in range(8)]; [baum(.18, .4+i*.33, .85, A('oak','slim')) for i in range(7)]; [blumen(.35+i*.8, .1, .6, .13, 40) for i in range(3)]; [fahne(2.75, .5+i*.22, c, .5) for i, c in enumerate(('sonne','rot','hblau','weiss','mint'))]
def elphi():
    n = 3; box('kante', 0, 0, -.02, n, n, .03); box('wass', .02, .02, .008, n-.04, n-.04, .012); x, y, w, d = .42, .62, 2.1, 1.65; box('kante', x-.14, y-.16, .008, w+.3, d+.55, .06); Z = .06; H = .82; box('klinker', x, y, Z, w, d, H); F, G = L1(y), R1(x+w)
    for q, a0, l in ((F,x,w),(G,y,d)):
        k = round(l/.13)
        for f in range(6): [wb('tief', q, a0+l*(i+.5)/k-.02, Z+.09+f*.12, .04, .05, 0, .004) for i in range(k)]
    wb('tief', F, x+w*.42, Z+.01, .26, .16, 0, .006); box('glasd', x+.07, y+.07, Z+H, w-.14, d-.14, .11); box('weiss', x, y, Z+H, w, d, .015); zb = Z+H+.11; X = lambda a: x+w*a; Y = lambda b: y+d*b
    top = lambda a, b: zb+.62+.5*a**2.2*(1-b*.55)+.22*(1-a)**2-.14*abs(S(a*P*3.1+.3))*(1-.4*b)-.1*abs(S(b*P*2.2))+.1*b*(1-a); N = 28; g = [[(X(i/N), Y(j/N), top(i/N, j/N)) for i in range(N+1)] for j in range(N+1)]
    add('weiss', [p for r in g for p in r], [[j*(N+1)+i, j*(N+1)+i+1, (j+1)*(N+1)+i+1, (j+1)*(N+1)+i] for j in range(N) for i in range(N)]); [ball('alu', *g[j][i][:2], g[j][i][2]+.002, .016, .4, 8, 4) for j in range(2, N, 3) for i in range(2, N, 3)]
    box('weiss', x-.01, y-.01, zb-.012, w+.02, d+.02, .02)
    for line, face in (([g[0][i] for i in range(N+1)], 'l'), ([g[j][N] for j in range(N+1)], 'r')):
        for i, (p, q) in enumerate(zip(line, line[1:])):
            add('glasw' if (i*5) % 7 < 3 else 'glasn', [(p[0],p[1],zb), (q[0],q[1],zb), q, p], [[0,1,2,3]]); h = min(p[2], q[2])-zb; o = (0,-.012) if face == 'l' else (.012,0); beam('alu', (p[0]+o[0]*.4,p[1]+o[1]*.4,zb), (p[0]+o[0]*.4,p[1]+o[1]*.4,p[2]), .007); beam('weiss', (p[0]+o[0],p[1]+o[1],p[2]), (q[0]+o[0],q[1]+o[1],q[2]), .03)
            for f in range(int(h/.12)):
                z = zb+.03+f*.12; a = (p[0]*.8+q[0]*.2+o[0], p[1]*.8+q[1]*.2+o[1]); b = (p[0]*.2+q[0]*.8+o[0], p[1]*.2+q[1]*.8+o[1]); t = R.random()
                if t < .3: add('weiss', [(a[0],a[1],z),(b[0],b[1],z),(b[0],b[1],z+.02),(a[0],a[1],z+.02)], [[0,1,2,3]])
                elif t < .4: add('winlit', [(a[0],a[1],z),(b[0],b[1],z),(b[0],b[1],z+.08),(a[0],a[1],z+.08)], [[0,1,2,3]])
                beam('alu', (p[0]+o[0]*.3,p[1]+o[1]*.3,z-.03), (q[0]+o[0]*.3,q[1]+o[1]*.3,z-.03), .006)
    [mensch(u(x,x+w), y-.09, z=.07) for _ in range(14)]; [baum(x+.15+i*.35, y+d+.25, .7, 'slim', .07) for i in range(6)]
    for bx, by, c in ((.55,.26,'rot'),(1.75,.2,'hblau')): box(c, bx, by, .02, .5, .11, .05); add(c, [(bx+.5,by,.02),(bx+.62,by+.055,.05),(bx+.5,by+.11,.02),(bx+.5,by,.07),(bx+.62,by+.055,.08),(bx+.5,by+.11,.07)], [[0,1,4,3],[1,2,5,4],[3,4,5]]); box('weiss', bx+.08, by+.015, .07, .28, .08, .05); box('glas', bx+.1, by+.01, .085, .24, .09, .02)
    [(beam('holz', (2.72, .7+i*.35, .0), (2.72, .7+i*.35, .14), .025)) for i in range(5)]
def eye():
    n = 3; grund(n, 'pfl'); box('wass', .02, .02, .012, 2.96, .95, .012); box('kante', .02, .95, .005, 2.96, .05, .06); cx, cy, r = 1.5, .8, 1.22; cz = r+.2; m = 'weiss'; W = .07; K = 32; q = lambda a, rr, o: (cx+rr*C(a), cy+o, cz+rr*S(a))
    for o in (-W, W): ring3(m, cx, cy+o, cz, r, .016, n=64, k=8)
    ring3(m, cx, cy, cz, r-.12, .014, n=64, k=8)
    for i in range(K*2): a, b = T*i/K/2, T*(i+1)/K/2; [beam(m, q(a,r,o), q(b,r-.12,0), .009) or beam(m, q(b,r,o), q(a,r-.12,0), .009) for o in (-W,W)]; beam(m, q(a,r,-W), q(a,r,W), .01)
    [beam('alu', q(T*i/K,r-.12,0), q(T*i/K+.5*(1 if i%2 else -1),.05,.08*(1 if i%2 else -1)), .0065) for i in range(K)]; beam(m, (cx,cy-.11,cz), (cx,cy+.55,cz), .1); cyl(m, cx, cy, cz-.06, .001, .12, .001, 4)
    for i in range(K): p = q(T*i/K, r+.065, 0); ball('glasw', *p, .05, .8, 14, 8); ring3(m, p[0], p[1]-.0, p[2], .05, .007, n=16, k=5)
    for s in (-1, 1): beam(m, (cx+s*.62, 1.95, .02), (cx, cy+.5, cz+.02), .075); box('kante', cx+s*.62-.12, 1.85, .01, .24, .24, .07)
    [beam('alu', (cx+s*.12, 2.75, .02), (cx, cy+.52, cz), .012) for s in (-1,0,1)]; box('kante', cx-.25, 2.66, .01, .5, .18, .08); box(m, .75, .72, .06, 1.5, .4, .03); [beam(m, (.8+i*.35,.74,0), (.8+i*.35,.74,.07), .03) for i in range(5)]; box('glasw', .9, 1.02, .09, 1.2, .1, .1)
    leute(n, 34, .15, 1.15, 2.85, 1.8); [baum(.2+i*.3, 2.35+u(-.05,.05), .9, 'oak') for i in range(3)]; [baum(2.15+i*.3, 2.35+u(-.05,.05), .9, 'oak') for i in range(3)]; [baum(.2+i*.33, 2.82, .95, 'oak') for i in range(9)]; [lampe(.25+i*.5, 1.1) for i in range(6)]; stand(.4, 1.5, 'rot'); stand(2.3, 1.5, 'hblau'); [blumen(.3+i*1.75, 1.95, .5, .13, 30) for i in range(2)]
    for bx, c in ((.3,'rot'),(2.0,'weiss')): box(c, bx, .22, .02, .55, .14, .06); box('weiss', bx+.06, .24, .08, .4, .1, .06); box('glas', bx+.08, .235, .095, .36, .11, .025)
def fernsehturm():
    n = 2; grund(n, 'pfl'); x, y = 1.05, 1.05; m = 'weiss'; tube('conc', x, y, [(.2,.0),(.13,.35),(.1,.9),(.085,2.6)], 28); cyl('alu', x, y, 2.52, .1, .1, .2, 28); ball('chrom', x, y, 2.86, .31, 1, 40, 22)
    for z, r in ((2.84,.313),(2.94,.303)): tube('glasd', x, y, [(r,z-.025),(r*.995,z+.025)], 40); [box('alu', x+r*C(a)-.004, y+r*S(a)-.004, z-.025, .008, .008, .05) for a in [T*i/30 for i in range(30)]]
    [tube('alu', x, y, [(.312*C(t-.012),2.86+.312*S(t-.012)),(.312*C(t+.012),2.86+.312*S(t+.012))], 40) for t in (-1.1,-.75,-.4,.55,.85,1.15)]; cyl('conc', x, y, 3.14, .1, .12, .07, 20); [cyl('alu', x, y, 3.2+i*.06, .085, .012, .085, 20) for i in range(3)]
    for i in range(8): cyl('rot' if i % 2 == 0 else 'weiss', x, y, 3.3+i*.19, .05-.005*i, .19, .046-.005*i, 14)
    ball('licht', x, y, 4.84, .02)
    for i in range(12): # folded roofs round the foot
        a, b = T*i/12, T*(i+1)/12; mid = (a+b)/2; add(m, [(x+.2*C(a),y+.2*S(a),.36),(x+.2*C(b),y+.2*S(b),.36),(x+.72*C(mid),y+.72*S(mid),.36),(x+.52*C(a),y+.52*S(a),.12),(x+.52*C(b),y+.52*S(b),.12)], [[0,2,3],[0,1,2],[1,4,2]])
    cyl('glasd', x, y, .01, .5, .13, .5, 36); cyl('wass', .35, .35, .012, .2, .016, .2, 24); fountain(.35, .35, .17); leute(n, 24, .1, .1, 1.9, .5); [baum(.2+i*.28, 1.84, .85, 'oak') for i in range(6)]; [baum(.16, .75+i*.3, .8, 'slim') for i in range(4)]; [baum(1.84, .8+i*.35, .75, 'slim') for i in range(3)]; [bank(.8+i*.35, .2) for i in range(3)]; tram_ = neu.bus(1.4, .12, 0, 'sonne'); blumen(.62, .33, .5, .1, 26)
def torso():
    n = 2; grund(n, 'pfl'); x, y = 1.05, 1.02; w = .62; cyl('platte', x, y, .008, .72, .014, .72, 40); z = .06; cyl('glasd', x, y, .02, .3, .06, .3, 24)
    for k in range(9): # nine cubes, each turned a little further
        def part(z=z):
            a, b = x-w/2, y-w/2; box('folie', a, b, z, w, w, .33)
            for q, a0 in ((L1(b), a), (R1(a+w), b), (('l', b+w+.006), a), (('r', a-.006), b)):
                for f in range(5): [wb('glasd', q, a0+.03+i*(w-.05)/8, z+.02+f*.062, .055, .036, -.004, .004) for i in range(8)]
            box('alu', a+.03, b+.03, z+.33, w-.06, w-.06, .045)
        rot2(part, x, y, math.radians(-12+k*10.5)); z += .375
    sp = lambda k: (x+.47*C(math.radians(-57+k*10.5)), y+.47*S(math.radians(-57+k*10.5)), .06+k*.375) # white spine outside
    for k in range(9):
        a, b = sp(k), sp(k+1); beam('weiss', a, b, .05)
    box('klinkb', .1, 1.45, .01, .5, .4, .3); flachdach(.1, 1.45, .31, .5, .4, 'weiss', 'gras'); row(L1(1.45), .1, .5, .12, .1, 3, .08); leute(n, 16, .12, .1, 1.9, .45); [baum(.25+i*.36, .16, .7, 'slim') for i in range(5)]; [baum(.75+i*.3, 1.84, .85, 'oak') for i in range(4)]; [baum(1.86, .5+i*.35, .75, 'slim') for i in range(4)]; [rad(.3+i*.06, .5, .04, .024, .006, 1) for i in range(6)]; [bank(.6+i*.4, .3) for i in range(3)]; box('wass', .1, .7, .012, .22, .6, .012)
def arena():
    n = 4; grund(n); x, y, ry = 2.0, 2.0, .86; cyl('platte', x, y, .012, 1.86, .014, 1.86, 64); K = 48; pr = [(1.36,.04),(1.55,.16),(1.66,.34),(1.68,.54),(1.6,.74),(1.42,.9),(1.18,.97),(1.0,.95)]; J = len(pr)-1
    f = lambda i, j: (x+pr[j][0]*C(T*i/K), y+ry*pr[j][0]*S(T*i/K), pr[j][1])
    for j in range(J):
        for i in range(K): # cushions in diamond form
            if (i+j) % 2: continue
            c = f(i+1, j); L_ = [f(i, j) if 0 else None]
    for j in range(-1, J):
        for i in range(K):
            if (i+j) % 2: continue
            g = lambda a, b: f(a, max(0, min(J, b))); a, b, c, d = g(i, j), g(i+1, j+1), g(i, j+2), g(i-1, j+1)
            if j+2 > J+1: continue
            mid = tuple(sum(p[e] for p in (a,b,c,d))/4 for e in range(3)); s = 1.018; o = (x+(mid[0]-x)*s, y+(mid[1]-y)*s, mid[2]+.012); add('folie', [a,b,c,d,o], [[0,1,4],[1,2,4],[2,3,4],[3,0,4]]); beam('alu', a, b, .01); beam('alu', a, d, .01)
    tube('glasd', x, y, [(1.34,.01),(1.34,.08)], K, 0, T, ry); tube('dunkel', x, y, [(1.0,.95),(.98,.9),(1.3,.72)], K, 0, T, ry)
    for i in range(10): r = 1.28-i*.055; tube('rot' if i % 3 else 'weiss', x, y, [(r,.74-i*.062),(r-.055,.74-i*.062),(r-.055,.74-(i+1)*.062)], K, 0, T, ry)
    tube('gras', x, y, [(.75,.1),(0,.1)], K, 0, T, ry); [box('laub2', x-.5+i*.2, y-.36, .101, .1, .72, .003) for i in range(5)]; [box('weiss', *q, .106, *s, .002) for q, s in (((x-.5,y-.36),(1.0,.012)),((x-.5,y+.35),(1.0,.012)),((x-.5,y-.36),(.012,.72)),((x+.49,y-.36),(.012,.72)),((x-.006,y-.36),(.012,.72)))]; ring = [(x+.1*C(T*i/20), y+.1*S(T*i/20), .108) for i in range(21)]; [beam('weiss', p, q, .008) for p, q in zip(ring, ring[1:])]
    [ball('hblau' if i % 2 else 'rot', x+u(-.45,.45), y+u(-.3,.3), .118, .013, 1.3, 6, 4) for i in range(20)]; leute(n, 50, .2, .12, 3.8, .42); [baum(.18, .5+i*.42, .9, 'oak') for i in range(9)]; [baum(.5+i*.42, 3.86, .9, 'oak') for i in range(8)]; [fahne(.5+i*.3, .2, A('rot','weiss'), .4) for i in range(4)]; neu.bus(2.6, .14, 0, 'rot'); neu.bus(3.2, .14, 0, 'weiss'); [baum(3.85, .4+i*.5, .8, 'slim') for i in range(7)]
def stand(x, y, c): box('holz2', x, y, .02, .22, .12, .09); add(c, [(x-.02,y-.05,.2),(x+.24,y-.05,.2),(x+.24,y+.14,.25),(x-.02,y+.14,.25)], [[0,1,2,3]]); [beam('holz2', (x+a,y+b,.02), (x+a,y+b,.22), .01) for a in (0,.22) for b in (-.04,.12)]
def dom():
    n = 4; grund(n, 'pfl'); m = 'domstein'; d = 'blei'; R.seed(11); X = 1.72; Y = .78; W = .62 # middle of the front, the front, width of a tower
    def pin(x, y, z, r=.03, h=.2): box(m, x-r*.7, y-r*.7, z-.1, r*1.4, r*1.4, .1); spitz(m, x, y, z, r, h, 8) # a little pointed turret
    def lanz(q, a, w, z, h, o=.006): # pointed window with a light frame and a post
        f = lambda b, zz, o=o, q=q: pt(q, b, o, zz); k = h-w*.9; add('tief', [f(a-w/2,z), f(a+w/2,z), f(a+w/2,z+k), f(a+w*.3,z+k+w*.5), f(a,z+h), f(a-w*.3,z+k+w*.5), f(a-w/2,z+k)], [list(range(7))]); wb(m, q, a-.006, z, .012, h*.92, 0, .012)
        beam('sandst', f(a-w/2,z+k,.012), f(a,z+h+.02,.012), .01); beam('sandst', f(a+w/2,z+k,.012), f(a,z+h+.02,.012), .01)
    def gabel(q, a, w, z, h): add(m, [pt(q,a-w/2,.03,z), pt(q,a+w/2,.03,z), pt(q,a,.03,z+h)], [[0,1,2]]); beam('sandst', pt(q,a-w/2,.035,z), pt(q,a,.035,z+h), .014); beam('sandst', pt(q,a+w/2,.035,z), pt(q,a,.035,z+h), .014); spitz(m, *pt(q,a,.03,z+h-.02), .014, .09, 6)
    def turm(x):
        y = Y+W/2
        for z, h, w in ((.01,.62,W),(.63,.55,W*.95),(1.18,.5,W*.89)):
            box(m, x-w/2, y-w/2, z, w, w, h); box('sandst', x-w/2-.012, y-w/2-.012, z+h-.02, w+.024, w+.024, .022)
            for q, c in ((L1(y-w/2), x), (R1(x+w/2), y)):
                for a in (-.25, .25): lanz(q, c+a*w*.86, w*.25, z+.08, h*.74); gabel(q, c+a*w*.86, w*.36, z+h*.84, .17)
                for a in (-.5, 0, .5): wb(m, q, c+a*w-.028, z, .056, h, 0, .05); pin(*pt(q, c+a*w, .028, z+h), .03, .17)
        w = W*.89; z = 1.68; r = .225; cyl(m, x, y, z, r, .55, r*.97, 8)
        for i in range(8):
            a = T*i/8; b = a+T/16; q = lambda s, zz, k=1.0, b=b: (x+r*.93*k*C(b)-s*S(b), y+r*.93*k*S(b)+s*C(b), zz); add('tief', [q(-.045,z+.08,1.02), q(.045,z+.08,1.02), q(.045,z+.36,1.02), q(0,z+.46,1.02), q(-.045,z+.36,1.02)], [[0,1,2,3,4]])
            beam(m, (x+r*C(a),y+r*S(a),z), (x+r*C(a),y+r*S(a),z+.58), .03); spitz(m, x+r*1.02*C(a), y+r*1.02*S(a), z+.55, .028, .2, 6); add(m, [q(-.085,z+.5,1.05), q(.085,z+.5,1.05), q(0,z+.72,1.05)], [[0,1,2]])
        for a in (-1, 1):
            for b in (-1, 1): box(m, x+a*w*.43-.045, y+b*w*.43-.045, z, .09, .09, .3); spitz(m, x+a*w*.43, y+b*w*.43, z+.3, .068, .42, 8); beam(m, (x+a*w*.43,y+b*w*.43,z+.32), (x+a*r*.6,y+b*r*.6,z+.5), .022)
        z = 2.23; h = 1.22; cyl('tief', x, y, z, r*.8, h*.93, .012, 8) # the open helm: a dark core behind ribs of stone
        for i in range(8):
            a = T*i/8; c = T*(i+1)/8; f = lambda a, k: (x+r*.95*(1-k)*C(a), y+r*.95*(1-k)*S(a), z+h*k); beam(m, f(a,0), f(a,.985), .034)
            for k in range(9): s = k/9.5; beam(m, f(a,s), f(c,s), .024); ball(m, *f(a,s+.05), .021, 1, 6, 4); s < .7 and beam(m, tuple((u_+v_)/2 for u_, v_ in zip(f(a,s),f(c,s))), tuple((u_+v_)/2 for u_, v_ in zip(f(a,s+.1),f(c,s+.1))), .016)
        cyl(m, x, y, z+h-.03, .018, .12, .012, 8); ball(m, x, y, z+h+.05, .045, .55, 10, 6); ball(m, x, y, z+h+.1, .03, .6, 10, 6)
    dx = .37; turm(X-dx); turm(X+dx)
    F = L1(Y+.05); box(m, X-.13, Y+.05, .01, .26, .5, 1.3); roof(d, X-.13, Y+.06, 1.3, .26, .5, .2, 1, .0, m, gut=False); lanz(F, X, .16, .62, .55); gabel(F, X, .25, 1.3, .24); lanz(F, X, .14, .03, .32, .03); gabel(F, X, .24, .33, .28)
    for a in (-dx, dx): lanz(L1(Y), X+a, .12, .03, .26, .055); gabel(L1(Y-.03), X+a, .2, .28, .2)
    y0, y1 = Y+W, 3.28; b = .27; s = .56; H = 1.02; h = .46 # nave and aisles
    box(m, X-b, y0-.1, .01, b*2, y1-y0+.1, H); roof(d, X-b, y0-.12, H+.01, b*2, y1-y0+.12, .4, 1, .025, m, gut=False); box(m, X-s, y0, .01, s*2, y1-y0, h); add(d, [(X+s+.01,y0,h),(X+s+.01,y1,h),(X+b,y1,h+.12),(X+b,y0,h+.12)], [[0,1,2,3]])
    def strebe(x, y, sx=1, sy=0): # flying buttress with its pillar
        box(m, x+sx*(s+.03)-.03, y+sy*(s+.03)-.03, .01, .06, .06, .78); pin(x+sx*(s+.03), y+sy*(s+.03), .8, .04, .24); beam(m, (x+sx*(s+.03),y+sy*(s+.03),.72), (x+sx*b,y+sy*b,.93), .028); beam(m, (x+sx*(s+.03),y+sy*(s+.03),.56), (x+sx*b,y+sy*b,.76), .024)
    Q = (2.02, 2.58); k = 9; step = (y1-y0)/k
    for i in range(k):
        y = y0+step*(i+.5)
        if not Q[0]-.08 < y < Q[1]+.08: lanz(R1(X+s), y, .11, .1, .3); lanz(R1(X+b), y, .11, .6, .36); gabel(R1(X+b), y, .15, H-.01, .13)
        if not Q[0]-.1 < y-step/2 < Q[1]+.1: strebe(X, y-step/2); pin(X+b, y-step/2, H+.05, .022, .13)
    l = .88; box(m, X-l, Q[0], .01, l*2, Q[1]-Q[0], H); roof(d, X-l, Q[0], H+.01, l*2, Q[1]-Q[0], .4, 0, .02, m, gut=False); c = sum(Q)/2; E_ = R1(X+l) # the arm across
    lanz(E_, c, .24, .5, .5); gabel(E_, c, .52, H-.02, .5); [(lanz(E_, c+a, .1, .04, .3), gabel(E_, c+a, .15, .34, .16)) for a in (-.16,0,.16)]; [(wb(m, E_, c+a-.035, 0, .07, H+.05, 0, .05), pin(X+l+.025, c+a, H+.14, .045, .36)) for a in (-.27,.27)]
    [(lanz(L1(Q[0]), X+a, .11, .56, .36), lanz(L1(Q[0]), X+a, .1, .1, .26), gabel(L1(Q[0]), X+a, .15, H-.01, .13)) for a in (.42,.6,.77)]; [pin(X+a, Q[0]-.01, H+.05, .022, .13) for a in (.34,.51,.69)]
    cyl(d, X, c, H+.3, .075, .42, .07, 8); [spitz(d, X+.08*C(T*i/8), c+.08*S(T*i/8), H+.68, .016, .12, 5) for i in range(8)]; spitz(d, X, c, H+.72, .075, .62, 8); ball('gold', X, c, H+1.36, .022); [beam('gold', (X,c,H+1.36), (X+.05*C(T*i/5),c+.02*S(T*i/5),H+1.36+.05*S(T*i/5)), .008) for i in range(5)]
    tube(m, X, y1, [(s,0),(s,h),(b,h+.1)], 12, 0, P); tube(m, X, y1, [(b,0),(b,H)], 12, 0, P); tube(d, X, y1, [(b+.02,H),(0,H+.38)], 12, 0, P); [strebe(X, y1, C(a), S(a)) for a in (.25,.75,1.25,1.9,2.5)] # the choir
    [box('platte', .35+i*.03, .44+i*.03, .012+i*.012, 3.0-i*.06, 3.4-i*.06, .012) for i in range(2)]; leute(n, 46, .2, .1, 3.8, .62); leute(n, 14, 2.9, .7, 3.8, 3.5)
    [baum(3.72, .55+i*.44, .95, A('oak','herbst')) for i in range(8)]; [baum(.22, .6+i*.45, .95, 'oak') for i in range(8)]; [baum(.5+i*.46, 3.84, .95, 'oak') for i in range(7)]; [lampe(.5+i*.6, .3) for i in range(6)]; neu.bus(.7, .14, 0, 'rot'); stand(3.0, .3, 'rot'); stand(3.3, .42, 'weiss'); [fahne(2.75+i*.1, .18, A('rot','weiss'), .4) for i in range(2)]
# --- places for the real cities: an agency's villa, a church, a palace and a castle on its rock, b275 to b278 ---
def walm(m, x, y, z, w, d, h, o=.05, k=.3): # hipped roof, k is how far the ridge stays from the short sides
    a = (x-o, y-o, x+w+o, y+d+o); r = [(x+w*k,y+d/2), (x+w*(1-k),y+d/2)] if w >= d else [(x+w/2,y+d*k), (x+w/2,y+d*(1-k))]
    v = [(a[0],a[1],z),(a[2],a[1],z),(a[2],a[3],z),(a[0],a[3],z),(*r[0],z+h),(*r[1],z+h)]; add(m, v, [[0,1,5,4],[1,2,5],[2,3,4,5],[3,0,4],[3,2,1,0]] if w >= d else [[0,1,4],[1,2,5,4],[2,3,5],[3,0,4,5],[3,2,1,0]])
    beam(m, v[4], v[5], .03); [beam(m, v[i], v[4 if (i in (0,3) if w >= d else i < 2) else 5], .022) for i in range(4)]
def kette(a, b, z, n=9, c=None): # a string of lights between two points
    f = lambda t: (a[0]+(b[0]-a[0])*t, a[1]+(b[1]-a[1])*t, z-.07*4*t*(1-t))
    for i in range(n): beam('eisen', f(i/n), f((i+1)/n), .004); ball('licht', *f((i+.5)/n), .012, 1, 6, 4)
def gabel():
    n = 2; grund(n); R.seed(5); x, y, w, d, h = .62, .78, 1.12, .82, .58; m = 'rosa' # the pink villa with its round bay and the terrace to the garden
    box('sandst', x-.012, y-.012, .01, w+.024, d+.024, .07); box(m, x, y, .08, w, d, h-.08); F, E = L1(y), R1(x+w); box('sandst', x-.016, y-.016, .345, w+.032, d+.032, .022); box('weiss', x-.03, y-.03, h-.03, w+.06, d+.06, .035)
    walm('schieferd', x, y, h, w, d, .36, .075, .3); g = .34; box(m, x+.3, y-.012, h, g, .36, .2); box('weiss', x+.285, y-.025, h+.19, g+.03, .38, .025); walm('schieferd', x+.3, y-.012, h+.21, g, .36, .1, .025, .3) # the gable above the door
    for a in (.37, .51): window(L1(y-.012), x+a-.04, h+.045, .075, .11, bars=1, cross=1)
    for a in (.1, .34, .53): window(F, x+a, .415, .09, .13, bars=1, cross=1, shut='lade' if a < .2 else None)
    window(F, x+.8, .415, .09, .13, bars=1, cross=1, shut='lade'); window(F, x+.08, .125, .1, .17, bars=2, cross=1); door(F, x+.35, .085, .1, .22, 'weiss', 0, None, True); window(F, x+.55, .125, .1, .17, bars=2, cross=1)
    for a in (.1, .36, .62): window(E, y+a, .415, .09, .13, bars=1, cross=1, shut='lade'); window(E, y+a, .125, .1, .17, bars=2, cross=1, shut='lade')
    bx, r = x+w-.2, .2; tube(m, bx, y, [(r,.01),(r,.36)], 20, P, T); tube('sandst', bx, y, [(r+.012,.01),(r+.012,.08)], 20, P, T); tube('weiss', bx, y, [(r+.02,.34),(r+.02,.365),(0,.372)], 20, P, T); tube('sandst', bx, y, [(r+.014,.365),(r+.014,.385),(r-.01,.385)], 20, P, T) # round bay
    for i in range(5):
        a = P+P*(i+.5)/5; q = lambda s, z, k=1.0, a=a: (bx+(r+.004)*k*C(a)-s*S(a), y+(r+.004)*k*S(a)+s*C(a), z); add('weiss', [q(-.05,.115), q(.05,.115), q(.05,.305), q(-.05,.305)], [[0,1,2,3]])
        for s in (-.023, .023): [add('glas', [q(s-.019,z0,1.02), q(s+.019,z0,1.02), q(s+.019,z1,1.02), q(s-.019,z1,1.02)], [[0,1,2,3]]) for z0, z1 in ((.125,.18),(.187,.24),(.25,.296))]
    box('platte', x-.06, y-.36, .012, .78, .36, .07); [box('platte', x+.3, y-.36-.04*(i+1), .012, .22, .045, .055-.018*i) for i in range(3)] # terrace
    for a, b in ((-.06,.3),(.52,.72)):
        for q in (a, b): box('sandst', x+q-.022, y-.382, .01, .044, .044, .19); box('sandst', x+q-.03, y-.39, .195, .06, .06, .014)
        k = max(1, round((b-a-.05)/.085)); s = (b-a-.05)/k; beam('weiss', (x+a+.02,y-.36,.17), (x+b-.02,y-.36,.17), .012); beam('weiss', (x+a+.02,y-.36,.095), (x+b-.02,y-.36,.095), .01)
        for i in range(k): u0 = x+a+.025+i*s; beam('weiss', (u0,y-.36,.095), (u0+s,y-.36,.17), .008); beam('weiss', (u0,y-.36,.17), (u0+s,y-.36,.095), .008)
    schirm(x+.12, y-.2, 'sandst', .08, .13); tisch(x+.12, y-.2, .085); box('holz2', x+.5, y-.24, .115, .17, .07, .01); [mensch(x+.54+i*.045, y-.27, None, .085) for i in range(3)]; busch(x-.02, y-.06, .04, 'pin', .08)
    # the garden: a magnolia, a long table, strings of lights and the sign of the agency
    beam('stamm', (.3,.42,.01), (.31,.44,.16), .03); [ball(A('pin','magno','magno'), .3+u(-.13,.13), .43+u(-.13,.13), .2+u(0,.17), .034, .9, 7, 5) for _ in range(46)]; cards('laub2', .3, .43, .27, .13, 26, .018); [ball('magno', u(.12,.5), u(.24,.62), .024, .008, .5, 5, 3) for _ in range(26)]
    box('holz2', .78, .2, .065, .4, .09, .01); [box('weiss', .79, .2, .075, .38, .09, .004)]; [(beam('holz', (.8+i*.18,.245,.02), (.8+i*.18,.245,.066), .012)) for i in range(3)]; [(mensch(.8+i*.075, .175, None), mensch(.83+i*.075, .32, None)) for i in range(5)]
    for a, b in (((.62,.12),(1.34,.14)), ((1.34,.14),(1.36,.46)), ((.62,.12),(.56,.48))): beam('eisen', (*a,.02), (*a,.3), .008); beam('eisen', (*b,.02), (*b,.3), .008); kette(a, b, .3)
    S0 = (1.5, .14); [box(c, S0[0]+i*.068, S0[1], .06, .0685, .02, .17) for i, c in enumerate(('mrot','mpink','mmag','mvio','mblau'))]; [box('eisen', S0[0]+e, S0[1]+.004, .01, .014, .012, .06) for e in (.03, .296)] # the letters d b w on the five colours
    f = lambda a, z, w_, h_: box('weiss', S0[0]+a, S0[1]-.008, .06+z, w_, .01, h_); t = .016
    f(.035,.035,.06,t); f(.035,.08,.06,t); f(.035,.035,t,.06); f(.08,.035,t,.11); f(.122,.035,.06,t); f(.122,.08,.06,t); f(.166,.035,t,.06); f(.122,.035,t,.11); f(.21,.035,.1,t); f(.21,.035,t,.06); f(.252,.035,t,.06); f(.294,.035,t,.06)
    hecke(1.95, .1, 1.95, 1.9); hecke(.08, 1.94, 1.9, 1.94); weg(.0, 1.02, .6, 1.14); hecke(.08, .72, .08, 1.86)
    [baum(*q) for q in ((.3,1.2,1.2,'pine'),(.28,1.62,1.3,'oak'),(.72,1.8,1.15,'pine'),(1.2,1.8,1.2,'oak'),(1.66,1.8,1.1,'oak'),(1.84,1.25,.8,'slim'))]; blumen(1.45, .36, .3, .12); busch(1.84, .5, .05, 'pin'); busch(1.84, .7, .045, 'weiss')
def kirche():
    n = 2; grund(n, 'pfl'); R.seed(8); m = 'sandst'; d = 'dachr'; X, Y = .98, .42; w = .4 # one tall tower in front, a high nave behind
    def fen(q, a, w_, z, h): f = lambda b, zz: pt(q, b, .006, zz); k = h-w_*.8; add('tief', [f(a-w_/2,z), f(a+w_/2,z), f(a+w_/2,z+k), f(a,z+h), f(a-w_/2,z+k)], [[0,1,2,3,4]]); wb(m, q, a-.005, z, .01, h*.9, 0, .012); beam('weiss', f(a-w_/2,z+k), f(a,z+h+.01), .01); beam('weiss', f(a+w_/2,z+k), f(a,z+h+.01), .01)
    for z, h, s in ((.01,.5,w),(.51,.42,w*.94),(.93,.36,w*.88)):
        box(m, X-s/2, Y-s/2, z, s, s, h); box('weiss', X-s/2-.014, Y-s/2-.014, z+h-.02, s+.028, s+.028, .022)
        for q, c in ((L1(Y-s/2), X), (R1(X+s/2), Y)): [fen(q, c+a*s, s*.24, z+.12, h*.66) for a in ((0,) if z < .1 else (-.22,.22))]; [wb(m, q, c+a*s-.022, z, .044, h-.02, 0, .03) for a in (-.48,.48)]
    door(L1(Y-w/2), X-.05, .02, .1, .17, 'tuer1', 2, None, False); z = 1.29; s = w*.88
    for a in (-1, 1): [spitz(m, X+a*s*.44, Y+b*s*.44, z, .035, .2, 8) for b in (-1, 1)]
    cyl(m, X, Y, z, .15, .2, .145, 8); [add('tief', [(X+.143*C(a)-e*S(a), Y+.143*S(a)+e*C(a), zz) for e, zz in ((-.025,z+.03),(.025,z+.03),(.025,z+.14),(0,z+.17),(-.025,z+.14))], [[0,1,2,3,4]]) for a in [T*(i+.5)/8 for i in range(8)]]
    cyl('weiss', X, Y, z+.2, .165, .02, .165, 8); cyl('patina', X, Y, z+.22, .15, .66, .006, 8); ball('gold', X, Y, z+.9, .02); beam('gold', (X,Y,z+.9), (X,Y,z+1.0), .008); beam('gold', (X-.025,Y,z+.965), (X+.025,Y,z+.965), .008)
    b, y0, y1, H = .3, Y+w/2, 1.62, .56; box(m, X-b, y0, .01, b*2, y1-y0, H); roof(d, X-b, y0, H+.01, b*2, y1-y0, .46, 1, .04, m, gut=False); k = 5
    for i in range(k): a = y0+(y1-y0)*(i+.5)/k; fen(R1(X+b), a, .1, .14, .36)
    for i in range(k+1): a = y0+.02+(y1-y0-.04)*i/k; box(m, X+b, a-.025, .01, .07, .05, .44); spitz(m, X+b+.04, a, .45, .03, .1, 6)
    tube(m, X, y1, [(b*.9,0),(b*.9,H)], 10, 0, P); tube(d, X, y1, [(b,H),(0,H+.4)], 10, 0, P); [dormer(R1(X+b-.05), y0+.15+i*.36, H+.1, .1, .07, .12, m, d) for i in range(3)]
    leute(n, 26, .12, .08, 1.88, .22); leute(n, 8, 1.5, .4, 1.85, 1.7); [baum(*q) for q in ((1.78,.5,.9,'oak'),(1.8,.95,.95,'herbst'),(1.8,1.4,.9,'oak'),(.2,.5,.95,'oak'),(.2,1.0,1,'oak'),(.22,1.5,1,'oak'),(.6,1.85,.9,'oak'),(1.4,1.85,.9,'oak'))]; [lampe(.4+i*.4, .1) for i in range(4)]; blumen(.35, .3, .26, .1); tisch(1.5, .3); tisch(1.66, .34)
def schloss():
    n = 3; grund(n); R.seed(3); m = 'korn'; d = 'schieferd' # a yellow palace with two wings around a court and a garden in front
    def trakt(x, y, w, d_, h, qs):
        box('sandst', x-.012, y-.012, .01, w+.024, d_+.024, .07); box(m, x, y, .08, w, d_, h-.08); box('weiss', x-.02, y-.02, h-.02, w+.04, d_+.04, .03); box('weiss', x-.008, y-.008, h*.53, w+.016, d_+.016, .014); walm(d, x, y, h+.01, w, d_, .24, .03, .5*min(w,d_)/max(w,d_))
        for q in qs:
            F, a, l = (L1(y), x, w) if q == 'l' else (R1(x+w), y, d_); k = round(l/.155)
            for i in range(k): c = a+l*(i+.5)/k; window(F, c-.035, .14, .07, .15, sill=None); window(F, c-.035, h*.6, .07, .12, sill=None)
            [wb('weiss', F, a+l*i/k-.008, .08, .016, h-.1, 0, .012) for i in range(k+1) if i % 2 == 0]
    trakt(.3, 1.9, 2.4, .5, .56, 'l'); trakt(.3, 1.0, .46, .9, .5, 'lr'); trakt(2.24, 1.0, .46, .9, .5, 'lr')
    x, y, w = 1.22, 1.78, .56; box(m, x, y, .01, w, .66, .76); box('weiss', x-.02, y-.02, .74, w+.04, .7, .03); F = L1(y); [window(F, x+.05+i*.17, .46, .1, .19, sill=None) for i in range(3)]; [cyl('weiss', x+.03+i*.166, y-.05, .1, .018, .32, .016, 10) for i in range(4)]; box('weiss', x-.01, y-.08, .42, w+.02, .1, .025); door(F, x+w/2-.05, .1, .1, .22, 'tuer1', 3)
    add('weiss', [(x,y-.005,.77),(x+w,y-.005,.77),(x+w/2,y-.005,.93)], [[0,1,2]]); walm(d, x, y, .77, w, .66, .3, .02, .3); c = (x+w/2, y+.33); cyl('weiss', *c, 1.0, .1, .14, .1, 8); tube('patina', *c, [(.12,1.14),(.115,1.2),(.07,1.26),(.02,1.29),(.02,1.36),(0,1.42)], 14); ball('gold', *c, 1.44, .018)
    box('sandhell', .82, .98, .018, 1.36, .84, .012); cyl('sandst', 1.5, 1.35, .02, .17, .05, .17, 20); cyl('wass', 1.5, 1.35, .055, .15, .02, .15, 20); cyl('sandst', 1.5, 1.35, .05, .03, .12, .05, 10); ball('weiss', 1.5, 1.35, .2, .03)
    box('sandhell', 1.4, .05, .018, .2, .95, .012); box('sandhell', .2, .5, .018, 2.6, .12, .012)
    for x0 in (.25, 1.68):
        for y0 in (.1, .68): hecke(x0, y0, x0+1.05, y0, .035, .025); hecke(x0, y0+.3, x0+1.05, y0+.3, .035, .025); blumen(x0+.1, y0+.08, .34, .14, 26); blumen(x0+.6, y0+.08, .34, .14, 26); [(spitz('laub3', x0+q, y0+.15, .02, .04, .16, 9), cards('laub1', x0+q, y0+.15, .09, .035, 26, .012)) for q in (.03,.52,1.02)]
    leute(n, 22, .9, .55, 2.1, 1.7); rahmen(n, .36, .9); [baum(2.88, .8+i*.4, .85, 'oak') for i in range(5)]; [lampe(.9+i*.4, .62) for i in range(4)]
def burg():
    n = 3; grund(n); R.seed(14); m = 'bruch'; f = 'fels' # walls and a keep on a rock
    for z, r, s in ((.0,1.24,.24),(.2,1.1,.22),(.38,.98,.16)): tube(f if z else 'laub3', 1.5, 1.55, [(r,z),(r*.9,z+s),(0,z+s+.01)], 15)
    for _ in range(150): a = u(0, T); q = u(.98, 1.27); busch(1.5+q*C(a), 1.55+q*S(a), u(.03,.06), None, .02+max(0, 1.24-q)*.9)
    for _ in range(16): a = u(0, T); q = u(1.1, 1.3); baum(min(2.88, max(.12, 1.5+q*C(a))), min(2.88, max(.12, 1.55+q*S(a))), u(.7,.95), A('oak','oak','pine','herbst'), .05)
    Z = .53; k = 9; ring = [(1.5+.84*C(T*i/k+.2), 1.55+.84*S(T*i/k+.2)) for i in range(k)]
    for i in range(k): # wall with battlements
        a, b = ring[i], ring[(i+1)%k]; L = math.hypot(b[0]-a[0], b[1]-a[1]); g = ((b[0]-a[0])/L, (b[1]-a[1])/L); o = (-g[1]*.03, g[0]*.03)
        def quad(s0, s1, z0, z1): add(m, [(a[0]+g[0]*s+e*o[0], a[1]+g[1]*s+e*o[1], z) for z in (z0, z1) for s, e in ((s0,-1),(s1,-1),(s1,1),(s0,1))], CF)
        quad(0, L, Z-.12, Z+.2); [quad(j*L/7+.01, j*L/7+L/14+.01, Z+.2, Z+.25) for j in range(7)]
    for i in (0, 2, 4, 6, 7): x, y = ring[i]; cyl(m, x, y, Z-.14, .1, .48, .095, 14); cyl('sandst', x, y, Z+.33, .11, .025, .11, 14); cyl('dachr', x, y, Z+.355, .125, .24, .004, 14); [box('tief', x+.097*C(a)-.008, y+.097*S(a)-.008, Z+.16, .016, .016, .07) for a in (-P/2, -P/4, 0)]
    x, y = 1.42, 1.78; box(m, x-.16, y-.16, Z, .32, .32, 1.02); box('sandst', x-.18, y-.18, Z+1.0, .36, .36, .03); [box(m, x-.18+(i%4)*.1, y-.18 if i < 4 else y+.14, Z+1.03, .06, .04, .06) for i in range(8)]; [box(m, x+.14 if i < 4 else x-.18, y-.18+(i%4)*.1, Z+1.03, .04, .06, .06) for i in range(8)] # the keep
    for z in (.3, .58, .82): [wb('tief', q, c-.014, Z+z, .028, .09, 0, .004) for q, c in ((L1(y-.16), x), (R1(x+.16), y))]
    beam('alu', (x,y,Z+1.0), (x,y,Z+1.44), .01); add('rot', [(x,y,Z+1.43),(x+.16,y-.03,Z+1.4),(x+.16,y-.03,Z+1.32),(x,y,Z+1.33)], [[3,2,1,0]])
    box(m, 1.68, 1.36, Z, .36, .62, .4); roof('dachr', 1.68, 1.36, Z+.4, .36, .62, .26, 1, .03, m, gut=False); [window(R1(2.04), 1.42+i*.18, Z+.2, .06, .1, sill=None, shut='rot') for i in range(3)]; window(L1(1.36), 1.82, Z+.2, .07, .1, sill=None)
    box(m, 1.0, 1.3, Z, .3, .26, .2); roof('dachr', 1.0, 1.3, Z+.2, .3, .26, .15, 0, .03, 'fachw' if 'fachw' in kit.M else 'putz', gut=False); box(m, 1.36, .66, Z-.3, .26, .18, .62); add('tief', [(1.43,.655,Z-.28),(1.55,.655,Z-.28),(1.55,.655,Z-.1),(1.49,.655,Z-.03),(1.43,.655,Z-.1)], [[0,1,2,3,4]]); walm('dachr', 1.36, .66, Z+.32, .26, .18, .16, .02, .3) # the gate
    [box('platte', 1.42-.0*i, .62-.055*i, .01, .14, .06, max(.02, Z-.3-.035*i)) for i in range(8)]; leute(n, 12, 1.1, .1, 1.9, .2)
J = [('windmuehle',2,windmuehle),('brandenburg',3,brandenburg),('bigben',2,bigben),('eiffel',4,eiffel),('neuschwanstein',4,neuschwanstein),('kolosseum',4,kolosseum),('pisa',2,pisa),('sagrada',3,sagrada),('atomium',3,atomium),('elphi',3,elphi),('eye',3,eye),('fernsehturm',2,fernsehturm),('torso',2,torso),('arena',4,arena),('dom',4,dom),('gabel',2,gabel),('kirche',2,kirche),('schloss',3,schloss),('burg',3,burg)]
old = tuerme.tower_materials; tuerme.tower_materials = lambda: (old(), mats())
import licht
GLOW = dict(windmuehle='korn dachs weiss', brandenburg='sandhell patina dachs', bigben='sandhell sandst gold dachs', eiffel='eiffel gold', neuschwanstein='schloss blauschiefer klinker gold', kolosseum='travert marmor tief', pisa='marmor', sagrada='sandhell sandst dachs weiss gold rot',
    atomium='chrom alu weiss', elphi='klinker weiss', eye='weiss alu', fernsehturm='conc chrom weiss rot', torso='weiss', arena='folie rot', dom='domstein blei sandst', gabel='rosa sandst weiss', kirche='sandst patina weiss gold', schloss='korn weiss patina gold', burg='bruch fels dachr') # what the floodlights reach
def lit(n, f):
    def g(): licht.FLOOD = set(GLOW[n].split()); f()
    return g
J = [(n, s, lit(n, f)) for n, s, f in J]
if __name__ == '__main__': main(lambda: J)
