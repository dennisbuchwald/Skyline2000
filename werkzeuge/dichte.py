"""Buildings per density (tile ids 320-369): old town blocks for the middle, a skyline for dense zones."""
from kit import *
import gebaeude as g
S1, S2, S3 = (*range(320, 325), *range(332, 336), *range(345, 349), *range(353, 357), *range(365, 370)), (*range(325, 332), *range(336, 342), *range(349, 353), *range(357, 360)), (*range(342, 345), *range(360, 365))
def size(i): return 1 if i in S1 else 2 if i in S2 else 3
def mansard(x, y, z, w, d, roof='slate', h=.17, bay=.2, k=None):
    """steep roof with dormers on both visible sides"""
    e = .07; add(roof, [(x-.02,y-.02,z),(x+w+.02,y-.02,z),(x+w+.02,y+d+.02,z),(x-.02,y+d+.02,z),(x+e,y+e,z+h),(x+w-e,y+e,z+h),(x+w-e,y+d-e,z+h),(x+e,y+d-e,z+h)], CF); box('roofg', x+e, y+e, z+h, w-2*e, d-2*e, .012)
    n = max(1, round(w/bay)); m = max(1, round(d/bay))
    for i in range(n): q = x+w/n*(i+.5); box('white', q-.04, y, z+.02, .08, .1, .1); box('win', q-.028, y-.006, z+.035, .056, .02, .07)
    for i in range(m): q = y+d/m*(i+.5); box('white', x+w-.1, q-.04, z+.02, .1, .08, .1); box('win', x+w-.012, q-.028, z+.035, .02, .056, .07)
    for _ in range(max(1, round(w*d*3))): box('brick', u(x+.12, x+w-.2), u(y+.12, y+d-.2), z+h, .06, .05, .1)
def alt(x, y, w, d, nf, wall, roof='slate', shop=None, base='stone', bal=True, fh=.165):
    """old town house: heavy ground floor, bands, cornice, balconies"""
    h = nf*fh; box(base, x-.012, y-.012, .02, w+.024, d+.024, .2); fac(x, y, .2, w, d, h, wall, nf, .16, fx=.42, fz=.62)
    if shop: shopfront(x, y, .02, w, d, .2, shop)
    else:
        for i in range(max(1, round(w/.17))): box('win', x+w/max(1, round(w/.17))*(i+.5)-.035, y-.02, .06, .07, .02, .1)
        for i in range(max(1, round(d/.17))): box('win', x+w+.002, y+d/max(1, round(d/.17))*(i+.5)-.035, .06, .02, .07, .1)
        box('dark', x+w/2-.045, y-.026, .02, .09, .02, .15)
    for z, t in ((.2, .02), (.2+h-.015, .035)): box('white', x-.03, y-.03, z, w+.06, d+.06, t)
    if bal:
        for f in range(1, nf):
            z = .2+f*fh; q = x+w/2-.09; box('conc', q, y-.09, z, .18, .09, .014); box('dark', q, y-.09, z+.014, .18, .008, .05)
            q = y+d/2-.09; box('conc', x+w, q, z, .09, .18, .014); box('dark', x+w+.082, q, z+.014, .008, .18, .05)
    mansard(x, y, .22+h, w, d, roof); return .22+h
def slim(H, kind, wall='white', top='white', crown=None, w=.7):
    """a narrow tower on one cell"""
    lot(1); a = (1-w)/2; box('glass2', a+.03, a+.03, .02, w-.06, w-.06, .2); [box('white', a+p, a+q, .02, .05, .05, .2) for p in (0, w-.05) for q in (0, w-.05)]
    if kind == 'glass': curtain(a, a, .22, w, w, H, wall, top, .13, .14)
    elif kind == 'bal':
        fac(a, a, .22, w, w, H, wall, None, .17, fx=.7)
        for f in range(1, round(H/.17)): z = .22+f*H/round(H/.17); box(top, a+.06, a-.07, z, w-.12, .07, .035); box(top, a+w, a+.06, z, .07, w-.12, .035)
    else: fac(a, a, .22, w, w, H, wall, None, .15, fx=.5, fz=.7, band=top)
    z = H+.22; rf(a, a, z, w, w, top, 2)
    if crown == 'box': curtain(a+.13, a+.13, z, w-.26, w-.26, .25, 'glass2', top)
    if crown == 'mast': cyl('steel', .5, .5, z, .02, .6, .004)
    [tree(q, .07, .4) for q in (.12, .5, .88)]; [tree(.93, q, .4) for q in (.3, .7)]
