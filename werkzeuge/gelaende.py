"""blender -b --python gelaende.py -- CITY SHARD SHARDS: renders the terrain relief of a city as 2048 px chunks."""
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(__file__)); from kit import *
city, k, n = sys.argv[-3], int(sys.argv[-2]), int(sys.argv[-1]); root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
own = f'{root}/assets/karten/{city}.json'; d = json.load(open(own if os.path.exists(own) else f'{root}/Original-Assets/staedte/{city}.json')); N = 128
L, W, T = (np.array(d[q]) for q in ('LAND','WATER','XTER')); wet = (T >= 16) & (W > 0); lvl = int(np.bincount(W[wet]).argmax()) if wet.any() else 0
flat = (T & 15) == 0; H = np.where((T & 15) == 13, L+1, L).astype(float); H[wet] = lvl; flat |= wet
V = np.zeros((N+1, N+1))
for a in range(N+1):
    for b in range(N+1):
        c = [(i, j) for i in (a-1, a) for j in (b-1, b) if 0 <= i < N and 0 <= j < N]; f = [H[q] for q in c if flat[q]]; V[a, b] = max(f) if f else max(H[q] for q in c)
S = 6; G = N*S+1; q = np.arange(G)/S; i = np.minimum(q.astype(int), N-1); f = q-i
Z = (V[np.ix_(i,i)]*np.outer(1-f,1-f)+V[np.ix_(i+1,i)]*np.outer(f,1-f)+V[np.ix_(i,i+1)]*np.outer(1-f,f)+V[np.ix_(i+1,i+1)]*np.outer(f,f))*STEP
def blur(m, r, times=3):
    for _ in range(times):
        for ax in (0, 1):
            p = np.pad(m, [(r+1, r) if x == ax else (0, 0) for x in (0, 1)], 'edge'); c = np.cumsum(p, ax); m = (np.take(c, range(2*r+1, c.shape[ax]), ax)-np.take(c, range(0, c.shape[ax]-2*r-1), ax))/(2*r+1)
    return m
