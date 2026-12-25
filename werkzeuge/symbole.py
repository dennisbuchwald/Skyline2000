"""python3 symbole.py OUT : clear vector icons for the interface, one SVG each. symbole.gd turns them into PNG.
Flat things are glyphs with one light and one shaded side, places are small isometric tiles in the colour of their zone."""
import sys, os, math
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
GREEN, BLUE, GOLD = '#45c95a', '#3ea2f5', '#ffbf2e'
RED, STEEL, DARK, WHITE, SKY, WOOD = '#f0503c', '#a9bac6', '#24343f', '#f4f8fa', '#7fd0ff', '#a8703f'
def tone(c, f):
    v = [int(c[i:i+2], 16) for i in (1, 3, 5)]
    v = [x*f if f <= 1 else x+(255-x)*(f-1) for x in v]
    return '#%02x%02x%02x' % tuple(int(max(0, min(255, x))) for x in v)
class I:
    def __init__(s): s.b, s.d, s.n = [], [], 0
    def grad(s, a, b, x2=0, y2=1):
        s.n += 1; s.d.append(f'<linearGradient id="g{s.n}" x1="0" y1="0" x2="{x2}" y2="{y2}"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'); return f'url(#g{s.n})'
    def soft(s, c, k=.16): return s.grad(tone(c, 1+k), tone(c, 1-k))
    def p(s, d, c, r=0, o=1): s.b.append(f'<path d="{d}" fill="{c}"' + (f' stroke="{c}" stroke-width="{r}" stroke-linejoin="round"' if r else '') + (f' opacity="{o}"' if o < 1 else '') + '/>')
    def l(s, d, c, w, o=1): s.b.append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" opacity="{o}"/>')
    def c(s, x, y, r, c, ry=None, o=1): s.b.append(f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{ry or r}" fill="{c}" opacity="{o}"/>')
    def r(s, x, y, w, h, c, q=0, t=''): s.b.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{q}" fill="{c}"{t and f" transform=\'{t}\'"}/>')
    def poly(s, P, c, r=0, o=1): s.p('M'+'L'.join('%.2f %.2f' % q for q in P)+'Z', c, r, o)
    # isometric: x runs down right, y runs down left, z up; the tile is 10 x 10
    ox, oy, k = 50, 38, 1
    def i(s, x, y, z): return (s.ox+(x-y)*4.6*s.k, s.oy+((x+y)*2.45-z*4.9)*s.k)
    def box(s, x, y, z, w, d, h, c, lit=1.18):
        i = s.i; s.poly([i(x,y+d,z), i(x+w,y+d,z), i(x+w,y+d,z+h), i(x,y+d,z+h)], tone(c, .86), .5); s.poly([i(x+w,y,z), i(x+w,y+d,z), i(x+w,y+d,z+h), i(x+w,y,z+h)], tone(c, .62), .5)
        s.poly([i(x,y,z+h), i(x+w,y,z+h), i(x+w,y+d,z+h), i(x,y+d,z+h)], tone(c, lit), .5)
    def left(s, y, x0, z0, x1, z1, c): s.poly([s.i(x0,y,z0), s.i(x1,y,z0), s.i(x1,y,z1), s.i(x0,y,z1)], c)
    def right(s, x, y0, z0, y1, z1, c): s.poly([s.i(x,y0,z0), s.i(x,y1,z0), s.i(x,y1,z1), s.i(x,y0,z1)], c)
    def plate(s, c, w=10, d=10): s.box(0, 0, -1, w, d, 1, c, 1.0); s.shade = tone(c, .8)
    def cast(s, x, y, w, d, n=1.5): s.poly([s.i(x,y+d,0), s.i(x+w,y+d,0), s.i(x+w,y,0), s.i(x+w+n,y+n*.2,0), s.i(x+w+n,y+d+n*.2,0), s.i(x+n,y+d+n*.2,0)], '#0b2a20', 0, .28)
    def gable(s, x, y, z, w, d, h, wall, roof): # ridge along x
        i = s.i; s.box(x, y, z, w, d, h, wall); e = .5; m = y+d/2; t = z+h+d*.42; q = z+h-.15
        s.poly([i(x+w,y,z+h), i(x+w,y+d,z+h), i(x+w,m,t)], tone(wall, .62), .4)
        s.poly([i(x-e,y-e,q), i(x+w+e,y-e,q), i(x+w+e,m,t+.3), i(x-e,m,t+.3)], tone(roof, .7), .6)
        s.poly([i(x-e,y+d+e,q), i(x+w+e,y+d+e,q), i(x+w+e,m,t+.3), i(x-e,m,t+.3)], tone(roof, 1.12), .6)
        s.poly([i(x+w+e,y+d+e,q), i(x+w+e,m,t+.3), i(x+w+e,m,t-.35), i(x+w+e,y+d+e,q-.6)], tone(roof, .8)); s.poly([i(x+w+e,y-e,q), i(x+w+e,m,t+.3), i(x+w+e,m,t-.35), i(x+w+e,y-e,q-.6)], tone(roof, .55))
    def windows(s, x, y, z, w, d, h, nx, ny, nz, c, m=.5): # both visible faces of a box
        for a in range(nz):
            z0 = z+m+(h-m)/nz*a; z1 = z0+(h-m)/nz-m
            for b in range(nx): u = (w-m)/nx; s.left(y+d, x+m+u*b, z0, x+u*(b+1), z1, tone(c, 1.0))
            for b in range(ny): u = (d-m)/ny; s.right(x+w, y+m+u*b, z0, y+u*(b+1), z1, tone(c, .8))
    def fir(s, x, y, k=1.0):
        a, b = x, y; s.c(a+3*k, b, 9*k, '#0b2a20', 3.2*k, .28); s.r(a-1.6*k, b-7*k, 3.2*k, 7*k, WOOD)
        for t, w, h in ((-5, 9, 12), (-11.5, 7.4, 11), (-18, 5.6, 10)): s.poly([(a-w*k,b+t*k),(a,b+(t-h)*k),(a,b+t*k)], tone(GREEN, 1.12), 1); s.poly([(a+w*k,b+t*k),(a,b+(t-h)*k),(a,b+t*k)], tone(GREEN, .66), 1)
    def oak(s, x, y, k=1.0): s.c(x+3*k, y, 9*k, '#0b2a20', 3.2*k, .28); s.r(x-1.7*k, y-9*k, 3.4*k, 9*k, WOOD); s.c(x, y-15*k, 9.5*k, tone(GREEN, .68)); s.c(x-1.8*k, y-16.6*k, 7.4*k, tone(GREEN, 1.0)); s.c(x-3.2*k, y-18.6*k, 4*k, tone(GREEN, 1.28))
    def save(s, n): open(f'{OUT}/{n}.svg', 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100"><defs>{"".join(s.d)}</defs>{"".join(s.b)}</svg>')
ICONS = []
def icon(f): ICONS.append(f); return f
LIT = '#fff3c4'
# --- zones ---------------------------------------------------------------
def house(s, c, x=1.9, y=1.7, w=6, d=6, h=3.7):
    s.cast(x, y, w, d); s.gable(x, y, 0, w, d, h, tone(c, 1.78), tone(c, .92)); s.left(y+d, x+.8, 1.1, x+2.3, 2.7, tone(c, .45)); s.left(y+d, x+3.6, 0, x+5, 2.8, tone(c, .45)); s.right(x+w, y+1.1, 1.1, y+2.5, 2.7, tone(c, .38)); s.right(x+w, y+3.5, 1.1, y+4.9, 2.7, tone(c, .38))
@icon
def i_home1(s): s.oy = 42; s.plate(GREEN); house(s, GREEN)
@icon
def i_homes(s): s.oy = 42; s.plate(GREEN); house(s, GREEN)
def block(s, c, x, y, w, d, h, nx, ny, nz, roof=True):
    W = tone(c, 1.72); s.cast(x, y, w, d); s.box(x, y, 0, w, d, h, W); s.windows(x, y, 0, w, d, h, nx, ny, nz, tone(c, .5))
    if roof: s.box(x-.25, y-.25, h, w+.5, d+.5, .55, tone(c, .85))
@icon
def i_home2(s): s.oy = 48; s.plate(GREEN); [s.gable(x, 2, 0, 2.7, 6, 5.4, tone(GREEN, 1.82 if n % 2 else 1.62), tone(GREEN, .95)) or s.windows(x, 2, 0, 2.7, 6, 5.4, 2, 3, 3, tone(GREEN, .48), .45) for n, x in enumerate((.7, 3.6, 6.5))]
@icon
def i_home3(s): s.k = .78; s.oy = 55; s.plate(GREEN); block(s, GREEN, 1, 1, 4, 4, 12.4, 3, 3, 7); block(s, GREEN, 5.4, 4.6, 3.7, 3.9, 8, 3, 3, 4)
@icon
def i_shop1(s): shop(s)
def shop(s):
    s.oy = 42; s.plate(BLUE); s.cast(1.8, 2, 6, 5.6); s.box(1.8, 2, 0, 6, 5.6, 3.6, tone(BLUE, 1.6)); s.left(7.6, 2.3, .5, 5, 2.2, tone(BLUE, .42)); s.left(7.6, 5.6, 0, 7, 2.2, tone(BLUE, .42)); s.right(7.8, 2.6, .5, 7, 2.2, tone(BLUE, .34))
    for n in range(6): # striped awning
        x = 1.8+n; s.poly([s.i(x,7.6,3.1), s.i(x+1,7.6,3.1), s.i(x+1,8.9,2.3), s.i(x,8.9,2.3)], WHITE if n % 2 else tone(BLUE, .85))
    s.box(1.6, 1.8, 3.6, 6.4, 6, .6, tone(BLUE, .9)); s.box(3, 3, 4.2, 1.7, 1.7, .8, tone(BLUE, 1.5))
@icon
def i_shops(s): shop(s)
@icon
def i_shop2(s):
    s.oy = 50; s.plate(BLUE); s.cast(1.4, 1.4, 7, 7); s.box(1.4, 1.4, 0, 7, 7, 2.4, tone(BLUE, .9)); s.windows(1.4, 1.4, 0, 7, 7, 2.4, 4, 4, 1, LIT, .4); s.box(1.4, 1.4, 2.4, 7, 7, 4.6, tone(BLUE, 1.55)); s.windows(1.4, 1.4, 2.4, 7, 7, 4.6, 5, 5, 2, tone(BLUE, .5)); s.box(1.1, 1.1, 7, 7.6, 7.6, .6, tone(BLUE, .85)); s.box(3, 3, 7.6, 3.6, 3.6, 1.2, tone(BLUE, 1.4))
@icon
def i_shop3(s): s.k = .78; s.oy = 55; s.plate('#a56bea'); glass(s, '#a56bea', .9, .9, 4, 4, 13); glass(s, '#a56bea', 5.3, 4.4, 3.8, 4, 8.4)
def glass(s, c, x, y, w, d, h):
    s.cast(x, y, w, d); s.box(x, y, 0, w, d, h, c)
    for a in range(1, int(h/1.3)+1): z = a*1.3-.5; s.left(y+d, x+.3, z, x+w-.3, z+.5, tone(c, 1.6)); s.right(x+w, y+.3, z, y+d-.3, z+.5, tone(c, 1.1))
    s.box(x+w*.25, y+d*.25, h, w*.5, d*.5, .9, tone(c, 1.4))
@icon
def i_work1(s): # barn and silo
    s.oy = 45; s.plate(GOLD); s.gable(1, 2.6, 0, 5.6, 5, 3, tone(GOLD, 1.7), RED); s.left(7.6, 2.8, 0, 4.8, 2.4, tone(GOLD, .45)); x, y = s.i(8.2, 3.4, 0)
    s.p(f'M{x-6.5} {y-24}V{y}a6.5 3.3 0 0 0 13 0V{y-24}Z', s.grad(tone(GOLD, 1.65), tone(GOLD, .7), 1, 0)); s.p(f'M{x-6.5} {y-24}a6.5 7 0 0 1 13 0a6.5 3.3 0 0 1 -13 0Z', tone(GOLD, .8))
def factory(s, big=False):
    s.k = .84 if big else .96; s.oy = 55 if big else 47; s.plate(GOLD); s.cast(1, 2.6, 8, 5.6)
    for x, h in ((1.9, 11), (4.3, 12.5)) if big else ((2, 9.5), (4.2, 9.5)): s.box(x, 1.2, 0, 1.3, 1.3, h, tone(GOLD, 1.35)); s.box(x-.05, 1.15, h-1.6, 1.4, 1.4, .9, RED)
    hh = 5 if big else 3; s.box(1, 2.6, 0, 8, 5.6, hh, tone(GOLD, 1.45)); s.windows(1, 2.6, 0, 8, 5.6, hh, 5, 3, 2 if big else 1, tone(GOLD, .45), .6)
    for n in range(3): # saw tooth roof
        x = 1+n*8/3; w = 8/3; i = s.i; s.poly([i(x,8.2,hh), i(x+w,8.2,hh), i(x+w,8.2,hh+2)], tone(GOLD, 1.3), .4); s.poly([i(x,2.6,hh), i(x+w,2.6,hh+2), i(x+w,8.2,hh+2), i(x,8.2,hh)], tone(GOLD, .95), .4)
        s.right(x+w, 2.6, hh, 8.2, hh+2, tone(GOLD, .55))
@icon
def i_work(s): factory(s)
@icon
def i_work2(s): factory(s)
@icon
def i_work3(s): factory(s, True)
# --- tools ---------------------------------------------------------------
@icon
def i_doze(s):
    Y = '#ffc21f'; s.r(12, 66, 54, 20, DARK, 10); [s.c(x, 76, 5.5, tone(STEEL, .75)) for x in (23, 39, 55)]; s.p('M14 64V46a4 4 0 0 1 4-4h40a8 8 0 0 1 8 8v14Z', s.soft(Y)); s.p('M20 42V18a5 5 0 0 1 5-5h20a5 5 0 0 1 5 4l5 25Z', s.soft(Y, .1)); s.p('M26 38V20h16l4 18Z', '#2d4a5c'); s.p('M26 38V20h8L28 38Z', '#5d8197'); s.r(56, 26, 5, 18, tone(STEEL, .6), 2)
    s.l('M62 68H80', tone(STEEL, .6), 6); s.p('M78 42c10 8 12 28 14 44h-9c-7-2-9-12-9-22 0-8 1-16 4-22Z', s.grad(tone(STEEL, 1.4), tone(STEEL, .7), 1, 0))
@icon
def i_land(s):
    s.oy = 40; s.box(0, 0, -2, 10, 10, 2, WOOD); s.poly([s.i(0,0,0), s.i(10,0,0), s.i(10,10,0), s.i(0,10,0)], GREEN); s.poly([s.i(0,5.6,0), s.i(4,6.4,0), s.i(5.4,10,0), s.i(0,10,0)], SKY)
    a, b = s.i(5, 4, 0); s.p(f'M{a-27} {b}C{a-14} {b-4} {a-10} {b-32} {a} {b-32}S{a+15} {b-3} {a+29} {b+1}C{a+12} {b+13} {a-10} {b+12} {a-27} {b}Z', s.grad(tone(GREEN, 1.35), tone(GREEN, .6), 1, .5)); s.p(f'M{a-8.5} {b-22}C{a-5} {b-29} {a-3} {b-32} {a} {b-32}S{a+5} {b-29} {a+8.5} {b-22}L{a+3} {b-25}L{a-1} {b-20}L{a-4} {b-25}Z', WHITE)
@icon
def i_tree(s): s.oak(66, 88, 1.75); s.fir(35, 92, 2.0)
@icon
def i_wood(s): s.fir(24, 62, 1.5); s.oak(74, 64, 1.4); s.oak(30, 92, 1.4); s.fir(68, 94, 1.6)
@icon
def i_row(s): s.fir(22, 58, 1.45); s.fir(48, 74, 1.45); s.fir(74, 90, 1.45)
@icon
def i_gaps(s): s.oak(22, 62, 1.35); s.oak(74, 90, 1.35); s.l('M36 71L58 82', '#ffffff', 3.5, .55)
@icon
def i_road(s):
    s.oy = 27; s.box(0, 0, -1, 10, 10, 1, '#5b6a75', 1.0); [s.poly([s.i(0,y,0), s.i(10,y,0), s.i(10,y+1.3,0), s.i(0,y+1.3,0)], '#c9d3da') for y in (0, 8.7)]; [s.poly([s.i(x,4.65,0), s.i(x+1.8,4.65,0), s.i(x+1.8,5.35,0), s.i(x,5.35,0)], '#ffd84d') for x in (.8, 4.1, 7.4)]
@icon
def i_rail(s):
    s.oy = 27; s.box(0, 0, -1, 10, 10, 1, '#8b7f73', 1.0); [s.box(x, 1.3, 0, 1, 7.4, .35, WOOD) for x in (.5, 2.5, 4.5, 6.5, 8.5)]; [s.box(0, y, .35, 10, .6, .6, STEEL, 1.6) for y in (2.7, 6.7)]
@icon
def i_bolt(s): s.p('M60 7L22 55H47L38 93L80 42H54Z', s.grad('#ffe066', '#ff9f1a'), 5); s.p('M60 7L22 55H47L54 42Z', '#fff2ad', 0, .55)
@icon
def i_tap(s):
    c = s.grad('#cfdde6', '#7e94a3'); s.r(36, 24, 7, 18, '#8fa3b1'); s.r(20, 14, 39, 11, RED, 5.5); s.p('M10 38H48A28 28 0 0 1 76 66V68H56V66A8 8 0 0 0 48 58H10Z', c, 2); s.p('M10 38H48A28 28 0 0 1 75 60H70A24 24 0 0 0 48 44H10Z', '#ffffff', 0, .45); s.r(4, 31, 10, 34, '#8fa3b1', 3); s.r(53, 65, 26, 7, '#8fa3b1', 3); s.p('M66 74C66 74 57 85 57 90A9 8.5 0 0 0 75 90C75 85 66 74 66 74Z', s.grad('#8fdcff', '#2b93ee'))
def shield(s, a, b): s.p('M50 6C62 14 74 17 88 17C88 52 78 80 50 95Z', b, 2); s.p('M50 6C38 14 26 17 12 17C12 52 22 80 50 95Z', a, 2)
def star(x, y, r, k=.42): return [(x+(r if n % 2 == 0 else r*k)*math.sin(n*math.pi/5), y-(r if n % 2 == 0 else r*k)*math.cos(n*math.pi/5)) for n in range(10)]
@icon
def i_badge(s): shield(s, '#4aa8f7', '#2a78cf'); s.poly(star(50, 49, 27, .45), '#ffd34d', 3)
@icon
def i_book(s): # mortarboard with a red cross: schools and doctors
    s.p('M24 44V66C24 76 72 76 72 66V44L48 56Z', '#35577a', 2); s.p('M48 55V73.6C60 73.6 72 71 72 66V44Z', '#27435f'); s.poly([(48,12),(94,34),(48,56),(2,34)], s.grad('#6b9cc9', '#41698f', 1, .4), 3); s.l('M48 34L14 42V62', '#ffd34d', 4); s.c(14, 66, 5.5, '#ffb92e')
    s.c(74, 74, 21, WHITE); s.p('M69 60H79V69H88V79H79V88H69V79H60V69H69Z', '#ee4035')
@icon
def i_park(s): s.oy = 44; s.plate(GREEN); a, b = s.i(6.4, 7, 0); s.c(a, b, 13, '#d9e7c0', 6.6); s.c(a, b, 11, SKY, 5.3); s.c(a-3, b-1.2, 5, '#c5ecff', 1.6); s.oak(*s.i(2.2, 5.6, 0), 1.05); s.oak(*s.i(4.6, 1.8, 0), 1.45)
@icon
def i_star(s):
    P = star(50, 53, 47, .46)
    s.poly(P, '#ffc531', 5)
    for n in range(10): s.poly([(50,53), P[n], P[(n+1) % 10]], '#ffd95e' if n % 2 == 0 else '#f5a81c')
@icon
def i_dist(s): s.oy = 27; [s.box(x, y, 0, 4.7, 4.7, 1.1, c, 1.0) for x, y, c in ((0,0,'#b57bff'), (5.3,0,BLUE), (0,5.3,GREEN), (5.3,5.3,GOLD))]
@icon
def i_move(s): s.p('M50 4L68 25H57V43H75V32L96 50L75 68V57H57V75H68L50 96L32 75H43V57H25V68L4 50L25 32V43H43V25H32Z', s.grad('#d6ebf9', '#7db4db'), 3)
@icon
def i_pick(s):
    T = 'rotate(45 50 50)'; s.b.append(f'<g transform="{T}">'); s.p('M42 40H58V82L53 94H47L42 82Z', '#d8eefc', 2); s.p('M42 62H58V82L53 94H47L42 82Z', '#43aef8', 2); s.r(33, 32, 34, 9, '#8fa3b1', 4); s.p('M40 31V16C40 2 60 2 60 16V31Z', s.grad('#ff7a63', '#d63a29', 1, 0), 2); s.b.append('</g>')
@icon
def i_look(s): s.b.append('<g transform="rotate(-45 50 50)">'); s.r(43, 66, 14, 38, s.grad('#7c5cff' if 0 else '#ffbf2e', '#e08a12', 1, 0), 6); s.r(45, 58, 10, 12, '#8fa3b1'); s.b.append('</g>'); s.c(41, 41, 33, '#dfe9ef'); s.c(41, 41, 25, s.grad('#a5e0ff', '#3f9ce6')); s.l('M25 40A17 17 0 0 1 38 25', '#ffffff', 5, .8)
UN = 'M40 14L10 41L40 68V52H58A13 13 0 0 1 58 78H36V93H58A27.5 27.5 0 0 0 58 37H40Z'
@icon
def i_undo(s): s.p(UN, s.grad('#e6eef3', '#9fb3c0'), 4)
@icon
def i_redo(s): s.b.append('<g transform="matrix(-1 0 0 1 100 0)">'); s.p(UN, s.grad('#e6eef3', '#9fb3c0'), 4); s.b.append('</g>')
# --- views ---------------------------------------------------------------
@icon
def i_drop(s): s.p('M50 6C50 6 19 43 19 63A31 31 0 0 0 81 63C81 43 50 6 50 6Z', s.grad('#8fdcff', '#2288e8')); s.l('M32 64A18 18 0 0 0 46 81', '#ffffff', 6, .75)
@icon
def i_car(s): # seen from the front
    s.r(16, 74, 15, 17, DARK, 5); s.r(69, 74, 15, 17, DARK, 5); s.p('M24 44L31 21C32 17 35 15 39 15H61C65 15 68 17 69 21L76 44Z', '#d9402e', 3); s.p('M30 43L36 24H64L70 43Z', '#bfe6fa'); s.p('M30 43L36 24H50L42 43Z', '#e6f6ff'); s.p('M10 56C10 47 17 42 24 42H76C83 42 90 47 90 56V76C90 79 88 81 85 81H15C12 81 10 79 10 76Z', s.grad('#ff6f58', '#d9402e')); [s.c(x, 58, 7.5, '#fff6cf') for x in (24, 76)]; s.r(37, 55, 26, 6, '#8e2318', 3); s.r(34, 67, 32, 8, WHITE, 2)
@icon
def i_dirt(s): # chimney with smoke
    s.p('M34 96L39 50H61L66 96Z', s.grad('#e8eef2', '#8fa1ad', 1, 0)); s.p('M37.6 63H62.4L63.8 76H36.2Z', RED); s.r(35, 46, 30, 8, '#6d7f8b', 3)
    for k, c in ((0, '#7f8f9a'), (-3, '#b4c1ca')): [s.c(x, y+k, r+k*.6, c) for x, y, r in ((30,30,15), (50,22,19), (71,29,15), (50,34,14))]
@icon
def i_value(s):
    A, B, C, D, E = (24,14), (76,14), (96,40), (50,92), (4,40); m, n = (34,40), (66,40)
    s.poly([A,B,C,D,E], '#2fbf8f', 4); s.poly([A,m,E], '#6fe3bd'); s.poly([A,B,(50,14),m], '#a8f5da'); s.poly([A,(50,14),m], '#a8f5da'); s.poly([(50,14),n,m], '#d9fff1'); s.poly([(50,14),B,n], '#8becc9'); s.poly([B,C,n], '#3fcf9f'); s.poly([E,m,D], '#3ccb9b'); s.poly([m,n,D], '#74e6c1'); s.poly([n,C,D], '#219a72')
@icon
def i_crime(s): # a burglar
    s.p('M14 96C14 78 28 70 50 70S86 78 86 96Z', '#3c4d5a'); [s.l(f'M{a} {y}H{b}', WHITE, 4.5) for a, b, y in ((24, 76, 80), (18, 82, 90))]; s.c(50, 46, 27, '#f3c79c'); s.p('M21 38C21 -1 79 -1 79 38Z', '#33434f', 2); s.r(18, 32, 64, 10, '#4b606e', 5); s.p('M23 44H77V55C70 61 58 60 50 54C42 60 30 61 23 55Z', '#1e2a33'); [s.c(x, 51, 4.6, WHITE) for x in (38, 62)]; s.l('M42 66Q50 62 58 66', '#9b6b45', 3)
@icon
def i_flame(s): s.p('M54 4C58 24 84 36 84 62A34 33 0 0 1 16 62C16 46 27 38 30 25C38 30 42 36 43 43C52 33 56 20 54 4Z', s.grad('#ff8a3c', '#e8342a')); s.p('M51 47C54 58 68 62 68 76A18 17.5 0 0 1 32 76C32 64 47 60 51 47Z', s.grad('#fff0a0', '#ffb52e'))
@icon
def i_zones(s): s.k = .92; s.oy = 50; [s.box(x, y, -1, 4.7, 4.7, 1, c, 1.0) for x, y, c in ((0,0,'#b06cf0'), (5.3,0,BLUE), (0,5.3,GOLD), (5.3,5.3,GREEN))]; [s.box(x, y, 0, 2.7, 2.7, h, c) for x, y, h, c in ((1,1,9,'#8f7be8'), (6.3,1,4.5,'#5fb2f7'), (1,6.3,3,'#e8b84a'))]; s.box(6.3, 6.3, 0, 2.7, 2.7, 1.8, WHITE); s.box(6.1, 6.1, 1.8, 3.1, 3.1, .9, RED)
def i_town(s): s.k = .82; s.oy = 55; glass(s, '#5b8fc0', 0, .5, 3.6, 3.6, 11); block(s, '#d9853f', 5.6, 0, 3.8, 3.8, 7, 3, 3, 4); block(s, '#8fa3b1', 2, 5.4, 6.6, 3.8, 4, 5, 3, 2)
@icon
def i_law(s): s.p('M20 6H62L82 26V94H20Z', s.grad('#ffffff', '#d5dfe6'), 3); s.p('M62 6V26H82Z', '#a9bac6', 2); [s.l(f'M32 {y}H{x}', '#8fa3b1', 5) for y, x in ((28,52), (42,70), (56,70))]; s.p('M56 78L52 98L61 92L70 98L66 78Z', '#b92f22'); s.c(61, 74, 13, RED); s.c(61, 74, 7.5, '#ff8b7a')
@icon
def i_coin(s):
    for n in range(3):
        y = 74-n*17; s.p(f'M8 {y-6}V{y+6}A42 17 0 0 0 92 {y+6}V{y-6}Z', s.grad('#ffc02e', '#c97a0a', 1, 0)); s.c(50, y-6, 42, '#ffdf6b', 17)
    s.c(50, 34, 31, '#f2ab1d', 11.8); s.c(50, 35.6, 29, '#ffd146', 10.2)
@icon
def i_map(s): s.poly([(6,24),(35,14),(35,82),(6,92)], '#6fd97f', 3); s.poly([(35,14),(65,24),(65,92),(35,82)], '#46b559', 3); s.poly([(65,24),(94,14),(94,82),(65,92)], '#6cc6f7', 3); s.l('M14 76L30 58L48 72L62 60', WHITE, 4, .8); s.p('M56 66C56 66 37 44 37 30A19 19 0 0 1 75 30C75 44 56 66 56 66Z', s.grad('#ff7a63', '#d8392a')); s.c(56, 30, 7.5, WHITE)
@icon
def i_cam(s): s.p('M34 26L40 15H60L66 26Z', '#b8c7d1', 3); s.r(6, 25, 88, 59, s.grad('#e3ebf0', '#9db0bd'), 10); s.r(6, 42, 88, 26, '#4a5d6a'); s.c(50, 55, 25, WHITE); s.c(50, 55, 19, '#24343f'); s.c(50, 55, 13, s.grad('#8fdcff', '#1f74cc')); s.c(45, 50, 4, WHITE); s.c(82, 34, 3.6, RED)
@icon
def i_people(s): s.p('M12 92C12 66 28 54 50 54S88 66 88 92Z', s.grad('#a9dcff', '#4d9fe0'), 4); s.c(50, 28, 21, s.grad('#d9f0ff', '#7dbdee'))
@icon
def i_dove(s): s.p('M20 10H80C89 10 95 16 95 25V57C95 66 89 72 80 72H47L25 92V72H20C11 72 5 66 5 57V25C5 16 11 10 20 10Z', s.grad('#8fdcff', '#3a97ea'), 2); [s.c(x, 33, 5, WHITE) for x in (36, 64)]; s.l('M32 47Q50 63 68 47', WHITE, 6)
@icon
def i_paper(s): s.p('M78 28H94V80A10 10 0 0 1 84 90H76Z', '#9db0bd', 2); s.p('M8 10H78V80A10 10 0 0 0 86 90H18A10 10 0 0 1 8 80Z', s.grad('#ffffff', '#dbe4ea'), 2); s.r(17, 20, 52, 12, '#33434f', 2); s.r(17, 40, 24, 22, '#4db0f5', 2); s.p('M17 62L25 50L31 57L35 53L41 62Z', '#2a78cf'); [s.l(f'M{a} {y}H67', '#a9bac6', 4) for a, y in ((49,43), (49,51), (49,59), (19,72), (19,80))]
@icon
def i_sun(s): [s.b.append(f'<g transform="rotate({n*45} 50 50)">') or s.r(46, 3, 8, 15, '#ffc02e', 4) or s.b.append('</g>') for n in range(8)]; s.c(50, 50, 25, s.grad('#ffe680', '#ffae1c'))
@icon
def i_snow(s): [s.b.append(f'<g transform="rotate({n*60} 50 50)">') or s.l('M50 50V8M50 22L39 13M50 22L61 13M50 36L41 29M50 36L59 29', '#a5e0ff', 6) or s.b.append('</g>') for n in range(6)]
@icon
def i_leaf(s): s.p('M90 8C94 48 82 80 44 82C28 83 18 72 20 56C23 26 56 16 90 8Z', '#e8791c'); s.p('M90 8C56 16 23 26 20 56C19.500 64 22 71 27 76Z', '#ffa63d'); s.l('M8 94L74 26M36 65L38 44M36 65L58 64M52 48L53 32M52 48L70 47', '#9c4a10', 4.5)
@icon
def i_bloom(s): [s.c(50+25*math.sin(n*math.tau/5), 50-25*math.cos(n*math.tau/5), 20, '#ff8fc0') for n in range(5)]; [s.c(50+19*math.sin(n*math.tau/5), 50-19*math.cos(n*math.tau/5), 11, '#ffb8d8') for n in range(5)]; s.c(50, 50, 13, '#ffcf3d')
@icon
def i_lock(s): s.l('M32 46V32A18 18 0 0 1 68 32V46', '#ffe08a', 10); s.r(18, 44, 64, 48, s.grad('#ffcf4d', '#f09a17'), 9); s.c(50, 63, 7, '#7a4a05'); s.r(47, 64, 6, 15, '#7a4a05', 3)
@icon
def i_lines(s): # a route with three stops
    s.l('M16 78H46C56 78 58 72 58 64V40C58 30 62 24 72 24H86', '#ffffff', 17); s.l('M16 78H46C56 78 58 72 58 64V40C58 30 62 24 72 24H86', '#2f8fe0', 10); [(s.c(x, y, 13, RED), s.c(x, y, 7.5, WHITE)) for x, y in ((16, 78), (58, 52), (85, 24))]
@icon
def i_trash(s): s.p('M22 32H78L72 88A7 7 0 0 1 65 94H35A7 7 0 0 1 28 88Z', s.grad('#7fc46a', '#3f7d3a'), 2); [s.l(d, '#2c5a2b', 5) for d in ('M38 44L41 82', 'M50 44V82', 'M62 44L59 82')]; s.r(14, 20, 72, 12, '#8fd67a', 5); s.r(38, 9, 24, 13, '#5fa552', 5); s.p('M22 32H32L38 94H35A7 7 0 0 1 28 88Z', '#ffffff', 0, .3)
@icon
def i_noise(s): s.p('M8 38H26L50 16V84L26 62H8Z', s.grad('#f4f8fa', '#a9bac6'), 5); [s.l(d, c, 7.5) for d, c in (('M62 38A17 17 0 0 1 62 62', GOLD), ('M72 26A33 33 0 0 1 72 74', '#ff8a3c'), ('M82 14A50 50 0 0 1 82 86', RED))]
@icon
def i_soil(s): s.p('M8 40H92V84A8 8 0 0 1 84 92H16A8 8 0 0 1 8 84Z', s.grad('#a8703f', '#5e3a1c')); s.p('M8 62C28 54 44 70 62 62S84 60 92 62V84A8 8 0 0 1 84 92H16A8 8 0 0 1 8 84Z', '#4a2d16'); s.p('M8 42C8 30 14 28 22 28H78C86 28 92 30 92 42L82 50L72 42L60 52L48 42L36 51L24 42Z', GREEN, 2); [s.c(x, y, r, '#b6e04a') for x, y, r in ((30, 72, 6), (52, 80, 5), (70, 74, 7))]; s.l('M50 26V12M50 18L60 8M50 20L40 12', '#2f9e44', 5)
@icon
def i_oneway(s): s.r(4, 30, 92, 40, s.grad('#4aa8f5', '#1f6fc4'), 8); s.p('M14 44H58V34L86 50L58 66V56H14Z', WHITE, 2)
@icon
def i_buslane(s): s.r(6, 6, 88, 88, s.grad('#d85a4a', '#a8321f'), 12); s.r(26, 20, 48, 52, WHITE, 8); s.r(32, 30, 36, 20, '#3a6a8c', 3); s.r(30, 72, 10, 9, WHITE, 3); s.r(60, 72, 10, 9, WHITE, 3); [s.c(x, 61, 4, GOLD) for x in (35, 65)]
@icon
def i_task(s): s.r(16, 12, 68, 82, s.grad('#d89a55', '#a5682c'), 9); s.r(24, 22, 52, 64, WHITE, 4); s.r(35, 5, 30, 17, '#8fa3b1', 6); [(s.l(f'M31 {y}L36 {y+5}L44 {y-5}', '#2f9e44', 5), s.l(f'M52 {y}H69', '#a9bac6', 5)) for y in (38, 54, 70)]
@icon
def i_time(s): s.c(50, 50, 43, s.grad('#e6eef3', '#8fa3b1')); s.c(50, 50, 34, WHITE); s.l('M50 27V50L66 60', DARK, 7); s.c(50, 50, 5, RED); s.p('M50 7A43 43 0 0 1 93 50H84A34 34 0 0 0 50 16Z', '#4db0f5')
for f in ICONS: s = I(); f(s); s.save(f.__name__[2:])