def ribs(x, y, z, w, d, h, c='white', bay=.15, t=.03):
    """vertical fins on both visible sides"""
    for i in range(round(w/bay)+1): box(c, x+i*w/round(w/bay)-t/2, y-.035, z, t, .04, h)
    for i in range(round(d/bay)+1): box(c, x+w-.008, y+i*d/round(d/bay)-t/2+.006, z, .04, t, h+.004)
def balconies(x, y, z, w, d, h, c='white', fh=.17):
    n = round(h/fh)
    for f in range(1, n): q = z+f*h/n; box(c, x-.03, y-.08, q, w+.11, .09, .03); box(c, x+w-.01, y-.08, q, .09, d+.1, .03); box('glass2', x-.03, y-.08, q+.03, w+.11, .008, .04); box('glass2', x+w+.072, y-.08, q+.03, .008, d+.1, .04)
def profile(cx, cy, P, m, fr=None, n=28, tw=0.):
    """round or twisted tower from (height, radius) pairs"""
    for k, ((z, r), (z2, r2)) in enumerate(zip(P, P[1:])):
        v = [(cx+q*math.cos(math.tau*i/n+tw*zz), cy+q*math.sin(math.tau*i/n+tw*zz), zz) for zz, q in ((z, r), (z2, r2)) for i in range(n)]
        add(m if fr or k % 2 else 'glass2', v, [[i, (i+1) % n, (i+1) % n+n, i+n] for i in range(n)]+[list(range(n, 2*n))])
        if fr: cyl(fr, cx, cy, z2-.012, r2*1.008, .02, n=n)
def twist(cx, cy, z, s, H, a, m='glass', fr='white', fh=.16):
    """square tower that turns on its way up"""
    n = round(H/fh)
    for f in range(n):
        for mat_, z0, h, k in ((m, z+f*fh, fh-.04, .97), (fr, z+f*fh+fh-.04, .04, 1)):
            t = a*f/n; c, q = math.cos(t)*s/2*k, math.sin(t)*s/2*k; p = [(cx-c+q, cy-q-c), (cx+c+q, cy+q-c), (cx+c-q, cy+q+c), (cx-c-q, cy-q+c)]
            add(mat_, [(*e, z0) for e in p]+[(*e, z0+h) for e in p], CF)
    return z+n*fh
def ground(n, m='walk', step=.36): lot(n, m); [(tree(.2+i*step, .1, .55), tree(n-.1, .2+i*step, .55)) for i in range(int((n-.2)/step))]
def court(cols_, roofs, nf, shop=None):
    """block edge building with a green yard"""
    lot(2); box('lawn', .55, .55, .012, .9, .9, .02); [tree(u(.7, 1.3), u(.75, 1.3), .9) for _ in range(5)]; a, t = .07, .52
    for k, (x, y, w, d) in enumerate(((a, 2-a-t, .93, t), (1.0, 2-a-t, .93, t), (2-a-t, 1.0, t, .41), (a, a+t, t, .83), (2-a-t, a+t, t, .41), (a, a, .62, t), (.69, a, .62, t), (1.31, a, .62, t))):
        alt(x, y, w, d, nf[k % len(nf)], cols_[k % len(cols_)], roofs[k % len(roofs)], shop[k % len(shop)] if shop and k > 4 else None)
