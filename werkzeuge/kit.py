"""Skyline 2000 asset kit: shared geometry helpers, materials, camera and light.
1 unit = 1 map tile. Camera is 2:1 dimetric. Visible faces: -y (left) and +x (right)."""
import bpy, math, random
from mathutils import Vector
PX = 128 / math.sqrt(2)          # pixels per unit for 128 px wide tiles
STEP = 48 / (PX * math.cos(math.radians(30)))  # one terrain level
B, M, EM = {}, {}, []            # mesh buffers, materials, smoke emitters
R = random.Random(1)
u = lambda a, b: R.uniform(a, b)

def mat(n, c, r=.8, m=0, noise=0, scale=8, em=0):
    x = bpy.data.materials.new(n); x.use_nodes = True; t = x.node_tree
    b = next(q for q in t.nodes if q.type == 'BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Roughness'].default_value = r; b.inputs['Metallic'].default_value = m
    if em: b.inputs['Emission Color'].default_value = (*c, 1); b.inputs['Emission Strength'].default_value = em
    if noise:
        g = t.nodes.new('ShaderNodeNewGeometry'); no = t.nodes.new('ShaderNodeTexNoise')
        no.inputs['Scale'].default_value = scale; no.inputs['Detail'].default_value = 6
        cr = t.nodes.new('ShaderNodeValToRGB'); e = cr.color_ramp.elements
        e[0].position, e[1].position = .3, .7
        e[0].color = (*[max(0, v*(1-noise)) for v in c], 1); e[1].color = (*[min(1, v*(1+noise)) for v in c], 1)
        t.links.new(g.outputs['Position'], no.inputs['Vector']); t.links.new(no.outputs[0], cr.inputs[0]); t.links.new(cr.outputs[0], b.inputs['Base Color'])
    M[n] = x

def materials():
    for a in [
        ('lawn',(.13,.31,.035),.95,0,.3,9),('dirt',(.4,.25,.12),.95,0,.25,8),('road',(.085,.09,.1),.9,0,.15,20),('lot',(.17,.175,.18),.9,0,.12,14),
        ('walk',(.45,.44,.41),.9,0,.1,15),('line',(.85,.85,.8)),('yel',(.85,.5,.04)),('water',(.012,.2,.42),.1,0,.2,5),('sand',(.62,.47,.26),.95,0,.15,10),
        ('glass',(.045,.2,.42),.08,.7),('glass2',(.1,.33,.42),.1,.6),('glassb',(.015,.16,.5),.08,.6),('glassg',(.05,.3,.24),.1,.6),('win',(.045,.09,.15),.12,.3),('winlit',(.75,.5,.2),.4,0,0,8,.5),
        ('conc',(.55,.53,.48),.8,0,.08),('white',(.8,.79,.75),.6),('cream',(.72,.6,.4),.8,0,.08),('beige',(.58,.44,.27),.85,0,.1),('dark',(.1,.11,.13),.6),('grey',(.3,.31,.32),.8,0,.12),
        ('metal',(.45,.48,.5),.4,.6),('steel',(.6,.64,.68),.3,.7),('rust',(.33,.13,.05),.8,.2,.35,12),('blueroof',(.13,.3,.46),.5,.2,.1,14),('redroof',(.5,.07,.05),.55,.1,.12,14),
        ('brick',(.36,.095,.055),.9,0,.22,25),('brick2',(.5,.19,.085),.9,0,.2,25),('brown',(.2,.11,.06),.9,0,.2,25),('stone',(.42,.37,.28),.9,0,.25,12),
        ('roofg',(.32,.32,.31),.95,0,.15,15),('slate',(.1,.125,.17),.8,0,.25,20),('tile',(.52,.13,.045),.8,0,.25,20),('rgreen',(.08,.27,.17),.7,0,.15,16),
        ('teal',(.05,.36,.36),.7),('mustard',(.72,.4,.06),.7),('pink',(.62,.22,.18),.7),('sky',(.2,.45,.65),.6),('gold',(.8,.5,.1),.3,.7),('copper',(.17,.45,.36),.6,.1,.15,10),
        ('trunk',(.12,.06,.03)),('leaf',(.045,.17,.02),.9,0,.5,14),('leaf2',(.12,.25,.025),.9,0,.5,14),('leaf3',(.38,.2,.03),.9,0,.4,14),('pine',(.02,.11,.035),.9,0,.5,14),
        ('red',(.62,.03,.02),.35),('blue',(.03,.14,.5),.35),('yellow',(.85,.5,.02),.35),('orange',(.75,.2,.02),.4),('green',(.04,.38,.08),.5),('neon',(.1,.8,1),.4,0,0,8,1.5),('magenta',(.9,.1,.55),.4,0,0,8,.8),
        ('burnt',(.13,.115,.1),.95,0,.35,12),('board',(.33,.2,.1),.9,0,.3,20),('sea',(.01,.14,.34),.1,0,.2,4)]:
        mat(*a)

