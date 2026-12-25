"""Hand made buildings and streets of the new set."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fein import *
import kit
L1 = lambda y: ('l', y)
R1 = lambda x: ('r', x)
def b116(): # family house: porch, dormer, garden with a swing
    grund(); x, y, w, d = .17, .3, .5, .46; box('stein', x-.006, y-.006, .01, w+.012, d+.012, .05); box('putz', x, y, .05, w, d, .33); F, G = L1(y), R1(x+w)
    for z in (.1, .26): row(G, y, d, z, .085, 3, .062, shut='tuer1')
    row(F, x, .22, .26, .085, 1, .062, shut='tuer1', flow=True); row(F, x+.27, .23, .26, .085, 1, .062, shut='tuer1', flow=True); window(F, x+.3, .1, .13, .085, bars=2, flow=True); window(F, x+w/2-.028, .425, .056, .06, sill=None)
    door(F, x+.085, .056, c='tuer2', roof='dachs'); roof('dachr', x, y, .38, w, d, .24, 1, .05, 'putz'); chim(x+.1, y+.3, .47, .19); solar(x, y, .38, w, d, .24, 4, 2, 1)
    weg(.29, .04, .29, .25); hecke(.05, .05, .22, .05); hecke(.36, .05, .7, .05); blumen(.42, .22, .24, .05, 20); busch(.2, .25, .034, 'pin')
    box('pfl', .78, .025, .003, .15, .42, .02); auto(.855, .22, 1, 'rot'); mensch(.33, .16, 'hblau'); hund(.4, .14)
    for a in (.78, .92): beam('holz2', (a,.6,.02), (.85,.6,.13) if 0 else (a,.6,.13), .009)
    beam('holz2', (.77,.6,.13), (.93,.6,.13), .01); beam('eisen', (.83,.6,.13), (.83,.58,.05), .003); beam('eisen', (.87,.6,.13), (.87,.58,.05), .003); box('rot', .825, .572, .046, .05, .018, .005); mensch(.85, .581, 'sonne', .05, .8)
    baum(.88, .84, 1.15, 'oak'); baum(.1, .86, 1.1, 'pine'); baum(.5, .9, .8, 'oak'); hecke(.05, .2, .05, .7)
def b112(): # bungalow with pool and terrace
    grund(); x, y, w, d = .1, .42, .56, .4; box('gelb', x, y, .012, w, d, .2); F, G = L1(y), R1(x+w); box('gelb', x, y-.14, .012, .24, .15, .2); roof('dachb', x, y, .21, w, d, .17, 0, .05, 'gelb'); roof('dachb', x, y-.14, .21, .24, .34, .1, 1, .045, 'gelb')
    window(L1(y-.14), x+.05, .08, .14, .085, shut='weiss', bars=2, flow=True); wb('glas', F, x+.27, .03, .25, .14, 0, .004); [wb('weiss', F, x+.265+q, .025, .009, .15, 0, .012) for q in (0,.08,.165,.25)]; wb('weiss', F, x+.265, .17, .26, .01, 0, .012); row(G, y+.02, d-.04, .08, .085, 2, .08, shut='weiss')
    box('holz2', .35, .22, .005, .34, .2, .02); tisch(.45, .33, .025); schirm(.45, .33, 'sonne', .025, .07); chim(x+.4, y+.24, .3, .13)
    box('platte', .36, .05, .004, .36, .155, .018); box('wass', .38, .068, .012, .32, .118, .0125); ball('rot', .45, .12, .028, .017, .5, 12, 5); ball('haut', .58, .13, .028, .009); [box(c, .745, q, .03, .035, .075, .006) for c, q in (('mint',.06),('oran',.13))]; mensch(.77, .3, 'pin')
    weg(.86, .03, .86, .5, .06); door(G, y+.17, .02, steps=1, c='tuer3', roof='weiss') if 0 else None; blumen(.12, .2, .2, .06, 18); zaun(.04, .04, .04, .5); zaun(.04, .04, .3, .04)
    baum(.87, .82, 1.1, 'oak'); baum(.78, .9, .8, 'slim'); busch(.72, .47, .04, 'weiss'); busch(.72, .74, .036, 'rot'); baum(.16, .92, .8, 'slim'); baum(.94, .55, .55, 'herbst')
def b120(): # three row houses, each with its own face
    grund(); w = .285; y, d = .3, .44
    for i, (c, r, t, s) in enumerate((('ziegel','dachs','tuer1','weiss'), ('gelb','dachr','tuer3','hblau'), ('blau','dachs','tuer2','weiss'))):
        x = .07+i*w; h = .4+.03*(i % 2); box(c, x, y, .012, w, d, h); box('stein', x, y-.005, .01, w, .01, .045); F = L1(y); z = h+.012; roof(r, x, y, z, w, d, .17, 1, .012 if i < 2 else .02, c); chim(x+.03, y+.24, z+.04, .16)
        door(F, x+.035, .055, .07, .13, t, 2, 'weiss'); window(F, x+.15, .085, .09, .095, bars=1, flow=i != 1); [window(F, x+q, .26, .062, .1, shut=s if i == 1 else None, flow=i == 2) for q in (.045,.175)]; window(F, x+w/2-.026, z+.045, .052, .055, sill=None); wb('weiss', F, x, .225, w, .012, 0, .012)
        weg(x+.07, .03, x+.07, .24, .055); zaun(x+.115, .045, x+w-.015, .045, A('weiss','eisen')); zaun(x+w-.008, .045, x+w-.008, .26, 'weiss'); [lambda: (blumen(x+.13, .07, .13, .09, 26)), lambda: (tisch(x+.19, .14), schirm(x+.19, .14, 'hblau')), lambda: (busch(x+.2, .11, .04, 'pin'), busch(x+.15, .19, .03, 'weiss'), mensch(x+.22, .2, 'sonne'))][i]()
    G = R1(.07+3*w); [row(G, y, d, z, .1, 2, .065) for z in (.085, .26)]; leine(.1, .87, .4, .87); baum(.55, .88, .85, 'oak'); baum(.8, .89, .95, 'oak'); busch(.96, .5, .025)
def b126(): # bakery with a giant pretzel, tables outside
    grund(1, 'pfl'); x, y, w, d, h = .1, .3, .78, .56, .27; box('putz', x, y, .012, w, d, h); F, G = L1(y), R1(x+w); box('ziegel2', x-.006, y-.006, .01, w+.012, d+.012, .055)
    for a, k in ((.03,.3),(.46,.29)): wb('schau', F, x+a, .07, k, .115, 0, .004); [wb(A('korn','oran','holz2','sonne'), F, x+a+.02+j*.034, .075+.045*q, .024, .014, .004, .007) for j in range(int((k-.03)/.034)) for q in (0,1)]; [wb('tuer1', F, *q, 0, .016) for q in ((x+a-.01,.06,k+.02,.012),(x+a-.01,.185,k+.02,.012),(x+a-.01,.06,.012,.13),(x+a+k-.002,.06,.012,.13),(x+a+k/2-.004,.06,.008,.13))]
    door(F, x+.36, .02, .075, .16, 'tuer1', 1, lamp=False); markise(F, x+.01, .235, w-.02, 'rot', .12, .045); wb('tuer1', F, x+.08, .238, w-.16, .055, 0, .018); [wb('weiss', F, x+.16+i*.045, .252, .028, .028, .018, .022) for i in range(10)]
    row(G, y, d, .1, .1, 3, .1, fr='tuer1'); markise(G, y+.03, .235, d-.06, 'rot', .07, .035); wb('weiss', F, x-.01, h-.01+.02, w+.02, .014, 0, .02); wb('weiss', G, y-.01, h+.01, d+.02, .014, 0, .02); flachdach(x, y, h+.02, w, d, 'putz'); klima(.62, .66, h+.03, .1); klima(.45, .7, h+.03, .07); cyl('alu', .25, .72, h+.03, .02, .06, n=12); schuessel(.8, .75, h+.03)
    cx, cz = .47, h+.165
    def donut(m, R0, r0, y0, sq=1., n=34, k=12):
        v = [(cx+(R0+r0*math.cos(b))*math.cos(a), y0+r0*sq*math.sin(b), cz+(R0+r0*math.cos(b))*math.sin(a)) for a in [math.tau*q/n for q in range(n)] for b in [math.tau*q/k for q in range(k)]]
        add(m, v, [[q*k+e, q*k+(e+1)%k, ((q+1)%n)*k+(e+1)%k, ((q+1)%n)*k+e] for q in range(n) for e in range(k)])
    donut('korn', .078, .044, .4); donut('pin', .078, .0445, .388, .9)
    for _ in range(46): a, b = u(0, math.tau), u(-.75, .75); e = (cx+(.078+.046*math.sin(b))*math.cos(a), .388-.041*math.cos(b), cz+(.078+.046*math.sin(b))*math.sin(a)); t = u(0, 3); beam(A('weiss','sonne','hblau','mint'), e, (e[0]+.012*math.cos(t), e[1]-.001, e[2]+.012*math.sin(t)), .006)
    [beam('eisen', (cx+q,.4,h+.02), (cx+q,.4,h+.09), .01) for q in (-.05,.05)]
    for a, c in ((.2,'sonne'),(.42,'mint'),(.68,'sonne')): tisch(a, .105); schirm(a, .105, c)
    mensch(.27, .07); mensch(.55, .13, 'rot'); mensch(.57, .165, 'mint', s=.75); mensch(.36, .16); [(cyl('ziegel2', q, .25, .02, .02, .03, .024, n=10), busch(q, .25, .03, z=.04)) for q in (.13,.85)]; baum(.94, .12, .8, 'oak'); lampe(.06, .06); box('holz2', .8, .16, .02, .05, .004, .05)
def b13(): # park: pond, ducks, playground, picnic
    grund(); [box('kies', .44+.02*math.sin(i*.5), i*.05, .008, .1, .055, .013) for i in range(1, 19)]; v = [(.24+(.16+.022*math.sin(3*a))*math.cos(a), .56+(.17+.02*math.cos(2*a))*math.sin(a)) for a in [math.tau*k/30 for k in range(30)]]
    for m, s, z in (('platte',1.1,.024),('wass',1,.0265)): add(m, [(.24+(p[0]-.24)*s, .56+(p[1]-.56)*s, z) for p in v], [list(range(30))])
    for p, c in (((.2,.55),'weiss'),((.27,.6),'weiss'),((.29,.5),'korn')): ball(c, *p, .034, .016, .7, 9, 5); ball(c, p[0]+.015, p[1]-.009, .05, .009, 1, 7, 5); ball('oran', p[0]+.025, p[1]-.015, .049, .0045, 1, 5, 3)
    [ball('laub2', .14+i*.02, .64+.012*(i%2), .028, .011, .12, 8, 3) for i in range(4)]; ball('pin', .16, .65, .032, .006, 1, 6, 4)
    beam('rot', (.68,.34,.02), (.68,.34,.12), .009); beam('rot', (.76,.34,.02), (.76,.34,.12), .009); beam('rot', (.68,.42,.02), (.68,.42,.12), .009); beam('rot', (.76,.42,.02), (.76,.42,.12), .009); box('sonne', .67, .33, .09, .1, .1, .008); add('hblau', [(.69,.33,.095),(.75,.33,.095),(.75,.17,.026),(.69,.17,.026)], [[0,1,2,3]]); [beam('sonne', (q,.33,.107), (q,.17,.036), .007) for q in (.69,.75)]; roof('rot', .67, .33, .15, .1, .1, .045, 1, .01, None, .006, False); [beam('rot', (a,b,.09), (a,b,.155), .007) for a in (.675,.765) for b in (.335,.425)]; mensch(.72, .38, 'mint', .098, .75); mensch(.8, .2, 'oran', s=.75); box('korn', .64, .09, .012, .19, .08, .012)
    for i in range(4):
        for j in range(4): box(['rot','weiss'][(i+j)%2], .7+i*.03, .6+j*.03, .021, .028, .028, .003)
    mensch(.71, .69, 'hblau'); mensch(.8, .64, 'pin'); box('holz2', .75, .65, .024, .024, .018, .016); bank(.55, .3, 1); bank(.4, .78, 1) if 0 else None; lampe(.42, .2, .16); lampe(.56, .8, .16); blumen(.08, .1, .28, .07, 40); hund(.6, .5); mensch(.57, .5, 'rot')
    [baum(*p) for p in ((.12,.85,1.25,'oak'),(.32,.88,1.1,'pine'),(.62,.91,1.15,'oak'),(.9,.88,1.05,'herbst'),(.93,.6,.75,'slim'),(.08,.3,.8,'slim'),(.93,.42,.5,'oak'))]
def b321(): # old town house with a cafe, bay window and mansard roof
    grund(1, 'pfl'); x, y, w, d = .13, .16, .74, .7; F, G = L1(y), R1(x+w); fh = .175; box('stein', x-.008, y-.008, .012, w+.016, d+.016, .21); H = .222+3*fh; box('rosa', x, y, .222, w, d, 3*fh)
    for f in range(3):
        z = .222+f*fh; k = dict(sill='weiss', fr='weiss', t=.013)
        for a in (.05,.17,.52,.64): window(F, x+a-.005, z+.04, .06, .105, flow=f == 1, **k); wb('weiss', F, x+a-.024, z+.164, .098, .009, 0, .024)
        for i in range(5): window(G, y+.05+i*.135, z+.04, .06, .105, **k); wb('weiss', G, y+.031+i*.135, z+.164, .098, .009, 0, .024)
        wb('weiss', F, x+.27, z, .2, fh, 0, .07); [window(('l', y-.07), x+.285+q, z+.035, .075, .11, sill=None, fr='tuer1', t=.007) for q in (0,.093)]; window(('r', x+.47), y-.06, z+.035, .05, .11, sill=None, fr='tuer1', t=.006, bars=0)
        if f: [(box('kante', x+w, y+q, z, .075, .16, .012), [box('eisen', x+w+.07, y+q+j*.0177, z+.012, .004, .004, .045) for j in range(10)], beam('eisen', (x+w+.072,y+q,z+.058), (x+w+.072,y+q+.16,z+.058), .006), beam('eisen', (x+w,y+q,z+.058), (x+w+.072,y+q,z+.058), .006), busch(x+w+.04, y+q+.03, .02, A('rot','pin'), z+.012)) for q in (.145,.415)]
    for z, o, t in ((.215,.03,.018),(H-.02,.05,.022),(H-.045,.028,.026)): box('weiss', x-o, y-o, z, w+2*o, d+2*o, t)
    [wb('weiss', q, a+j*.04, H-.06, .012, .04, 0, .03) for q, a, l in ((F,x,w),(G,y,d)) for j in range(int(l/.04)+1)]; box('weiss', x+.26, y-.08, H-.02, .22, .1, .03); roof('kupfer', x+.27, y-.07, H+.01, .2, .2, .09, 1, .012, 'weiss', .01, False)
    e, h = .075, .16; z = H+.002; add('dachs', [(x-.02,y-.02,z),(x+w+.02,y-.02,z),(x+w+.02,y+d+.02,z),(x-.02,y+d+.02,z),(x+e,y+e,z+h),(x+w-e,y+e,z+h),(x+w-e,y+d-e,z+h),(x+e,y+d-e,z+h)], CF); box('flach', x+e, y+e, z+h, w-2*e, d-2*e, .012); [beam('kupfer', p, q, .016) for p, q in (((x+e,y+e,z+h+.008),(x+w-e,y+e,z+h+.008)), ((x+w-e,y+e,z+h+.008),(x+w-e,y+d-e,z+h+.008)), ((x+w+.02,y-.02,z),(x+w-e,y+e,z+h)), ((x-.02,y-.02,z),(x+e,y+e,z+h)), ((x+w+.02,y+d+.02,z),(x+w-e,y+d-e,z+h)))]
    [dormer(('l', y+.012), x+a, z+.012, .095, .085, .12, 'weiss', 'kupfer') for a in (.065,.58)]; [dormer(('r', x+w-.012), y+.08+i*.21, z+.012, .1, .085, .12, 'weiss', 'kupfer') for i in range(3)]
    for a, b in ((.26,.3),(.3,.62),(.6,.55)): chim(x+a, y+b, z+h, .09, 'ziegel', .06)
    box('holz2', x+.4, y+.25, z+h+.01, .2, .18, .012); tisch(x+.5, y+.34, z+h+.022); schirm(x+.5, y+.34, 'sonne', z+h+.022, .055); schuessel(x+.2, y+.5, z+h+.01); busch(x+.43, y+.28, .025, 'pin', z+h+.02)
    for a, k in ((.03,.2),(.5,.21)): wb('schau', F, x+a, .05, k, .12, .008, .012); [wb('tuer1', F, *q, .008, .022) for q in ((x+a-.01,.04,k+.02,.012),(x+a-.01,.168,k+.02,.012),(x+a-.01,.04,.012,.13),(x+a+k-.002,.04,.012,.13),(x+a+k/2-.004,.04,.007,.13))]; markise(('l',y-.008), x+a-.015, .21, k+.03, 'tuer1', .075, .035)
    door(('l',y-.07), x+.33, .02, .08, .16, 'tuer2', 1); box('stein', x+.27, y-.07, .012, .2, .07, .2) if 0 else None; wb('stein', F, x+.27, .012, .2, .21, 0, .07)
    for i in range(4): wb('schau' if i % 3 else 'glas', G, y+.06+i*.16, .055, .1, .11, .008, .012); [wb('weiss', G, *q, .008, .022) for q in ((y+.052+i*.16,.045,.116,.01),(y+.052+i*.16,.165,.116,.012),(y+.052+i*.16,.045,.01,.13),(y+.158+i*.16,.045,.01,.13))]
    tisch(.24, .055); tisch(.76, .055); mensch(.5, .05, 'mint'); mensch(.63, .06, 'rot'); mensch(.95, .4, 'hblau'); [(box('ziegel2', .92, q, .02, .045, .045, .03), baum(.942, q+.022, .62, 'slim', .05)) for q in (.17,.7)]; lampe(.06, .06, .19)
def b129(): # glass office with a roof garden
    grund(1, 'pfl'); x, y, w, H = .15, .19, .66, 1.12; F, G = L1(y), R1(x+w); box('glasb', x, y, .19, w, w, H); n = 7; fh = H/n
    for f in range(n+1): box('weiss', x-.014, y-.014, .19+f*fh-.012, w+.028, w+.028, .02)
    for q in (F, G):
        a0 = x if q[0] == 'l' else y
        for i in range(12): wb('alu', q, a0+w*i/11-.003, .19, .006, H, 0, .02)
        for f in range(n):
            for i in range(11):
                r = R.random(); a = a0+w*i/11+.004
                if r < .16: wb('vorh', q, a, .2+f*fh+fh*u(.35,.6), w/11-.008, fh*.38, 0, .002)
                elif r < .22: wb('licht', q, a, .202+f*fh, w/11-.008, fh*.8, 0, .002)
        [wb('oran' if f % 2 else 'sonne', q, a0+w*i/11+.004, .2+f*fh, w/11-.008, fh-.022, 0, .006) for f, i in ((1,2),(2,3),(3,4),(4,5),(5,6))]
    box('schau', x+.03, y+.03, .012, w-.06, w-.06, .18); [box('weiss', x+a, y+b, .012, .035, .035, .18) for a, b in ((0,0),(.31,0),(w-.035,0),(w-.035,.31),(w-.035,w-.035))]; [box('dunkel', x+.03+i*.1, y+.026, .012, .007, .006, .17) for i in range(7)]; [box('dunkel', x+w-.034, y+.03+i*.1, .012, .006, .007, .17) for i in range(7)]
    z = .19+H+.008; flachdach(x, y, z, w, w, 'weiss', 'gras', .045); box('holz2', x+.05, y+.05, z, .3, .24, .014); tisch(x+.13, y+.16, z+.014); schirm(x+.13, y+.16, 'mint', z+.014); tisch(x+.27, y+.13, z+.014); mensch(x+.2, y+.1, 'weiss', z+.014); mensch(x+.3, y+.22, 'hblau', z+.014); box('weiss', x+.36, y+.34, z, .24, .25, .13); box('glasb', x+.38, y+.335, z+.03, .2, .008, .08); klima(x+.4, y+.4, z+.13, .1); beam('alu', (x+.55,y+.5,z+.13), (x+.55,y+.5,z+.36), .008); ball('rot', x+.55, y+.5, z+.365, .008); [baum(x+a, y+b, .55, k, z) for a, b, k in ((.1,.45,'oak'),(.22,.55,'oak'),(.55,.1,'slim'),(.6,.24,'oak'))]; [busch(x+.42+i*.05, y+.06, .02, A('pin','sonne'), z) for i in range(3)]
    blumen(.05, .05, .2, .06, 26); blumen(.72, .05, .2, .06, 26); mensch(.42, .08, 'weiss', h='dunkel'); mensch(.5, .1, 'hblau'); mensch(.9, .5); [(box('weiss', .885, q, .02, .055, .055, .028), baum(.912, q+.027, .72, 'oak', .045)) for q in (.22,.68)]; cyl('alu', .33, .09, .02, .02, .07, .004, n=4); cyl('sonne', .33, .09, .09, .004, .05, .022, n=4)
def b368(): # brick factory with saw roof, chimney, loading ramp
    grund(1, 'asph'); x, y, w, d, h = .08, .3, .8, .6, .34; box('ziegel', x, y, .012, w, d, h); box('stein', x-.006, y-.006, .01, w+.012, d+.012, .045); F, G = L1(y), R1(x+w); z = h+.012
    for i in range(4):
        a = x+i*w/4; b = w/4; add('ziegel', [(a,y,z),(a+b,y,z),(a+b,y,z+.12),(a,y+d,z),(a+b,y+d,z),(a+b,y+d,z+.12)], [[0,1,2],[3,5,4],[1,4,5,2]]); add('dachz', [(a-.004,y-.02,z),(a+b,y-.02,z+.122),(a+b,y+d+.02,z+.122),(a-.004,y+d+.02,z),(a-.004,y-.02,z+.012),(a+b,y-.02,z+.134),(a+b,y+d+.02,z+.134),(a-.004,y+d+.02,z+.012)], CF)
        wb('glas', ('r',a+b), y+.03, z+.015, d-.06, .08, 0, .004); [wb('weiss', ('r',a+b), y+.03+j*(d-.06)/6-.003, z+.015, .006, .08, 0, .009) for j in range(7)]
        wb('ziegel3', F, a-.012, .012, .024, h, 0, .016)
        if i != 1: window(F, a+.045, .1, .11, .17, 'weiss', bars=3, cross=3, cur=0, t=.009); wb('stein', F, a+.035, .285, .13, .016, 0, .014)
    wb('ziegel3', G, y-.002, h-.02, d, .02, 0, .012); wb('ziegel3', F, x, h-.02, w, .02, 0, .012); wb('dachg', F, x+.225, .02, .15, .17, 0, .01); wb('stein', F, x+.215, .19, .17, .016, 0, .016); wb('sonne', F, x+.225, .02, .012, .17, .01, .013); wb('sonne', F, x+.363, .02, .012, .17, .01, .013)
    for i in range(4): window(G, y+.04+i*.14, .1, .1, .17, 'weiss', bars=3, cross=3, cur=0, t=.009)
    sx, sy = .2, .78; cyl('ziegel2', sx, sy, .012, .062, 1.0, .042, n=22); [cyl(m, sx, sy, q, r, .05, r-.002, n=22) for m, q, r in (('weiss',.83,.047),('rot',.88,.046),('weiss',.93,.045))]; cyl('stein', sx, sy, 1.0, .052, .025, n=22); cyl('dunkel', sx, sy, 1.025, .036, .003, n=18); [beam('eisen', (sx+.05,sy-.045,.45+i*.025), (sx+.062,sy-.032,.45+i*.025), .004) for i in range(22)]
    auto(.62, .13, 0, 'hblau', True); box('weiss', .33, .09, .035, .15, .075, .09); [rad(.36+q, .092, .034, .017, .012, 1) for q in (0,.09)]; box('holz2', .1, .1, .02, .07, .07, .03); box('holz2', .115, .11, .05, .05, .05, .03); [(cyl(c, .19+i*.035, .22, .02, .014, .04, n=12)) for i, c in enumerate(('rot','hblau','hblau'))]; mensch(.29, .22, 'oran', h='sonne'); mensch(.24, .15, 'oran', h='sonne'); [box('weiss', .93, .1+i*.09, .0195, .04, .006, .002) for i in range(8)]; zaun(.96, .05, .96, .28, 'eisen', .06); baum(.94, .92, .7, 'oak'); klima(.5, .24, .02, .07)
    kit.EM.append((sx, sy, 1.03))
def b365(): # farm: red barn, silo, animals, field, tractor
    grund(); x, y, w, d = .2, .5, .52, .38; box('stein', x-.005, y-.005, .01, w+.01, d+.01, .04); box('scheune', x, y, .05, w, d, .2); roof('dachs', x, y, .25, w, d, .2, 0, .045, 'scheune'); F, G = L1(y), R1(x+w)
    wb('weiss', F, x+.18, .02, .17, .165, 0, .012); [wb('scheune', F, x+.19+q, .028, .07, .148, .012, .017) for q in (0,.08)]; [beam('weiss', pt(F, x+.19+q, .019, .03), pt(F, x+.26+q, .019, .175), .008) for q in (0,.08)]; [beam('weiss', pt(F, x+.26+q, .019, .03), pt(F, x+.19+q, .019, .175), .008) for q in (0,.08)]; [window(F, x+q, .11, .06, .07, sill=None) for q in (.06,.41)]; window(G, y+d/2-.035, .27, .07, .07, sill=None); window(G, y+.05, .1, .07, .075); window(G, y+.25, .1, .07, .075); beam('eisen', (x+.26,y+d/2,.47), (x+.26,y+d/2,.54), .006); box('sonne', x+.235, y+d/2-.002, .53, .05, .005, .012)
    cyl('alu', .1, .62, .012, .075, .38, n=26); [cyl('kante', .1, .62, q, .0765, .006, n=26) for q in (.08,.15,.22,.29,.36)]; ball('alu', .1, .62, .392, .075, .7, 26, 9, half=True)
    for i in range(6): box('beet', .06+i*.055, .06, .012, .038, .34, .014); [(cards('laub2', .079+i*.055, .08+j*.036, .034, .015, 8, .01), ball(['sonne','rot','oran'][i//2], .079+i*.055, .08+j*.036, .042, .0085, 1, 6, 4)) for j in range(9)]
    zaun(.46, .1, .92, .1, 'holz2'); zaun(.92, .1, .92, .42, 'holz2'); zaun(.46, .1, .46, .42, 'holz2')
    for px, py, m in ((.55,.2,'weiss'),(.68,.32,'weiss'),(.8,.18,'holz')): ball(m, px, py, .048, .021, .85, 10, 6); ball(m, px+.026, py-.008, .058, .011, 1, 8, 5); [box('dunkel', px+a, py+b, .018, .006, .006, .018) for a in (-.012,.009) for b in (-.01,.006)]; m == 'weiss' and [ball('dunkel', px+a, py-.018, .055+b, .007, .8, 6, 4) for a, b in ((-.006,0),(.008,.004))]
    [(rad(.8+(i%2)*.075, .56+(i//2)*.0, .052, .034, .055, 1, 'korn')) for i in range(2)]; rad(.84, .56, .11, .034, .055, 1, 'korn'); mensch(.4, .45, 'hblau', h='korn'); baum(.9, .84, 1.15, 'oak'); baum(.1, .88, 1, 'oak'); baum(.8, .92, .8, 'herbst')
    box('rot', .53, .435, .04, .07, .03, .028); box('glas', .53, .437, .068, .032, .026, .03); box('rot', .528, .435, .098, .036, .03, .005); [rad(a, b, .02+r, r, .012, 1) for a, r in ((.545,.024),(.592,.014)) for b in (.43,.47)]
def b146(): # residential high rise with wooden loggias and green roofs, 2x2
    grund(2); 
    for x, y, w, d, n, c in ((.62,.75,.85,.85,13,'weiss'), (.28,.42,.62,.62,7,'ziegel2')):
        fh = .175; H = n*fh; box(c, x, y, .012, w, d, H+.02); F, G = L1(y), R1(x+w)
        for f in range(n):
            z = .02+f*fh
            for q, a0, l in ((F,x,w),(G,y,d)):
                if f == 0: wb('schau', q, a0+.04, .03, l-.08, .125, 0, .004); [wb('dunkel', q, a0+.04+j*(l-.08)/6-.003, .03, .006, .13, 0, .012) for j in range(7)]; wb('holz2', q, a0, .165, l, .02, 0, .05); continue
                k = 4 if l > .7 else 3; b = l/k
                for i in range(k):
                    a = a0+i*b
                    if (i+f//1) % 2 == 0: # loggia
                        wb('glas', q, a+.02, z+.018, b-.04, .135, 0, .003); wb('dunkel', q, a+b/2-.003, z+.018, .006, .135, 0, .006); wb('kante', q, a+.004, z-.004, b-.008, .016, 0, .085); wb('holz2', q, a+.004, z+.012, b-.008, .05, .077, .085); wb('holz2', q, a+.004, z+.012, .008, .16, 0, .085) if q is F else None
                        R.random() < .55 and [cards('laub1', *pt(q, a+u(.03,b-.03), .066, z+.07), .02, 26, .01), ball(A('rot','pin','sonne'), *pt(q, a+u(.04,b-.04), .075, z+.078), .009, 1, 6, 4)]
                        R.random() < .25 and mensch(*pt(q, a+b*.6, .045, 0)[:2], None, z+.012, .95)
                    else: window(q, a+b/2-.045, z+.045, .09, .1, 'dunkel', sill='kante', bars=1, cross=0)
        z = H+.03; flachdach(x, y, z, w, d, c, 'gras', .05); box('weiss', x+w*.5, y+d*.5, z, w*.36, d*.36, .13); klima(x+w*.56, y+d*.56, z+.13, .09); box('holz2', x+.05, y+.05, z, w*.42, d*.36, .014); tisch(x+.14, y+.14, z+.014); schirm(x+.14, y+.14, A('rot','mint'), z+.014); mensch(x+.24, y+.12, None, z+.014)
        [baum(x+w*a, y+d*b, .6, 'oak', z) for a, b in ((.8,.15),(.65,.28),(.2,.7),(.12,.88),(.92,.4))]; [add('solar', [(x+w*.52+i*.1,y+d*.36,z+.012),(x+w*.52+i*.1+.085,y+d*.36,z+.012),(x+w*.52+i*.1+.085,y+d*.46,z+.06),(x+w*.52+i*.1,y+d*.46,z+.06)], [[0,1,2,3]]) for i in range(3)]
    box('pfl', .2, .04, .004, .72, .36, .018); weg(1.05, .05, 1.05, .72, .1); box('kies', 1.55, .3, .008, .34, .5, .013); beam('rot', (1.62,.45,.02), (1.62,.45,.15), .01); beam('rot', (1.82,.45,.02), (1.82,.45,.15), .01); beam('rot', (1.62,.45,.15), (1.82,.45,.15), .01); [(beam('eisen', (q,.45,.15), (q,.43,.06), .003), box('sonne', q-.015, .42, .055, .03, .02, .005)) for q in (1.68,1.76)]; mensch(1.68, .432, 'pin', .058, .75); mensch(1.7, .62, 'mint', s=.75); mensch(1.8, .66, 'oran'); bank(1.6, .72); schirm(.36, .2, 'rot'); tisch(.36, .2); schirm(.62, .16, 'sonne'); tisch(.62, .16); mensch(.5, .3); mensch(.78, .28, 'weiss'); mensch(1.05, .4, 'hblau'); hund(1.1, .36); lampe(.98, .2); lampe(1.5, .2); blumen(1.12, .5, .3, .08, 36); blumen(1.15, .08, .3, .08, 36)
    for p in ((.12,1.2,1.2),(.15,1.55,1.1),(.3,1.85,1.2),(.8,1.88,1.1),(1.3,1.86,1.2),(1.75,1.8,1.3),(1.82,1.4,1.1),(1.8,1.05,1.2),(1.35,.3,1),(1.9,.15,.9),(.1,.75,.9),(1.64,1.62,.9)): baum(*p, A('oak','oak','oak','pine','herbst','slim'))
    hecke(1.5, .27, 1.93, .27); hecke(1.93, .27, 1.93, .82)
def strasse(k=0): # straight street along x with parked cars, trees and lamps
    box('kante', 0, 0, -.01, 1, 1, .02); box('pfl', 0, 0, .0, 1, .16, .022); box('pfl', 0, .84, 0, 1, .16, .022); box('asph', 0, .175, 0, 1, .65, .0135); box('kante', 0, .16, 0, 1, .016, .026); box('kante', 0, .824, 0, 1, .016, .026)
    [box('weiss', .06+i*.25, .494, .0132, .13, .012, .0012) for i in range(4)]; cyl('eisen', .3+.2*k, .36, .0125, .024, .002, n=16)
    if k == 1: [box('weiss', .36, .2+i*.055, .0134, .24, .03, .0012) for i in range(12)]; mensch(.45, .42, 'rot'); mensch(.52, .58, 'sonne'); [lampe(q, p) for q in (.3,.68) for p in (.13,)]
    else: auto(.3+.3*(k % 3)/2, .33, 0, z=.014); auto(.72-.3*(k % 2), .66, 0, van=k == 2, z=.014)
    for q in (.2,.8): (k != 1) and (box('beet', q-.03, .05, .012, .06, .06, .012), baum(q, .08, .62, 'oak'))
    lampe(.5, .92, .2); mensch(.15+.2*k, .09); mensch(.6, .93); mensch(.9, .9)
JOBS = dict(b116=(1,b116), b112=(1,b112), b120=(1,b120), b126=(1,b126), b13=(1,b13), b321=(1,b321), b129=(1,b129), b368=(1,b368), b365=(1,b365), b146=(2,b146), s0=(1,lambda: strasse(0)), s1=(1,lambda: strasse(1)), s2=(1,lambda: strasse(2)))
