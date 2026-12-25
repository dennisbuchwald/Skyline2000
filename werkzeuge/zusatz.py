"""Pictures that both graphic sets share: blender -b --python zusatz.py -- OUT NAMES|all [SAMPLES] [SHARD SHARDS]
Bridges, tunnels, vehicles, extensions of the services, houses for the styles of a quarter, tourism and parties."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from neu import *
import neu, wege
ax_ = lambda X: (lambda m, x, y, z, w, d, h: box(m, *((x, y, z, w, d, h) if X else (y, x, z, d, w, h))))
def turn(): # half a turn around the middle of the cell
    for m, (v, f) in list(B.items()): B[m] = ([(1-x, 1-y, z) for x, y, z in v], f)
# --- bridges and tunnels --------------------------------------------------
def pylon(X, front):
    b = ax_(X); lo, hi = (.0, .06) if X else (.94, 1.0); y = lo if front else (.94 if X else .0); H = 1.75; m = 'bruecke'
    b('stein', .36, y-.06, -.34, .28, .18, .37); b('kante', .34, y-.075, .02, .32, .21, .03)
    for q in (.4,.53): b(m, q, y, .04, .07, .06, H)
    for i in range(8): b(m, .46, y+.012, .1+i*.21, .08, .036, .03); p = ((.44, y+.03, .1+i*.21), (.56, y+.03, .31+i*.21)); beam(m, *[(q if X else (q[1], q[0], q[2])) for q in p], .018)
    b(m, .385, y-.012, H+.03, .23, .084, .05); ball('licht', *((.5, y+.03) if X else (y+.03, .5)), H+.1, .02, 1, 10, 7)
    if front:
        for z in (.62, 1.18, H-.03): b(m, .43, .0, z, .14, 1, .075); b('bruecke2', .425, .0, z+.075, .15, 1, .012)
        for z in (.7, 1.26): 
            for s in (0, 1): p = ((.5, .05 if s else .95, z), (.5, .5, z+.4)); beam(m, *[(q if X else (q[1], q[0], q[2])) for q in p], .03)
def tunnel(d):
    X = d < 2; wege.road(3 if X else 12, 'r', 0, True); b = ax_(X); far = d in (0, 2); x = .84 if far else .0; f = x if far else x+.16; F = lambda o0, o1: (f-o1, o1-o0) if far else (f+o0, o1-o0)
    b('stein', x, .0, .0, .16, .15, .5); b('stein', x, .85, .0, .16, .15, .5); b('stein', x, .15, .4, .16, .7, .1); b('kante', x-.015, -.01, .5, .19, 1.02, .035)
    o, t = F(-.06, .002); b('schwarz', o, .15, .012, t, .7, .39); o, t = F(0, .02)
    for i in range(9): # voussoirs of the arch
        a = math.pi*(i+.5)/9; b('kante', o, .5-.35*math.cos(a)-.035, .2+.2*math.sin(a)-.03, t, .07, .06)
    o, t = F(0, .012); b('sonne', o, .4, .44, t, .2, .03)
    for y in (.06, .94): p = (.5, y) if X else (y, .5); lampe(*p, .2)
# --- vehicles --------------------------------------------------------------
def wheels(X, xs, w): [rad(*((.5+a, .5+q) if X else (.5+q, .5+a)), .034, .021, .016, 1 if X else 0) for a in xs for q in (-w, w)]
def lorry(X, c, back):
    b = ax_(X); b('dunkel', .3, .455, .03, .4, .09, .016); b('weiss', .28, .443, .05, .27, .114, .13); b(c, .279, .441, .085, .272, .118, .035); b(c, .57, .447, .035, .1, .106, .1); b('glas', .6, .445, .088, .072, .11, .034); b('licht', .668, .455, .05, .004, .02, .012); b('licht', .668, .525, .05, .004, .02, .012); b('rot', .277, .455, .05, .004, .02, .012); wheels(X, (-.17,-.09,.12), .047); back and turn()
def waste_truck(X, back):
    b = ax_(X); b('dunkel', .29, .455, .03, .42, .09, .018); b('oran', .6, .444, .045, .095, .112, .112); b('glas', .632, .442, .098, .064, .116, .038); b('weiss', .6, .446, .157, .08, .108, .008)
    b('white', .335, .438, .055, .255, .124, .118); b('oran', .333, .436, .085, .259, .128, .022); [b('grau', .36+i*.05, .434, .056, .008, .132, .118) for i in range(5)]; b('oran', .283, .442, .05, .055, .116, .135); b('dunkel', .28, .455, .062, .01, .09, .055); b('sonne', .278, .452, .05, .008, .096, .01)
    b('sonne', .645, .47, .165, .016, .06, .016); [b(m, x, y, .055, .003, .02, .014) for m, x in (('licht',.695),('rot',.281)) for y in (.455,.525)]; wheels(X, (-.16,-.09,.14), .05); back and turn()
def coach(X, c, stripe='weiss'):
    b = ax_(X); b(c, .29, .445, .03, .42, .11, .115); b('glas', .3, .443, .078, .4, .114, .042); [b(c, .3+i*.057, .442, .078, .007, .116, .042) for i in range(8)]; b(stripe, .289, .444, .052, .422, .112, .012); b('weiss', .3, .455, .145, .4, .09, .01); b('grau', .42, .47, .155, .12, .06, .014); [b(m, x, y, .045, .003, .02, .014) for m, x in (('licht',.709),('rot',.288)) for y in (.455,.525)]; wheels(X, (-.13,.13), .046)
def tram(X):
    b = ax_(X)
    for x0 in (.06, .51):
        b('dunkel', x0+.02, .46, .022, .39, .08, .03); b('weiss', x0, .447, .045, .43, .106, .115); b('tram', x0-.002, .445, .045, .434, .11, .04); b('glas', x0+.012, .444, .092, .406, .112, .046); [b('weiss', x0+.012+i*.066, .443, .092, .008, .114, .046) for i in range(7)]; b('grau', x0+.03, .46, .16, .37, .08, .012)
    b('dunkel', .485, .46, .05, .03, .08, .1); P_ = lambda q: q if X else (q[1], q[0], q[2]); beam('dunkel', P_((.25,.5,.17)), P_((.32,.5,.235)), .009); beam('dunkel', P_((.32,.5,.235)), P_((.26,.5,.29)), .009); b('dunkel', .255, .45, .288, .01, .1, .007)
def bike(X, i, back):
    P_ = lambda a, q, z: (.5+a, .5+q, z) if X else (.5+q, .5+a, z); c = ('rot','hblau','sonne')[i]; [rad(*P_(a, 0, .036), .023, .007, 1 if X else 0) for a in (-.035,.035)]; beam(c, P_(-.035,0,.036), P_(0,0,.06), .007); beam(c, P_(0,0,.06), P_(.035,0,.036), .007); beam(c, P_(.03,0,.04), P_(.022,0,.088), .006); x, y, _ = P_(-.008, 0, 0); mensch(x, y, ('mint','oran','pin')[i], .05, 1.15); back and turn()
def ship(X):
    b = ax_(X); P_ = lambda a, q, z: (a, q, z) if X else (q, a, z); n = 16; prof = [(.08,.36),(.2,.44),(3.0,.44),(3.5,.3),(3.86,.02)]
    for m, z0, z1, k0, k1 in (('hblau',-.02,.16,.9,.96), ('weiss',.16,.36,.96,1.0)):
        ring_ = [(a, q) for a, q in prof]+[(a, -q) for a, q in reversed(prof)]; v = [P_(a, 2+q*k, z) for z, k in ((z0,k0),(z1,k1)) for a, q in ring_]; l = len(ring_); add(m, v, [[i, (i+1)%l, (i+1)%l+l, i+l] for i in range(l)]+[list(range(l)), list(range(l, 2*l))])
    b('holz2', .2, 1.62, .355, 2.8, .76, .012)
    for f in range(5):
        x0, x1, w = .35+f*.09, 2.95-f*.13, .37-.012*f; z = .37+f*.115; b('weiss', x0, 2-w, z, x1-x0, 2*w, .115); k = int((x1-x0)/.1)
        [b('glas', x0+.03+i*.1, 2-w-.004, z+.03, .07, 2*w+.008, .055) for i in range(k)]; b('glas', x1-.002, 2-w+.04, z+.03, .006, 2*w-.08, .055); b('weiss', x0-.03, 2-w-.03, z+.108, x1-x0+.06, 2*w+.06, .012)
    for i in range(6):
        for s in (-1, 1): ball('oran', *P_(.75+i*.34, 2+s*.4, .47), .055, .7, 12, 7)
    b('rot', .95, 1.86, .94, .3, .28, .3); b('dunkel', .95, 1.86, 1.24, .3, .28, .05); b('weiss', .948, 1.858, 1.08, .304, .284, .05); kit.EM.append(P_(1.1, 2, 1.3)); b('wass', 1.6, 1.86, .945, .42, .28, .014); [schirm(*P_(x, y, 0)[:2], A('rot','sonne','hblau'), .945, .06) for x in (1.48,2.12) for y in (1.8,2.2)]; [mensch(*P_(1.4+u(0,.85), 1.75+u(0,.5), 0)[:2], None, .95) for _ in range(14)]; beam('weiss', P_(2.3,2,.95), P_(2.3,2,1.3), .02)
    for i in range(22): t = i/21; beam(('rot','sonne','hblau','weiss')[i%4], P_(3.3-t*1.0, 2, .45+.85*t), P_(3.3-t*1.0, 2.0, .41+.85*t), .024)
# --- parties ---------------------------------------------------------------
def stand(x, y, c, w=.2): box('holz2', x, y, .02, w, .09, .055); [box(A('rot','oran','laub2','sonne','lila'), x+.01+i*(w-.02)/5, y+.01, .075, (w-.03)/5, .07, .016) for i in range(5)]; [beam('weiss', (x+a,y+b,.02), (x+a,y+b,.17), .007) for a in (.004,w-.004) for b in (-.03,.095)]; [add((c,'weiss')[i%2], [(x+w*i/6,y-.045,.158),(x+w*(i+1)/6,y-.045,.158),(x+w*(i+1)/6,y+.035,.2),(x+w*i/6,y+.035,.2),(x+w*(i+1)/6,y+.11,.165),(x+w*i/6,y+.11,.165)], [[0,1,2,3],[3,2,4,5]]) for i in range(6)]
def market():
    grund(1, 'pfl'); [stand(x, y, c) for x, y, c in ((.1,.12,'rot'),(.42,.12,'mint'),(.72,.14,'sonne'),(.12,.45,'hblau'),(.45,.47,'oran'),(.73,.45,'rot'),(.1,.78,'pin'),(.42,.8,'laub1'),(.72,.78,'hblau'))]; crowd(34, n=1)
def party():
    grund(1, 'pfl'); x, y = .33, .62; cyl('holz2', x, y, .02, .2, .025, n=26); cyl('weiss', x, y, .04, .02, .24, n=12); [add(('rot','weiss')[i%2], [(x,y,.36),(x+.23*math.cos(i*.524),y+.23*math.sin(i*.524),.25),(x+.23*math.cos(i*.524+.524),y+.23*math.sin(i*.524+.524),.25)], [[0,1,2]]) for i in range(12)]
    for i in range(7): a = i*.898; X, Y = x+.15*math.cos(a), y+.15*math.sin(a); beam('gold', (X,Y,.04), (X,Y,.26), .005); tierchen(X, Y, A('weiss','holz2','pin'), 1.2); mensch(X, Y, None, .1, .8)
    fahne(x, y, 'sonne', .1, .35); tent(.75, .3, 'hblau', .16); box('holz', .62, .66, .02, .3, .22, .05); [box('dunkel', q, .82, .07, .05, .04, .1) for q in (.63,.86)]; [mensch(.68+i*.06, .74, A('rot','lila','sonne'), .07) for i in range(4)]; beam('alu', (.62,.88,.02), (.62,.88,.3), .008); beam('alu', (.92,.88,.02), (.92,.88,.3), .008); [ball(('rot','sonne','hblau','mint')[i%4], .62+i*.033, .88, .3-.03*math.sin(i/9*math.pi), .012, 1, 6, 5) for i in range(10)]; [fahne(q, .06, c, .26) for q, c in ((.1,'rot'),(.35,'mint'),(.93,'oran'))]; crowd(40, n=1)
def balloon():
    for i in range(12):
        a0, a1 = i*math.tau/12, (i+1)*math.tau/12; pr = [(.05,.38),(.15,.5),(.24,.66),(.27,.82),(.22,.97),(.12,1.06),(.0,1.09)]; add(('rot','sonne','weiss')[i%3], [(.5+r*math.cos(a), .5+r*math.sin(a), z) for r, z in pr for a in (a0,a1)], [[k*2,k*2+1,k*2+3,k*2+2] for k in range(len(pr)-1)])
    box('holz2', .455, .455, .2, .09, .09, .07); [beam('holz', (.5+a,.5+b,.27), (.5+a*1.1,.5+b*1.1,.39), .004) for a in (-.04,.04) for b in (-.04,.04)]; mensch(.48, .5, 'rot', .24); mensch(.52, .5, 'hblau', .24)
# --- new places --------------------------------------------------------------
def hotel():
    lot(2, 'walk'); x, y, w, d = .45, .7, 1.2, .8; fac(x, y, .02, w, d, 1.25, 'cream', 6, .2, fx=.52, band='weiss'); H = 1.27; flachdach(x, y, H, w, d, 'weiss'); box('weiss', x+.35, y+.25, H, .5, .35, .12); roof('dachg', x+.33, y+.23, H+.12, .54, .39, .1, 0, .03, 'weiss')
    F = L1(y); box('rot', x+.4, .38, .22, .4, .34, .02); [beam('gold', (x+a,.4,.02), (x+a,.4,.23), .012) for a in (.42,.78)]; box('tuer2', x+.46, .06, .021, .28, .64, .004); wb('glas', F, x+.47, .03, .26, .17, .01, .02); [wb('sonne', F, x+.14+i*.24, 1.1, .16, .035, .012, .03) for i in range(4)]
    for i, c in enumerate(('hblau','rot','sonne')): fahne(x+.15+i*.42, y+.03, c, .26, H)
    box('platte', .08, .1, .01, .62, .4, .018); neu.pool(.14, .15, .44, .27); [schirm(q, .5, c) for q, c in ((.16,'rot'),(.36,'sonne'),(.56,'rot'))]; auto(1.62, .28, 0, 'dunkel'); bus(1.5, .5, 0, 'weiss'); [baum(q, 1.82, 1, 'slim') for q in (.3,.6,.9,1.2,1.5,1.8)]; [baum(1.84, q, .95, 'slim') for q in (.8,1.1,1.4)]; hecke(.06, .06, .74, .06); crowd(12, n=2)
def promenade():
    box('kante', 0, 0, -.1, 1, 1, .1); box('holz2', .01, .01, 0, .98, .98, .018); [box('holz', .01, i*.0833, .0175, .98, .005, .002) for i in range(1, 12)]
    for s in ((.03,.03,.97,.03),(.97,.03,.97,.97),(.03,.97,.97,.97),(.03,.03,.03,.97)):
        n = 5; [beam('weiss', (s[0]+(s[2]-s[0])*i/n, s[1]+(s[3]-s[1])*i/n, .01), (s[0]+(s[2]-s[0])*i/n, s[1]+(s[3]-s[1])*i/n, .075), .009) for i in range(n+1) if i not in (2,3)]
    box('weiss', .58, .6, .02, .24, .16, .12); [add(('mint','weiss')[i%2], [(.57+i*.0433,.56,.14),(.6133+i*.0433,.56,.14),(.6133+i*.0433,.78,.18),(.57+i*.0433,.78,.18)], [[0,1,2,3]]) for i in range(6)]; cone(.7, .68, .17); [(tisch(a, b), schirm(a, b, c)) for a, b, c in ((.25,.3,'rot'),(.62,.27,'hblau'),(.24,.7,'sonne'))]; bank(.4, .1); bank(.82, .35, 1); lampe(.08, .08); lampe(.92, .92); [baum(a, b, .75, 'slim') for a, b in ((.08,.92),(.92,.1))]; crowd(14, n=1)
def dump(ext=False):
    lot(3, 'dirt'); zaun(.05, .05, 2.95, .05, 'holz2', .1, .08); zaun(2.95, .05, 2.95, 2.95, 'holz2', .1, .08)
    for x, y, r, h in ((.75,2.15,.62,.55),(1.75,2.35,.5,.42),(.6,1.05,.42,.3)):
        ball('beet', x, y, .0, r, h/r, 26, 9, half=True)
        for _ in range(int(230*r)): a = u(0, math.tau); q = r*math.sqrt(R.random())*.95; z = h*math.sqrt(max(0, 1-(q/r)**2)); s = u(.025,.07); box(A('rot','hblau','weiss','sonne','mint','grau','holz2','dunkel','oran','kante'), x+q*math.cos(a)-s/2, y+q*math.sin(a)-s/2, z-.02, s, s*u(.6,1.2), s*u(.4,.9))
    [bus(1.35, .35, 0, 'oran')]; box('oran', 1.3, .95, .06, .22, .14, .1); box('glas', 1.33, .948, .12, .09, .144, .07); [box('dunkel', 1.27, .93+q, .02, .3, .04, .05) for q in (0,.14)]; beam('oran', (1.5,1.02,.14), (1.72,1.02,.36), .03); beam('oran', (1.72,1.02,.36), (1.9,1.02,.16), .026); box('eisen', 1.86, .96, .1, .08, .12, .07)
    if ext: box('white', 1.95, .3, .02, .85, 1.0, .42); kit.vault('rgreen', 1.93, .28, .44, .89, 1.04, .2, 1); [wb('laub1', L1(.3), 2.02+i*.26, .03, .2, .26, 0, .012) for i in range(3)]; row(R1(2.8), .3, 1.0, .17, .13, 5, .13, sill=None); [box(c, 2.05+i*.2, .1, .02, .14, .12, .1) for i, c in enumerate(('hblau','sonne','laub1','rot'))]
    else: box('white', 2.2, .4, .02, .5, .4, .24); rf(2.2, .4, .26, .5, .4, 'blue', 1); [box(c, 2.05+i*.2, .1, .02, .14, .12, .1) for i, c in enumerate(('hblau','sonne','laub1'))]
    [mensch(*p, 'oran', h='sonne') for p in ((1.2,.7),(1.9,1.4),(2.5,1.7),(1.0,.55))]; crowd(4, n=3)
def burner(ext=False): # clean lines, a green roof and one tall white chimney
    lot(3, 'walk'); H = 1.05; box('white', .35, 1.1, .02, 1.5, 1.45, H); kit.vault('rgreen', .32, 1.07, H+.02, 1.56, 1.51, .3, 1); F, G = L1(1.1), R1(1.85)
    [wb('glasb', F, .47+i*.24, .3, .19, .6, 0, .008) for i in range(5)] if not ext else [wb('glasb', F, .47+i*.24, .3, .19, .6, 0, .008) for i in range(5)]; [wb(('laub1','laub2','mint')[i%3], G, 1.18+i*.215, .06, .17, .93, 0, .01) for i in range(6)]
    box('white', .6, .62, .02, 1.05, .5, .34); [wb('dunkel', L1(.62), .67+i*.32, .03, .25, .22, 0, .006) for i in range(3)]; box('oran', .58, .6, .35, 1.09, .54, .035)
    x, y = 2.25, 2.2; cyl('white', x, y, .02, .15, 2.35, .1, 34); [cyl('rot', x, y, z, .125, .1, .122, 34) for z in (1.95,2.17)]; cyl('dunkel', x, y, 2.35, .085, .03, .085, 24); kit.EM.append((x, y, 2.42)); beam('alu', (1.8,2.1,.8), (x,y,.95), .1)
    [(cyl('alu', 2.2+i*.36, 1.35, .02, .15, .62, n=28), ball('alu', 2.2+i*.36, 1.35, .64, .15, .45, 24, 9, half=True)) for i in range(2)]
    if ext: box('white', 2.05, .3, .02, .75, .72, .62); kit.vault('rgreen', 2.03, .28, .64, .79, .76, .18, 1); [wb('glasb', L1(.3), 2.12+i*.22, .12, .17, .36, 0, .008) for i in range(3)]; cyl('white', 2.72, 2.2, .02, .11, 1.9, .08, 30); cyl('rot', 2.72, 2.2, 1.62, .096, .1, .092, 30); kit.EM.append((2.72, 2.2, 1.98))
    else: box('gras', 2.0, .25, .02, .8, .75, .02); [baum(a, b, 1, 'oak') for a, b in ((2.2,.45),(2.55,.7),(2.6,.35))]
    b = [(m, len(v)) for m, (v, f) in B.items()]; waste_truck(True, False)
    for m, (v, f) in list(B.items()): n = dict(b).get(m, 0); B[m] = (v[:n]+[(x+.55, y-.18, z) for x, y, z in v[n:]], f)
    [baum(q, 2.85, 1.1, 'oak') for q in (.3,.8,1.3,1.8,2.6)]; hecke(.08, .08, 1.0, .06); [mensch(*p, 'oran', h='sonne') for p in ((.5,.45),(1.8,.5),(1.75,.9))]; crowd(5, n=3)
def metro(): # stairs down, beside a street
    box('dunkel', .3, .44, .015, .4, .1, .004); [box('kante', .3+i*.05, .44, .016, .05, .1, .012+.0*i) for i in range(3)]; [box('glas', .28, y, .02, .44, .008, .07) for y in (.43,.545)]; box('hblau', .27, .42, .15, .3, .14, .014); [beam('eisen', (a,b,.02), (a,b,.15), .008) for a in (.28,.56) for b in (.43,.55)]; beam('eisen', (.74,.49,.02), (.74,.49,.26), .012); box('hblau', .69, .48, .22, .1, .02, .1); box('weiss', .72, .477, .245, .01, .003, .05); box('weiss', .76, .477, .245, .01, .003, .05); beam('weiss', (.725,.478,.29), (.74,.478,.26), .006); beam('weiss', (.755,.478,.29), (.74,.478,.26), .006)
def halt(c): # bus stop with a shelter
    box('eisen', .3, .545, .02, .3, .01, .14); box('glas', .31, .543, .04, .28, .008, .1); box(c, .29, .46, .155, .32, .1, .014); [beam('eisen', (a,.47,.02), (a,.47,.155), .007) for a in (.3,.6)]; bank(.38, .5); beam('eisen', (.7,.49,.02), (.7,.49,.24), .01); cyl(c, .7, .49, .235, .001, .001); box(c, .665, .482, .19, .07, .012, .07); box('weiss', .68, .479, .21, .04, .003, .03); mensch(.35, .47); mensch(.48, .465)
# --- extensions ----------------------------------------------------------------
def pad(x, y, z, r, c='rot'): cyl('dunkel', x, y, z, r, .03, n=32); cyl('line', x, y, z+.028, r*.82, .004, n=32); cyl('dunkel', x, y, z+.031, r*.74, .004, n=32); [box('line', x+a*r, y+b*r, z+.034, w*r, d*r, .004) for a, b, w, d in ((-.34,-.35,.13,.7),(.21,-.35,.13,.7),(-.22,-.07,.44,.14))]; big(1.8, x, y, heli, x, y, z+.036, c, z=z+.036)
def antenna(x, y, z, h): [beam('rot' if i % 2 else 'weiss', (x,y,z+h*i/6), (x,y,z+h*(i+1)/6), .024-.002*i) for i in range(6)]; [(beam('alu', (x-.09,y,z+h*q), (x+.09,y,z+h*q), .009), ball('weiss', x+.07, y-.03, z+h*q-.03, .045, .7, 12, 6)) for q in (.45,.72)]
def gym(): box('white', 1.45, .22, .02, 1.3, .98, .4); kit.vault('blueroof', 1.42, .19, .42, 1.36, 1.04, .22, 0); row(L1(.22), 1.45, 1.3, .24, .13, 6, .16, sill=None, shut=None); row(R1(2.75), .22, .98, .2, .16, 5, .14, sill=None, shut=None); door(L1(.22), 2.02, .03, .12, .16, 'tuer3', 1); wb('hblau', L1(.22), 1.45, .1, 1.3, .05, 0, .008); [solar(1.42, .19, .44, 1.36, 1.04, .1, 2, 1, 1, 0)] and None
def wing_er(): fac(1.98, .2, .02, .82, .85, .34, 'white', 2, .2); rf(1.98, .2, .36, .82, .85, 'white', 2); box('rot', 1.94, .03, .2, .9, .2, .03); [beam('alu', (a,.05,.02), (a,.05,.21), .014) for a in (1.98,2.8)]; box('rot', 2.3, .19, .4, .07, .02, .2); box('rot', 2.235, .188, .465, .2, .02, .07); auto(2.2, .12, 0, 'weiss', True); auto(2.55, .12, 0, 'weiss', True); [box('hblau', q, .105, .125, .02, .03, .01) for q in (2.18,2.53)]
def second_fire(): fac(.55, 1.05, .64, 1.15, 1.05, .42, 'redroof', 2, .24); rf(.55, 1.05, 1.06, 1.15, 1.05, 'white', 0); pad(1.12, 1.58, 1.07, .4, 'sonne'); antenna(2.12, 1.92, 1.45, .55)
def radio(): fac(2.05, .22, .02, .72, .66, .62, 'sky', 3, .2); rf(2.05, .22, .64, .72, .66, 'white', 1); antenna(2.4, .55, .64, .95)
def dome_hall(): cyl('kante', 2, .8, .01, .52, .05, n=40); cyl('glasb', 2, .8, .05, .47, .2, n=40); [beam('weiss', (2+.475*math.cos(a), .8+.475*math.sin(a), .05), (2+.475*math.cos(a), .8+.475*math.sin(a), .26), .014) for a in [i*.3927 for i in range(16)]]; ball('copper', 2, .8, .25, .5, .62, 36, 12, half=True); cyl('weiss', 2, .8, .55, .06, .07, n=14)
def reading_room(): box('kante', .28, .06, .01, 1.4, .33, .03); kit.vault('glasb', .3, .08, .04, 1.36, .29, .24, 0); [beam('weiss', (.3+i*.17, .08+.145-.145*math.cos(t), .045+.24*math.sin(t)), (.3+i*.17, .08+.145-.145*math.cos(t+.393), .045+.24*math.sin(t+.393)), .011) for i in range(9) for t in [k*.3927 for k in range(8)]]
def pyramid():
    s, x, y, h = .74, 1.13, .02, .42; q = [(x,y,.02),(x+s,y,.02),(x+s,y+s*.5,.02),(x,y+s*.5,.02),(x+s/2,y+s*.25,.02+h)]; add('glasb', q, [[0,1,4],[1,2,4],[2,3,4],[3,0,4]]); [beam('weiss', q[i], q[4], .014) for i in range(4)]; [beam('weiss', tuple(q[i][k]+(q[4][k]-q[i][k])*t for k in range(3)), tuple(q[(i+1)%4][k]+(q[4][k]-q[(i+1)%4][k])*t for k in range(3)), .008) for i in range(2) for t in (0,.2,.4,.6,.8)]
    curtain(2.56, .75, .02, .34, 1.4, .5, 'glasb', 'white'); rf(2.56, .75, .53, .34, 1.4, 'white', 1)
def cells(): fac(3.18, .6, .02, .46, 2.75, .8, 'beige', 4, .16, fx=.35); rf(3.18, .6, .82, .46, 2.75, 'conc', 3)
def digester(): [(cyl('alu', x, y, .33, .2, .16, n=30), ball('alu', x, y, .49, .2, .8, 30, 8, half=True), [cyl('hblau', x, y, .36+i*.05, .203, .01, n=30) for i in range(3)]) for x, y in ((1.3,1.32),(1.6,1.58))]; cyl('alu', 1.0, .98, .01, .15, .34, n=26); ball('alu', 1.0, .98, .35, .15, .6, 26, 7, half=True)
def upper_deck(): fac(.3, .95, .44, 1.4, .75, .36, 'white', 2, .24, 'glass2', fx=.75); rf(.3, .95, .8, 1.4, .75, 'blue', 4); box('hblau', .6, .93, .84, .8, .02, .13); [box('weiss', .7+i*.14, .926, .87, .08, .004, .07) for i in range(5)]
def clock_tower():
    x, y, s = 1.42, .62, .42; box('ziegel2', x, y, .02, s, s, 1.35); [box('weiss', x-.015, y-.015, z, s+.03, s+.03, .03) for z in (.45,.95,1.35)]; row(L1(y), x, s, .55, .22, 2, .09); row(R1(x+s), y, s, .55, .22, 2, .09); kit.hip('slate', x, y, 1.38, s, s, .42)
    for F, c in ((L1(y), x+s/2), (R1(x+s), y+s/2)): wb('weiss', F, c-.12, 1.02, .24, .24, 0, .012); wb('dunkel', F, c-.005, 1.14, .01, .09, .012, .018); wb('dunkel', F, c, 1.135, .065, .01, .012, .018); [wb('gold', F, c-.13, 1.01+q, .26, .012, 0, .018) for q in (0,.25)]
def third_stack(i): fac(2.95, 2.85, .02, .8, .8, .7, 'brick2', 3, .22); rf(2.95, 2.85, .72, .8, .8, 'grey', 2); stack(3.4, 2.62, 1.75, .09)
EXT = {214: gym, 209: wing_er, 211: second_fire, 210: radio, 217: dome_hall, 245: reading_room, 212: pyramid, 216: cells, 244: digester, 236: upper_deck, 237: clock_tower, 201: lambda: third_stack(201), 202: lambda: third_stack(202), 207: lambda: third_stack(207)}
def extended(i):
    ID[0] = i; GROUND[0] = 'pfl'; SPOT.clear(); R.seed(i*77+5); g.build(i); n = g.size(i); EXT[i]()
    if i == 209: big(2, 1.45, 1.75, heli, 1.45, 1.75, 1.43, 'rot', z=1.43)
    if i == 210: big(1.7, 1.5, 1.65, heli, 1.5, 1.65, 1.38, 'hblau', z=1.38)
    life(i, n)
# --- styles of a quarter ----------------------------------------------------------
def beams(F, a, z, w, h, n, m='holz'): # timber frame on a wall
    t = .015; [wb(m, F, a, z+q, w, t, 0, .007) for q in (0, h*.5, h-t)]; b = w/n
    for i in range(n+1): wb(m, F, a+min(b*i, w-t), z, t, h, 0, .0075)
    for i, s in ((0, 1), (n-1, -1)): p, q = a+b*i+(0 if s > 0 else b), a+b*i+(b if s > 0 else 0); beam(m, pt(F, p, .003, z+.01), pt(F, q, .003, z+h*.5), .011)
def timber(x, y, w, d, nf, c='weiss', r='dachr', ax=1, shop=None, rh=None):
    fh = .16; H = nf*fh; box('stein', x-.004, y-.004, .01, w+.008, d+.008, .045); box(c, x, y, .05, w, d, H); F, G = L1(y), R1(x+w); nw, nd = max(2, round(w/.13)), max(2, round(d/.13))
    for f in range(nf):
        z = .05+f*fh
        for q, a, l, n in ((F,x,w,nw),(G,y,d,nd)):
            beams(q, a, z, l, fh, n); b = l/n
            for i in range(n):
                if shop and f == 0: continue
                if q is F and f == 0 and i == n//2: door(F, a+b*i+b/2-.033, .05, .066, .12, 'tuer2', 1); continue
                if (i+f) % 2 == 0 or n < 3: window(q, a+b*i+b/2-.024, z+.05, .048, .068, 'weiss', shut=A('tuer1','tuer2',None), flow=R.random() < .6, sill=None, t=.008)
    if shop: wb('schau', F, x+.03, .06, w-.06, .1, .008, .012); markise(F, x+.02, .178, w-.04, shop); door(G, y+.06, .05, .066, .12, 'tuer1', 1)
    rh = rh or (w if ax else d)*.62; z = .05+H; roof(r, x, y, z, w, d, rh, ax, .04, c); q, a, l = (F, x, w) if ax else (G, y, d); beams(q, a+l*.12, z, l*.76, .012, 2); [beam('holz', pt(q, a+l*e, .004, z+.006), pt(q, a+l/2, .004, z+rh*.9), .012) for e in (.05,.5,.95)]; beam('holz', pt(q, a+l*.27, .004, z+rh*.48), pt(q, a+l*.73, .004, z+rh*.48), .012); window(q, a+l/2-.022, z+rh*.14, .044, .06, sill=None, t=.008); chim(x+w*.22, y+d*.62, z+rh*.2, rh*.6)
def alt1(k):
    if k == 0: grund(); timber(.2, .32, .56, .5, 2, 'weiss', 'dachr'); hecke(.05, .05, .36, .05); weg(.5, .04, .5, .3); blumen(.62, .08, .28, .1, 30); baum(.12, .88, 1, 'oak'); baum(.9, .86, .9, 'herbst'); bank(.12, .2); mensch(.7, .25); hund(.78, .24)
    if k == 1: grund(1, 'pfl'); timber(.1, .3, .4, .56, 3, 'gelb', 'dachb'); timber(.52, .3, .4, .56, 2, 'weiss', 'dachr'); tisch(.22, .13); schirm(.22, .13, 'rot'); lampe(.52, .1); busch(.85, .16, .035, 'rot'); mensch(.62, .16); mensch(.68, .14, s=.75)
    if k == 2: grund(); timber(.18, .3, .62, .46, 2, 'rosa', 'dachs', 0); zaun(.05, .05, .4, .05, 'holz2'); zaun(.55, .05, .95, .05, 'holz2'); weg(.47, .04, .47, .28); baum(.86, .14, .8, 'slim'); baum(.14, .86, 1.1, 'oak'); beds(.05, .12, 2); baum(.88, .88, 1, 'pine')
    if k == 3: grund(1, 'pfl'); timber(.12, .3, .74, .56, 2, 'weiss', 'dachr', 0, 'rot'); [(tisch(q, .13), schirm(q, .13, c)) for q, c in ((.2,'rot'),(.5,'sonne'))]; lampe(.78, .1); mensch(.35, .14); mensch(.66, .2); fahne(.92, .2, 'rot', .3)
def alt2(k):
    grund(2, 'pfl'); L_ = [(.12,.95,.5,.7,3,'weiss','dachr',1),(.66,1.05,.5,.72,4,'gelb','dachb',1),(1.2,.95,.62,.74,3,'rosa','dachs',0)] if k == 0 else [(.12,1.05,.78,.74,4,'weiss','dachs',0),(.95,1.0,.48,.8,5,'rosa','dachr',1),(1.46,.62,.42,1.1,4,'gelb','dachb',1)]
    [timber(*q[:6], q[6], q[7], shop=('rot','mint','hblau')[i] if (i+k) % 2 == 0 else None) for i, q in enumerate(L_)]; fountain(.72, .48, .17); [(tisch(a, b), schirm(a, b, c)) for a, b, c in ((.25,.7,'rot'),(1.15,.6,'sonne'),(.3,.3,'hblau'))]; [lampe(a, b) for a, b in ((.1,.1),(1.0,.12),(1.3,.4))]; baum(1.2, .2, 1.1, 'oak'); baum(.12, .55, .8, 'slim'); crowd(18, n=2); [baum(q, 1.9, 1, 'oak') for q in (.4,1.0,1.6)]
def turf(x, y, z, w, d, n=6): box('gras', x+.01, y+.01, z, w-.02, d-.02, .022); [box('holz', *q, z-.012, *s, .05) for q, s in (((x-.01,y-.01),(w+.02,.02)),((x-.01,y+d-.01),(w+.02,.02)),((x-.01,y),(.02,d)),((x+w-.01,y),(.02,d)))]; [busch(u(x+.05,x+w-.05), u(y+.05,y+d-.05), u(.025,.045), A(None,'sonne','pin','weiss'), z+.02) for _ in range(n)]
def panels(x, y, z, n, m=1): [add('solar', [(x+i*.115,y+j*.15,z+.015),(x+i*.115+.1,y+j*.15,z+.015),(x+i*.115+.1,y+j*.15+.11,z+.07),(x+i*.115,y+j*.15+.11,z+.07)], [[0,1,2,3]]) for i in range(n) for j in range(m)]
def eco1(k):
    grund()
    if k == 0: box('holz2', .18, .3, .012, .6, .5, .34); [window(L1(.3), .23+i*.18, .2, .13, .1, 'weiss', flow=True) for i in range(3)]; door(L1(.3), .3, .03, c='tuer1'); window(L1(.3), .5, .05, .22, .11, 'weiss', bars=3); row(R1(.78), .3, .5, .2, .1, 2, .12); turf(.18, .3, .352, .6, .5); panels(.24, .5, .37, 4); greenhouse(.05, .08)
    else: box('holzw', .15, .34, .012, .44, .46, .2); box('holz', .4, .34, .012, .42, .46, .4); window(L1(.34), .19, .06, .17, .11, 'dunkel', bars=2); [window(L1(.34), .45, z, .3, .12, 'dunkel', bars=3, flow=z > .2) for z in (.06,.24)]; row(R1(.82), .34, .46, .24, .11, 2, .12); turf(.15, .34, .212, .25, .46, 3); turf(.4, .34, .412, .42, .46, 4); panels(.45, .56, .43, 3); beds(.06, .06, 3)
    beds(.76, .06, 3); baum(.1, .9, 1.1, 'oak'); baum(.9, .88, 1.1, 'oak'); baum(.5, .92, .9, 'slim'); mensch(.45, .18); mensch(.6, .14, 'laub2'); [rad(.42+q, .1, .035, .02, .004, 1) for q in (0,.06)]
def eco2(k):
    grund(2); L_ = [(.3,.75,1.4,.85,2),(.45,.9,1.05,.7,3),(.65,1.05,.6,.55,4)] if k == 0 else [(.3,.4,.6,1.25,3),(1.05,.85,.65,.8,5)]; fh = .19
    for x, y, w, d, n in L_:
        H = n*fh; box(('holz2','holzw')[k], x, y, .012, w, d, H)
        for f in range(n):
            for q, a, l in ((L1(y),x,w),(R1(x+w),y,d)): c = max(2, round(l/.2)); [window(q, a+l*(i+.5)/c-.055, .05+f*fh, .11, .115, 'weiss', bars=2, flow=(i+f) % 2 == 0, sill=None) for i in range(c)]; wb('holz', q, a, f*fh+.004, l, .014, 0, .02)
        turf(x, y, H+.012, w, d, 12)
    x, y, w, d, n = L_[-1]; panels(x+.08, y+.2, n*fh+.035, int((w-.12)/.115), 2); [baum(L_[0][0]+a, L_[0][1]+.08, .5, 'oak', L_[0][4]*fh+.03) for a in (.1,.3,.5)]; pond = (.5,.33) if k == 0 else (1.4,.4); ball('wass', *pond, .012, .17, .05, 24, 5); [baum(a, 1.88, 1.1, 'oak') for a in (.2,.6,1.0,1.4,1.8)]; baum(1.86, .3, 1, 'oak'); beds(1.0, .1, 4); beds(1.2, .1, 4); greenhouse(1.5, .12 if k == 0 else .62); crowd(10, n=2)
def eco3(): # two towers full of trees
    grund(3); fh = .19
    for x, y, w, n in ((.45,1.25,1.05,15),(1.55,.6,1.0,11)):
        box('dunkel', x, y, .012, w, w, n*fh)
        for f in range(n):
            z = .012+f*fh
            for q, a in ((L1(y),x),(R1(x+w),y)):
                wb('glas', q, a+.03, z+.03, w-.06, fh*.74, 0, .004); [wb('weiss', q, a+w*i/6-.004, z, .008, fh, 0, .009) for i in range(7)]; s = ((f*3+(0 if q[0] == 'l' else 1)) % 4)*w*.16; wb('weiss', q, a+s, z-.01, w*.5, .028, 0, .12); wb('weiss', q, a+s, z+.018, w*.5, .03, .108, .12)
                for i in range(4): e = a+s+w*.5*(i+.5)/4; p = pt(q, e, .075, z+.03); cards('laub1', p[0], p[1], z+.075, .05, 42, .014); cards('laub2', p[0], p[1], z+.085, .052, 26, .013, .9, .1)
                p = pt(q, a+s+w*.2, .07, z+.02); baum(p[0], p[1], .42, A('oak','oak','herbst'), z+.02)
        turf(x, y, n*fh+.02, w, w, 14); panels(x+.1, y+.4, n*fh+.05, 6, 2); [baum(x+w*a, y+w*b, .7, 'oak', n*fh+.04) for a, b in ((.15,.15),(.5,.12),(.85,.2),(.88,.8))]
    ball('wass', .75, .55, .012, .3, .04, 30, 5); [baum(a, 2.86, 1.2, 'oak') for a in (.2,.6,1,1.4,1.8,2.2,2.6)]; [baum(2.85, a, 1.2, 'oak') for a in (.3,.7,1.9,2.4)]; beds(1.2, .1, 4); crowd(16, n=3)
def tech1(k):
    grund(1, 'gras')
    if k == 0: box('weiss', .15, .3, .012, .7, .5, .16); wb('glas', L1(.3), .2, .035, .45, .115, 0, .005); [wb('dunkel', L1(.3), .2+i*.15, .035, .007, .115, 0, .01) for i in range(4)]; wb('tuer3', L1(.3), .69, .02, .07, .13, 0, .01); box('dunkel', .3, .24, .175, .6, .56, .16); wb('glasb', L1(.24), .33, .19, .54, .13, 0, .006); wb('glasb', R1(.9), .28, .19, .48, .13, 0, .006); box('weiss', .28, .22, .335, .64, .6, .025); neu.pool(.14, .1, .34, .13); auto(.75, .13, 0, 'weiss')
    else: cyl('weiss', .48, .55, .012, .33, .04, n=40); cyl('glasb', .48, .55, .05, .3, .2, n=40); cyl('weiss', .48, .55, .25, .35, .035, n=40); cyl('glasb', .5, .57, .285, .22, .15, n=40); cyl('weiss', .5, .57, .435, .26, .03, n=40); [beam('weiss', (.48+.3*math.cos(a),.55+.3*math.sin(a),.05), (.48+.3*math.cos(a),.55+.3*math.sin(a),.25), .009) for a in [i*.45 for i in range(14)]]; weg(.48, .04, .48, .22); auto(.82, .16, 1, 'hblau')
    [baum(a, b, .9, 'slim') for a, b in ((.08,.9),(.92,.9),(.5,.94))]; busch(.08, .14, .035); busch(.93, .1, .03); mensch(.6, .1)
def glasstower(x, y, w, d, n, m='glasb', tw=0, fh=.145): # floors that turn a little
    for f in range(n):
        a = tw*f/n; c, s = math.cos(a), math.sin(a); k = 1-.18*(f/n)**2; q = [(-w/2*k,-d/2*k),(w/2*k,-d/2*k),(w/2*k,d/2*k),(-w/2*k,d/2*k)]; P_ = lambda o, z: [(x+w/2+(a_+o*(1 if a_ > 0 else -1))*c-(b_+o*(1 if b_ > 0 else -1))*s, y+d/2+(a_+o*(1 if a_ > 0 else -1))*s+(b_+o*(1 if b_ > 0 else -1))*c, z) for a_, b_ in q]
        z = .02+f*fh; add(m, P_(0, z)+P_(0, z+fh), CF); add('weiss', P_(.014, z+fh-.02)+P_(.014, z+fh+.004), CF)
        for i in range(4): p, r = P_(.004, z)[i], P_(.004, z)[(i+1) % 4]; [beam('weiss', (p[0]+(r[0]-p[0])*t, p[1]+(r[1]-p[1])*t, z), (p[0]+(r[0]-p[0])*t, p[1]+(r[1]-p[1])*t, z+fh), .008) for t in [j/7 for j in range(7)]]
    z = .02+n*fh; add('weiss', P_(0, z)+P_(0, z+.05), CF); return z+.05
def tech2(k):
    grund(2, 'pfl')
    if k == 0: z = glasstower(.4, .55, 1.0, 1.0, 9); klima(.6, .8, z, .14); klima(.95, 1.1, z, .1); antenna(.75, 1.2, z, .4)
    else: glasstower(.3, .75, .62, .9, 7, 'glas'); z = glasstower(1.0, .6, .68, .68, 12, 'glasb', .35); antenna(1.34, .94, z, .35); box('weiss', .7, .85, .62, .45, .22, .13); box('glasb', .7, .845, .645, .45, .23, .08)
    box('wass', .15, .1, .01, .8, .24, .014); [cyl('schaum', .25+i*.15, .22, .02, .012, .07, .003, n=8) for i in range(5)]; [baum(a, b, .95, 'slim') for a, b in ((1.1,.15),(1.35,.15),(1.6,.15),(1.88,.4),(1.88,.8),(1.88,1.2),(.12,.6),(.12,1.0))]; [baum(a, 1.88, 1, 'oak') for a in (.3,.8,1.3,1.75)]; crowd(18, n=2)
def tech3():
    grund(3, 'pfl'); z = glasstower(1.0, 1.0, 1.25, 1.25, 20, 'glasb', 1.2); antenna(1.62, 1.62, z, .6); glasstower(.3, .5, .7, .55, 5, 'glas'); turf(.3, .5, .79, .7, .55); box('wass', 1.3, .15, .01, 1.4, .4, .014); [cyl('schaum', 1.45+i*.18, .35, .02, .018, .12, .004, n=8) for i in range(7)]; [baum(a, 2.86, 1.2, 'oak') for a in (.3,.8,1.3,1.8,2.3)]; [baum(2.8, a, 1.1, 'slim') for a in (.8,1.2,1.6,2.0,2.4)]; crowd(40, n=3)
def jobs():
    J = [('py%d%s' % (1-X, 'fb'[1-f]), 1, (lambda X=X, f=f: pylon(X, f))) for X in (1, 0) for f in (1, 0)]+[('tu%d' % d, 1, (lambda d=d: tunnel(d))) for d in range(4)]
    for X in (1, 0):
        a = 1-X; J += [('lk%d_%d%s' % (a, i, b), 1, (lambda X=X, c=c, b=b: lorry(X, c, b))) for i, c in enumerate(('rot','hblau','laub1')) for b in ('', '_b')]+[('mu%d%s' % (a, b), 1, (lambda X=X, b=b: waste_truck(X, b))) for b in ('', '_b')]+[('bu%d' % a, 1, lambda X=X: coach(X, 'rot')), ('sb_%d' % a, 1, lambda X=X: coach(X, 'sonne', 'dunkel')), ('tr%d' % a, 1, lambda X=X: tram(X)), ('ship%d' % a, 4, lambda X=X: ship(X))]+[('bk%d_%d%s' % (a, i, b), 1, (lambda X=X, i=i, b=b: bike(X, i, b))) for i in range(3) for b in ('', '_b')]
    J += [('markt', 1, market), ('fest', 1, party), ('ballon', 1, balloon), ('b303', 2, hotel), ('b304', 1, promenade), ('b306', 3, burner), ('u306', 3, lambda: burner(True)), ('sack', 1, wege.bags), ('b305', 3, dump), ('u305', 3, lambda: dump(True)), ('metro', 1, metro), ('halt', 1, lambda: halt('hblau')), ('halt2', 1, lambda: halt('rot'))]+[('u%d' % i, g.size(i), (lambda i=i: extended(i))) for i in EXT]
    J += [('b%d' % i, s, (lambda f=f, k=k: f(k))) for i, s, f, k in ((370,1,alt1,0),(371,1,alt1,1),(372,1,alt1,2),(376,1,alt1,3),(373,2,alt2,0),(374,2,alt2,1),(380,1,eco1,0),(381,1,eco1,1),(382,2,eco2,0),(383,2,eco2,1),(390,1,tech1,0),(391,1,tech1,1),(392,2,tech2,0),(393,2,tech2,1))]+[('b384', 3, eco3), ('b394', 3, tech3)]+wege.STREETS
    return J
if __name__ == '__main__':
    old = neu.materials2
    def materials():
        old(); F = fein.fine; F('bruecke', (.4,.022,.012), r=.45, var=.08); F('bruecke2', (.25,.015,.01), r=.5, var=.08); F('schwarz', (.012,.013,.016), r=1, ao=0, bev=0); F('tram', (.75,.06,.05), r=.35, var=.02); F('wohn', (.42,.2,.14), 'pave', .88, var=.12, bev=0)
    neu.materials2 = materials; neu.main(jobs)