def add(m, v, f):
    V, F = B.setdefault(m, ([], [])); o = len(V); V.extend(v); F.extend([[i+o for i in q] for q in f])
CF = [[0,3,2,1],[4,5,6,7],[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]]
def box(m, x, y, z, w, d, h):
    add(m, [(x,y,z),(x+w,y,z),(x+w,y+d,z),(x,y+d,z),(x,y,z+h),(x+w,y,z+h),(x+w,y+d,z+h),(x,y+d,z+h)], CF)
def taper(m, x, y, z, w, d, h, k):
    a, b = w*(1-k)/2, d*(1-k)/2
    add(m, [(x,y,z),(x+w,y,z),(x+w,y+d,z),(x,y+d,z),(x+a,y+b,z+h),(x+w-a,y+b,z+h),(x+w-a,y+d-b,z+h),(x+a,y+d-b,z+h)], CF)
def cyl(m, x, y, z, r, h, r2=None, n=24):
    r2 = r if r2 is None else r2
    v = [(x+math.cos(math.tau*i/n)*q, y+math.sin(math.tau*i/n)*q, zz) for q, zz in ((r,z),(r2,z+h)) for i in range(n)]
    add(m, v, [[i,(i+1)%n,(i+1)%n+n,i+n] for i in range(n)]+[list(range(n))[::-1], list(range(n,2*n))])
def beam(m, p, q, t=.02):
    p, q = Vector(p), Vector(q); d = (q-p).normalized(); a = d.cross(Vector((0,0,1)) if abs(d.z) < .9 else Vector((1,0,0))).normalized()*t/2; b = d.cross(a).normalized()*t/2
    add(m, [tuple(o+s*a+k*b) for o in (p,q) for s,k in ((-1,-1),(1,-1),(1,1),(-1,1))], CF)
def ball(m, x, y, z, r, sq=1, n=20, k=10, j=0, half=False):
    v, f = [], []
    a0 = math.pi/2 if half else 0
    for q in range(k+1):
        a = a0+(math.pi-a0)*q/k
        for i in range(n):
            s = r*(1 if not j else u(1-j, 1+j*.6)); v.append((x+s*math.sin(a)*math.cos(math.tau*i/n), y+s*math.sin(a)*math.sin(math.tau*i/n), z-s*sq*math.cos(a)))
    for q in range(k):
        for i in range(n): f.append([q*n+i, q*n+(i+1)%n, (q+1)*n+(i+1)%n, (q+1)*n+i])
    add(m, v, f)
def tree(x, y, s=1, z=0, kind=None):
    s *= u(.8, 1.2); kind = kind or ('pine' if R.random() < .3 else 'oak')
    if kind == 'pine':
        cyl('trunk', x, y, z, .015*s, .1*s, n=6)
        for i in range(4): cyl('pine', x, y, z+(.06+i*.09)*s, (.12-i*.025)*s, .15*s, .005, n=11)
    else:
        cyl('trunk', x, y, z, .016*s, .14*s, n=6); m = R.choice(['leaf','leaf','leaf2','leaf2','leaf3'] if R.random() < .35 else ['leaf','leaf2'])
        for i in range(6): ball(m, x+u(-.06,.06)*s, y+u(-.06,.06)*s, z+(.2+u(-.04,.07))*s, .075*s, 1, 10, 6, .16)
