"""blender -b --python symbole.py -- OUT : small glossy icons for the toolbar"""
import sys, math
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__))); from kit import *
out = sys.argv[sys.argv.index('--')+1]; sc = scene(48); sc.render.film_transparent = True; sc.render.resolution_x = sc.render.resolution_y = 420; sc.view_settings.view_transform = 'Standard'; sc.view_settings.look = 'None'; sc.view_settings.exposure = -.25
C = dict(red=(.9,.05,.03), blue=(.03,.25,.9), lblue=(.12,.55,1), gold=(1,.5,.03), yel=(1,.62,.02), green=(.08,.55,.08), lgreen=(.25,.8,.12), dgreen=(.03,.3,.06), white=(.9,.92,.95), grey=(.3,.34,.38), dark=(.03,.04,.05), orange=(1,.25,.01), brown=(.3,.12,.04), cream=(.95,.85,.65), pink=(.95,.2,.5), viol=(.4,.15,.9), steel=(.6,.65,.7))
for k, c in C.items(): mat('s_'+k, c, .28, .7 if k in ('gold','steel') else 0)
def ext(c, pts, d=.3, y=0, bev=.04, holes=()):
    cu = bpy.data.curves.new('c', 'CURVE'); cu.dimensions = '2D'; cu.fill_mode = 'BOTH'; cu.extrude = d/2; cu.bevel_depth = bev; cu.bevel_resolution = 3
    for P in [pts, *holes]:
        s = cu.splines.new('POLY'); s.points.add(len(P)-1); s.use_cyclic_u = True
        for q, (a, b) in zip(s.points, P): q.co = (a, b, 0, 1)
    o = bpy.data.objects.new('c', cu); o.rotation_euler = (math.pi/2, 0, 0); o.location = (0, y, 0); cu.materials.append(M['s_'+c]); sc.collection.objects.link(o)
def cir(x, z, r, n=40, a0=0, a1=math.tau): return [(x+r*math.cos(a0+(a1-a0)*i/n), z+r*math.sin(a0+(a1-a0)*i/n)) for i in range(n+(a1-a0 < 6.2))]
def star(x, z, r, k=.45, n=5): return [(x+(r if i%2==0 else r*k)*math.sin(i*math.pi/n), z+(r if i%2==0 else r*k)*math.cos(i*math.pi/n)) for i in range(2*n)]
def rec(x0, z0, x1, z1): return [(x0,z0),(x1,z0),(x1,z1),(x0,z1)]
def bx(c, x, y, z, sx, sy, sz, r=.03):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(x+sx/2,y+sy/2,z+sz/2)); o = bpy.context.object; o.scale = (sx,sy,sz); bpy.ops.object.transform_apply(scale=True, location=False, rotation=False); b = o.modifiers.new('b','BEVEL'); b.width = r; b.segments = 3; o.data.materials.append(M['s_'+c]); return o
def cy(c, x, y, z, r, h, rot=(0,0,0), n=40):
    bpy.ops.mesh.primitive_cylinder_add(vertices=n, radius=r, depth=h, location=(x,y,z), rotation=rot); o = bpy.context.object; b = o.modifiers.new('b','BEVEL'); b.width = .03; b.segments = 2; o.data.materials.append(M['s_'+c]); bpy.ops.object.shade_auto_smooth()
def ball(c, x, y, z, r): bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=(x,y,z), segments=32, ring_count=16); o = bpy.context.object; o.data.materials.append(M['s_'+c]); bpy.ops.object.shade_smooth()
def cone(c, x, y, z, r, h): bpy.ops.mesh.primitive_cone_add(vertices=32, radius1=r, depth=h, location=(x,y,z+h/2)); o = bpy.context.object; o.data.materials.append(M['s_'+c]); bpy.ops.object.shade_auto_smooth()
def roof(c, x, y, z, sx, sy, h): add('s_'+c, [(x,y,z),(x+sx,y,z),(x+sx,y+sy,z),(x,y+sy,z),(x,y+sy/2,z+h),(x+sx,y+sy/2,z+h)], [[0,1,5,4],[2,3,4,5],[1,2,5],[3,0,4],[0,3,2,1]])
def plate(c): bx(c, -1, -1, -.22, 2, 2, .2, .05)
def tree(x, y, s): cy('brown', x, y, .15*s, .07*s, .3*s); cone('green', x, y, .25*s, .42*s, .75*s); cone('lgreen', x, y, .65*s, .32*s, .65*s)
PT = [[(0,1),(-.45,-.08),(-.08,-.08),(-.25,-1),(.5,.22),(.1,.22),(.35,1)]]
def i_doze():
    for y in (-.62, .38): bx('dark', -.75, y, 0, 1.35, .26, .42, .16)
    bx('yel', -.7, -.4, .3, 1.15, .8, .38); bx('yel', -.6, -.36, .66, .62, .72, .55); bx('dark', -.54, -.4, .78, .5, .8, .32, .02); bx('yel', -.66, -.42, 1.18, .74, .84, .1); cy('dark', .25, .18, .85, .06, .45); bx('steel', .82, -.75, .02, .14, 1.5, .62); bx('grey', .4, -.6, .2, .5, .1, .12); bx('grey', .4, .5, .2, .5, .1, .12)
