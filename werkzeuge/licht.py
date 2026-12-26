"""What the game needs to light a picture by itself: next to NAME.png (without any shadow on the ground) it writes
NAME_d.png, the same view with red = height, green = lamps and windows, blue = how much a surface looks up (snow) or, below .35, into the sun,
and NAME_h.png, the height seen from above, 16 pixels per cell, for the shadows.
Blender loses materials when pictures and data take turns, so render twice: once with BILD=1 and once with DATEN=1."""
import bpy, math
HIGH = 6.0 # height that is full red
LAMP = {'licht', 'neon', 'winlit', 'magenta'}
PANE = {'glas', 'win', 'vorh'}
WALL = {'glasb', 'glass', 'glass2', 'glassb', 'glassg', 'glasd', 'glasn', 'glasw', 'glaso', 'glasr'}
SHOP = {'schau'}
LEAF = {'laub1', 'laub2', 'laub3', 'nadel', 'nadel2', 'herbst', 'leaf', 'leaf2', 'leaf3', 'pine'}
FLOOD = set() # materials of the building on the stage that lamps on the ground light up at night
MATS = {}
def data_mat(n):
	kind = 'lamp' if n in LAMP else 'pane' if n in PANE else 'wall' if n in WALL else 'shop' if n in SHOP else 'leaf' if n in LEAF else 'flood' if n in FLOOD else 'water' if n in ('wass', 'water', 'sea') else 'plain'
	if kind in MATS: return MATS[kind]
	x = bpy.data.materials.new('data_'+kind); x.use_nodes = True; t = x.node_tree; t.nodes.clear(); N = t.nodes.new; K = t.links.new
	def ma(op, a, b=None, clamp=False):
		q = N('ShaderNodeMath'); q.operation = op; q.use_clamp = clamp
		for i, v in enumerate((a, b)):
			if v is None: continue
			if isinstance(v, (int, float)): q.inputs[i].default_value = v
			else: K(v, q.inputs[i])
		return q.outputs[0]
	g = N('ShaderNodeNewGeometry'); p = N('ShaderNodeSeparateXYZ'); K(g.outputs['Position'], p.inputs[0]); nn = N('ShaderNodeSeparateXYZ'); K(g.outputs['Normal'], nn.inputs[0])
	red = ma('DIVIDE', p.outputs[2], HIGH, True); up = ma('MULTIPLY', ma('SUBTRACT', nn.outputs[2], .35), 2.2, True)
	if kind == 'leaf': up = ma('ADD', ma('MULTIPLY', up, .5), .35, True)
	# walls: 0 in the shade by themselves to .35 in full sun; everything that looks up: .4 to 1
	d = N('ShaderNodeVectorMath'); d.operation = 'DOT_PRODUCT'; K(g.outputs['Normal'], d.inputs[0]); d.inputs[1].default_value = (-.47, -.88, 0); face = ma('MULTIPLY', ma('MULTIPLY', d.outputs['Value'], 1.25, True), .35)
	up = .35 if kind == 'water' else ma('MAXIMUM', face, ma('MULTIPLY', ma('ADD', .4, ma('MULTIPLY', up, .6)), ma('GREATER_THAN', up, .02)))
	green = 0.0
	if kind == 'lamp': green = 1.0
	if kind == 'shop': green = .94
	if kind == 'flood': green = .07
	if kind == 'pane': green = ma('ADD', ma('MULTIPLY', g.outputs['Random Per Island'], .75), .12)
	if kind == 'wall': # one light per room behind a curtain wall
		v = N('ShaderNodeVectorMath'); v.operation = 'SCALE'; K(g.outputs['Position'], v.inputs[0]); v.inputs['Scale'].default_value = 1/.145; f = N('ShaderNodeVectorMath'); f.operation = 'FLOOR'; K(v.outputs[0], f.inputs[0]); w = N('ShaderNodeTexWhiteNoise'); K(f.outputs[0], w.inputs['Vector']); green = ma('ADD', ma('MULTIPLY', w.outputs['Value'], .75), .12)
	c = N('ShaderNodeCombineXYZ')
	for i, v in enumerate((red, green, up)):
		if isinstance(v, float): c.inputs[i].default_value = v
		else: K(v, c.inputs[i])
	e = N('ShaderNodeEmission'); K(c.outputs[0], e.inputs['Color']); o = N('ShaderNodeOutputMaterial'); K(e.outputs[0], o.inputs['Surface']); MATS[kind] = x; return x
def extra(sc, obs, path, s, top=True):
	"""the two data pictures of what is on the stage; the camera is put back afterwards"""
	r = sc.render; v = sc.view_settings; c = sc.camera; keep = (sc.cycles.samples, sc.cycles.use_denoising, v.view_transform, v.look, v.exposure, sc.cycles.pixel_filter_type, r.filter_size, r.resolution_x, r.resolution_y, r.resolution_percentage, tuple(c.location), tuple(c.rotation_euler), c.data.ortho_scale, c.data.shift_x, c.data.shift_y, sc.cycles.max_bounces)
	old = [o.data.materials[0] for o in obs]
	for o in obs: o.data.materials[0] = data_mat(o.name.split('.')[0])
	sc.cycles.samples = 12; sc.cycles.use_denoising = False; v.view_transform = 'Raw'; v.look = 'None'; v.exposure = 0; sc.cycles.pixel_filter_type = 'BOX'; r.filter_size = 1; sc.cycles.max_bounces = 0
	r.filepath = path+'_d.png'; bpy.ops.render.render(write_still=True)
	if top:
		c.location = (s/2, s/2, 50); c.rotation_euler = (0, 0, 0); c.data.ortho_scale = s; c.data.shift_x = c.data.shift_y = 0; r.resolution_x = r.resolution_y = s*16; r.resolution_percentage = 100; r.filepath = path+'_h.png'; bpy.ops.render.render(write_still=True)
	for o, m in zip(obs, old): o.data.materials[0] = m
	(sc.cycles.samples, sc.cycles.use_denoising, v.view_transform, v.look, v.exposure, sc.cycles.pixel_filter_type, r.filter_size, r.resolution_x, r.resolution_y, r.resolution_percentage, c.location, c.rotation_euler, c.data.ortho_scale, c.data.shift_x, c.data.shift_y, sc.cycles.max_bounces) = keep