def car(x, y, ax, c=None, z=.022):
    c = c or R.choice(['red','blue','yellow','white','dark','steel']); L, W = .17, .08
    w, d = (L, W) if ax == 0 else (W, L)
    box(c, x-w/2, y-d/2, z+.01, w, d, .035); box('win', x-w*.3, y-d*.3, z+.045, w*.6, d*.6, .028)
def gable(m, x, y, z, w, d, h, ax=1, o=.035, wall=None):
    if ax:
        v = [(x-o,y-o,z),(x+w+o,y-o,z),(x+w+o,y+d+o,z),(x-o,y+d+o,z),(x+w/2,y-o,z+h),(x+w/2,y+d+o,z+h)]; f = [[0,4,5,3],[1,2,5,4],[0,3,2,1]]
        if wall: add(wall, [(x,y,z),(x+w,y,z),(x+w/2,y,z+h*.9)], [[0,1,2]])
    else:
        v = [(x-o,y-o,z),(x+w+o,y-o,z),(x+w+o,y+d+o,z),(x-o,y+d+o,z),(x-o,y+d/2,z+h),(x+w+o,y+d/2,z+h)]; f = [[0,1,5,4],[2,3,4,5],[0,3,2,1]]
        if wall: add(wall, [(x+w,y,z),(x+w,y+d,z),(x+w,y+d/2,z+h*.9)], [[0,1,2]])
    add(m, v, f)
def hip(m, x, y, z, w, d, h, o=.035):
    k = min(w, d)/2; x0, y0, x1, y1 = x-o, y-o, x+w+o, y+d+o
    p, q = ((x+k, y+d/2, z+h), (x+w-k, y+d/2, z+h)) if w >= d else ((x+w/2, y+k, z+h), (x+w/2, y+d-k, z+h))
    v = [(x0,y0,z),(x1,y0,z),(x1,y1,z),(x0,y1,z),p,q]
    add(m, v, [[0,1,5,4],[1,2,5],[2,3,4,5],[3,0,4],[0,3,2,1]] if w >= d else [[0,1,4],[1,2,5,4],[2,3,5],[3,0,4,5],[0,3,2,1]])
def fac(x, y, z, w, d, h, wall, nf=None, bay=.19, win='win', fx=.55, fz=.58, sill='white', band=None, lit=.03):
    box(wall, x, y, z, w, d, h); nf = nf or max(1, round(h/.17)); fh = h/nf; e = .008; nx, ny = max(1, round(w/bay)), max(1, round(d/bay))
    for f in range(nf):
        zz = z+f*fh+fh*(1-fz)/2
        if band: box(band, x-.008, y-.008, z+f*fh-.008, w+.016, d+.016, .018)
        for i in range(nx):
            ww = w/nx*fx; xx = x+w/nx*(i+.5)-ww/2; box('winlit' if R.random() < lit else win, xx, y-e/2, zz, ww, .02, fh*fz)
            if sill: box(sill, xx-.004, y-e*1.6, zz-.01, ww+.008, .02, .01)
        for i in range(ny):
            ww = d/ny*fx; yy = y+d/ny*(i+.5)-ww/2; box('winlit' if R.random() < lit else win, x+w-.012, yy, zz, .016, ww, fh*fz)
            if sill: box(sill, x+w-.007, yy-.004, zz-.01, .02, ww+.008, .01)
def curtain(x, y, z, w, d, h, g='glass', fr='white', fh=.13, bay=.15, t=.012):
    box(g, x, y, z, w, d, h); n = max(1, round(h/fh))
    for i in range(n+1): box(fr, x-.007, y-.007, z+i*h/n-t/2, w+.014, d+.014, t)
    for k in range(1, round(w/bay)): box(fr, x+w*k/round(w/bay)-t/2, y-.012, z, t, .02, h)
    for k in range(1, round(d/bay)): box(fr, x+w-.008, y+d*k/round(d/bay)-t/2, z, .02, t, h)
    for a in (-.012, w-.014):
        for b in (-.012, d-.014): box(fr, x+a, y+b, z, .026, .026, h)