def build(i):
    R.seed(i*77+5); z = 0
    # --- homes, middle: town houses wall to wall, then whole blocks around a yard
    if 320 <= i <= 324: k = i-320; lot(1); alt(.05, .07, .9, .86, [4, 4, 3, 4, 3][k], ['cream', 'pink', 'mustard', 'white', 'sky'][k], ['slate', 'tile', 'tile', 'slate', 'slate'][k], bal=k != 2)
    elif i == 325: court(['cream', 'pink', 'white', 'mustard', 'sky'], ['slate'], [4, 3, 4])
    elif i == 326: court(['white', 'mustard', 'cream', 'pink'], ['tile'], [3, 4])
    elif i == 327: court(['brick2', 'brick', 'stone'], ['slate', 'slate', 'tile'], [4])
    elif i == 328:
        lot(2, 'lawn'); [(fac(.2, y, .02, 1.6, .42, h, 'white', None, .2, fx=.7), rf(.2, y, h+.02, 1.6, .42, 'white', 4)) for y, h in ((1.35, 1.25), (.4, .9))]
        for y, h in ((1.35, 1.25), (.4, .9)): [box(['orange', 'teal', 'yellow'][(e+f) % 3], .27+e*.4, y-.08, .16+f*.18, .24, .09, .07) for e in range(4) for f in range(int(h/.18)-1)]
        rim(2, .33, .8); [tree(u(.2, 1.8), u(1.0, 1.15), .8) for _ in range(5)]; [tree(q, .15, .6) for q in (.3, .8, 1.3, 1.8)]
    elif i == 329: court(['cream', 'white', 'stone'], ['slate'], [5]); cyl('cream', 1.83, .17, .02, .22, 1.25, n=20); [cyl('win', 1.83, .17, .28+f*.165, .224, .09, n=20) for f in range(5)]; cyl('white', 1.83, .17, 1.22, .25, .05, n=20); g.dome(1.83, .17, 1.27, .23, 'copper'); cyl('gold', 1.83, .17, 1.46, .012, .16)
    elif i == 330:
        ground(2); [(fac(x, y, .02, w, d, h, c, None, .2, fx=.66, band='white'), balconies(x, y, .02, w, d, h, 'white'), rf(x, y, h+.02, w, d, 'white', 3)) for x, y, w, d, h, c in ((.2, 1.1, 1.55, .7, 1.45, 'cream'), (.2, .25, .7, .7, 1.05, 'brick2'), (1.1, .25, .65, .7, 1.2, 'stone'))]; [tree(u(.3, 1.6), u(1.2, 1.7), .6, 1.5) for _ in range(5)]
    elif i == 331:
        ground(2); fac(.24, .75, .02, 1.52, .95, 1.0, 'cream', None, .18, fx=.45, band=None); [(fac(x, .3, .02, .55, .9, 1.5, 'cream', None, .16, fx=.45), box('white', x-.03, .27, 1.5, .61, .96, .05), hip('copper', x, .3, 1.55, .55, .9, .25)) for x in (.2, 1.25)]; rf(.24, .75, 1.02, 1.52, .95, 'white', 4); [shopfront(x, .3, .02, .55, .9, .22, 'red') for x in (.2, 1.25)]
    # --- homes, dense: narrow towers first, then ever taller
    elif 332 <= i <= 335: [lambda: slim(1.9, 'bal', 'glass2', 'white'), lambda: slim(1.6, 'bal', 'cream', 'white', 'box'), lambda: slim(2.1, 'fac', 'brown', 'conc'), lambda: slim(1.75, 'glass', 'glassg', 'white', 'box')][i-332]()
    elif i == 336: ground(2, 'lawn'); fac(.4, .4, .02, 1.15, 1.15, 2.8, 'white', None, .2, fx=.7); balconies(.4, .4, .02, 1.15, 1.15, 2.8, 'white'); rf(.4, .4, 2.82, 1.15, 1.15, 'white', 4); curtain(.65, .65, 2.83, .6, .6, .22, 'glass2'); rim(2, .33, .8)
    elif i == 337: ground(2, 'lawn'); [(curtain(x, y, .02, .72, .72, h, m), ribs(x, y, .02, .72, .72, h, 'white', .24), rf(x, y, h+.02, .72, .72, 'white', 2)) for x, y, h, m in ((.25, 1.05, 3.1, 'glassg'), (1.05, .3, 2.4, 'glassg'))]; box('water', .25, .3, .02, .55, .4, .02); rim(2, .33, .7)
    elif i == 338: ground(2); fac(.35, .35, .02, 1.3, 1.3, .35, 'stone', 2, .2); shopfront(.35, .35, .02, 1.3, 1.3, .24, 'teal'); fac(.45, .45, .37, 1.1, 1.1, 2.5, 'brick2', None, .18, fx=.55); rf(.45, .45, 2.87, 1.1, 1.1, 'white', 3); fac(.65, .65, 2.87, .7, .7, .4, 'brick2', 2, .18); mansard(.65, .65, 3.27, .7, .7, 'copper', .25)
    elif i == 339: ground(2, 'lawn'); z = twist(1, 1, .02, 1.15, 4.0, 1.2, 'glass', 'white'); cyl('white', 1, 1, z, .35, .1); rim(2, .33, .8)
    elif i == 340: ground(2); profile(1, 1, [(.02+f*.17, .66+(.03 if f % 2 else 0)) for f in range(23)], 'white', n=32); rf(.75, .75, 3.78, .5, .5, 'white', 2); [tree(q, .12, .6) for q in (.4, .9, 1.4)]
    elif i == 341: ground(2); [(curtain(x, x, z_, s, s, h, 'glassb', 'white', .14, .16), box('white', x-.03, x-.03, z_+h, s+.06, s+.06, .05)) for x, z_, s, h in ((.35, .02, 1.3, 1.5), (.45, 1.57, 1.1, 1.4), (.55, 3.02, .9, 1.1))]; [tree(u(.62, 1.35), u(.6, .75), .5, 4.17) for _ in range(5)]
    elif i == 342:
        ground(3, 'lawn'); [(curtain(x, y, .02, .95, .95, h, 'glass', 'white', .14, .19), ribs(x, y, .02, .95, .95, h, 'white', .19), rf(x, y, h+.02, .95, .95, 'white', 3, k)) for x, y, h, k in ((.45, 1.6, 5.4, True), (1.6, .45, 4.6, False))]; box('white', 1.2, 1.2, 2.9, .75, .6, .22); curtain(1.2, 1.2, 2.6, .75, .6, .3, 'glass2'); rim(3, .36, .9); box('water', .4, .4, .02, .9, .6, .02)
    elif i == 343: ground(3, 'lawn'); fac(.5, .5, .02, 2, 2, .4, 'stone', 2, .22); rf(.5, .5, .42, 2, 2, 'white', 5); [tree(u(.6, 2.3), u(.6, .85), .7, .44) for _ in range(7)]; z = twist(1.5, 1.5, .43, 1.45, 5.3, 1.5, 'glassb', 'white'); cyl('steel', 1.5, 1.5, z, .03, .7, .005); rim(3, .36, .9)
    elif i == 344: ground(3); [(fac(x, y, .02, 1.0, 1.0, h, 'conc', None, .2, fx=.7), balconies(x, y, .02, 1.0, 1.0, h, 'conc', .2), rf(x, y, h+.02, 1.0, 1.0, 'conc', 3)) for x, y, h in ((.4, 1.6, 5.0), (1.6, 1.55, 4.0), (.45, .4, 3.0))]; box('lawn', 1.6, .3, .02, 1.1, 1.1, .02); [tree(u(1.7, 2.6), u(.4, 1.3), .9) for _ in range(6)]
    # --- shops, middle
    elif 345 <= i <= 348: k = i-345; lot(1); alt(.05, .07, .9, .86, [3, 4, 3, 4][k], ['white', 'cream', 'brick2', 'stone'][k], ['tile', 'slate', 'slate', 'copper'][k], ['red', 'green', 'blue', 'orange'][k], bal=False); box(['red', 'gold', 'blue', 'teal'][k], .25, .03, .24, .5, .03, .08)
    elif i == 349:
        ground(2); box('stone', .14, .2, .02, 1.7, 1.6, 1.15); ribs(.14, .2, .021, 1.7, 1.6, 1.12, 'stone', .28, .07)
        for q in range(6): box('glassb', .21+q*.283, .185, .28, .16, .03, .8); box('glassb', 1.825, .27+q*.267, .28, .03, .16, .8)
        shopfront(.14, .2, .02, 1.7, 1.6, .26, 'green'); box('white', .1, .16, 1.15, 1.78, 1.68, .05); mansard(.2, .26, 1.2, 1.58, 1.48, 'copper', .3, .3); box('gold', .6, .14, 1.02, .8, .03, .1)
    elif i == 350: ground(2); box('brick2', .2, .35, .02, 1.6, 1.4, .45); vault('glass2', .2, .35, .47, 1.6, 1.4, .5); [vault('white', .19+q*.395, .34, .47, .04, 1.42, .52) for q in range(5)]; shopfront(.2, .35, .02, 1.6, 1.4, .3, 'orange'); [awn(.25+q*.4, .2, .16, .3, c) for q, c in enumerate(('red', 'green', 'blue', 'yellow'))]
    elif i == 351: court(['stone', 'cream', 'white'], ['slate', 'copper'], [4], ['red', 'blue', 'green'])
    elif i == 352: ground(2); fac(.2, .3, .02, 1.6, 1.45, 1.35, 'white', 8, .2, fx=.5, sill='gold'); box('white', .16, .26, 1.35, 1.68, 1.53, .05); mansard(.2, .3, 1.4, 1.6, 1.45, 'slate', .32); box('red', .75, .1, .24, .5, .22, .03); [box('gold', a_, .1, .02, .02, .02, .22) for a_ in (.76, 1.22)]; [(beam('steel', (.4+q*.4, .3, 1.75), (.4+q*.4, .3, 2.05), .015), box(['red', 'blue', 'yellow', 'green'][q], .41+q*.4, .295, 1.94, .15, .01, .1)) for q in range(4)]
    # --- shops, dense
    elif 353 <= i <= 356: [lambda: slim(2.2, 'glass', 'glassb', 'white'), lambda: slim(1.9, 'fac', 'cream', 'white', 'box'), lambda: slim(2.4, 'glass', 'glass', 'dark', 'mast'), lambda: slim(1.7, 'glass', 'glass2', 'white', 'box')][i-353]()
    elif i == 357: ground(2); curtain(.35, .35, .02, 1.3, 1.3, 3.6, 'glassb', 'steel', .14, .16); add('glassb', [(.35,.35,3.62),(1.65,.35,3.62),(1.65,1.65,3.62),(.35,1.65,3.62),(.35,1.65,4.4),(1.65,1.65,4.4)], [[0,1,5,4],[1,2,5],[2,3,4,5],[3,0,4]]); [box('white', .35+q*.65-.015, .34, .02, .03, .03, 3.6) for q in range(3)]
    elif i == 358: g.tower_setback(2, 4.0, 'stone', [(1.45, .4), (1.15, .32), (.8, .28)], crown='spire')
    elif i == 359: ground(2); [(curtain(x, y, .02, s, s, h, 'glass', 'dark', .14, .16), rf(x, y, h+.02, s, s, 'dark', 2)) for x, y, s, h in ((.3, .85, .85, 3.9), (.95, .3, .7, 2.7))]; [beam('white', (.3+(k % 2)*.85, .84, .1+k*.6), (.3+((k+1) % 2)*.85, .84, .7+k*.6), .03) for k in range(6)]
    elif i == 360: # splinter of glass
        ground(3); H = 7.4; a, b = .5, 2.5
        for q in range(4): e = q*.045; add(['glass2', 'glass', 'glassb', 'glass'][q], [(a+e,a+e,.02),(b-e,a+e,.02),(b-e,b-e,.02),(a+e,b-e,.02),(1.47,1.47,H-q*.5),(1.53,1.47,H-q*.5),(1.53,1.53,H-q*.5),(1.47,1.53,H-q*.5)], CF)
        for f in range(1, 40): t = f/42; r = 1-t*.97; box('white', 1.5-r-.004, 1.5-r-.004, .02+t*H, 2*r+.008, 2*r+.008, .016)
        for t0 in (-.5, 0, .5): beam('white', (1.5+t0, .5, .02), (1.5+t0*.03, 1.47, H), .025); beam('white', (2.5, 1.5+t0, .02), (1.53, 1.5+t0*.03, H), .025)
    elif i == 361: # round and pointed
        ground(3); H = 5.6; P = [(.02+H*k/26, .78*(.80+.34*math.sin(math.pi*min(1, k/26*1.02)*.92))*(1 if k < 17 else math.sqrt(max(.004, 1-((k-17)/9.05)**2)))) for k in range(27)]; profile(1.5, 1.5, P, 'glassb', 'white', 30)
        for s_ in (1, -1):
            for j in range(10):
                for k in range(25): (z1, r1), (z2, r2) = P[k], P[k+1]; f1, f2 = j*.628+s_*k*.13, j*.628+s_*(k+1)*.13; beam('white', (1.5+r1*1.01*math.cos(f1), 1.5+r1*1.01*math.sin(f1), z1), (1.5+r2*1.01*math.cos(f2), 1.5+r2*1.01*math.sin(f2), z2), .022)
    elif i == 362: # wider at the top, garden under a glass roof
        ground(3); n = 26
        for f in range(n): t = f/n; w = 1.5+.65*t**1.6; box('glass', 1.5-w/2, 1.5-w*.36, .02+f*.17, w, w*.72, .13); box('white', 1.5-w/2-.01, 1.5-w*.36-.01, .15+f*.17, w+.02, w*.72+.02, .04)
        z = .02+n*.17; [tree(u(.7, 2.3), u(.95, 1.9), .8, z) for _ in range(9)]; vault('glass2', .45, .78, z+.02, .5, 1.5, .5, 1); vault('glass2', 2.0, .78, z+.02, .5, 1.5, .5, 1)
    elif i == 363: # bank tower with a lit pyramid
        ground(3); fac(.45, .45, .02, 2.1, 2.1, .5, 'stone', 2, .25, 'glassb'); rf(.45, .45, .52, 2.1, 2.1, 'white', 5); fac(.65, .65, .52, 1.7, 1.7, 4.8, 'steel', None, .19, 'glassb', fx=.72, fz=.66, sill=None, lit=.06); box('white', .62, .62, 5.32, 1.76, 1.76, .06); taper('glass2', .7, .7, 5.38, 1.6, 1.6, .85, .03); [beam('white', (p, q, 5.38), (1.5, 1.5, 6.24), .025) for p, q in ((.7, .7), (2.3, .7), (2.3, 2.3), (1.5, .7), (2.3, 1.5))]
    elif i == 364: # three towers on one base
        ground(3); curtain(.4, .4, .02, 2.2, 2.2, .45, 'glass2'); rf(.4, .4, .47, 2.2, 2.2, 'white', 6); [(curtain(x, y, .48, .85, .85, h, m, 'white', .14, .17), rf(x, y, h+.5, .85, .85, 'white', 2, k)) for x, y, h, m, k in ((.5, 1.6, 5.2, 'glassb', True), (1.6, 1.5, 4.2, 'glass', False), (.6, .5, 3.0, 'glassg', False))]
    # --- industry: a farm yard feel for light zones, stacked works for dense ones
    elif i == 365: lot(1, 'lawn'); box('redroof', .15, .35, .02, .7, .5, .26); gable('slate', .15, .35, .28, .7, .5, .24, 0, .04, 'redroof'); box('white', .4, .34, .02, .2, .02, .18); cyl('steel', .13, .2, .02, .09, .42, n=16); ball('steel', .13, .2, .44, .09, .7, 14, 7); box('dirt', .35, .05, .012, .5, .28, .012); [box('mustard', .45+q*.14, .1, .02, .1, .1, .08) for q in range(3)]
    elif i == 366: lot(1, 'dirt'); box('board', .1, .5, .02, .8, .4, .22); gable('tile', .1, .5, .24, .8, .4, .16, 0, .05, 'board'); [cyl('trunk', .2+q*.09, .1, .05+.07*(q % 2), .035, .001) or beam('board', (.15, .12+q*.07, .05), (.65, .12+q*.07, .05), .06) for q in range(4)]; box('orange', .75, .15, .02, .14, .2, .1); tree(.93, .93, .7)
    elif i == 367: lot(1, 'lawn'); [(box('white', .1+q*.29, .15, .02, .25, .7, .1), vault('glass2', .1+q*.29, .15, .12, .25, .7, .11, 1)) for q in range(3)]; tree(.93, .06, .5); tree(.06, .93, .6)
    elif i == 368: lot(1, 'lot'); fac(.1, .25, .02, .8, .65, .75, 'brick', 4, .2, fx=.65); rf(.1, .25, .77, .8, .65, 'brick', 3); stack(.75, .75, 1.25, .05); box('dark', .3, .24, .02, .25, .02, .16)
    elif i == 369: lot(1, 'lot'); fac(.1, .4, .02, .8, .5, .55, 'grey', 3, .2, fx=.7); saw(.1, .4, .57, .8, .5, 2); tank(.25, .2, .11, .5, 'steel'); tank(.55, .2, .11, .5); beam('metal', (.25, .2, .5), (.55, .2, .5), .03)
