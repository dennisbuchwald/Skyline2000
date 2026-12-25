"""Own designs for tile ids 112-255 (function and footprint follow the rules, the look is new)."""
from kit import *
import kit
def lawn1(p='walk'): lot(1, 'lawn')
def H1(wall, roof, w=.5, d=.5, nf=2, ax=1, garage=False, pool=False, wing=False):
    lot(1, 'lawn'); x, y = .2, .26; h = .16*nf
    fac(x, y, .02, w, d, h, wall, nf, .17, fx=.45, fz=.52); gable(roof, x, y, h+.02, w, d, .2, ax, wall=wall)
    if wing: fac(x+w-.02, y+.18, .02, .2, .3, .17, wall, 1); gable(roof, x+w-.02, y+.18, .19, .2, .3, .1, 0, wall=wall)
    box('brick', x+.09, y+d*.65, h+.05, .07, .07, .2); box('dark', x+w*.42, y-.012, .02, .08, .03, .12); box('white', x+w*.32, y-.1, .14, .2, .11, .015)
    box('walk', x+w*.4, .03, 0, .1, y-.03, .027)
    if garage: box(wall, .74, .5, .02, .2, .28, .14); gable(roof, .74, .5, .16, .2, .28, .08, 1, .02); box('white', .765, .49, .02, .15, .02, .1); box('road', .75, .03, 0, .18, .47, .027); car(.84, .25, 1)
    else: box('road', .8, .03, 0, .14, .5, .027); (R.random() < .8) and car(.87, .28, 1)
    if pool: box('white', .1, .8, 0, .34, .15, .027); box('water', .12, .82, 0, .3, .11, .03)
    else: tree(.13, .88, .9)
    tree(.88, .9, 1); tree(.1, .12, .5); tree(.6, .92, .7)
def ROW(cols, roofs):
    lot(1, 'lawn'); n = len(cols); w = .84/n
    for i, c in enumerate(cols):
        h = .42+.03*(i % 2); fac(.08+i*w, .28, .02, w, .48, h, c, 2, .14, fx=.5); gable(roofs[i % len(roofs)], .08+i*w, .28, h+.02, w, .48, .15, 1, .01, c)
        box('dark', .08+i*w+w*.35, .268, .02, .07, .03, .12); box('walk', .08+i*w+w*.33, .03, 0, .09, .25, .027); box('brick', .1+i*w, .55, h, .05, .06, .2)
    for q in (.12,.38,.64,.9): tree(q, .9, .7)
    tree(.95, .13, .45)
def SHOP(wall, c, h=.24, hi=0, sign=None):
    lot(1); fac(.12, .22, .02, .76, .62, h+hi, wall, max(1, round((h+hi)/.2)), .2); shopfront(.12, .22, .02, .76, .62, .2, c); rf(.12, .22, .02+h+hi, .76, .62, wall, 3)
    if sign: box(sign, .3, .2, h+hi+.03, .4, .03, .1)
    tree(.1, .1, .5); tree(.9, .1, .5)
def PETROL():
    lot(1, 'lot'); box('white', .45, .5, .02, .45, .36, .2); box('glass2', .48, .49, .05, .4, .02, .12); rf(.45, .5, .22, .45, .36, 'red', 1)
    for a in ((.2,.16),(.2,.36),(.62,.16),(.62,.36)): box('steel', a[0], a[1], .02, .03, .03, .26)
    box('white', .1, .1, .28, .65, .34, .05); box('red', .095, .095, .295, .66, .35, .02); box('yellow', .35, .2, .02, .05, .1, .09); box('yellow', .5, .2, .02, .05, .1, .09); car(.27, .26, 1); car(.88, .25, 1); beam('steel', (.08,.8,0), (.08,.8,.4), .025); box('red', .02, .78, .36, .12, .04, .12)
def OFF1(h, style):
    lot(1); a, w = .16, .68
    if style == 'g': curtain(a, a, .02, w, w, h, 'glass2')
    elif style == 'b': fac(a, a, .02, w, w, h, 'brick2', None, .17)
    else: fac(a, a, .02, w, w, h, 'cream', None, .15, fx=.7)
    shopfront(a, a, .02, w, w, .17, 'teal'); rf(a, a, h+.02, w, w, 'conc', 3)
    for q in (.07,.35,.65,.93): tree(q, .07, .45)