def rf(x, y, z, w, d, wall='conc', n=4, pad=False):
    t = .03; box('roofg', x, y, z, w, d, .012)
    for a in ((x-t/2,y-t/2,w+t,t),(x-t/2,y+d-t/2,w+t,t),(x-t/2,y,t,d),(x+w-t/2,y,t,d)): box(wall, a[0], a[1], z-.012, a[2], a[3], .055)
    if pad:
        r = min(w, d)*.36; cyl('dark', x+w/2, y+d/2, z+.012, r, .03, n=32); cyl('line', x+w/2, y+d/2, z+.04, r*.8, .004, n=32); cyl('dark', x+w/2, y+d/2, z+.043, r*.7, .004, n=32)
        for a in ((-.3,-.3,.12,.6),(.18,-.3,.12,.6),(-.2,-.06,.4,.12)): box('line', x+w/2+a[0]*r, y+d/2+a[1]*r, z+.046, a[2]*r, a[3]*r, .004)
        return
    for _ in range(n):
        q = u(.06, .14)*min(1.3, max(.6, w)); xx = u(x+.05, max(x+.06, x+w-q-.05)); yy = u(y+.05, max(y+.06, y+d-q-.05)); k = R.random()
        if k < .55: box('metal', xx, yy, z, q, q*.8, u(.04,.09)); cyl('dark', xx+q/2, yy+q*.4, z+.09, q*.25, .01, n=12)
        elif k < .8: box('conc', xx, yy, z, q*1.3, q, .11)
        else: cyl('steel', xx+q/2, yy+q/2, z, q*.4, .08, n=12)
def awn(x, y, z, w, c='red', dp=.12):
    n = max(2, round(w/.12))
    for i in range(n): box([c,'white'][i%2], x+i*w/n, y-dp, z, w/n, dp, .02)
def shopfront(x, y, z, w, d, h=.2, c='red', frame='white'):
    box('glass2', x+.04, y-.01, z+.02, w-.08, .02, h*.75); box('glass2', x+w-.01, y+.04, z+.02, .02, d-.08, h*.75); awn(x+.04, y, z+h*.85, w-.08, c)
def stack(x, y, h, r=.05, c='brick2', z=0, smoke=True):
    cyl(c, x, y, z, r*1.25, h, r, n=18); cyl('white', x, y, z+h*.86, r*1.07, h*.05, n=18); cyl('red', x, y, z+h*.92, r*1.05, h*.05, n=18); cyl('dark', x, y, z+h, r*.8, .008, n=18)
    if smoke: EM.append((x, y, z+h))
def sphere_tank(x, y, r, m='sky'):
    for i in range(8):
        a = math.tau*i/8; beam('white', (x+r*.92*math.cos(a), y+r*.92*math.sin(a), 0), (x+r*.92*math.cos(a), y+r*.92*math.sin(a), r*1.25), .022)
    ball(m, x, y, r*1.25, r, 1, 28, 14); cyl('white', x, y, r*1.23, r*1.02, .025, n=28); box('metal', x-.04, y-.04, r*2.24, .08, .08, .04)
def tank(x, y, r, h, m='white'):
    cyl(m, x, y, 0, r, h, n=28); cyl('metal', x, y, h, r, r*.25, r*.15, n=28); cyl('metal', x, y, h*.5, r*1.02, .015, n=28)
    beam('dark', (x+r, y-.02, 0), (x+r, y-.02, h), .015)
def saw(x, y, z, w, d, n, m='steel'):
    s = d/n
    for i in range(n):
        a = y+i*s; add(m, [(x,a,z),(x+w,a,z),(x+w,a+s,z),(x,a+s,z),(x+w,a+s*.95,z+s*.55),(x,a+s*.95,z+s*.55)], [[0,1,4,5],[1,2,4],[0,5,3],[2,3,5,4]])
        box('glass2', x+.05, a+s*.2, z+s*.11, w-.1, s*.3, .012)
