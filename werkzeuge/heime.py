"""Light homes of the new set, each twice: its front looks to the left (lh1..) or to the right (lg1..).
blender -b --python heime.py -- assets/zusatz15 all 64 SHARD SHARDS, once with BILD=1 and once with DATEN=1; then packen_neu.py spiel zusatz."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from neu import *
import neu
def win_row(F, a, w, z, n, ww=.06, hh=.075, **k): row(F, a, w, z, hh, n, ww, **k)
def base(x, y, w, d, h, wall): box('stein', x-.005, y-.005, .01, w+.01, d+.01, .035); box(wall, x, y, .04, w, d, h); return .04+h
def hipp(m, x, y, z, w, d, h, o=.045): # hipped roof with a soft edge and gutters
    box('weiss', x-o+.006, y-o+.006, z-.012, w+2*o-.012, d+2*o-.012, .014); hip(m, x, y, z, w, d, h, o); [beam('alu', p, q, .013) for p, q in (((x-o,y-o,z+.004),(x+w+o,y-o,z+.004)), ((x+w+o,y-o,z+.004),(x+w+o,y+d+o,z+.004)))]
    k = min(w, d)/2; e = ((x+k,y+d/2,z+h),(x+w-k,y+d/2,z+h)) if w >= d else ((x+w/2,y+k,z+h),(x+w/2,y+d-k,z+h)); beam(m, *e, .02); [beam(m, p, q, .016) for p, q in (((x-o,y-o,z),e[0]), ((x+w+o,y-o,z),e[1] if w >= d else e[0]), ((x+w+o,y+d+o,z),e[1]))]
def shed(m, x, y, z, w, d, h, wall, o=.035, t=.018): # single slope, high at the back
    add(wall, [(x,y,z),(x+w,y,z),(x+w,y+d,z),(x,y+d,z),(x+w,y+d,z+h),(x,y+d,z+h)], [[0,1,4,5],[1,2,4],[0,5,3],[2,3,5,4],[0,3,2,1]]); k = h/d
    v = [(a, b, z+(b-y)*k+q) for q in (.002, t) for a, b in ((x-o,y-o),(x+w+o,y-o),(x+w+o,y+d+o),(x-o,y+d+o))]; add(m, v, CF); beam('alu', (x-o,y-o,z-o*k+.004), (x+w+o,y-o,z-o*k+.004), .014)
    add('weiss', [(x+w+o+q, b, z+(b-y)*k+e) for q in (0,.006) for b, e in ((y-o,-.01),(y+d+o,-.01),(y+d+o,t+.003),(y-o,t+.003))], CF)
def drive(x, y1, w=.15, car=True, c=None): box('pfl', x, .025, .003, w, y1-.025, .02); car and auto(x+w/2, max(.14, y1*.5), 1, c)
def garage(x, y, w=.2, d=.3, wall='putz', top='weiss'): box(wall, x, y, .012, w, d, .15); flachdach(x, y, .162, w, d, top, 'kies2', .026); wb('kante', L1(y), x+.025, .02, w-.05, .11, 0, .008); [wb('weiss', L1(y), x+.025, .02+i*.027, w-.05, .003, .008, .01) for i in range(1, 4)]
def back(*t): [baum(*q) for q in t]
def pane(F, a, z, w, h, n=2, fr='dunkel'): # large modern glazing
    wb('glas', F, a, z, w, h, 0, .004); [wb(fr, F, a+w*i/n-.003, z, .006, h, 0, .01) for i in range(n+1)]; wb(fr, F, a, z+h-.004, w, .008, 0, .01); wb(fr, F, a, z-.004, w, .008, 0, .01); R.random() < .7 and wb('vorh', F, a+.006, z, w*.14, h, .004, .0055)
def h1(): # bungalow, hipped roof, wing towards the street
    grund(); x, y, w, d = .1, .4, .74, .36; t = base(x, y, w, d, .16, 'putz'); base(x, y-.15, .3, .16, .16, 'putz'); hipp('dachb', x, y, t, w, d, .135); roof('dachb', x, y-.15, t, .3, .33, .085, 1, .04, 'putz'); F = L1(y)
    window(L1(y-.15), .19, .08, .12, .085, bars=2, flow=True); door(F, .46, .035, h=.125, c='tuer1', steps=1); win_row(F, .56, .27, .085, 2); win_row(R1(x+w), y, d, .085, 2); chim(.6, .62, t+.07, .1)
    weg(.5, .04, .5, .36); hecke(.05, .05, .42, .05, .04); hecke(.58, .05, .95, .05, .04); blumen(.6, .33, .2, .05, 20); mensch(.7, .2, 'hblau'); tisch(.8, .2); back((.9,.9,1.05,'oak'), (.12,.9,.95,'pine'), (.5,.92,.8,'oak')); busch(.93, .55, .04)
def h2(): # modern cube, larch, upper floor pushed aside
    grund(); x, y = .12, .36; box('weiss', x, y, .012, .66, .42, .17); box('holz2', .3, y-.03, .19, .48, .44, .165); flachdach(x, y, .184, .66, .42, 'weiss', 'gras', .03); flachdach(.3, y-.03, .358, .48, .44, 'weiss', 'kies2', .03); F, G = L1(y), R1(.78)
    pane(F, .17, .03, .24, .12, 3); door(F, .47, .025, h=.125, c='dunkel', steps=1, lamp=False); pane(F, .6, .06, .13, .085, 2); pane(L1(y-.03), .35, .215, .19, .11, 3); pane(L1(y-.03), .62, .235, .1, .08, 1); pane(G, .42, .05, .12, .1, 2); pane(G, .58, .22, .14, .1, 2)
    [add('solar', [(.4+i*.11,.52,.372),(.49+i*.11,.52,.372),(.49+i*.11,.64,.41),(.4+i*.11,.64,.41)], [[0,1,2,3]]) for i in range(3)]; box('platte', .14, .2, .004, .3, .16, .018); tisch(.22, .27, .022); tisch(.35, .27, .022, 'holz2'); drive(.8, .5, .15, True, 'dunkel'); weg(.51, .04, .51, .32); [cards('laub2', .08+i*.045, .07, .04, .025, 22, .014, 1.6) for i in range(8)]
    back((.1,.88,1.05,'slim'), (.24,.9,.9,'slim'), (.86,.88,1.1,'oak')); mensch(.29, .3, 'weiss')
def h3(): # two halves under one long roof
    grund(); x, y, w, d = .09, .34, .82, .4; t = base(x, y, w/2, d, .28, 'putz'); base(x+w/2, y, w/2, d, .28, 'gelb'); roof('dachr', x, y, t, w, d, .13, 0, .045, 'gelb'); F, G = L1(y), R1(x+w)
    for a, c, s in ((x,'tuer1',1), (x+w/2,'tuer3',-1)):
        m = a+w/4; door(F, m+s*.1-.0375, .035, h=.125, c=c, steps=1, roof='dachs'); window(F, m-s*.08-.045, .085, .09, .075, bars=2, flow=True); [window(F, m+q-.028, .215, .056, .072, shut='weiss' if s > 0 else 'tuer3') for q in (-.09,.09)]; weg(m+s*.1, .04, m+s*.1, .3, .055)
    win_row(G, y, d, .085, 2); win_row(G, y, d, .215, 2); chim(x+w/2-.03, y+.22, t+.1, .1); box('weiss', x+w/2-.004, y-.006, .04, .008, .01, .28); hecke(x+w/2, .06, x+w/2, .3, .035, .03); zaun(.045, .045, .2, .045); zaun(.36, .045, .62, .045); zaun(.86, .045, .95, .045)
    blumen(.12, .27, .13, .05, 16); blumen(.72, .27, .1, .05, 14); mensch(.4, .16, 'pin'); back((.14,.9,.95,'oak'), (.86,.9,1,'herbst'), (.5,.91,.8,'slim')); schirm(.7, .16, 'hblau'); tisch(.7, .16)
def h4(cols=('ziegel2','putz','ziegel2'), m='dachs'): # part of a terrace that joins its neighbours
    grund(); w = 1/3; y, d, h = .33, .42, .3; F = L1(y)
    for i, c in enumerate(cols):
        x = i*w; box(c, x, y, .012, w, d, h); box('stein', x, y-.005, .01, w, .01, .035); door(F, x+.035, .03, .062, .12, ('tuer1','tuer2','tuer3')[i], 1, 'weiss', lamp=False); window(F, x+.16, .08, .1, .08, bars=2); [window(F, x+q, .2, .058, .075) for q in (.05,.21)]
        weg(x+.066, .03, x+.066, .28, .05); hecke(x+w-.012, .05, x+w-.012, .27, .03, .022); hecke(x+.13, .05, x+w-.03, .05, .03, .024); (blumen(x+.15, .24, .12, .05, 14), busch(x+.22, .14, .035, 'pin'))[0] if i % 2 else (tisch(x+.21, .16), mensch(x+.26, .2))
    z = h+.012; o = .035; r = .125; e = z-o*r/(d/2)
    for b0, b1 in ((y-o, y+d/2), (y+d+o, y+d/2)): add(m, [(a, b, c+q) for q in (0,.018) for a, b, c in ((0,b0,e),(1,b0,e),(1,b1,z+r),(0,b1,z+r))], CF)
    add(cols[-1], [(q, b, c) for q in (.002,.997) for b, c in ((y,z),(y+d,z),(y+d/2,z+r))], [[0,1,2],[3,4,5]]); beam('alu', (0,y-o,e), (1,y-o,e), .014); beam(m, (0,y+d/2,z+r+.018), (1,y+d/2,z+r+.018), .022); [chim(i*w+.26, y+.24, z+.09, .09, 'ziegel', .045) for i in range(3)]; [box('glas', i*w+.12, y+.06, z+.047, .05, .006, .035) for i in range(3)]
    leine(.1, .88, .4, .88); back((.6,.9,.8,'oak'), (.9,.9,.75,'slim'))
def h5(): # classic house, broad side to the street, garage beside it
    grund(); x, y, w, d = .09, .36, .56, .42; t = base(x, y, w, d, .28, 'weiss'); roof('dachs', x, y, t, w, d, .14, 0, .05, 'weiss'); F, G = L1(y), R1(x+w); sh = dict(shut='tuer3')
    window(F, x+.06, .08, .09, .08, bars=2, flow=True, **sh); door(F, x+.243, .035, h=.13, c='tuer2', steps=2, roof='dachs'); window(F, x+.41, .08, .09, .08, bars=2, flow=True, **sh); win_row(F, x, w, .215, 3, **sh); win_row(G, y, d, .215, 2); solar(x, y, t, w, d, .14, 4, 2, -1, 0); chim(x+.42, y+.25, t+.09, .1)
    garage(.71, .46, .22, .32, 'weiss'); drive(.745, .46, .15, True, 'rot'); weg(x+.28, .04, x+.28, .28); hecke(.05, .05, .29, .05, .04); hecke(.45, .05, .7, .05, .04); busch(.15, .3, .036, 'rot'); busch(.58, .3, .036, 'weiss'); mensch(.46, .2, 'sonne'); hund(.52, .18); back((.12,.9,1.1,'oak'), (.5,.91,.95,'oak'), (.88,.9,1,'pine'))
def h6(): # old brick villa, hipped roof, bay window
    grund(); x, y, w, d = .16, .32, .58, .48; t = base(x, y, w, d, .32, 'ziegel'); hipp('dachs', x, y, t, w, d, .16, .05); F, G = L1(y), R1(x+w); box('weiss', x-.006, y-.006, .195, w+.012, d+.012, .014)
    box('weiss', x+.05, y-.07, .012, .18, .08, .19); pane(L1(y-.07), x+.07, .07, .14, .09, 3, 'weiss'); hip('dachg', x+.05, y-.07, .2, .18, .14, .05, .015); door(F, x+.3, .035, .08, .14, 'tuer1', 2, 'dachg'); window(F, x+.46, .085, .065, .09); win_row(F, x, w, .235, 4, .055, .085); win_row(G, y, d, .085, 3, .058, .09); win_row(G, y, d, .235, 3, .055, .085)
    chim(x+.12, y+.26, t+.08, .14); chim(x+.42, y+.3, t+.08, .14); weg(x+.34, .04, x+.34, .24); zaun(.045, .045, .44, .045, 'eisen'); zaun(.56, .045, .955, .045, 'eisen'); zaun(.955, .045, .955, .6, 'eisen'); blumen(.6, .22, .15, .06, 20); [busch(q, .26, .036, 'rot') for q in (.18,.42)]; back((.09,.88,1.15,'oak'), (.9,.86,1.2,'oak'), (.88,.2,.75,'slim'), (.08,.2,.7,'slim')); mensch(.7, .15, 'mint')
def h7(): # dark timber house, metal roof, tall gable window
    grund(); x, y, w, d = .22, .26, .4, .54; t = base(x, y, w, d, .2, 'holz'); roof('dachz', x, y, t, w, d, .19, 1, .035, 'holz'); F, G = L1(y), R1(x+w); pane(F, x+.1, .045, .2, .17, 3); add('glas', [(x+.09,y-.004,t+.01),(x+.31,y-.004,t+.01),(x+.2,y-.004,t+.125)], [[0,1,2]]); beam('dunkel', (x+.2,y-.008,t), (x+.2,y-.008,t+.125), .008); beam('dunkel', (x+.09,y-.008,t+.008), (x+.31,y-.008,t+.008), .01)
    door(G, y+.08, .03, h=.13, c='sonne', steps=1); pane(G, y+.24, .08, .22, .07, 3); box('holz2', x-.02, .11, .005, w+.04, .15, .022); tisch(x+.1, .18, .027); schirm(x+.1, .18, 'mint', .027); mensch(x+.28, .19, 'rot', .027); cyl('dunkel', x+.1, y+.38, t+.1, .014, .13, n=12)
    drive(.77, .42, .15, True, 'mint'); weg(.7, .3, .7, .42, .05); [cards('laub2', .06+i*.05, .06, .04, .026, 22, .014, 1.5) for i in range(13)]; back((.1,.84,1.15,'pine'), (.1,.5,.9,'pine'), (.84,.86,1.1,'pine'), (.88,.62,.8,'slim'), (.5,.92,.8,'oak'))
def h8(): # long flat bungalow with carport and pool
    grund(); x, y, w, d = .08, .5, .62, .32; box('sand2', x, y, .012, w, d, .165); box('stein', x+.4, y-.02, .012, .1, .1, .2); flachdach(x-.02, y-.05, .178, w+.04, d+.07, 'weiss', 'kies2', .028); F, G = L1(y), R1(x+w); pane(F, x+.03, .03, .34, .125, 4); door(F, x+.525, .025, h=.125, c='tuer3', steps=1, lamp=False); pane(G, y+.08, .07, .16, .08, 2)
    box('weiss', .72, .44, .155, .23, .4, .02); [beam('weiss', (a,b,.01), (a,b,.16), .014) for a in (.735,.935) for b in (.455,.825)]; box('pfl', .74, .025, .003, .19, .8, .02); auto(.835, .6, 1, 'weiss'); box('platte', .08, .12, .004, .5, .36, .017); box('wass', .13, .17, .012, .34, .15, .0125); ball('rot', .2, .22, .028, .017, .5, 12, 5); mensch(.4, .24, 'haut', .008, .8); [box(c, .13+i*.09, .37, .026, .035, .08, .007) for i, c in enumerate(('mint','weiss','oran'))]; schirm(.45, .41, 'sonne')
    hecke(.05, .06, .66, .06, .055); weg(.65, .1, .65, .46, .05); klima(.3, .66, .19, .07); back((.12,.92,.9,'slim'), (.35,.92,1,'oak'), (.62,.92,.95,'oak'))
def h9(): # storey and a half with a cross gable
    grund(); x, y, w, d = .12, .36, .64, .42; t = base(x, y, w, d, .19, 'salbei'); roof('dachb', x, y, t, w, d, .17, 0, .045, 'salbei'); F, G = L1(y), R1(x+w); box('salbei', x+.21, y-.03, .04, .22, .3, .29); roof('dachb', x+.21, y-.03, .33, .22, .3, .08, 1, .028, 'salbei'); f = L1(y-.03)
    window(f, x+.27, .22, .1, .08, bars=2, flow=True); door(f, x+.283, .035, h=.13, c='tuer2', steps=2, roof='weiss'); window(F, x+.06, .08, .09, .08, bars=2, flow=True); window(F, x+.49, .08, .09, .08, bars=2, flow=True); win_row(G, y, d, .085, 2); window(G, y+d/2-.03, .235, .06, .07); chim(x+.08, y+.25, t+.1, .11)
    weg(x+.32, .04, x+.32, .26); [zaun(a, .045, b, .045) for a, b in ((.045,.36),(.5,.955))]; blumen(.14, .27, .15, .06, 22); blumen(.6, .27, .15, .06, 22); beds(.8, .55); swing(.8, .3); back((.1,.9,1,'oak'), (.88,.9,1.1,'herbst'), (.5,.92,.8,'slim')); mensch(.68, .15, 'sonne', s=.75)
def h10(): # mono pitch roof, white and wood
    grund(); x, y, w, d = .12, .34, .56, .46; t = base(x, y, w, d, .22, 'weiss'); shed('dachz', x, y, t, w, d, .13, 'weiss'); F, G = L1(y), R1(x+w); wb('holz2', F, x+.32, .03, .24, .22, 0, .01); pane(F, x+.04, .035, .23, .17, 3); door(('l',y-.01), x+.36, .03, h=.13, c='dunkel', steps=1, lamp=False); pane(('l',y-.01), x+.47, .1, .06, .11, 1); pane(G, y+.06, .08, .12, .08, 2); pane(G, y+.26, .19, .13, .11, 2)
    [add('solar', [(x+.05+i*.1,y+.1+j*.14,t+.053+j*.0396),(x+.138+i*.1,y+.1+j*.14,t+.053+j*.0396),(x+.138+i*.1,y+.225+j*.14,t+.0884+j*.0396),(x+.05+i*.1,y+.225+j*.14,t+.0884+j*.0396)], [[0,1,2,3]]) for i in range(5) for j in range(2)]
    drive(.75, .56, .18, True, 'hblau'); box('platte', .12, .22, .004, .27, .12, .018); tisch(.2, .27, .022); mensch(.3, .27, 'oran'); weg(.52, .04, .52, .3); hecke(.05, .06, .44, .06, .045); busch(.62, .27, .035, 'weiss'); trampolin(.85, .72); back((.1,.9,1,'slim'), (.4,.92,.95,'oak'), (.62,.92,.8,'slim'))
def h11(): # small old cottage with a vegetable garden
    grund(); x, y, w, d = .2, .44, .46, .34; t = base(x, y, w, d, .16, 'putz'); roof('dachr', x, y, t, w, d, .15, 0, .045, 'putz'); F, G = L1(y), R1(x+w); door(F, x+.193, .035, h=.12, c='tuer3', steps=1, roof='holz'); [window(F, x+q, .08, .065, .07, shut='tuer3', flow=True) for q in (.065,.33)]; window(G, y+.13, .08, .07, .07, shut='tuer3'); chim(x+.06, y+.2, t+.08, .12, 'stein'); [cards('laub1', x+.43+u(-.03,.03), y-.004, .04+j*.03, .035, 26, .013, .9, -.2) for j in range(5)]
    [box('beet', .07+i*.07, .1, .012, .045, .24, .014) for i in range(4)]; [cards('laub2', .092+i*.07, .12+j*.034, .034, .016, 9, .011) for i in range(4) for j in range(7)]; weg(.43, .04, .43, .4); blumen(.52, .1, .2, .1, 34); zaun(.045, .045, .37, .045, 'holz2'); zaun(.49, .045, .955, .045, 'holz2'); mensch(.38, .22, 'hblau', h='korn'); back((.85,.3,.95,'oak'), (.87,.76,1.15,'oak'), (.1,.88,1.1,'oak'), (.45,.91,.85,'herbst')); hund(.6, .3)
def h12(): # young terrace: three narrow cubes, each a step back
    grund(); w = .29
    for i, (c, g) in enumerate((('weiss','tuer1'), ('ziegel3','sonne'), ('sand2','tuer3'))):
        x = .06+i*w; y = .3+.04*(i % 2); F = L1(y); box(c, x, y, .012, w, .46, .31+.03*(i % 2)); top = .33+.03*(i % 2); flachdach(x+.006, y, top, w-.012, .46, 'weiss' if c != 'weiss' else 'kante', 'gras' if i != 1 else 'kies2', .026); door(F, x+.03, .025, .062, .125, g, 1, lamp=False); pane(F, x+.13, .04, .12, .105, 2); pane(F, x+.05, .195, .19, .09, 3)
        weg(x+.06, .03, x+.06, y-.03, .05); hecke(x+w-.004, .05, x+w-.004, y-.03, .035, .024); (tisch if i else lambda a, b: busch(a, b, .04, 'pin'))(x+.19, .16)
    G = R1(.06+3*w); [pane(G, a, z, .1, .085, 2) for a in (.38,.6) for z in (.07,.2)]; mensch(.52, .12, 'mint'); klima(.42, .6, .37, .06); back((.12,.91,.8,'slim'), (.4,.91,.85,'oak'), (.68,.91,.8,'slim'), (.92,.9,.85,'oak'))
H = [h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12]
def turn(): # the same home, but its front looks to the right
    for m, (v, f) in B.items(): v[:] = [(1-b, 1-a, c) for a, b, c in v]
def one(i, right): ID[0] = i; GROUND[0] = 'gras'; SPOT.clear(); H[i-1](); right and turn()
def jobs(): return [(('lg' if r else 'lh')+str(i), 1, (lambda i=i, r=r: one(i, r))) for i in range(1, 13) for r in (0, 1)]
if __name__ == '__main__': main(jobs)
