"""The app icon: blender -b --python app_icon.py -- OUT.png [SAMPLES]. Then app_icon_rahmen.py puts sky, sun and rounded frame around it."""
import bpy, math, random, sys
out, samples = sys.argv[sys.argv.index('--')+1], int((sys.argv[sys.argv.index('--')+2:] or ['64'])[0]); random.seed(5)
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene

def mat(n, c, r=.6, m=0, glow=0):
	x = bpy.data.materials.new(n); x.use_nodes = True; b = x.node_tree.nodes['Principled BSDF']
	b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Roughness'].default_value = r; b.inputs['Metallic'].default_value = m
	if glow: b.inputs['Emission Color'].default_value = (*c, 1); b.inputs['Emission Strength'].default_value = glow
	return x
M = {'gras': mat('gras', (.16,.5,.06), .9), 'erde': mat('erde', (.33,.13,.05), .9), 'teer': mat('teer', (.05,.06,.1), .7), 'gelb': mat('gelb', (1,.6,.02), .5, 0, .6), 'geh': mat('geh', (.62,.6,.62), .8),
	'an': mat('an', (1,.62,.16), .4, 0, 2.6), 'aus': mat('aus', (.03,.09,.22), .12, .3), 'stamm': mat('stamm', (.2,.08,.03)), 'laub': mat('laub', (.1,.42,.05), .9), 'laub2': mat('laub2', (.3,.6,.05), .9), 'rot': mat('rot', (.9,.05,.03), .4, 0, .8),
	'weiss': mat('weiss', (.86,.87,.9)), 'blau': mat('blau', (.06,.3,.75), .3), 'ziegel': mat('ziegel', (.75,.2,.09)), 'tuerkis': mat('tuerkis', (.04,.5,.52), .35), 'sand': mat('sand', (.9,.62,.32))}

def box(m, x, y, z, w, d, h, bev=.02):
	bpy.ops.mesh.primitive_cube_add(size=1, location=(x+w/2, y+d/2, z+h/2)); o = bpy.context.object; o.scale = (w, d, h); bpy.ops.object.transform_apply(location=False, rotation=False)
	o.data.materials.append(M[m])
	if bev: b = o.modifiers.new('b', 'BEVEL'); b.width = bev; b.segments = 3
	return o
def tower(m, x, y, w, h, floors, cols, z=.1, lit=.45): # windows on the two sides the camera sees, big enough to read when small
	box(m, x, y, z, w, w, h, .035); fh = h/floors; cw = w/cols
	for f in range(floors):
		for c in range(cols):
			for side in (0, 1):
				k = 'an' if random.random() < lit else 'aus'; a = c*cw+cw*.2; zz = z+f*fh+fh*.24
				if side: box(k, x+a, y-.012, zz, cw*.6, .03, fh*.56, 0)
				else: box(k, x+w-.018, y+a, zz, .03, cw*.6, fh*.56, 0)
	box('weiss', x-.03, y-.03, z+h, w+.06, w+.06, .07, .02); return z+h+.07
def tree(x, y, s=1, m='laub'):
	bpy.ops.mesh.primitive_cylinder_add(radius=.03*s, depth=.16*s, location=(x, y, .1+.08*s)); bpy.context.object.data.materials.append(M['stamm'])
	for dx, dy, dz, r in ((0,0,.27,.15), (.07,-.04,.21,.11), (-.07,.05,.22,.11)):
		bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=r*s, location=(x+dx*s, y+dy*s, .1+dz*s)); o = bpy.context.object; o.data.materials.append(M[m]); bpy.ops.object.shade_smooth()

# the plot: soil, grass, a crossing in front
box('erde', -2.1, -2.1, -.42, 4.2, 4.2, .42, .14); box('gras', -2.12, -2.12, -.06, 4.24, 4.24, .14, .06)
box('teer', -2.13, -1.52, .05, 4.26, .56, .045, .01); box('teer', .96, -2.13, .051, .56, 4.26, .045, .01)
for i in range(11):
	if not 7 <= i <= 8: box('gelb', -1.98+i*.38, -1.265, .09, .2, .05, .012, 0)
	if not 1 <= i <= 2: box('gelb', 1.215, -1.98+i*.38, .09, .05, .2, .012, 0)
box('geh', -2.0, -.9, .05, 2.84, 2.88, .05, .02)

# five towers, rising to the middle like the logo
t = tower('blau', -.55, -.05, .95, 3.3, 8, 2, .1, .55); z = tower('blau', -.4, .1, .65, .5, 1, 2, t, 1)
bpy.ops.mesh.primitive_cone_add(radius1=.1, radius2=.012, depth=.7, location=(-.075, .425, z+.35)); bpy.context.object.data.materials.append(M['weiss'])
bpy.ops.mesh.primitive_uv_sphere_add(radius=.08, location=(-.075, .425, z+.73)); bpy.context.object.data.materials.append(M['rot'])
tower('sand', -1.75, .05, .9, 2.5, 6, 2, .1, .5); tower('ziegel', -.1, 1.1, .8, 2.7, 6, 2, .1, .5); t = tower('tuerkis', -1.5, -.8, .75, 1.35, 3, 2, .1, .6); box('laub', -1.42, -.72, t-.02, .59, .59, .1, .04); t = tower('weiss', -.35, -.8, .8, .95, 2, 2, .1, .6); box('laub2', -.27, -.72, t-.02, .64, .64, .1, .04)
for q in ((-1.85,-1.8,1.2,'laub'), (-1.2,-1.85,1,'laub2'), (-.45,-1.8,1.25,'laub'), (.35,-1.85,1,'laub2'), (1.8,-.5,1.2,'laub2'), (1.83,.25,1,'laub'), (1.8,1.0,1.25,'laub2'), (1.82,1.75,1.1,'laub'), (1.82,-1.82,1.25,'laub')): tree(*q)
for x, y, c, turn in ((-.75,-1.47,'rot',0), (1.28,.45,'gelb',1)): # two cars
	w, d = (.2,.36) if turn else (.36,.2); box(c, x, y, .11, w, d, .1, .03); box('aus', x+w*.2, y+d*.2, .2, w*.6, d*.6, .07, .02)

sc.render.engine = 'CYCLES'; sc.cycles.samples = samples; sc.cycles.use_denoising = True; sc.render.film_transparent = True; sc.render.resolution_x = sc.render.resolution_y = 1400
try:
	p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'METAL'; p.get_devices()
	for d in p.devices: d.use = True
	sc.cycles.device = 'GPU'
except Exception: pass
sc.view_settings.view_transform = 'Standard'
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.42,.36,.75,1); w.node_tree.nodes['Background'].inputs[1].default_value = .75
def sun(rot, col, e, ang=.06): l = bpy.data.lights.new('s', 'SUN'); l.color = col; l.energy = e; l.angle = ang; o = bpy.data.objects.new('s', l); o.rotation_euler = [math.radians(a) for a in rot]; sc.collection.objects.link(o)
sun((52, 0, 62), (1,.72,.42), 4.2); sun((60, 0, -28), (.55,.6,1), .9, .5)
cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; cam.ortho_scale = 7.3; o = bpy.data.objects.new('c', cam); sc.collection.objects.link(o); sc.camera = o
a, e = math.radians(-45), math.radians(27); d = 20; mid = (0, 0, 1.55)
o.location = (mid[0]+d*math.cos(e)*math.cos(a), mid[1]+d*math.cos(e)*math.sin(a), mid[2]+d*math.sin(e)); o.rotation_euler = (math.pi/2-e, 0, a+math.pi/2)
sc.render.filepath = out; bpy.ops.render.render(write_still=True)