def vault(m, x, y, z, w, d, h, ax=0, n=14):
    L, W = (w, d) if ax == 0 else (d, w); P = [(W/2-math.cos(math.pi*i/n)*W/2, math.sin(math.pi*i/n)*h) for i in range(n+1)]
    v = [((x+l, y+a, z+b) if ax == 0 else (x+a, y+l, z+b)) for l in (0, L) for a, b in P]
    add(m, v, [[i, i+1, i+n+2, i+n+1] for i in range(n)]+[list(range(n+1)), list(range(n+1, 2*n+2))[::-1]])
def crane(x, y, h, L=.9, m='yellow'):
    for a in (-.03,.03):
        for b in (-.03,.03): beam(m, (x+a,y+b,0), (x+a,y+b,h), .014)
    k = int(h/.12)
    for i in range(k):
        z = i*h/k; beam(m, (x-.03,y-.03,z), (x+.03,y-.03,z+h/k), .01); beam(m, (x+.03,y-.03,z), (x+.03,y+.03,z+h/k), .01)
    beam(m, (x-L*.35,y,h), (x+L*.65,y,h), .035); beam(m, (x,y,h), (x,y,h+.18), .03); beam('dark', (x,y,h+.18), (x+L*.6,y,h), .008); beam('dark', (x,y,h+.18), (x-L*.33,y,h), .008)
    box('conc', x-L*.38, y-.04, h-.1, .12, .08, .1); beam('dark', (x+L*.45,y,h), (x+L*.45,y,h-.35), .008); box('white', x+.03, y-.035, h-.09, .07, .07, .08)
def fence(n, m='grey', h=.07):
    for i in range(n*5+1):
        q = .05+i*(n-.1)/(n*5); beam(m, (q,.05,0), (q,.05,h), .01); beam(m, (n-.05,q,0), (n-.05,q,h), .01)
    beam(m, (.05,.05,h), (n-.05,.05,h), .01); beam(m, (n-.05,.05,h), (n-.05,n-.05,h), .01)
def lot(n, m='walk'): box('walk', 0, 0, -.01, n, n, .024); box(m, .035, .035, 0, n-.07, n-.07, .02)
def rim(n, ds=.27, s=.7, skip=()):
    k = int(n/ds)
    for i in range(k):
        q = (i+.5)*n/k
        if 'b' not in skip: tree(q, n-.1, s)
        if 'l' not in skip: tree(.1, q, s)
def scene(samples=40):
    bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; M.clear(); materials()
    s = bpy.data.lights.new('sun','SUN'); s.energy = 4.4; s.angle = .03; s.color = (1,.93,.82); so = bpy.data.objects.new('sun', s)
    so.rotation_euler = (math.radians(43), 0, math.radians(-28)); sc.collection.objects.link(so)
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = next(q for q in w.node_tree.nodes if q.type == 'BACKGROUND')
    bg.inputs[0].default_value = (.55,.7,1,1); bg.inputs[1].default_value = .8
    c = bpy.data.cameras.new('c'); c.type = 'ORTHO'; c.clip_end = 500; co = bpy.data.objects.new('c', c); co.rotation_euler = (math.radians(60), 0, math.radians(45)); sc.collection.objects.link(co); sc.camera = co
    sc.render.engine = 'CYCLES'; p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'METAL'; p.get_devices()
    for d in p.devices: d.use = d.type == 'METAL'
    sc.cycles.device = 'GPU'; sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4; sc.render.use_persistent_data = True
    sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - Medium High Contrast'; sc.view_settings.exposure = .12
    sc.render.image_settings.file_format = 'PNG'; return sc
def flush(sc):
    out = []
    for m, (v, f) in B.items():
        me = bpy.data.meshes.new(m); me.from_pydata(v, [], f); me.materials.append(M[m]); me.update(); ob = bpy.data.objects.new(m, me); sc.collection.objects.link(ob); out.append(ob)
    B.clear(); return out
def aim(sc, t, w, h):
    f = Vector((math.sin(math.radians(60))*math.sin(math.radians(45)), -math.sin(math.radians(60))*math.cos(math.radians(45)), .5))
    sc.camera.location = Vector(t)+f*100; sc.camera.data.ortho_scale = max(w, h)/PX; sc.render.resolution_x, sc.render.resolution_y = w, h