def IND1(k):
    lot(1, 'lot')
    if k == 0: box('brick2', .1, .3, .02, .6, .55, .26); saw(.1, .3, .28, .6, .55, 3); tank(.84, .75, .1, .3)
    if k == 1: fac(.1, .4, .02, .7, .45, .24, 'brick', 1); rf(.1, .4, .26, .7, .45, 'brick', 2); stack(.25, .7, .62, .045); tank(.85, .2, .08, .22, 'steel')
    if k == 2: box('conc', .1, .3, .02, .75, .55, .2); vault('blueroof', .1, .3, .22, .75, .55, .13); box('dark', .3, .29, .02, .2, .02, .15); box('orange', .6, .1, .02, .1, .12, .08)
    if k == 3: tank(.28, .65, .17, .4); tank(.68, .7, .17, .32, 'steel'); box('beige', .15, .15, .02, .6, .22, .2); rf(.15, .15, .22, .6, .22, 'beige', 2); beam('metal', (.28,.65,.3), (.68,.7,.3), .035)
    if k == 4: box('steel', .1, .25, .02, .8, .6, .16); gable('redroof', .1, .25, .18, .8, .6, .13, 0, .02, 'steel'); box('dark', .895, .4, .02, .02, .2, .13)
    if k == 5:
        for i in range(9): box(R.choice(['red','blue','orange','green','white']), .12+(i%3)*.27, .2+(i//3)*.22, .02+(.1 if R.random() < .3 else 0), .24, .1, .1)
        box('conc', .5, .82, .02, .35, .12, .14)
    if k == 6:
        for i in range(4): box('board', .15+i*.18, .5, .02, .13, .35, u(.06,.14))
        box('yellow', .2, .15, .02, .2, .12, .1); box('conc', .6, .12, .02, .28, .22, .17); rf(.6, .12, .19, .28, .22, 'conc', 1)
    if k == 7: cyl('sand', .3, .6, .02, .22, .18, .02); cyl('dark', .7, .65, .02, .2, .15, .02); box('metal', .2, .15, .02, .22, .18, .2); beam('yellow', (.35,.25,.2), (.65,.6,.3), .05)
def park1(): lot(1, 'lawn'); box('walk', .43, .03, 0, .13, .94, .026); cyl('water', .27, .5, 0, .15, .028); [tree(u(.1,.9), v, u(.8,1.1)) for v in (.12,.3,.7,.85) for _ in range(2)]; box('board', .62, .5, .02, .16, .05, .03)
def B2(wall, h, roofc=None, style='f', shop=None, m='lawn', pad=False, w=1.4, d=1.4, band=None, **k):
    lot(2, m); x = (2-w)/2; y = .34
    if style == 'c': curtain(x, y, .02, w, d, h, wall, k.get('fr','white'))
    else: fac(x, y, .02, w, d, h, wall, None, k.get('bay',.2), fx=k.get('fx',.55), band=band, sill=k.get('sill','white'))
    if shop: shopfront(x, y, .02, w, d, .24, shop)
    else: box('walk', .85, .03, 0, .3, .32, .027); box('teal', .85, y-.14, .2, .3, .15, .02); box('glass2', .9, y-.012, .03, .2, .02, .15)
    if roofc: hip(roofc, x, y, h+.02, w, d, .3)
    else: rf(x, y, h+.02, w, d, k.get('par','white'), 6, pad)
    rim(2, .33, .8); [tree(1.88, q, .6) for q in (.2,.7,1.2)]; [tree(q, .13, .55) for q in (.2,.55,1.45,1.8)]
def garden2(houses, wl, rl, pool=True):
    lot(2, 'lawn'); box('road', .92, .03, 0, .18, 1.2, .026)
    for i, (x, y) in enumerate(houses):
        c = wl[i % len(wl)]; fac(x, y, .02, .6, .5, .34, c, 2, .17, fx=.48); hip(rl[i % len(rl)], x, y, .36, .6, .5, .2) if i % 2 else gable(rl[i % len(rl)], x, y, .36, .6, .5, .2, wall=c); box('brick', x+.1, y+.3, .4, .06, .06, .18)
    if pool: box('white', .75, 1.42, 0, .5, .42, .026); box('water', .8, 1.47, 0, .4, .32, .03)
    rim(2, .3, .9); [tree(u(.1,1.9), .12, .5) for _ in range(5)]; car(1.0, .3, 1); car(1.0, .7, 1)
def tower_setback(n, H, wall, steps, g=None, fr='white', crown=None, m='walk', shop='teal'):
    lot(n, m); c = n/2; z = .02
    for i, (s, k) in enumerate(steps):
        h = H*k; x = c-s/2
        curtain(x, x, z, s, s, h, g, fr, .14, .17) if g else fac(x, x, z, s, s, h, wall, None, .19, fx=.55)
        z += h; rf(x, x, z, s, s, wall or fr, 2 if i < len(steps)-1 else 4)
    if shop: shopfront(c-steps[0][0]/2, c-steps[0][0]/2, .02, steps[0][0], steps[0][0], .24, shop)
    if crown == 'spire': cyl('steel', c, c, z, .07, H*.12, .05); cyl('steel', c, c, z+H*.1, .02, H*.2, .003)
    if crown == 'pyr': s = steps[-1][0]*.8; taper('copper', c-s/2, c-s/2, z, s, s, s*.8, .05)
    for i in range(int(n/.35)): q = .2+i*.35; tree(q, .1, .6); tree(n-.1, q, .6); tree(.1, q, .6)
    return z
def IND2(k):
    lot(2, 'lot')
    if k == 0: vault('steel', .2, .3, .02, 1.5, .65, .4); vault('blueroof', .2, 1.05, .02, 1.5, .65, .4); box('dark', 1.69, .45, .02, .02, .3, .22); box('conc', .3, .1, .02, .5, .15, .15)
    if k == 1: tank(.6, .75, .42, .4, 'orange'); tank(1.45, 1.4, .24, .8); tank(1.45, .8, .24, .8, 'white'); tank(.75, 1.55, .3, .45, 'steel'); box('conc', .9, .15, .02, .8, .3, .2); beam('metal', (.6,.75,.45), (1.45,1.4,.7), .05)
    if k == 2: fac(.2, .5, .02, 1.5, .8, .4, 'beige', 2); rf(.2, .5, .42, 1.5, .8, 'beige', 5); box('brick2', .3, 1.35, .02, .9, .45, .6); rf(.3, 1.35, .62, .9, .45, 'brick2', 2); stack(1.55, 1.6, .95, .06)
    if k == 3: fac(.2, .7, .02, 1.1, .9, .3, 'white', 1); rf(.2, .7, .32, 1.1, .9, 'teal', 5); tank(1.6, 1.5, .18, .7, 'teal'); tank(1.6, 1.0, .18, .7, 'teal'); [car(.3+i*.25, .35, 1) for i in range(6)]
    if k == 4: box('brick2', .2, .5, .02, 1.5, 1.2, .35); saw(.2, .5, .37, 1.5, 1.2, 4); [stack(.4+i*.4, 1.78, .85, .05) for i in range(3)]; tank(1.75, .3, .12, .3)
    if k == 5: fac(.2, .5, .02, 1.4, 1.2, .42, 'brick', 2); rf(.2, .5, .44, 1.4, 1.2, 'brick', 4); fac(.5, .9, .44, .7, .7, .3, 'brick2', 1); rf(.5, .9, .74, .7, .7, 'brick2', 1); [stack(1.78, .8+i*.4, 1.1, .06) for i in range(3)]
    if k == 6: box('grey', .2, .45, .02, 1.6, .7, .5); saw(.2, .45, .52, 1.6, .7, 2, 'blueroof'); fac(.2, 1.2, .02, 1.6, .6, .35, 'conc', 2); rf(.2, 1.2, .37, 1.6, .6); [stack(.5+i*.45, 1.5, 1.15, .065, 'steel') for i in range(3)]
    if k == 7: fac(.15, .4, .02, 1.65, 1.35, .55, 'grey', 2, .25); rf(.15, .4, .57, 1.65, 1.35, 'dark', 5); [stack(.4+i*.4, 1.4, 1.35, .07, 'conc') for i in range(3)]; box('yellow', .3, .15, .02, .3, .14, .1)
def SITE(n, k):
    lot(n, 'dirt'); fence(n, 'yellow', .06)
    if k == 0:
        for i in range(4):
            for j in range(3): cyl('conc', n*.2+i*n*.18, n*.3+j*n*.2, 0, .03, .2, n=8)
        box('conc', n*.15, n*.25, 0, n*.62, n*.5, .05)
    else:
        nf = k+1; w = n*.6
        for f in range(nf+1): box('conc', n*.18, n*.3, .02+f*.24, w, w*.8, .03)
        for f in range(nf):
            for i in range(5):
                for a in (0, w*.8-.04): box('conc', n*.18+i*(w-.04)/4, n*.3+a, .02+f*.24, .04, .04, .24)
                if 0 < i < 4: box('conc', n*.18+w-.04, n*.3+i*(w*.8-.04)/4, .02+f*.24, .04, .04, .24)
        box('board', n*.2, n*.28, .05, w*.5, .02, .2)
    if k: crane(n*.86, n*.86, .5+n*.35, n*.55, 'yellow' if k % 2 else 'red')
    box('yellow', n*.12, .15, .02, .25, .14, .1); box('dark', n*.12+.03, .14, .02, .2, .16, .04); cyl('dirt', n*.72, n*.15+.05, .01, .16, .12, .02); [box('board', n*.45+i*.02, .12+i*.06, .02, .26, .05, .05) for i in range(3)]; box('blue', n*.88, n*.2, .02, .1, .25, .11)
def DEAD(n, h):
    lot(n, 'burnt'); w = n*.68; x = n*.16; fac(x, x, .02, w, w, h, 'burnt', None, .2, 'dark', sill=None, lit=0); rf(x, x, h+.02, w, w, 'burnt', 3)
    for _ in range(14): box(R.choice(['board','burnt','grey']), u(.1,n-.2), u(.08,.2), .02, u(.05,.14), u(.04,.08), u(.03,.07)); 
    for i in range(int(h*9)): (box('board', x+u(0,w-.14), x-.014, u(.05,h-.1), .13, .02, .1) if i % 2 else box('board', x+w-.006, x+u(0,w-.14), u(.05,h-.1), .02, .13, .1))
def ELL(n, wall, h, wing, roofc=None, m='lawn', **k):
    lot(n, m); a = n*.13; t = n*wing
    for q in ((a, n-a-t, n-2*a, t), (a, a+.1, t, n-2*a-t-.1)): 
        fac(q[0], q[1], .02, q[2], q[3]+.001, h, wall, None, .21, **k); hip(roofc, q[0], q[1], h+.02, q[2], q[3], .22) if roofc else rf(q[0], q[1], h+.02, q[2], q[3], 'white', 4)
def cols(x, y, w, h, k, m='white', z=.02):
    for i in range(k): cyl(m, x+i*w/(k-1), y, z, .035, h, n=10)
    box(m, x-.06, y-.07, z+h, w+.12, .16, .06); box(m, x-.08, y-.12, 0, w+.16, .2, .035)
def parking(x, y, k, rows=2):
    box('lot', x, y, 0, k*.13, .5*rows, .024)
    for r in range(rows):
        for i in range(k):
            box('line', x+i*.13, y+r*.5+.05, 0, .008, .2, .026); (R.random() < .7) and car(x+i*.13+.065, y+r*.5+.15, 1)
def smokeplant(col, roof='grey', st=3, sc='conc', extra=None):
    lot(4, 'lot'); fac(.4, 1.3, .02, 2.5, 1.6, .85, col, 3, .28); rf(.4, 1.3, .87, 2.5, 1.6, roof, 8); box(roof, .8, 1.7, .88, 1.6, .9, .4); rf(.8, 1.7, 1.28, 1.6, .9, 'steel', 3); fac(.4, .8, .02, 1.5, .5, .4, 'white', 2); rf(.4, .8, .42, 1.5, .5)
    for i in range(st): stack(.7+i*.75, 3.35, 2.5, .13, sc)
def dome(x, y, z, r, m): ball(m, x, y, z, r, .9, 28, 8, half=True)
def build(i):
    R.seed(i*77+5); L = lot
    if i == 13: park1()
    elif 112 <= i <= 123: [lambda: H1('white','tile',.44,.42,1), lambda: H1('sky','slate',.46,.4,1,0), lambda: H1('mustard','tile',.42,.44,1),
        lambda: H1('brick2','slate',.5,.45,2), lambda: H1('white','slate',.5,.45,2,0), lambda: H1('teal','tile',.48,.46,2), lambda: H1('brick','slate',.48,.46,2,1,True), lambda: H1('cream','tile',.5,.46,2,0,True),
        lambda: ROW(['brick','cream','teal'],['slate']), lambda: ROW(['mustard','brick2','sky'],['slate','tile']), lambda: H1('white','slate',.5,.42,2,0,True,True), lambda: H1('stone','slate',.52,.42,2,1,False,True,True)][i-112]()
    elif i == 124: PETROL()
    elif 125 <= i <= 127: SHOP(['brick2','cream','white'][i-125], ['green','red','blue'][i-125], .24, [.25,0,0][i-125], ['neon','red','blue'][i-125])
    elif i == 128: OFF1(.75,'c')
    elif i == 129: OFF1(1.15,'g')
    elif i == 130: SHOP('brick','red',.24,.28)
    elif i == 131: OFF1(.85,'b')
    elif 132 <= i <= 139: IND1(i-132)
    elif i == 140: garden2([(.15,.3),(1.22,.3),(.12,1.15)], ['cream','white','sky'], ['tile','slate'])
    elif i == 141: ELL(2,'brick',.5,.27,'slate'); rim(2,.34,.8); cyl('water',1.2,.75,0,.2,.03); [tree(u(.9,1.8),u(.2,1),.8) for _ in range(7)]
    elif i == 142: garden2([(.15,.25),(1.22,.25),(.15,1.05),(1.22,1.05)], ['cream','pink','white'], ['tile'], False)
    elif i == 143: fac(0,0,-9,.1,.1,.1,'white') ; B2('brick',.75,'slate',w=1.3,d=1.25)
    elif i == 144: L(2,'lawn'); fac(.2,1.05,.02,1.55,.6,1.05,'brick2',None,.2); rf(.2,1.05,1.07,1.55,.6,'white',4); fac(.35,.3,.02,1.35,.5,.75,'teal',None,.2); rf(.35,.3,.77,1.35,.5,'white',3); rim(2,.33,.8)
    elif i == 145:
        L(2,'lawn'); fac(.3,.9,.02,1.4,.6,1.5,'white',None,.2,fx=.7)
        for f in range(8):
            for q in range(4): box('steel',.36+q*.35,.8,.15+f*.18,.22,.1,.04)
        rf(.3,.9,1.52,1.4,.6,'white',5); box('white',.5,.3,0,.6,.35,.026); box('water',.55,.34,0,.5,.27,.03); rim(2,.33,.9); [tree(1.8,q,.8) for q in (.2,.5,.8)]
    elif i == 146: B2('cream',2.2,w=1.25,d=1.25,band='white')
    elif i == 147: B2('brown',2.25,w=1.3,d=1.3,band='conc',fx=.62)
    elif i == 148: L(2,'lot'); box('white',.3,.9,.02,1.3,.85,.3); shopfront(.3,.9,.02,1.3,.85,.26,'red'); rf(.3,.9,.32,1.3,.85,'red',5); box('red',.7,.86,.36,.5,.04,.16); parking(.35,.1,10,1); rim(2,.4,.6,('l',))
    elif i == 149: L(2,'lot'); box('cream',.2,.8,.02,1.6,1,.38); shopfront(.2,.8,.02,1.6,1,.3,'orange'); rf(.2,.8,.4,1.6,1,'white',8); parking(.3,.1,11,1)
    elif i == 150: B2('brick2',.6,shop='green',m='walk')
    elif i == 151: L(2,'lawn'); ball('glass2',.65,.8,.02,.42,1,24,8,half=True); ball('glass2',1.35,1.2,.02,.52,1,24,8,half=True); ball('glass2',.7,1.5,.02,.32,1,24,8,half=True); box('white',.9,.3,.02,.6,.4,.25); rf(.9,.3,.27,.6,.4,'white',2); [tree(u(.1,1.9),u(.08,.2),.6) for _ in range(6)]; rim(2,.4,.7)
    elif i == 152: B2('stone',.72,'copper',shop='blue',m='walk')
    elif i == 153: B2('brick',1.05,shop='red',m='walk',band='white')
    elif i == 154: tower_setback(2,1.75,'brick2',[(1.5,.42),(1.1,.33),(.72,.25)],crown='pyr')
    elif i == 155: L(2); [(curtain(a,b,.02,s,s,h,'glass','white'),rf(a,b,h+.02,s,s,'white',3)) for a,b,s,h in ((.3,.95,.8,1.7),(.95,.75,.75,1.25),(.35,.3,.65,.85))]; rim(2,.4,.6); [tree(q,.1,.55) for q in (.3,.8,1.3,1.8)]
    elif i == 156: B2('cream',2.0,w=1.35,d=1.3,m='walk',fx=.4,shop='teal')
    elif i == 157: tower_setback(2,2.5,None,[(1.4,.8),(1.05,.2)],'glassb','white','spire')
    elif 158 <= i <= 165: IND2(i-158)
    elif 166 <= i <= 169: SITE(2,i-166)
    elif 170 <= i <= 173: DEAD(2,[.6,.9,1.2,1.7][i-170])
    elif i == 174: L(3,'lawn'); cyl('white',1.5,1.55,.02,.85,1.7,n=8); [cyl('win',1.5,1.55,.1+f*.18,.862,.09,n=8) for f in range(9)]; cyl('roofg',1.5,1.55,1.72,.8,.02,n=8); rf(1.2,1.25,1.74,.6,.6,'white',0,True); fac(.5,.4,.02,2,.5,.3,'white',1); rf(.5,.4,.32,2,.5,'teal',5); rim(3,.36,1); [tree(2.88,q,.8) for q in (.3,.8,1.3,1.8,2.3)]
    elif i == 175: L(3,'lawn'); fac(.55,.7,.02,1.7,1.6,2.3,'cream',None,.21,band='white'); rf(.55,.7,2.32,1.7,1.6,'white',6); [tree(q,.2,.9) for q in (.3,.7,1.1,1.5)]; parking(1.9,.1,7,1); rim(3,.36,1)
    elif i == 176:
        L(3,'lawn')
        for k,(a,b) in enumerate(((.3,.4),(1.65,.4),(.3,1.6),(1.65,1.6))): fac(a,b,.02,1.05,.75,.5,['cream','brick2','white','brick'][k],3,.18); hip('tile',a,b,.52,1.05,.75,.28)
        cyl('water',1.5,1.38,0,.13,.03); rim(3,.33,.9); [tree(1.5,q,.7) for q in (.2,.6,.9,1.8,2.3)]
    elif i == 177: L(3,'lawn'); [(curtain(a,b,.02,1,.8,h,g,'white'),rf(a,b,h+.02,1,.8,'white',3)) for a,b,h,g in ((.4,1.4,2.45,'glass2'),(1.35,.85,1.7,'glass2'))]; box('white',.35,.3,0,.85,.5,.026); box('water',.4,.35,0,.75,.4,.03); rim(3,.36,1); [tree(2.85,q,.9) for q in (.2,.6,1.9,2.4)]
    elif i == 178: L(3,'lawn'); [(fac(.3+f*.22,.4+f*.2,.02+f*.24,2.3-f*.44,2.2-f*.4,.24,'brick2',1,.24,fx=.8,sill=None),rf(.3+f*.22,.4+f*.2,.26+f*.24,2.3-f*.44,2.2-f*.4,'brick',2)) for f in range(4)]; [tree(u(.4,2.5),.52,.35,.27) for _ in range(8)]; rim(3,.36,.9)
    elif i == 179: tower_setback(3,2.35,None,[(1.9,1)],'glass','dark')
    elif i == 180: ELL(3,'cream',.55,.22,'copper','walk'); cyl('water',1.9,1.1,0,.35,.04); cyl('white',1.9,1.1,0,.06,.2); [tree(1.4+k%4*.4,.3+(k//4)*1.35,.7) for k in range(8)]
    elif i == 181: L(3); fac(.35,.6,.02,2.2,1.9,1.05,'brick2',None,.22,band='cream'); rf(.35,.6,1.07,2.2,1.9,'cream',7); box('red',.45,.42,.3,.16,.16,1.65); [box('yellow',.47,.41,.42+k*.25,.12,.18,.12) for k in range(6)]; box('dark',.7,.3,.32,1.6,.3,.07); box('winlit',.72,.29,.34,1.56,.02,.03); rim(3,.36,.6); [tree(2.88,q,.7) for q in (.3,.9,1.5,2.1)]
    elif i == 182: L(3,'lot'); [parking(.2,.2+k*1.0,19,2) for k in range(2)]; beam('steel',(2.4,2.6,0),(2.4,2.6,.7),.06); box('white',1.8,2.56,.55,1.0,.07,.55); box('magenta',1.84,2.545,.59,.92,.02,.47); box('white',.3,2.4,.02,.7,.35,.2); rf(.3,2.4,.22,.7,.35,'red',2)
    elif i == 183: tower_setback(3,3.35,None,[(1.85,.93),(1.4,.07)],'glass2','white')
    elif i == 184: z=tower_setback(3,3.5,'cream',[(2,.35),(1.55,.35),(1.1,.2),(.7,.1)],crown='spire')
    elif i == 185: L(3); [(box('white',.4,.4,.02+f*.24,2.2,2.2,.1),box('glass',.45,.45,.12+f*.24,2.1,2.1,.14)) for f in range(6)]; rf(.4,.4,1.48,2.2,2.2,'white',9); [tree(q,.15,.9) for q in (.3,.8,1.3,1.8,2.3,2.8)]; [tree(2.85,q,.9) for q in (.5,1.1,1.7,2.3)]
    elif i == 186: z=tower_setback(3,2.35,'stone',[(2.1,.4),(1.6,.4),(1.05,.2)]); dome(1.5,1.5,z,.42,'copper'); cyl('gold',1.5,1.5,z+.36,.03,.3,.005); [cyl('copper',a,b,.96,.13,.3,.01) for a in (.55,2.45) for b in (.55,2.45)]
    elif i == 187: L(3); curtain(.45,1.1,.02,1.3,1.4,3.6,'glass','steel'); rf(.45,1.1,3.62,1.3,1.4,'steel',3,True); curtain(1.5,.6,.02,1.1,1.3,2.3,'glassb','white'); rf(1.5,.6,2.32,1.1,1.3,'white',4); fac(.4,.4,.02,1.1,.7,.7,'white',None,.2,fx=.75); rf(.4,.4,.72,1.1,.7,'white',3); box('blue',.6,1.08,3.7,1.0,.04,.22); rim(3,.36,.7); [tree(2.88,q,.7) for q in (.3,.8,1.4,2)]; [tree(q,.14,.6) for q in (.4,1,1.6,2.2)]
    elif i == 188: L(3,'lot'); [sphere_tank(a,b,.32) for a,b in ((.6,.7),(1.4,.55),(.6,1.5))]; tank(1.75,1.85,.6,.4,'teal'); box('conc',2.2,.4,.02,.5,.9,.25); rf(2.2,.4,.27,.5,.9,'conc',3); tank(.55,2.4,.25,.5); beam('metal',(.6,.7,.4),(1.75,1.85,.45),.05)
    elif i == 189: L(3,'lot'); fac(.35,.5,.02,2.2,1.6,.85,'brick',3,.26); rf(.35,.5,.87,2.2,1.6,'dark',7); box('grey',.7,.9,.88,1.3,.8,.35); rf(.7,.9,1.23,1.3,.8,'steel',2); [stack(.6+k*.55,2.45,2.0,.1,'brick2') for k in range(4)]
    elif i == 190: L(3,'lot'); box('dark',.3,.4,.02,1.3,1.0,.5); saw(.3,.4,.52,1.3,1,3,'steel'); box('grey',1.4,1.4,.02,1.2,1.2,.7); rf(1.4,1.4,.72,1.2,1.2,'grey',6); tank(.7,2.1,.4,.7,'rust'); beam('yellow',(.7,2.1,.75),(1.6,1.8,.9),.08); tank(2.3,.7,.25,.5); stack(2.7,2.7,1.3,.07,'steel'); [cyl('dark',1.9+k*.25,.35,.01,.13,.1,.01) for k in range(3)]
    elif i == 191: L(3,'lot'); fac(.3,.6,.02,1.7,.9,.5,'white',2,.24); rf(.3,.6,.52,1.7,.9,'blue',6); box('steel',.3,1.6,.02,2.2,.95,.4); gable('blueroof',.3,1.6,.42,2.2,.95,.25,0,.02,'steel'); tank(2.45,1.0,.24,.75); tank(2.45,.45,.2,.55,'steel'); stack(.25,2.75,1.3,.07,'steel')
    elif i == 192: L(3,'lot'); [(box('cream',.25,.3+k*.82,.02,2.4,.74,.3),vault('steel',.25,.3+k*.82,.32,2.4,.74,.24),box('dark',2.645,.5+k*.82,.02,.02,.34,.24)) for k in range(3)]
    elif i == 193: L(3,'lot'); [(box('white',a,b,.02,1.1,.95,.28),gable('redroof',a,b,.3,1.1,.95,.2,0,.03,'white'),box('dark',a+1.095,b+.3,.02,.02,.3,.2)) for a,b in ((.2,.4),(.2,1.6),(1.6,1.0))]; [box(R.choice(['red','blue','orange','green']),1.6+k%4*.28,.2+(k//4)*.18,.02,.25,.1,.1) for k in range(12)]
    elif i in (194,195): SITE(3,[3,1][i-194])
    elif i in (196,197): DEAD(3,[1.5,2.1][i-196])
    elif i in (198,199): L(1,'conc'); box('conc',.15,.2,.02,.7,.6,.4); box('water',.3,.19,.02,.4,.03,.3); rf(.15,.2,.42,.7,.6,'steel',2)
    elif i == 200: cyl('conc',.5,.5,0,.09,.03); cyl('white',.5,.5,0,.035,1.05,.018); box('white',.47,.44,1.03,.06,.13,.05); [beam('white',(.5,.42,1.06),(.5+.48*math.cos(a),.42,1.06+.48*math.sin(a)),.026) for a in (.5,.5+2.094,.5+4.189)]
    elif i == 201: smokeplant('brick2','white',2,'white'); [tank(3.4,.6+k*.55,.23,.6) for k in range(3)]; [sphere_tank(.6+k*.7,.45,.24) for k in range(2)]
    elif i == 202: smokeplant('blueroof','steel',2,'steel'); tank(3.3,2.6,.55,.8); tank(3.3,1.3,.45,.6,'orange'); [box('metal',2.3+k*.12,.3,.02,.05,.6,.4+k*.1) for k in range(5)]
    elif i == 203:
        L(4,'lawn'); box('lot',.2,.2,0,3.6,2.2,.022); fac(.5,1.0,.02,1.5,1.2,.8,'white',3,.3); rf(.5,1.0,.82,1.5,1.2,'white',5); cyl('conc',2.6,.95,.02,.42,.6); dome(2.6,.95,.6,.42,'conc')
        for a,b in ((1.0,3.0),(2.7,2.9)):
            pr=[(.72,0),(.6,.4),(.5,.8),(.46,1.15),(.5,1.5)]; [cyl('conc',a,b,z0,r0,z1-z0,r1,n=36) for (r0,z0),(r1,z1) in zip(pr,pr[1:])]; cyl('dark',a,b,1.49,.45,.02,n=36); EM.append((a,b,1.6))
        rim(4,.36,.8); parking(.5,.3,10,1)
    elif i == 204:
        L(4,'sand')
        for a in range(5):
            for b in range(4):
                x,y=.25+a*.72,.4+b*.9
                if a==2 and b in(1,2): continue
                add('glassb',[(x,y,.06),(x+.6,y,.06),(x+.6,y+.5,.34),(x,y+.5,.34)],[[0,1,2,3]]); [beam('white',(x+k*.15,y-.002,.065),(x+k*.15,y+.5,.35),.012) for k in range(5)]; beam('steel',(x+.3,y+.4,0),(x+.3,y+.4,.28),.03)
        cyl('white',2,2.1,0,.2,1.3,.14); cyl('gold',2,2.1,1.25,.24,.16); box('white',1.75,1.45,.02,.5,.4,.25)
    elif i == 205: L(4,'lawn'); cyl('conc',1.8,2.1,0,.4,.55,.25); v=[]; [cyl('white',1.8,2.1,.5+k*.09,.3+k*.2,.09,.5+k*.2,n=40) for k in range(6)]; cyl('grey',1.8,2.1,1.035,1.36,.008,n=40); [beam('red',(1.8+1.2*math.cos(a),2.1+1.2*math.sin(a),1.0),(1.8,2.1,2.0),.03) for a in (0,2.1,4.2)]; ball('red',1.8,2.1,2.0,.09); fac(2.9,.3,.02,.8,.9,.5,'white',2); rf(2.9,.3,.52,.8,.9,'white',3); parking(.4,.2,12,1); rim(4,.4,.9)
    elif i == 206:
        L(4,'lot'); ball('steel',2,2.1,.02,1.25,.75,36,8,half=True); [cyl('neon',2,2.1,z0,r,.03,n=40) for z0,r in ((.12,1.27),(.45,1.12))]; cyl('white',2,2.1,.92,.35,.25); cyl('neon',2,2.1,1.17,.25,.04)
        for a in range(6): t=a*1.047; x,y=2+1.5*math.cos(t),2.1+1.5*math.sin(t); cyl('white',x,y,0,.17,.7); cyl('neon',x,y,.5,.175,.04); beam('steel',(x,y,.55),(2+.9*math.cos(t),2.1+.9*math.sin(t),.6),.08)
        fac(.3,.15,.02,1.2,.45,.35,'white',2); rf(.3,.15,.37,1.2,.45,'white',3)
    elif i == 207: smokeplant('conc','dark',3,'conc'); [cyl('dark',3.35,.6+k*.6,.01,.33,.28,.03) for k in range(4)]; beam('yellow',(3.3,.9,.4),(2.8,1.8,.8),.09)
    elif i == 208: L(3,'lawn'); box('walk',1.25,.03,0,.5,.6,.026); fac(.35,.8,.02,2.3,1.3,.7,'white',2,.24); rf(.35,.8,.72,2.3,1.3,'white',4); cols(1.0,.7,1,.55,6); add('white',[(.92,.62,.63),(2.08,.62,.63),(1.5,.62,.87),(.92,.85,.63),(2.08,.85,.63),(1.5,.85,.87)],[[0,1,2],[1,4,5,2],[0,2,5,3]]); cyl('white',1.5,1.45,.72,.42,.35,n=28); [cyl('white',1.5+.4*math.cos(k*.45),1.45+.4*math.sin(k*.45),.72,.03,.38,n=8) for k in range(14)]; dome(1.5,1.45,1.08,.42,'copper'); cyl('gold',1.5,1.45,1.44,.04,.3,.005); rim(3,.36,.9); [tree(q,.25,.8) for q in (.3,.7,2.2,2.6)]
    elif i == 209: L(3,'lawn'); fac(.5,1.2,.02,1.9,1.1,1.35,'white',None,.2,fx=.7); rf(.5,1.2,1.37,1.9,1.1,'white',0,True); fac(.35,.45,.02,1.5,.8,.5,'teal',None,.2); rf(.35,.45,.52,1.5,.8,'white',4); box('white',.8,.43,.55,.4,.05,.4); box('red',.95,.42,.6,.1,.02,.3); box('red',.85,.42,.7,.3,.02,.1); parking(1.95,.15,7,1); box('white',2.3,.8,.03,.12,.25,.12); rim(3,.36,.9)
    elif i == 210: L(3); fac(.5,.8,.02,2,1.5,.85,'white',None,.22,'glassb',fx=.8,band='blue'); rf(.5,.8,.87,2,1.5,'blue',5); fac(1.0,1.2,.87,1.0,.9,.45,'blue',2,win='win'); rf(1.0,1.2,1.32,1,.9,'white',0,True); box('blue',1.1,.6,.3,.8,.2,.05); cyl('gold',1.5,.785,.62,.1,.05); [(car(.4+k*.3,.35,1,'white'),box('blue',.375+k*.3,.34,.1,.05,.03,.02)) for k in range(6)]; rim(3,.36,.8)
    elif i == 211: L(3); fac(.4,.8,.02,2.1,1.5,.6,'redroof',2,.24); rf(.4,.8,.62,2.1,1.5,'white',5); [(box('white',.5+k*.48,.785,.02,.38,.03,.3),box('dark',.53+k*.48,.78,.04,.32,.02,.22)) for k in range(4)]; fac(1.9,1.7,.02,.45,.45,1.25,'brick',None); hip('slate',1.9,1.7,1.27,.45,.45,.2); [(box('red',.56+k*.48,.3,.04,.16,.4,.13),box('white',.57+k*.48,.33,.17,.05,.36,.03),box('win',.57+k*.48,.295,.1,.14,.02,.05)) for k in range(3)]; rim(3,.36,.8)
    elif i == 212: L(3,'lawn'); box('stone',.25,.4,0,2.5,2,.09); box('white',.45,.7,.09,2.1,1.5,.5); rf(.45,.7,.6,2.1,1.5,'white',2); cols(.6,.62,1.8,.45,9,z=.09); [cyl('white',2.63,.8+k*.2,.09,.035,.45,n=10) for k in range(8)]; box('white',2.52,.62,.54,.17,1.65,.07); hip('glass2',1.0,1.1,.62,1,.8,.3); rim(3,.36,.9); [tree(q,.2,.7) for q in (.3,.7,2.3,2.7)]
    elif i == 213: L(3,'lawn'); cyl('sand',1.6,1.5,0,.72,.024,n=40); cyl('water',1.6,1.5,0,.62,.028,n=40); [beam('walk',a,b,.09) for a,b in (((.05,.6,.01),(2.95,.6,.01)),((.6,.05,.01),(.6,2.95,.01)),((2.45,.05,.01),(2.45,2.95,.01)))]; cyl('white',.6,.6,0,.24,.03); [cyl('white',.6+.18*math.cos(k),.6+.18*math.sin(k),.03,.015,.2,n=6) for k in range(6)]; cyl('copper',.6,.6,.23,.25,.14,.01); [tree(x,y,u(.9,1.3)) for x,y in ((u(.1,2.9),u(.1,2.9)) for _ in range(75)) if (x-1.6)**2+(y-1.5)**2>.62 and abs(x-.6)>.12 and abs(x-2.45)>.1 and abs(y-.6)>.1 and (x-.6)**2+(y-.6)**2>.1]
    elif i == 214: ELL(3,'cream',.5,.26,None,'lawn'); box('brick2',.4,1.6,.52,.5,.5,.25); rf(.4,1.6,.77,.5,.5,'brick2',1); box('redroof',1.4,.25,0,1.35,1.2,.027); [box('line',1.45,.3+k*.36,0,1.25,.015,.03) for k in range(4)]; box('yellow',1.6,1.55,.02,.5,.13,.14); rim(3,.36,.9)
    elif i == 215:
        L(4,'lot'); n=44
        for k in range(7):
            r0=1.05+k*.1; pts=[(2+r*math.cos(math.tau*q/n),2+r*.92*math.sin(math.tau*q/n)) for r in (r0,r0+.1) for q in range(n)]; z=.12+k*.085
            add(['blue','sky'][k%2] if k<6 else 'white',[(a,b,z) for a,b in pts]+[(a,b,0) for a,b in pts],[[q,(q+1)%n,(q+1)%n+n,q+n] for q in range(n)]+[[q+n,(q+1)%n+n,(q+1)%n+3*n,q+3*n] for q in range(n)]+[[(q+1)%n,q,q+2*n,(q+1)%n+2*n] for q in range(n)])
        for q in range(n): t=math.tau*q/n; box('white',2+1.77*math.cos(t)-.02,2+1.63*math.sin(t)-.02,0,.04,.04,.75)
        cyl('walk',2,2,0,1.9,.03,n=44); box('lawn',1.3,1.2,0,1.4,1.6,.05); [box('green',1.3,1.2+k*.4,0,1.4,.2,.055) for k in range(4)]; box('line',1.3,1.99,0,1.4,.02,.06); cyl('line',2,2,0,.2,.058); cyl('green',2,2,0,.18,.06)
        for a,b in ((.4,.5),(3.6,.5),(.4,3.5),(3.6,3.5)): beam('steel',(a,b,0),(a,b,1.45),.05); box('white',a-.18,b-.03,1.4,.36,.06,.2)
    elif i == 216: L(4,'dirt'); [(box('conc',a,b,0,w,d,.3)) for a,b,w,d in ((.15,.15,3.7,.08),(.15,3.77,3.7,.08),(.15,.15,.08,3.7),(3.77,.15,.08,3.7))]; [(box('conc',a-.12,b-.12,0,.24,.24,.55),box('glass2',a-.15,b-.15,.55,.3,.3,.13),hip('slate',a-.15,b-.15,.68,.3,.3,.1)) for a in (.25,3.75) for b in (.25,3.75)]; [(fac(.7,.7+k*1.0,.02,2.4,.6,.65,'beige',3,.16,fx=.35),rf(.7,.7+k,.67,2.4,.6,'conc',5)) for k in range(3)]
    elif i == 217: L(4,'lawn'); fac(.6,2.0,.02,2.8,1.1,.8,'brick',None,.23,band='cream'); hip('slate',.6,2,.82,2.8,1.1,.4); fac(1.75,1.75,.02,.5,.5,1.5,'brick',None); taper('copper',1.72,1.72,1.52,.56,.56,.6,.03); [(fac(a,.6,.02,.8,1.35,.55,'brick2',None,.22),hip('slate',a,.6,.57,.8,1.35,.3)) for a in (.35,2.85)]; box('walk',1.9,.03,0,.2,1.7,.026); cyl('walk',2,.9,0,.35,.032); cyl('white',2,.9,0,.06,.25); rim(4,.36,1); [tree(a,b,.8) for a in (1.45,2.55) for b in (.2,.6,1.0,1.4)]
    elif i == 218:
        L(4,'lawn'); [beam('walk',a,b,.13) for a,b in (((.1,1.9,.01),(3.9,1.9,.01)),((1.9,.1,.01),(1.9,3.9,.01)))]; cyl('water',.95,.95,0,.55,.03,n=30); cyl('sand',2.9,.95,0,.6,.03,n=30); cyl('water',2.7,1.1,0,.25,.035); ball('glass2',.95,2.9,.02,.6,.8,24,8,half=True); cyl('stone',2.95,2.95,0,.5,.35,.2,n=9); cyl('dirt',2.95,2.95,0,.75,.025)
        for x,y in ((2.9,.75),(3.15,.9),(2.8,2.45),(3.4,2.6)): box('grey',x,y,.09,.16,.08,.09); [box('grey',x+a,y+b,.02,.03,.03,.08) for a in (0,.13) for b in (0,.05)]
        box('redroof',1.6,.1,.35,.6,.12,.12); box('white',1.6,.1,0,.08,.12,.4); box('white',2.12,.1,0,.08,.12,.4); [tree(x,y,u(.8,1.2)) for x,y in ((u(.1,3.9),u(.1,3.9)) for _ in range(120)) if abs(x-1.9)>.15 and abs(y-1.9)>.15 and all((x-a)**2+(y-b)**2>.55 for a,b in ((.95,.95),(2.9,.95),(.95,2.9),(2.95,2.95)))]
    elif i == 219: L(1,'lawn'); cyl('walk',.5,.5,0,.4,.026); box('stone',.38,.38,.02,.24,.24,.3); cyl('copper',.5,.5,.32,.07,.3,.05); ball('copper',.5,.5,.68,.06); beam('copper',(.5,.5,.55),(.62,.42,.8),.04); [tree(a,b,.6) for a in (.1,.9) for b in (.1,.9)]
    elif i == 220: L(1,'conc'); box('white',.25,.3,.02,.45,.45,.22); hip('blueroof',.25,.3,.24,.45,.45,.14); cyl('blue',.8,.3,.02,.09,.16); beam('blue',(.8,.3,.12),(.5,.3,.12),.06)
    elif i in (221,222): box('road',0,0,-.01,1,1,.022); [box('line',.08+k*.3,.47,0,.18,.05,.014) for k in range(3)]; box('line',0,.05,0,1,.02,.014); box('line',0,.93,0,1,.02,.014)
    elif i == 223: box('board',0,.25,.04,1,.5,.04); [cyl('board',a,b,-.3,.03,.4,n=8) for a in (.15,.5,.85) for b in (.3,.7)]
    elif i == 224: box('conc',0,0,-.1,1,1,.14); [beam('orange',(a,b,.04),(.5+(a-.5)*.7,b,.75),.05) for a in (.2,.8) for b in (.25,.7)]; box('orange',.25,.2,.72,.5,.6,.06); beam('orange',(.5,.9,.8),(.5,-.6,.95),.06); beam('dark',(.5,.6,1.15),(.5,-.5,.97),.012); beam('orange',(.5,.6,.78),(.5,.6,1.15),.05); box('white',.42,-.1,.78,.14,.12,.1); [box(c,.1+k*.28,.8,.04,.24,.1,.1) for k,c in enumerate(('red','blue','green'))]
    elif i in (225,226): L(1,'lot'); cyl('white',.5,.5,.02,.12,.9,.1); cyl('glass2',.5,.5,.92,.16,.16,.21); cyl('white',.5,.5,1.08,.22,.04); cyl('red',.5,.5,1.12,.015,.2); box('white',.2,.15,.02,.5,.25,.2)
    elif i in (227,228,229,232): L(1,'lot'); box('white',.12,.2,.02,.76,.62,.18); (vault('blueroof',.12,.2,.2,.76,.62,.16) if i!=228 else rf(.12,.2,.2,.76,.62,'blue',4)); box('glass2',.2,.19,.05,.6,.02,.11)
    elif i in (230,231): L(1,'lot'); z=.12; ball('white',.5,.5,z,.06,1); beam('white',(.5,.12,z),(.5,.88,z),.09); beam('white',(.1,.55,z),(.9,.55,z),.05); beam('blue',(.35,.85,z),(.65,.85,z),.03); box('blue',.485,.8,z,.03,.1,.14)
    elif i == 233: L(1); box('conc',.25,.3,.02,.5,.4,.05); box('dark',.3,.35,.06,.4,.3,.012); [beam('green',(a,b,.05),(a,b,.25),.02) for a in (.27,.73) for b in (.32,.68)]; box('glass2',.24,.29,.25,.52,.42,.03); beam('steel',(.15,.2,0),(.15,.2,.4),.025); box('blue',.08,.18,.36,.14,.04,.14); [tree(a,.88,.6) for a in (.15,.5,.85)]
    elif i == 234: L(1,'conc'); box('white',.3,.3,.02,.4,.4,.2); cyl('grey',.5,.5,.22,.04,.15); ball('white',.5,.5,.4,.15)
    elif i == 235: L(2,'lawn'); [beam('steel',(1+.5*a,1+.5*b,0),(1+.32*a,1+.32*b,1.05),.05) for a in (-1,1) for b in (-1,1)]; cyl('white',1,1,1.02,.3,.12,.5,n=32); cyl('white',1,1,1.14,.5,.3,n=32); cyl('blue',1,1,1.24,.505,.1,n=32); cyl('white',1,1,1.44,.5,.18,.04,n=32); cyl('steel',1,1,0,.06,1.05); rim(2,.4,.8)
    elif i in (236,237): L(2,'lot'); fac(.3,.95,.02,1.4,.75,.4,['white','brick2'][i-236],1,.24,'glass2',fx=.75); (rf(.3,.95,.42,1.4,.75,'blue',4) if i==236 else gable('slate',.3,.95,.42,1.4,.75,.3,0,.05,'brick2')); box(['blue','tile'][i-236],.25,.6,.3,1.5,.25,.03); [beam('steel',(.35+k*.32,.65,0),(.35+k*.32,.65,.3),.025) for k in range(5)]; [(box(['white','yellow'][k%2],.35+k*.5,.2,.04,.42,.12,.14),box('win',.37+k*.5,.195,.1,.38,.13,.05)) for k in range(3)]; rim(2,.4,.7,('l',))
    elif i in (238,239): L(2,'lot'); [parking(.15,.12+k*.92,13,2) for k in range(2)]; [tree(a,1.02,.6) for a in (.3,.7,1.1,1.5)]
    elif i in (240,242): L(2,'lot'); box('cream',.2,1,.02,1.5,.8,.3); gable('slate',.2,1,.32,1.5,.8,.22,0,.06,'cream'); [box(R.choice(['red','blue','orange','green','white']),.2+(k%5)*.3,.2+(k//5)*.2,.02+.1*(k%3==0),.27,.12,.11) for k in range(15)]
    elif i == 241: B2('green',1.0,m='lot')
    elif i == 246: L(2,'lot'); vault('steel',.2,.3,.02,1.6,1.4,.75)
    elif i == 243: L(2,'lawn'); fac(.45,.8,.02,1.1,.7,.42,'white',2,.18); hip('slate',.45,.8,.44,1.1,.7,.25); cols(.75,.72,.5,.36,4); box('walk',.9,.03,0,.2,.6,.026); cyl('water',1,.35,0,.12,.05); rim(2,.28,1); [tree(q,.2,.7) for q in (.2,.5,1.5,1.8)]
    elif i == 244: L(2,'conc'); [(cyl('conc',a,b,0,.4,.16,n=32),cyl('water',a,b,0,.35,.17,n=32),beam('metal',(a-.38,b,.19),(a+.38,b,.19),.04),cyl('white',a,b,.1,.05,.14)) for a,b in ((.5,.5),(1.45,.5),(.5,1.45))]; box('white',1.1,1.1,.02,.7,.7,.3); rf(1.1,1.1,.32,.7,.7,'blue',4)
    elif i == 245: L(2,'lawn'); box('stone',.3,.4,0,1.4,1.3,.07); fac(.45,.65,.07,1.1,.95,.45,'brick2',2,.22); rf(.45,.65,.52,1.1,.95,'cream',0); cyl('cream',1,1.12,.52,.38,.15,n=28); dome(1,1.12,.67,.38,'copper'); cols(.7,.55,.6,.4,5,'cream',.07); rim(2,.33,.8); [tree(q,.18,.6) for q in (.2,.5,1.5,1.8)]
    elif i == 247: L(2,'lawn'); fac(.7,.75,.02,.65,1.05,.5,'stone',1,.2,'glassb',fx=.4,fz=.7); gable('slate',.7,.75,.52,.65,1.05,.4,1,.03,'stone'); [(box('stone',a,.5,.02,.24,.3,.85),taper('slate',a-.01,.49,.87,.26,.32,.55,.03)) for a in (.58,1.23)]; box('stone',.8,.6,.02,.45,.2,.75); cyl('glassb',1.02,.597,.5,.001,.001); box('glassb',.92,.59,.4,.2,.02,.25); box('board',.94,.588,.02,.16,.02,.22); box('walk',.92,.03,0,.2,.5,.026); rim(2,.33,.9); [tree(1.85,q,.8) for q in (.2,.6,1,1.4)]
    elif i == 248:
        [box('board',a,b,.03,w,d,.035) for a,b,w,d in ((.1,1.45,2.8,.13),(1.45,.1,.13,2.8),(.6,.3,.09,2.4),(2.35,.3,.09,2.4))]; box('white',1.2,1.2,.05,.65,.65,.28); hip('blueroof',1.2,1.2,.33,.65,.65,.22)
        for a in (.38,.85,2.12,2.6):
            for b in (.45,.9,1.85,2.3): ball('white',a,b,.03,.09,.6,12,6); beam('white',(a-.13,b,.04),(a+.13,b,.04),.07); beam('steel',(a,b,.03),(a,b,.5),.012); add('white',[(a,b-.006,.12),(a+.15,b-.006,.12),(a,b-.006,.48),(a,b+.006,.12),(a+.15,b+.006,.12),(a,b+.006,.48)],[[0,1,2],[3,5,4],[0,3,4,1],[1,4,5,2],[2,5,3,0]])
    elif i == 249: L(3,'conc'); fence(3); cyl('grey',1.5,1.5,0,.6,.06,n=32); cyl('dark',1.5,1.5,0,.45,.07,n=32); box('yellow',1.05,1.48,.03,.9,.04,.045); box('green',.4,2,.02,.6,.5,.3); rf(.4,2,.32,.6,.5,'grey',2)
    elif i == 250: L(3,'lot'); tank(1.9,1.8,.75,.65); fac(.3,.5,.02,.9,1.3,.5,'white',2,.22); rf(.3,.5,.52,.9,1.3,'blue',5); [tank(.45+k*.35,2.4,.14,.75,'sky') for k in range(3)]; [beam('blue',(1.4+k*.12,.3,.1),(1.4+k*.12,1.2,.1),.06) for k in range(5)]; box('conc',2.2,.3,.02,.5,.5,.3)
    elif i == 251:
        L(4,'lawn'); taper('dark',.5,.5,.3,3,3,4.2,.42); [box('white',.5+(.87*f/14),.5+(.87*f/14),.35+f*.3,3-1.74*f/14+.02,3-1.74*f/14,.05) for f in range(14)]; [taper('glass',.55+.87*f/14,.47+.87*f/14,.42+f*.3,2.95-1.74*f/14+.06,2.9-1.74*f/14,.17,.985) for f in range(14)]; [taper('conc',a,b,0,.6,.6,.9,.6) for a in (.3,3.1) for b in (.3,3.1)]; box('roofg',1.45,1.45,4.5,1.1,1.1,.06); rf(1.45,1.45,4.56,1.1,1.1,'white',2,True); cyl('red',1.6,2.4,4.5,.02,.7,.004); rim(4,.4,.9)
    elif i == 252:
        L(4,'lawn'); cyl('white',2,2,0,.35,4.4,.25,n=24)
        for k,(z,r) in enumerate(((.3,1.6),(.95,1.45),(1.6,1.35),(2.25,1.25),(2.9,1.15),(3.6,1.35))): cyl('white',2,2,z,r*.85,.12,r,n=40); cyl('glass2',2,2,z+.12,r*.9,.2,n=40); cyl('white',2,2,z+.32,r,.05,n=40); cyl('lawn',2,2,z+.36,r*.97,.02,n=40); [tree(2+q*math.cos(t),2+q*math.sin(t),.9,z+.38) for q,t in ((r*u(.6,.92),u(0,6.28)) for _ in range(26))]
        ball('glass2',2,2,4.4,.4,1); rim(4,.36,1)
    elif i == 253: L(4,'lot'); [(cyl('dark',2+.18*math.sin(k*.5),2+.12*math.cos(k*.6),.02+k*.36,1.35-k*.09,.36,1.28-k*.09,n=9),cyl('gold',2+.18*math.sin(k*.5),2+.12*math.cos(k*.6),.3+k*.36,1.32-k*.09,.04,n=9),cyl('winlit',2+.18*math.sin(k*.5),2+.12*math.cos(k*.6),.14+k*.36,1.335-k*.09,.05,n=9)) for k in range(11)]; [beam('gold',(2+1.6*math.cos(t),2+1.6*math.sin(t),0),(2+.45*math.cos(t+.7),2+.45*math.sin(t+.7),4.1),.07) for t in (.3,1.35,2.4,3.45,4.5,5.55)]; cyl('dark',2,2,3.98,.3,.9,.01,n=9)
    elif i == 254:
        L(4,'lawn'); [beam('white',(2+1.35*math.cos(t),2+1.35*math.sin(t),0),(2+.8*math.cos(t),2+.8*math.sin(t),1.6),.22) for t in (.4,1.65,2.9,4.15,5.4)]; cyl('steel',2,2,0,.35,1.6); cyl('white',2,2,1.4,.9,.5,1.4,n=40); [(cyl('glassb',2,2,1.9+k*.36,1.38,.2,n=40),cyl('white',2,2,2.1+k*.36,1.42,.16,n=40)) for k in range(4)]; cyl('lawn',2,2,3.34,1.36,.03,n=40); cyl('water',2.2,1.7,3.35,.45,.03); [tree(2+q*math.cos(t),2+q*math.sin(t),1.1,3.36) for q,t in ((u(.6,1.25),u(0,6.28)) for _ in range(45))]
        [beam('steel',(2+1.36*math.cos(t)*math.cos(a),2+1.36*math.sin(t)*math.cos(a),3.36+1.2*math.sin(a)),(2+1.36*math.cos(t)*math.cos(a+.2),2+1.36*math.sin(t)*math.cos(a+.2),3.36+1.2*math.sin(a+.2)),.03) for t in [k*.628 for k in range(10)] for a in [j*.2 for j in range(8)]]; rim(4,.4,.9)
    elif i == 255: L(4,'lawn'); [beam('gold',(2+1.4*math.cos(t),2+1.4*math.sin(t),0),(2+.12*math.cos(t),2+.12*math.sin(t),2.6),.13) for t in (.785,2.356,3.927,5.498)]; [cyl('white',2,2,z,r,.06,n=32) for z,r in ((.8,.95),(1.5,.6))]; cyl('steel',2,2,0,.12,2.9); cyl('white',2,2,2.6,.25,.2,.8,n=36); cyl('glass2',2,2,2.8,.78,.18,n=36); cyl('white',2,2,2.98,.8,.12,.3,n=36); cyl('gold',2,2,3.1,.03,.8,.004); fac(1.3,.4,.02,1.4,.5,.3,'white',1); rf(1.3,.4,.32,1.4,.5,'teal',2); rim(4,.36,1)
def size(i): return 4 if i in (*range(201,208),215,216,217,218,251,252,253,254,255) else 3 if 174<=i<=197 or 208<=i<=214 or i in (248,249,250) else 2 if 140<=i<=173 or 235<=i<=247 else 1
