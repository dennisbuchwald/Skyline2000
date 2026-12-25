class_name Air extends Node2D
## What happens over the roofs: birds, balloons, rain, snow and fog, and signs above traffic jams.

var m ## main.gd
var veil: ColorRect
var birds := [] ## {p, v, n, t}
var balloons := [] ## {p, h, t, n}
var jams := [] ## {i, t}
var _bird := 6.0
var _ball := 25.0
var _jam := 2.0
var _slow := {} ## cell -> seconds of standing cars
var _drew := false
func _init(main_) -> void: m = main_; name = "Luft"
func _ready() -> void:
	var c := CanvasLayer.new(); c.layer = 0; add_child(c); veil = ColorRect.new(); veil.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(veil); veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var q := ShaderMaterial.new(); q.shader = preload("res://luft.gdshader"); q.set_shader_parameter("noise", preload("res://grafik/rauschen.png")); veil.material = q; veil.hide(); z_index = 5
func forget() -> void: birds.clear(); balloons.clear(); jams.clear(); _slow.clear()

func frame(dt: float) -> void: # dt is 0 while the game stands still
	var l: Daylight = m.light; var cold: bool = l.season.y > .4; var some: bool = (l.rain > .01 or l.fog > .01) and m.view == ""; veil.visible = some
	if some:
		var q: ShaderMaterial = veil.material; var far := clampf(m.lens() * 1.6, .35, 1)
		for e in [["origin", m.cam.position], ["room", veil.size], ["zoom", m.cam.zoom.x], ["t", m.time], ["rain", 0.0 if cold else l.rain * far], ["flakes", l.rain if cold else 0.0], ["fog", l.fog + l.rain * .22]]: q.set_shader_parameter(e[0], e[1])
	var r: Rect2 = m.seen(); var near: bool = m.lens() > .28 and m.view == ""; _bird -= dt; _ball -= dt; _jam -= dt
	if _bird < 0:
		_bird = randf_range(14, 34)
		if near and l.night < .4 and l.rain < .4: var left := randf() < .5; birds.append({"p": r.position + Vector2(-90 if left else r.size.x + 90, r.size.y * randf_range(.1, .8)), "v": Vector2(randf_range(90, 130) * (1 if left else -1), randf_range(-28, 28)), "n": randi_range(5, 11), "t": randf() * 9})
	if _ball < 0:
		_ball = randf_range(70, 150); var y: int = m.sim.month() % 12
		if near and y > 3 and y < 9 and l.rain < .1 and l.night < .2: for k in randi_range(1, 3): balloons.append({"p": Vector2(r.position.x - 260 - k * 190, r.position.y + r.size.y * randf_range(.25, .85)), "v": Vector2(randf_range(24, 32), randf_range(-3, 3)), "t": randf() * 9, "n": randi() % 3})
	for b in birds: b.p += b.v * dt; b.t += dt
	for b in balloons: b.p += b.v * dt; b.t += dt
	var wide := r.grow(1500); birds = birds.filter(func(b): return wide.has_point(b.p)); balloons = balloons.filter(func(b): return wide.has_point(b.p))
	if _jam < 0: _jam = 1.5; _find_jams(near)
	var now: bool = not (birds.is_empty() and balloons.is_empty() and jams.is_empty()) and m.view == ""
	if now or _drew: queue_redraw()
	_drew = now
func _find_jams(near: bool) -> void: # where cars stand for long
	var stand := {}
	for q in m.street.cars: if q.wait > 1.2 and q.stay <= 0: stand[q.p[q.j]] = stand.get(q.p[q.j], 0) + 1
	for i in stand: _slow[i] = _slow.get(i, 0) + 1.5 * mini(stand[i], 2)
	for i in _slow.keys(): if not stand.has(i): _slow[i] -= 3.0; if _slow[i] <= 0: _slow.erase(i)
	jams = []; if not near: return
	var list := _slow.keys().filter(func(i): return _slow[i] > 12 and m.sim.traffic[i] > 60); list.sort_custom(func(a, b): return _slow[a] > _slow[b])
	for i in list:
		if jams.size() > 4: break
		if jams.all(func(j): return absi(j / Sim.N - i / Sim.N) + absi(j % Sim.N - i % Sim.N) > 9): jams.append(i)

const SILK := [["e5483b", "ffd24a"], ["2f8fe0", "f4f1e8"], ["35b26a", "ffb347"]]
func _draw() -> void:
	if m.view != "": return
	var l: Daylight = m.light; var day := clampf(1.05 - l.night, .35, 1)
	for b in birds:
		for k in b.n:
			var side: int = (k + 1) / 2 * (1 if k % 2 else -1); var p: Vector2 = b.p + Vector2(-absf(side) * 15 * signf(b.v.x), side * 9 + sin(b.t * 1.3 + k) * 3); var f: float = sin(b.t * 9 + k * 1.7) * 4
			draw_circle(p + Vector2(46, 150), 2.2, Color(0, .05, .1, .14)); draw_polyline(PackedVector2Array([p + Vector2(-7, -f), p + Vector2(-2.5, -1.5), p, p + Vector2(2.5, -1.5), p + Vector2(7, -f)]), Color(day, day, day), 1.9, true)
	for b in balloons: _balloon(b, day)
	var z: float = 1.0 / maxf(m.cam.zoom.x, .4)
	for i in jams:
		var p: Vector2 = m.pos_i(i) + Vector2(0, -46 - 3 * sin(m.time * 2.4)); var s := 13 * z
		draw_colored_polygon(PackedVector2Array([p + Vector2(-5, s / z * .8) * z, p + Vector2(5, s / z * .8) * z, p + Vector2(0, 19) * z]), Color("f2a51f")); draw_circle(p, s, Color("f2a51f"), true, -1, true); draw_circle(p, s * .84, Color("fff7e6"), true, -1, true)
		for k in 3: draw_circle(p + Vector2(0, -6 + 6 * k) * z, 2.3 * z, [Color("e5483b"), Color("f2a51f"), Color("35b26a")][k], true, -1, true)
func _balloon(b: Dictionary, day: float) -> void:
	var p: Vector2 = b.p + Vector2(0, -170 + sin(b.t * .6) * 6); var a := Color(SILK[b.n][0]) * Color(day, day, day); var c := Color(SILK[b.n][1]) * Color(day, day, day); var ring := []
	draw_set_transform(b.p + Vector2(130, 0), 0, Vector2(1, .45)); draw_circle(Vector2.ZERO, 26, Color(0, .05, .1, .16)); draw_set_transform(Vector2.ZERO)
	for k in 7: ring.append(-cos(k * PI / 6) * 1.0) # stripes from left to right, seen on a globe
	for k in 6:
		var q := PackedVector2Array(); var o := PackedVector2Array()
		for u in 13: var h := u / 12.0; var w := sin(PI * pow(h, .72) * .94 + .02) * 34; q.append(p + Vector2(ring[k] * w, -40 + h * 86)); o.append(p + Vector2(ring[k + 1] * w, -40 + h * 86))
		o.reverse(); q.append_array(o); var shade := 1.08 - .09 * k; var e := a if k % 2 else c; draw_colored_polygon(q, Color(e.r * shade, e.g * shade, e.b * shade))
	for x in [-6, 6]: draw_line(p + Vector2(x * .8, 45), p + Vector2(x * .8, 60), Color(.25, .2, .15), 1, true)
	draw_rect(Rect2(p + Vector2(-7, 59), Vector2(14, 10)), Color("8a5a33") * Color(day, day, day)); draw_rect(Rect2(p + Vector2(-7, 59), Vector2(14, 2.5)), Color("b98a55") * Color(day, day, day))