def i_land(): plate('brown'); bx('lgreen', -1, -1, -.04, 2, 2, .1); bx('lblue', -1, -1, -.02, .75, 2, .1, .02); tree(.35, .35, 1.15); tree(.6, -.45, .85)
def i_tree(): tree(0, 0, 1.7)
def i_road(): bx('grey', -1, -.62, -.1, 2, 1.24, .14); [bx('white', -.9+i*.68, -.05, .03, .4, .1, .03, .005) for i in range(3)]; [bx('white', -1, y, .03, 2, .07, .03, .005) for y in (-.55, .48)]
def i_rail(): [bx('brown', -.95+i*.4, -.65, -.05, .2, 1.3, .12) for i in range(5)]; [bx('steel', -1.05, y, .07, 2.1, .1, .14, .02) for y in (-.42, .32)]
def i_bolt(): ext('red', PT[0], .3)
def i_tap(): cy('blue', .15, 0, .25, .2, 1.3, (0,math.pi/2,0)); cy('blue', -.5, 0, -.02, .2, .55); ball('blue', -.5, 0, .25, .2); cy('steel', .2, 0, .55, .08, .4); cy('steel', .2, 0, .75, .07, .8, (0,math.pi/2,0)); cy('steel', .72, 0, .25, .32, .14, (0,math.pi/2,0)); ball('lblue', -.5, 0, -.72, .19); cone('lblue', -.5, 0, -.66, .165, .34)
def house(c, r): bx(c, -.55, -.5, 0, 1.1, 1, .6); roof(r, -.68, -.64, .58, 1.36, 1.28, .6); bx('cream', .54, -.12, .02, .04, .26, .4, .01); bx('cream', -.25, -.53, .2, .32, .04, .25, .01)
def i_homes(): plate('green'); house('lgreen', 'dgreen'); flush(sc)
def i_shops(): plate('blue'); bx('lblue', -.65, -.6, 0, 1.3, 1.2, .62); bx('blue', -.7, -.65, .6, 1.4, 1.3, .12); bx('cream', -.5, -.63, .12, 1, .04, .3, .01); bx('cream', .64, -.45, .12, .04, .9, .3, .01); bx('white', .6, -.6, .44, .28, 1.2, .08)
def i_work(): plate('gold'); bx('yel', -.8, -.5, 0, 1.6, 1.1, .5); [cy('yel', x, .2, .75, .13, 1.3) for x in (-.55, -.12)]; [cy('red', x, .2, 1.33, .135, .14) for x in (-.55, -.12)]; [roof('gold', .1+i*.35, -.5, .5, .35, 1.1, .3) for i in range(2)]; [bx('cream', -.68+i*.4, -.53, .15, .24, .04, .2, .01) for i in range(4)]; flush(sc)
def i_badge(): ext('gold', [(0,-1),(.5,-.72),(.78,-.2),(.72,.45),(.85,.75),(.45,.72),(0,1),(-.45,.72),(-.85,.75),(-.72,.45),(-.78,-.2),(-.5,-.72)], .22, 0, .07); ext('white', star(0, .05, .48), .1, -.2)
def i_book(): ext('brown', [(-1.02,-.62),(0,-.78),(1.02,-.62),(1.02,.6),(0,.42),(-1.02,.6)], .1, .1); ext('cream', [(-.94,-.5),(-.5,-.42),(-.04,-.66),(-.04,.5),(-.5,.74),(-.94,.64)], .16); ext('white', [(.94,-.5),(.5,-.42),(.04,-.66),(.04,.5),(.5,.74),(.94,.64)], .16); [ext('grey', rec(x,z,x+.5,z+.05), .02, -.14, .005) for x in (-.76,.26) for z in (.3,.08,-.14)]
def i_park(): plate('lgreen'); tree(-.4, .35, 1.1); tree(.45, .5, .8); cy('lblue', .3, -.35, 0, .42, .08); bx('brown', -.75, -.6, .12, .55, .22, .07)
def i_star(): ext('gold', star(0, 0, 1, .48), .3, 0, .07)
def i_dist(): plate('steel'); [bx(c, x, y, 0, .86, .86, .16+h) for c, x, y, h in (('green',-.93,.07,.1),('blue',.07,.07,.25),('gold',-.93,-.93,.02),('red',.07,-.93,.12))]
def i_move(): ext('lblue', [(0,1),(.32,.62),(.12,.62),(.12,.12),(.62,.12),(.62,.32),(1,0),(.62,-.32),(.62,-.12),(.12,-.12),(.12,-.62),(.32,-.62),(0,-1),(-.32,-.62),(-.12,-.62),(-.12,-.12),(-.62,-.12),(-.62,-.32),(-1,0),(-.62,.32),(-.62,.12),(-.12,.12),(-.12,.62),(-.32,.62)], .2)
def rot(P, a): return [(x*math.cos(a)-z*math.sin(a), x*math.sin(a)+z*math.cos(a)) for x, z in P]
def i_pick(): a = -.75; ext('lblue', rot([(-.13,-.7),(0,-1),(.13,-.7),(.17,.2),(-.17,.2)], a), .22); ext('steel', rot(rec(-.34,.2,.34,.36), a), .3); ext('red', rot([(-.2,.38),(.2,.38),(.26,.75),(.15,1),(-.15,1),(-.26,.75)], a), .3)
def i_look(): ext('steel', cir(-.2,.2,.72), .16, 0, .05, [cir(-.2,.2,.52)]); ext('lblue', cir(-.2,.2,.52), .03, .02, .01); ext('brown', rot(rec(-.13,-1.25,.13,-.68), .785), .22, 0, .05)
def arr(k): P = [(-.95,.15),(-.25,.75),(-.25,.38)]+[(.05+.8*math.sin(t), -.42+.8*math.cos(t)) for t in [i*.18 for i in range(9)]]+[(.52,-.5)]+[(.05+.42*math.sin(t), -.42+.38*math.cos(t)) for t in [i*.18 for i in range(8,-1,-1)]]+[(-.25,-.06),(-.25,-.45)]; ext('steel', [(k*x, z) for x, z in P][::k], .2)
def i_undo(): arr(1)
def i_redo(): arr(-1)
# views and infos
def i_drop(): ext('lblue', [(0,1)]+[(.62*math.cos(t), -.3+.62*math.sin(t)) for t in [.45-i*(math.pi+.9)/30 for i in range(31)]], .3, 0, .06)
def i_car(): bx('red', -.95, -.45, .15, 1.9, .9, .36, .1); bx('red', -.5, -.4, .48, .95, .8, .34, .1); bx('dark', -.46, -.42, .54, .87, .84, .2, .03); [cy('dark', x, y, .17, .2, .16, (math.pi/2,0,0)) for x in (-.55,.55) for y in (-.42,.42)]
def i_dirt(): [ball('grey', x, y, z, r) for x, y, z, r in ((-.45,0,.45,.36),(0,.1,.75,.46),(.45,0,.5,.36),(.1,-.2,.4,.36))]; cy('red', 0, 0, -.35, .2, .8); cy('white', 0, 0, -.2, .205, .16)
def i_value(): ext('lgreen', [(-.4,.85),(.55,.85),(1,.35),(.1,-.95),(-.85,.35)], .25); ext('white', [(-.3,.62),(.45,.62),(.7,.38),(-.55,.38)], .06, -.18)
def i_crime(): ext('white', cir(0,.25,.62), .3); ext('white', rec(-.32,-.6,.32,-.2), .26); [ext('dark', cir(x,.2,.17), .05, -.2, .01) for x in (-.24,.24)]; [ext('dark', rec(x-.02,-.6,x+.02,-.35), .05, -.19, .005) for x in (-.12,.12)]
def i_flame(): ext('red', [(-.05,1),(.2,.45),(.42,.6),(.68,0),(.6,-.5),(.3,-.85),(-.3,-.85),(-.62,-.5),(-.66,.05),(-.35,.5)], .28, 0, .07); ext('yel', [(0,.2),(.28,-.25),(.26,-.6),(0,-.78),(-.26,-.6),(-.3,-.25)], .1, -.22)
def i_town(): bx('steel', -.9, -.3, 0, .6, .6, 1); bx('lblue', -.2, -.2, 0, .55, .55, 1.6); bx('white', .4, -.4, 0, .55, .6, .8); [bx('yel', -.8+(i%2)*.22, -.32, .2+i//2*.28, .12, .04, .14, .005) for i in range(6)]
def i_law(): ext('cream', rec(-.62,-.9,.62,.9), .1); [ext('grey', rec(-.42,z,.42,z+.07), .02, -.1, .005) for z in (.5,.25,0)]; ext('red', cir(.25,-.5,.24), .06, -.12, .02)
def i_coin(): [cy('gold', 0, 0, z, .7, .16) for z in (0,.2,.4)]; cy('yel', 0, 0, .5, .5, .06)
def i_map(): ext('lgreen', [(-1,-.6),(-.35,-.8),(-.35,.6),(-1,.8)], .08); ext('green', [(-.33,-.8),(.33,-.6),(.33,.8),(-.33,.6)], .08); ext('lblue', [(.35,-.6),(1,-.8),(1,.6),(.35,.8)], .08); ext('red', [(0,-.1),(.3,.45),(.2,.8),(-.2,.8),(-.3,.45)], .12, -.18)
def i_cam(): bx('grey', -.9, -.25, -.55, 1.8, .5, 1.1, .1); bx('grey', -.4, -.25, .5, .8, .5, .25, .06); cy('dark', 0, -.3, 0, .42, .2, (math.pi/2,0,0)); cy('lblue', 0, -.42, 0, .28, .06, (math.pi/2,0,0))
def i_people(): ball('cream', 0, 0, .52, .36); cone('lblue', 0, 0, -.85, .7, 1.25)
def i_dove(): ball('lblue', .15, 0, -.1, .62); ball('lblue', -.35, 0, .5, .38); cone('lblue', .85, 0, -.35, .3, .7); ball('white', -.5, -.3, .58, .11); ball('dark', -.54, -.38, .58, .06); ext('orange', [(-.7,.52),(-1.08,.4),(-.68,.34)], .12); ext('yel', cir(-.33,.66,.42,20,.1,math.pi-.1), .6, 0, .04)
def i_paper(): ext('white', rec(-.8,-.85,.8,.85), .1); ext('dark', rec(-.62,.48,.62,.68), .02, -.1, .005); ext('lblue', rec(-.62,-.2,-.05,.3), .02, -.1, .005); [ext('grey', rec(a,z,.62,z+.07), .02, -.1, .005) for a, z in ((.1,.2),(.1,0),(.1,-.2),(-.62,-.42),(-.62,-.62))]
def i_sun(): ball('yel', 0, 0, 0, .5); [ext('yel', rot([(-.09,.66),(.09,.66),(.05,1),(-.05,1)], i*math.pi/4), .1) for i in range(8)]
def i_snow(): [ext('lblue', rot(P, i*math.pi/3), .16) for i in range(6) for P in (rec(-.08,0,.08,1), rot([(x+.0, z) for x, z in rec(-.06,.0,.06,.36)], 0))]; [ext('lblue', rot([(-.06,.55),(.06,.5),(.34,.8),(.26,.9)], i*math.pi/3), .14) for i in range(6)]; [ext('lblue', rot([(.06,.55),(-.06,.5),(-.34,.8),(-.26,.9)], i*math.pi/3), .14) for i in range(6)]
def i_leaf(): ext('orange', rot([(0,1),(.3,.62),(.5,.2),(.48,-.2),(.28,-.55),(0,-.72),(-.28,-.55),(-.48,-.2),(-.5,.2),(-.3,.62)], -.6), .16, 0, .05); ext('brown', rot(rec(-.05,-1.1,.05,.6), -.6), .22)
def i_bloom(): [ext('pink', cir(.52*math.sin(i*math.tau/5), .52*math.cos(i*math.tau/5), .4), .16, 0, .05) for i in range(5)]; ext('yel', cir(0,0,.3), .3, -.05, .05)
FLAT = 'snow leaf bloom bolt badge book star move pick look undo redo drop value crime flame law map paper sun'.split()
cam = sc.camera; keep = set(sc.collection.objects); import re
only = sys.argv[sys.argv.index('--')+2:]
sun = bpy.data.objects['sun']; sun.data.energy = 3.4; sun.data.angle = .3
for fn in [k for k in list(globals()) if k.startswith('i_')]:
    n = fn[2:]
    if only and n not in only: continue
    for o in list(sc.collection.objects):
        if o not in keep: bpy.data.objects.remove(o)
    globals()[fn](); flush(sc); bpy.context.view_layer.update(); flat = n in FLAT or n in ('tap','cam','dove','people','dirt')
    d = Vector((.38,-1,.32)) if flat else Vector((1,-1.35,1.05)); d.normalize(); cam.rotation_euler = d.to_track_quat('Z','Y').to_euler(); bpy.context.view_layer.update()
    inv = cam.rotation_euler.to_matrix().transposed(); P = []; dg = bpy.context.evaluated_depsgraph_get()
    for o in sc.collection.objects:
        if o not in keep: e = o.evaluated_get(dg); P += [inv @ (e.matrix_world @ Vector(c)) for c in e.bound_box]
    lo = [min(p[k] for p in P) for k in (0,1)]; hi = [max(p[k] for p in P) for k in (0,1)]
    c = cam.rotation_euler.to_matrix() @ Vector(((lo[0]+hi[0])/2, (lo[1]+hi[1])/2, 0)); cam.location = c+d*30; cam.data.ortho_scale = max(hi[0]-lo[0], hi[1]-lo[1])*1.03
    sun.rotation_euler = (math.radians(48), 0, math.radians(-25)); sc.render.filepath = '%s/%s.png' % (out, n); bpy.ops.render.render(write_still=True)
