"""Finer building kit: textured walls and roofs, real window frames, dense trees, people, gardens."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, math, random
from kit import *
import kit
def fine(n, c, kind='', r=.8, m=0, var=.12, scale=9, c2=None, bev=.006, ao=.55):
    x = bpy.data.materials.new(n); x.use_nodes = True; t = x.node_tree; N = t.nodes.new; K = t.links.new; b = next(q for q in t.nodes if q.type == 'BSDF_PRINCIPLED')
    b.inputs['Roughness'].default_value = r; b.inputs['Metallic'].default_value = m
    def ma(op, a, c_=None):
        q = N('ShaderNodeMath'); q.operation = op
        for i, v in enumerate((a, c_)):
            if v is None: continue
            if isinstance(v, (int, float)): q.inputs[i].default_value = v
            else: K(v, q.inputs[i])
        return q.outputs[0]
    def mix(f, a, c_, mode='MIX'):
        q = N('ShaderNodeMix'); q.data_type = 'RGBA'; q.blend_type = mode
        for i, v in ((0, f), (6, a), (7, c_)):
            if isinstance(v, (int, float)): q.inputs[i].default_value = v
            elif isinstance(v, tuple): q.inputs[i].default_value = (*v, 1)
            else: K(v, q.inputs[i])
        return q.outputs[2]
    g = N('ShaderNodeNewGeometry'); p = N('ShaderNodeSeparateXYZ'); K(g.outputs['Position'], p.inputs[0]); nn = N('ShaderNodeSeparateXYZ'); K(g.outputs['True Normal'], nn.inputs[0]); X, Y, Z = p.outputs
    side = ma('GREATER_THAN', ma('ABSOLUTE', nn.outputs[0]), ma('ABSOLUTE', nn.outputs[1])); along = ma('ADD', ma('MULTIPLY', side, Y), ma('MULTIPLY', ma('SUBTRACT', 1, side), X))
    no = N('ShaderNodeTexNoise'); no.inputs['Scale'].default_value = scale; no.inputs['Detail'].default_value = 5; K(g.outputs['Position'], no.inputs['Vector']); f = N('ShaderNodeMapRange'); f.inputs[1].default_value = .32; f.inputs[2].default_value = .68; K(no.outputs[0], f.inputs[0])
    d2 = c2 or tuple(v*(1-var*1.6) for v in c); col = mix(f.outputs[0], d2, tuple(min(1, v*(1+var)) for v in c)); H = None
    if kind in ('brick', 'roof', 'slate', 'pave'):
        W, R_, mo = dict(brick=(.036, .0135, .0022), roof=(.03, .022, .003), slate=(.036, .02, .0018), pave=(.06, .06, .003))[kind]
        v = N('ShaderNodeCombineXYZ'); K(X if kind == 'pave' else along, v.inputs[0]); K(Y if kind == 'pave' else Z, v.inputs[1]); q = N('ShaderNodeTexBrick'); K(v.outputs[0], q.inputs['Vector']); q.inputs['Scale'].default_value = 1; q.inputs['Brick Width'].default_value = W; q.inputs['Row Height'].default_value = R_; q.inputs['Mortar Size'].default_value = mo; q.inputs['Mortar Smooth'].default_value = .3; q.inputs['Bias'].default_value = 0
        if kind == 'pave': q.offset = 0
        q.inputs['Color1'].default_value = (.68, .68, .68, 1); q.inputs['Color2'].default_value = (1.25, 1.2, 1.15, 1); q.inputs['Mortar'].default_value = dict(brick=(1.25, 1.35, 1.35, 1), roof=(.35, .3, .3, 1), slate=(.45, .45, .5, 1), pave=(.62, .6, .58, 1))[kind]
        col = mix(1., col, q.outputs[0], 'MULTIPLY'); H = q.outputs[1]
    if kind in ('siding', 'planks', 'metal'):
        a = Z if kind == 'siding' else along; s = ma('FRACT', ma('MULTIPLY', a, dict(siding=36, planks=30, metal=26)[kind])); li = ma('LESS_THAN', s, .16); col = mix(li, col, mix(1., col, (.62, .62, .64), 'MULTIPLY')); H = li
    if kind == 'grass': li = ma('GREATER_THAN', ma('FRACT', ma('MULTIPLY', X, 5.5)), .5); col = mix(ma('MULTIPLY', li, .28), col, mix(1., col, (1.35, 1.25, 1.1), 'MULTIPLY'))
    if ao:
        o = N('ShaderNodeAmbientOcclusion'); o.samples = 8; o.inputs['Distance'].default_value = .11; e = N('ShaderNodeMapRange'); e.inputs[1].default_value = .25; e.inputs[2].default_value = .95; e.inputs[3].default_value = 1-ao; K(o.outputs['AO'], e.inputs[0]); q = N('ShaderNodeCombineXYZ'); [K(e.outputs[0], q.inputs[i]) for i in range(3)]; col = mix(1., col, q.outputs[0], 'MULTIPLY')
    K(col, b.inputs['Base Color']); be = None
    if bev: be = N('ShaderNodeBevel'); be.samples = 6; be.inputs[0].default_value = bev; K(be.outputs[0], b.inputs['Normal'])
    if H is not None:
        bu = N('ShaderNodeBump'); bu.invert = True; bu.inputs['Strength'].default_value = .7; bu.inputs['Distance'].default_value = .006; K(H, bu.inputs['Height']); K(bu.outputs[0], b.inputs['Normal'])
        if be: K(be.outputs[0], bu.inputs['Normal'])
    M[n] = x
def fine_materials():
    F = fine
    F('gras', (.15,.33,.045), 'grass', .95, var=.22, scale=16, c2=(.09,.24,.03), bev=0); F('beet', (.16,.08,.04), r=.95, var=.4, scale=40); F('pfl', (.62,.57,.5), 'pave', .85, var=.08); F('platte', (.66,.62,.55), var=.12, scale=30); F('kante', (.6,.59,.56), var=.06, scale=30); F('asph', (.105,.108,.118), r=.92, var=.16, scale=50, bev=0); F('kies', (.6,.5,.36), var=.3, scale=90, bev=0)
    F('putz', (.86,.8,.69), var=.05, r=.85); F('weiss', (.9,.88,.83), var=.03, r=.55, ao=.4); F('gelb', (.86,.56,.17), var=.06, r=.85); F('rosa', (.76,.36,.27), var=.06, r=.85); F('salbei', (.42,.56,.38), 'siding', .8, var=.05); F('blau', (.24,.44,.6), 'siding', .75, var=.05); F('holzw', (.85,.8,.7), 'siding', .75, var=.05)
    F('ziegel', (.47,.15,.085), 'brick', .9, var=.16); F('ziegel2', (.6,.27,.14), 'brick', .9, var=.14); F('ziegel3', (.33,.12,.09), 'brick', .9, var=.16); F('stein', (.56,.5,.4), 'brick', .9, var=.16); F('sand2', (.72,.6,.42), var=.08)
    F('dachr', (.66,.2,.075), 'roof', .8, var=.2, scale=20); F('dachb', (.36,.13,.075), 'roof', .8, var=.2, scale=20); F('dachs', (.17,.2,.26), 'slate', .6, var=.2, scale=20); F('dachg', (.2,.4,.34), 'metal', .5, m=.2, var=.12); F('dachz', (.38,.42,.46), 'metal', .45, m=.4, var=.1); F('flach', (.4,.39,.37), var=.16, scale=30); F('kies2', (.5,.48,.44), var=.2, scale=120)
    F('holz', (.36,.19,.08), 'planks', .8, var=.2); F('holz2', (.55,.34,.16), 'planks', .75, var=.16); F('scheune', (.52,.075,.045), 'planks', .85, var=.16); F('tuer1', (.08,.24,.2), r=.4); F('tuer2', (.5,.07,.04), r=.4); F('tuer3', (.1,.2,.42), r=.4); F('dunkel', (.07,.075,.085), r=.5, ao=0); F('eisen', (.05,.055,.06), r=.45, m=.4, ao=0); F('alu', (.62,.65,.68), r=.3, m=.7); F('kupfer', (.26,.55,.46), r=.55, var=.12)
    F('glas', (.3,.5,.62), r=.07, m=.35, c2=(.035,.09,.15), scale=5, bev=0, ao=.3); F('glasb', (.22,.55,.72), r=.05, m=.55, c2=(.03,.2,.36), scale=2.2, bev=0, ao=.25); F('schau', (.55,.62,.55), r=.1, m=.1, c2=(.16,.17,.16), scale=9, bev=0, ao=.3); F('vorh', (.85,.82,.74), r=.9, bev=0)
    F('laub1', (.13,.3,.035), r=.8, var=.3, scale=30, bev=0, ao=.65); F('laub2', (.24,.42,.05), r=.8, var=.25, scale=30, bev=0, ao=.5); F('laub3', (.05,.15,.03), r=.9, var=.3, scale=30, bev=0, ao=.7); F('nadel', (.035,.17,.07), r=.85, var=.3, scale=30, bev=0, ao=.65); F('nadel2', (.09,.27,.09), r=.85, var=.3, scale=30, bev=0, ao=.5); F('herbst', (.7,.3,.04), r=.8, var=.25, scale=30, bev=0, ao=.5); F('stamm', (.23,.13,.07), r=.9, var=.25, scale=40)
    F('rot', (.72,.05,.03), r=.35, var=.03); F('hblau', (.05,.24,.62), r=.35, var=.03); F('sonne', (.95,.62,.06), r=.4, var=.03); F('oran', (.9,.32,.04), r=.4, var=.03); F('pin', (.9,.25,.42), r=.5, var=.05); F('lila', (.45,.18,.65), r=.5, var=.05); F('mint', (.3,.68,.55), r=.45, var=.03); F('haut', (.8,.5,.33), r=.7, var=.02, bev=0); F('gummi', (.03,.03,.035), r=.8, bev=0, ao=0); F('wass', (.09,.46,.62), r=.05, m=.1, c2=(.04,.3,.5), scale=14, bev=0, ao=.2); F('korn', (.8,.55,.16), var=.2, scale=60); F('licht', (1,.85,.5), r=.3, ao=0); F('solar', (.03,.06,.17), r=.12, m=.5, ao=0)
A = lambda *q: R.choice(q)
# --- walls ---------------------------------------------------------------
def wb(m, F, a, z, w, h, o0, o1): # box on a wall; F = ('l', y) or ('r', x)
    box(m, a, F[1]-o1, z, w, o1-o0, h) if F[0] == 'l' else box(m, F[1]+o0, a, z, o1-o0, w, h)
def pt(F, a, o, z): return (a, F[1]-o, z) if F[0] == 'l' else (F[1]+o, a, z)
def window(F, a, z, w, h, fr='weiss', shut=None, flow=False, bars=1, cross=1, sill='kante', cur=.6, g='glas', t=.012):
    wb(g, F, a, z, w, h, 0, .003)
    if R.random() < cur: k = u(.16,.3)*w; wb('vorh', F, a+t/2, z+t/2, k, h-t, .003, .0045); wb('vorh', F, a+w-k-t/2, z+t/2, k, h-t, .003, .0045)
    elif R.random() < .3: wb('vorh', F, a, z+h*u(.45,.7), w, h*.5, .003, .0045)
    for q in ((a-t,z-t,w+2*t,t), (a-t,z+h,w+2*t,t*1.2), (a-t,z,t,h), (a+w,z,t,h)): wb(fr, F, *q, 0, .015)
    for i in range(1, bars+1): wb(fr, F, a+w*i/(bars+1)-.003, z, .006, h, 0, .009)
    for i in range(1, cross+1): wb(fr, F, a, z+h*(.62 if cross == 1 else i/(cross+1))-.003, w, .006, 0, .009)
    if sill: wb(sill, F, a-t*1.6, z-t*1.7, w+t*3.2, t, 0, .026)
    if shut: k = w*.5; [(wb(shut, F, q, z-.004, k, h+.008, 0, .012), [wb(shut, F, q+.006, z+h*e, k-.012, .004, .012, .016) for e in (.15,.32,.49,.66,.83)]) for q in (a-t-k, a+w+t)]
    if flow: wb('holz', F, a-.006, z-.02, w+.012, .022, .012, .042); [ball(A('rot','pin','weiss','sonne','laub2','laub1'), *pt(F, a+w*(i+.5)/7, .028+u(-.008,.008), z+.008+u(0,.008)), .0115, 1, 6, 4) for i in range(7)]
def row(F, a, w, z, h, n, ww, **k): [window(F, a+w*(i+.5)/n-ww/2, z, ww, h, **k) for i in range(n)]
def door(F, a, z, w=.075, h=.135, c='tuer1', steps=2, roof=None, lamp=True):
    wb(c, F, a, z, w, h, 0, .008); wb('weiss', F, a-.012, z, .012, h+.012, 0, .016); wb('weiss', F, a+w, z, .012, h+.012, 0, .016); wb('weiss', F, a, z+h, w, .012, 0, .016); wb('glas', F, a+w*.22, z+h*.6, w*.56, h*.28, .008, .01); wb('licht', F, a+w*.8, z+h*.45, .008, .008, .008, .016)
    for i in range(steps): wb('platte', F, a-.02-.012*i, .02, w+.04+.024*i, max(.01, (z-.02)*(steps-i)/(steps+.0)), 0, .035+.022*i)
    if lamp: wb('eisen', F, a+w+.02, z+h*.75, .012, .02, 0, .018); wb('licht', F, a+w+.022, z+h*.72, .008, .012, .004, .016)
    if roof: wb(roof, F, a-.03, z+h+.018, w+.06, .012, 0, .075); [wb('weiss', F, a+q, z+h-.02, .008, .04, .0, .05) for q in (-.024, w+.016)]
def swap(ax, x, y): return (lambda a, b, z: (x+a, y+b, z)) if ax else (lambda a, b, z: (x+b, y+a, z))
def roof(m, x, y, z, w, d, h, ax=1, o=.045, wall=None, t=.02, gut=True):
    """thick gable roof with ridge caps, white barge boards and gutters"""
    W, D = (w, d) if ax else (d, w); P = swap(ax, x, y); k = h/(W/2); e = z-o*k
    if wall: add(wall, [P(a, b, c) for b in (.001, D-.001) for a, c in ((0,z),(W,z),(W/2,z+h-.002))], [[0,1,2],[3,5,4],[0,3,4,1],[1,4,5,2],[2,5,3,0]])
    for a0, a1 in ((-o, W/2), (W+o, W/2)):
        v = [P(a, b, c+q) for q in (0, t) for a, b, c in ((a0,-o,e),(a1,-o,z+h),(a1,D+o,z+h),(a0,D+o,e))]; add(m, v, CF)
        for b in (-o-.007, D+o): add('weiss', [P(a, b+s, c+q) for q in (-.012, t+.004) for a, s, c in ((a0,0,e),(a1,0,z+h),(a1,.007,z+h),(a0,.007,e))], CF)
        if gut: beam('alu', P(a0, -o, e+.002), P(a0, D+o, e+.002), .016)
    n = int(D/.035)
    for i in range(n+1): q = -o+(D+2*o)*i/(n+1); beam(m, P(W/2, q, z+h+t), P(W/2, q+(D+2*o)/(n+1)*.9, z+h+t+.003), .024)
def chim(x, y, z, h=.12, m='ziegel', s=.055): box(m, x, y, z, s, s*.9, h); box('kante', x-.007, y-.007, z+h, s+.014, s*.9+.014, .012); cyl('ziegel2', x+s/2, y+s*.45, z+h+.012, .014, .026, n=10)
def dormer(F, a, z, w=.12, h=.1, dep=.16, wall='putz', m='dachr'):
    if F[0] == 'l': x, y = a, F[1]; box(wall, x, y, z, w, dep, h); roof(m, x, y, z+h, w, dep, .05, 1, .014, wall, .01, False)
    else: x, y = F[1]-dep, a; box(wall, x, y, z, dep, w, h); roof(m, x, y, z+h, dep, w, .05, 0, .014, wall, .01, False)
    window(F, a+w*.24, z+.026, w*.52, h*.62, sill=None)
def solar(x, y, z, w, d, h, n, m, side, ax=1): # panels on a gable slope
    W, D = (w, d) if ax else (d, w); P = swap(ax, x, y)
    for i in range(n):
        for j in range(m): 
            f = lambda s: (W/2+side*(W/2)*s, z+h*(1-s)+.027); a, b = f(.18+.34*j), f(.18+.34*j+.31); c = D*.12+i*D*.76/n; q = D*.76/n*.92; add('solar', [P(e[0], g, e[1]+k) for k in (0,.008) for e, g in ((a,c),(b,c),(b,c+q),(a,c+q))], CF); add('alu', [P(e[0], g, e[1]-.003+k) for k in (0,.008) for e, g in ((a,c-.004),(b,c-.004),(b,c+q+.004),(a,c+q+.004))], CF)
# --- green ---------------------------------------------------------------
def cards(m, x, y, z, r, n, s, sq=.9, lo=-.35):
    v, f = [], []
    for _ in range(n):
        a = u(0, math.tau); c = u(lo, 1); q = math.sqrt(1-c*c); d = Vector((q*math.cos(a), q*math.sin(a), c)); o = Vector((x, y, z))+Vector((d.x*r, d.y*r, d.z*r*sq))*u(.86, 1.12)
        d = (d+Vector((u(-.6,.6), u(-.6,.6), u(-.2,.6)))).normalized(); e = d.cross(Vector((u(-1,1), u(-1,1), u(-1,1)))).normalized()*s*u(.7,1.3); g = d.cross(e); k = len(v); v += [tuple(o-e), tuple(o-g*.55), tuple(o+e), tuple(o+g*.55)]; f.append([k, k+1, k+2, k+3])
    add(m, v, f)
def baum(x, y, s=1, kind=None, z=.02):
    s *= u(.88, 1.14); kind = kind or A('oak','oak','oak','pine','slim')
    if kind == 'pine':
        cyl('stamm', x, y, z, .014*s, .08*s, n=7)
        for i in range(6): t = i/5; r = (.105-.085*t)*s; zz = z+(.05+.062*i)*s; cyl('nadel', x, y, zz, r, .085*s, .004, n=12); cards('nadel', x, y, zz+.012*s, r*.98, int(46*(1.1-t)), .019*s, .3, -.1); cards('nadel2', x, y, zz+.02*s, r*.8, int(22*(1.1-t)), .016*s, .5, .1)
        return
    if kind == 'slim':
        cyl('stamm', x, y, z, .012*s, .08*s, n=7); ball('laub3', x, y, z+.21*s, .052*s, 2.6, 12, 8); [cards(m, x, y, z+.21*s, .062*s, n, .0115*s, 2.5, lo) for m, n, lo in (('laub1',330,-1),('laub2',200,-.2))]; return
    cyl('stamm', x, y, z, .017*s, .13*s, .011*s, n=7); au = kind == 'herbst'
    for i in range(7):
        a = i*2.4; r = (.062 if i else 0)*s; bx, by, bz = x+r*math.cos(a), y+r*math.sin(a), z+(.2+(.045 if i % 2 else -.005)+(.05 if not i else 0))*s; q = u(.058, .074)*s
        ball('herbst' if au else 'laub3', bx, by, bz, q*.86, .9, 10, 6); cards('herbst' if au else 'laub1', bx, by, bz, q, 150, .0112*s); cards('sonne' if au else 'laub2', bx, by, bz+.004, q*1.04, 95, .0102*s, .95, .1)
def busch(x, y, r=.035, bl=None, z=.02): ball('laub3', x, y, z+r*.6, r*.85, .9, 9, 6); cards('laub1', x, y, z+r*.6, r, 40, r*.3); cards('laub2', x, y, z+r*.65, r*1.02, 22, r*.26, .9, .2); bl and [ball(bl, x+u(-.8,.8)*r, y+u(-.8,.4)*r, z+r*u(1, 1.5), .0075, 1, 5, 4) for _ in range(9)]
def hecke(x0, y0, x1, y1, h=.055, w=.04): # hedge along one axis
    box('laub3', min(x0,x1)-w/2, min(y0,y1)-w/2, .015, abs(x1-x0)+w, abs(y1-y0)+w, h); n = int((abs(x1-x0)+abs(y1-y0))/.03)+1
    for i in range(n+1): t = i/n; cx, cy = x0+(x1-x0)*t, y0+(y1-y0)*t; cards('laub1', cx, cy, .015+h*.6, w*.72, 26, .012); cards('laub2', cx, cy, .02+h*.72, w*.66, 14, .011, .9, .2)
def zaun(x0, y0, x1, y1, m='weiss', h=.05, step=.027):
    L_ = abs(x1-x0)+abs(y1-y0); n = max(1, round(L_/step)); dx, dy = (x1-x0)/n, (y1-y0)/n
    for i in range(n+1): box(m, x0+dx*i-.005, y0+dy*i-.005, .015, .01, .01, h if i % 5 else h*1.2)
    for z in (.03, .015+h*.72): beam(m, (x0,y0,z), (x1,y1,z), .008)
def blumen(x, y, w, d, n=22): box('beet', x, y, .014, w, d, .012); [(ball(A('rot','pin','sonne','weiss','lila','oran'), x+u(.06,.94)*w, y+u(.06,.94)*d, .042+u(0,.012), .0095, 1, 6, 4), cards('laub2', x+u(.06,.94)*w, y+u(.06,.94)*d, .03, .014, 5, .009)) for _ in range(n)]
def grund(n=1, m='gras'):
    box('kante', 0, 0, -.01, n, n, .026); box(m, .025, .025, 0, n-.05, n-.05, .02)
    if m == 'gras': [cards('laub2', u(.05,n-.05), u(.05,n-.05), .019, .012, 4, .007, .8, .1) for _ in range(45*n*n)]; [ball(A('weiss','sonne'), u(.05,n-.05), u(.05,n-.05), .025, .005, 1, 5, 3) for _ in range(16*n*n)]
def weg(x0, y0, x1, y1, w=.07): # stepping stones
    n = max(2, round(math.hypot(x1-x0, y1-y0)/.052)); [box('platte', x0+(x1-x0)*(i+.5)/n-w/2, y0+(y1-y0)*(i+.5)/n-.02, .012, w, .04, .013) for i in range(n)] if abs(x1-x0) < abs(y1-y0) else [box('platte', x0+(x1-x0)*(i+.5)/n-.02, y0-w/2, .012, .04, w, .013) for i in range(n)]
# --- small things --------------------------------------------------------
def rad(x, y, z, r, w, ax, m='gummi'): # wheel, axle along ax
    v = [((x+s*w/2, y+r*math.cos(math.tau*i/14), z+r*math.sin(math.tau*i/14)) if ax == 0 else (x+r*math.cos(math.tau*i/14), y+s*w/2, z+r*math.sin(math.tau*i/14))) for s in (-1, 1) for i in range(14)]; add(m, v, [[i, (i+1) % 14, (i+1) % 14+14, i+14] for i in range(14)]+[list(range(14)), list(range(14, 28))])
def auto(x, y, ax=1, c=None, van=False, z=.02):
    """small car, ax 0 along x, 1 along y"""
    c = c or A('rot','hblau','sonne','weiss','mint','dunkel','oran'); P = (lambda a, b, h: (x+a, y+b, z+h)) if ax == 0 else (lambda a, b, h: (x-b, y+a, z+h)); L_, W = .098, .043
    def hull(m, pr, w0, w1): # side profile from bottom to top, pairs of (a0, a1, h, half width)
        v = [P(a, b, h) for a0, a1, h, w in pr for a, b in ((a0,-w),(a1,-w),(a1,w),(a0,w))]; f = [[0,1,2,3], [len(v)-4+i for i in range(4)]]
        for k in range(len(pr)-1): f += [[k*4+i, k*4+(i+1) % 4, k*4+4+(i+1) % 4, k*4+4+i] for i in range(4)]
        add(m, v, f)
    hull(c, [(-L_*.97,L_*.97,.014,W*.94), (-L_,L_,.024,W), (-L_,L_,.044,W), (-L_*.95,L_*.93,.056,W*.93)], 0, 0)
    if van: hull(c, [(-L_*.95,L_*.62,.055,W*.95), (-L_*.93,L_*.45,.105,W*.86)], 0, 0); hull('glas', [(-L_*.2,L_*.66,.064,W*.965), (-L_*.2,L_*.5,.094,W*.9)], 0, 0)
    else: hull('glas', [(-L_*.72,L_*.45,.055,W*.9), (-L_*.5,L_*.12,.086,W*.72)], 0, 0); hull(c, [(-L_*.52,L_*.14,.085,W*.74), (-L_*.48,L_*.1,.0905,W*.68)], 0, 0)
    for a in (-L_*.6, L_*.6):
        for b in (-W, W): p = P(a, b*.96, .016); rad(*p, .0175, .014, 1 if ax == 0 else 0); rad(*P(a, b*1.03, .016), .009, .012, 1 if ax == 0 else 0, 'alu')
    for b in (-.6, .6):
        for a, m in ((L_, 'licht'), (-L_, 'rot')): p = P(a, b*W, .04); box(m, p[0]-.006, p[1]-.006, p[2]-.004, .012, .012, .009)
def mensch(x, y, c=None, z=.022, s=1, h=None): cyl(A('dunkel','hblau','holz'), x, y, z, .0085*s, .022*s, .0105*s, n=9); cyl(c or A('rot','sonne','mint','weiss','pin','hblau','oran'), x, y, z+.021*s, .0125*s, .024*s, .0095*s, n=10); ball('haut', x, y, z+.054*s, .0098*s, 1, 9, 6); ball(h or A('stamm','dunkel','korn'), x-.001, y+.001, z+.0575*s, .0101*s, .85, 9, 6)
def hund(x, y, c='holz2'): box(c, x-.014, y-.006, .03, .028, .012, .012); [box(c, x+a, y+b, .02, .005, .005, .011) for a in (-.013,.008) for b in (-.006,.002)]; ball(c, x+.018, y, .046, .008, 1, 7, 5)
def bank(x, y, ax=0): (box('holz2', x, y, .036, .1, .028, .007), box('holz2', x, y+.028, .045, .1, .006, .026), [box('eisen', x+q, y+.004, .02, .006, .026, .017) for q in (.01,.084)]) if ax == 0 else (box('holz2', x, y, .036, .028, .1, .007), box('holz2', x-.006, y, .045, .006, .1, .026), [box('eisen', x+.004, y+q, .02, .026, .006, .017) for q in (.01,.084)])
def schirm(x, y, c='rot', z=.02, r=.058):
    beam('weiss', (x,y,z), (x,y,z+.105), .006)
    for i in range(8): a, b = math.tau*i/8, math.tau*(i+1)/8; add([c,'weiss'][i % 2], [(x,y,z+.12), (x+r*math.cos(a),y+r*math.sin(a),z+.088), (x+r*math.cos(b),y+r*math.sin(b),z+.088)], [[0,1,2]])
def tisch(x, y, z=.02, c='weiss'): cyl(c, x, y, z+.03, .026, .005, n=14); beam('eisen', (x,y,z), (x,y,z+.03), .006); [(box('holz2', x+a-.009, y+b-.009, z+.018, .018, .018, .004), beam('eisen', (x+a,y+b,z), (x+a,y+b,z+.018), .008)) for a, b in ((.04,0),(-.04,0),(0,-.04))]
def leine(x0, y0, x1, y1): # washing line
    beam('alu', (x0,y0,.02), (x0,y0,.1), .007); beam('alu', (x1,y1,.02), (x1,y1,.1), .007); beam('weiss', (x0,y0,.097), (x1,y1,.097), .003)
    for i, c in enumerate(('weiss','rot','hblau','sonne','weiss')): t = (i+.7)/5.6; q = (x0+(x1-x0)*t, y0+(y1-y0)*t); s = .024; dx, dy = (x1-x0), (y1-y0); l = math.hypot(dx, dy); dx, dy = dx/l*s/2, dy/l*s/2; add(c, [(q[0]-dx,q[1]-dy,.096),(q[0]+dx,q[1]+dy,.096),(q[0]+dx,q[1]+dy+.004,.06+u(-.006,.008)),(q[0]-dx,q[1]-dy+.004,.06)], [[0,1,2,3]])
def lampe(x, y, h=.2): beam('eisen', (x,y,.01), (x,y,h), .009); cyl('eisen', x, y, .01, .012, .02, n=8); ball('licht', x, y, h+.01, .015, 1, 10, 7); cyl('eisen', x, y, h+.02, .018, .008, .004, n=10)
def klima(x, y, z, s=.08): box('alu', x, y, z+.006, s, s*.8, s*.6); cyl('dunkel', x+s/2, y+s*.4, z+.006+s*.6, s*.28, .004, n=16); cyl('alu', x+s/2, y+s*.4, z+.01+s*.6, s*.1, .003, n=10); [box('dunkel', x+s, y+s*.1, z+.014+i*s*.13, .002, s*.6, .004) for i in range(4)]
def flachdach(x, y, z, w, d, m='weiss', b='kies2', h=.04): box(b, x+.01, y+.01, z, w-.02, d-.02, .008); [box(m, *q, z-.012, *s, h) for q, s in (((x-.012,y-.012),(w+.024,.024)), ((x-.012,y+d-.012),(w+.024,.024)), ((x-.012,y),(.024,d)), ((x+w-.012,y),(.024,d)))]
def markise(F, a, z, w, c='rot', dp=.1, dr=.04):
    n = max(3, round(w/.035))
    for i in range(n):
        q, r = a+w*i/n, a+w*(i+1)/n; add([c,'weiss'][i % 2], [pt(F, q, 0, z), pt(F, r, 0, z), pt(F, r, dp, z-dr), pt(F, q, dp, z-dr), pt(F, r, dp, z-dr-.014), pt(F, q, dp, z-dr-.014)], [[0,1,2,3],[3,2,4,5]])
def schuessel(x, y, z): beam('alu', (x,y,z), (x,y,z+.03), .006); ball('weiss', x+.004, y-.006, z+.042, .02, .5, 12, 5)
def flush2(sc):
    obs = flush(sc)
    for o in obs: o.data.shade_smooth(); o.data.set_sharp_from_angle(angle=.7)
    return obs
def scene2(samples=80):
    sc = scene(samples); fine_materials(); s = bpy.data.objects['sun']; s.data.angle = .045; s.data.energy = 4.7; s.data.color = (1,.92,.79); sc.cycles.max_bounces = 5; sc.render.resolution_percentage = 200; sc.render.film_transparent = True; return sc
