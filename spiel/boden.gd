class_name Ground extends Node2D
## Draws the terrain of a city from its height data, so it can change at any time.

var N := Sim.N
const PART := 16
const FINE := 4 ## mesh steps per cell
var look := ShaderMaterial.new()
var edge := Node2D.new()
var sim: Sim
var low := 4
var high := 9

func _init() -> void:
	look.shader = preload("res://boden.gdshader"); look.set_shader_parameter("size", float(N)); look.set_shader_parameter("noise", preload("res://grafik/rauschen.png"))
	var n := PART * FINE; var v := PackedVector2Array(); var ix := PackedInt32Array()
	for a in n + 1:
		for b in n + 1: v.append(Vector2(a, b) / FINE)
	for k in 2 * n - 1: # back to front, near hills cover far ones
		for a in range(maxi(0, k - n + 1), mini(n, k + 1)):
			var o := a * (n + 1) + k - a; ix.append_array([o, o + n + 1, o + n + 2, o, o + n + 2, o + 1])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var parts := N / PART
	for k in 2 * parts - 1:
		for a in range(maxi(0, k - parts + 1), mini(parts, k + 1)):
			var m := MeshInstance2D.new(); m.mesh = mesh; m.material = look; m.set_instance_shader_parameter("chunk", Vector2(a, k - a) * PART); var y := k * PART * 32.0
			RenderingServer.canvas_item_set_custom_rect(m.get_canvas_item(), true, Rect2((2 * a - k - 1) * PART * 64.0, y - 16 * 48.0, PART * 128.0, PART * 64.0 + 18 * 48.0)); add_child(m)
	add_child(edge); edge.draw.connect(_draw_edge)

func show_city(s: Sim) -> void:
	sim = s; s.terrain_dirty = false
	var w := s.wet.duplicate()
	for i in w.size(): w[i] = 255 if w[i] else 0
	var wet := Image.create_from_data(N, N, false, Image.FORMAT_L8, w); var deep: Image = wet.duplicate(); deep.shrink_x2(); deep.shrink_x2()
	_give("heights", Image.create_from_data(N + 1, N + 1, false, Image.FORMAT_L8, s.corner)); _give("wet", wet); _give("deep", deep)
	low = 99; high = 0
	for h in s.corner: low = mini(low, h); high = maxi(high, h)
	edge.queue_redraw()

func _give(key: String, im: Image) -> void:
	var t = look.get_shader_parameter(key)
	if t is ImageTexture: t.update(im)
	else: look.set_shader_parameter(key, ImageTexture.create_from_image(im))

func _draw_edge() -> void: # the cut through the ground at the two front sides
	if not sim: return
	for side in 2:
		for e in N:
			var i := Sim.at(N - 1, e) if side == 0 else Sim.at(e, N - 1); var q := PackedVector2Array(); var h := []; var bank := .13 if sim.wet[i] else 0.0
			for k in 2:
				var a := N if side == 0 else e + k; var b := e + k if side == 0 else N; h.append(sim.corner[a * (N + 1) + b] - bank); q.append(Vector2((a - b) * 64.0, (a + b) * 32.0))
			var c := Color("7a6c5c") if side == 0 else Color("bca38a"); var up := func(z: float) -> Vector2: return Vector2(0, -z * 48)
			edge.draw_colored_polygon(PackedVector2Array([q[0] + up.call(h[0]), q[1] + up.call(h[1]), q[1] + up.call(-2), q[0] + up.call(-2)]), c)
			if sim.wet[i]: edge.draw_colored_polygon(PackedVector2Array([q[0] + up.call(h[0]), q[1] + up.call(h[1]), q[1] + up.call(h[1] - .5), q[0] + up.call(h[0] - .5)]), Color("1d62a0") if side == 0 else Color("3f83bd"))