m = wet[np.ix_(np.minimum(np.arange(G)//S, N-1),)*1][:, np.minimum(np.arange(G)//S, N-1)].astype(float) if False else wet[np.minimum(np.arange(G)//S, N-1)][:, np.minimum(np.arange(G)//S, N-1)].astype(float)
near, far = blur(m, 3), blur(m, 13); t = np.clip((near-.42)/.4, 0, 1); Z -= t*t*(3-2*t)*.8
rng = np.random.default_rng(3); sl = np.hypot(*np.gradient(blur(Z, 1, 1)))*S; Z += blur(rng.random((G, G)), 1, 1)*.0+np.clip(sl-.2, 0, .5)*(blur(rng.random((G, G)), 1, 2)-.5)*.9
sc = scene(14)
def grid(name, z, col):
    me = bpy.data.meshes.new(name); A, Bb = np.meshgrid(q, q, indexing='ij'); v = np.stack([A, -Bb, z], -1).reshape(-1, 3); I = np.arange(G*G).reshape(G, G)
    F = np.stack([I[:-1,:-1], I[:-1,1:], I[1:,1:], I[1:,:-1]], -1).reshape(-1, 4); me.vertices.add(len(v)); me.vertices.foreach_set('co', v.ravel()); me.loops.add(F.size); me.loops.foreach_set('vertex_index', F.ravel())
    me.polygons.add(len(F)); me.polygons.foreach_set('loop_start', np.arange(0, F.size, 4)); me.update(); me.validate(); me.shade_smooth()
    at = me.attributes.new('w', 'FLOAT_COLOR', 'POINT'); c = np.ones((G*G, 4)); c[:, 0] = col[0].ravel(); c[:, 1] = col[1].ravel(); at.data.foreach_set('color', c.ravel()); ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob); return ob
def tree_mat(name): x = bpy.data.materials.new(name); x.use_nodes = True; t = x.node_tree; return x, t, next(q for q in t.nodes if q.type == 'BSDF_PRINCIPLED')
def noise(t, s, det=8): g = t.nodes.new('ShaderNodeNewGeometry'); o = t.nodes.new('ShaderNodeTexNoise'); o.inputs['Scale'].default_value = s; o.inputs['Detail'].default_value = det; t.links.new(g.outputs['Position'], o.inputs['Vector']); return o.outputs[0]
def ramp(t, src, stops):
    r = t.nodes.new('ShaderNodeValToRGB'); e = r.color_ramp.elements
    while len(e) < len(stops): e.new(.5)
    for el, (p, c) in zip(e, stops): el.position = p; el.color = (*c, 1)
    t.links.new(src, r.inputs[0]); return r.outputs[0]
def mix(t, f, a, b): m = t.nodes.new('ShaderNodeMix'); m.data_type = 'RGBA'; t.links.new(f, m.inputs[0]); t.links.new(a, m.inputs[6]); t.links.new(b, m.inputs[7]); return m.outputs[2]
g3 = lambda v: (v, v, v)
x, t, b = tree_mat('land'); b.inputs['Roughness'].default_value = .95
grass = mix(t, ramp(t, noise(t, .12, 5), [(.42, g3(0)), (.62, g3(1))]), ramp(t, noise(t, 5), [(.3, (.035,.115,.012)), (.7, (.085,.2,.022))]), ramp(t, noise(t, 4), [(.3, (.095,.135,.025)), (.7, (.17,.19,.04))]))
rock = ramp(t, noise(t, 4.5), [(.28, (.07,.035,.014)), (.5, (.19,.095,.035)), (.72, (.33,.19,.08))]); sand = ramp(t, noise(t, 6), [(.3, (.33,.23,.1)), (.7, (.48,.35,.18))])
ge = t.nodes.new('ShaderNodeNewGeometry'); sx = t.nodes.new('ShaderNodeSeparateXYZ'); t.links.new(ge.outputs['Normal'], sx.inputs[0]); at = t.nodes.new('ShaderNodeAttribute'); at.attribute_name = 'w'; sp = t.nodes.new('ShaderNodeSeparateColor'); t.links.new(at.outputs['Color'], sp.inputs[0])
c = mix(t, ramp(t, sx.outputs[2], [(.86, g3(1)), (.95, g3(0))]), grass, rock); c = mix(t, ramp(t, sp.outputs[0], [(.1, g3(0)), (.24, g3(1))]), c, sand); t.links.new(c, b.inputs['Base Color'])
bu = t.nodes.new('ShaderNodeBump'); bu.inputs['Strength'].default_value = .35; bu.inputs['Distance'].default_value = .08; t.links.new(noise(t, 9), bu.inputs['Height']); t.links.new(bu.outputs[0], b.inputs['Normal'])
grid('land', Z, (near, far)).data.materials.append(x)
x, t, b = tree_mat('sea'); b.inputs['Roughness'].default_value = .16; at = t.nodes.new('ShaderNodeAttribute'); at.attribute_name = 'w'; sp = t.nodes.new('ShaderNodeSeparateColor'); t.links.new(at.outputs['Color'], sp.inputs[0])
c = ramp(t, sp.outputs[1], [(.3, (.16,.55,.5)), (.55, (.025,.33,.45)), (.8, (.01,.17,.38)), (1, (.006,.1,.29))])
fo = t.nodes.new('ShaderNodeMath'); fo.operation = 'ADD'; ns = t.nodes.new('ShaderNodeMath'); ns.operation = 'MULTIPLY'; ns.inputs[1].default_value = .22; t.links.new(noise(t, 2.2, 4), ns.inputs[0]); t.links.new(sp.outputs[0], fo.inputs[0]); t.links.new(ns.outputs[0], fo.inputs[1])
white = t.nodes.new('ShaderNodeRGB'); white.outputs[0].default_value = (.8,.88,.86,1); c = mix(t, ramp(t, fo.outputs[0], [(.615, g3(0)), (.65, g3(.75)), (.67, g3(0)), (.75, g3(0)), (.77, g3(.35)), (.79, g3(0))]), c, white.outputs[0]); t.links.new(c, b.inputs['Base Color'])
bu = t.nodes.new('ShaderNodeBump'); bu.inputs['Strength'].default_value = .5; bu.inputs['Distance'].default_value = .05; t.links.new(noise(t, 5, 4), bu.inputs['Height']); t.links.new(bu.outputs[0], b.inputs['Normal'])
sea = np.full((G, G), lvl*STEP-.1); grid('sea', np.where(near > .15, sea, sea-3), (near, far)).data.materials.append(x)
# visible map edges
v, f = [], []
for e in range(G-1):
    for p, r in (((q[e], -N, Z[e, -1]), (q[e+1], -N, Z[e+1, -1])), ((N, -q[e+1], Z[-1, e+1]), (N, -q[e], Z[-1, e]))):
        o = len(v); v += [(p[0], p[1], -1.6), (r[0], r[1], -1.6), r, p]; f.append([o, o+1, o+2, o+3])
add('dirt', v, f)
for e in range(G-1):
    if near[e, -1] > .5 and near[e+1, -1] > .5: z = lvl*STEP-.1; add('sea', [(q[e],-N-.01,Z[e,-1]),(q[e+1],-N-.01,Z[e+1,-1]),(q[e+1],-N-.01,z),(q[e],-N-.01,z)], [[0,1,2,3]])
    if near[-1, e] > .5 and near[-1, e+1] > .5: z = lvl*STEP-.1; add('sea', [(N+.01,-q[e+1],Z[-1,e+1]),(N+.01,-q[e],Z[-1,e]),(N+.01,-q[e],z),(N+.01,-q[e+1],z)], [[0,1,2,3]])
flush(sc); sc.render.film_transparent = True; out = f'{root}/assets/roh/gelaende' + (f'_{city}' if os.path.exists(own) else ''); os.makedirs(out, exist_ok=True); C = 2048
jobs = [(cx, cy) for cy in range(-1, 5) for cx in range(-4, 4)]
for cx, cy in jobs[k::n]:
    X, Y = (cx+.5)*C, (cy+.5)*C
    if abs(X)-C/2 > min(Y+C/2+600, 8192-(Y-C/2)+300)*2: continue
    aim(sc, ((X/64+Y/32)/2, -(Y/32-X/64)/2, 0), C, C); sc.render.filepath = f'{out}/{cx}_{cy}.png'; bpy.ops.render.render(write_still=True)
