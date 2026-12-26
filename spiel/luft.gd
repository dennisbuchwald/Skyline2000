class_name Air extends Node2D
## What happens over the roofs: birds, balloons, rain, snow and fog, and signs above traffic jams.

const RIGHT := 3 ## headings of the gull pictures
const LEFT := 1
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

func _draw() -> void:
	if m.view != "": return
	var l: Daylight = m.light; var day := clampf(1.05 - l.night, .35, 1)
	var tint := Color(day, day, day)
	for b in birds: # a loose flock, every gull beats and glides by itself
		for k in b.n:
			var side: int = (k + 1) / 2 * (1 if k % 2 else -1); var p: Vector2 = b.p + Vector2(-absf(side) * 21 * signf(b.v.x) + sin(k * 2.4) * 9, side * 13 + sin(b.t * .9 + k * 1.9) * 5); var beat := sin(b.t * 7.5 + k * 1.7); var glide := sin(b.t * .55 + k * 1.3) > .1
			draw_texture_rect(m.puff, Rect2(p + Vector2(52, 176), Vector2(15, 7)), false, Color(0, .05, .1, .3)); m.sprite(self, "mw%d_%d" % [LEFT if b.v.x < 0 else RIGHT, 2 if glide else clampi(roundi(2 + 2.4 * beat), 0, 4)], p, tint)
	for b in balloons: _balloon(b, day)
	var z: float = 1.0 / maxf(m.cam.zoom.x, .4)
	for i in jams:
		var p: Vector2 = m.pos_i(i) + Vector2(0, -46 - 3 * sin(m.time * 2.4)); var s := 13 * z
		draw_colored_polygon(PackedVector2Array([p + Vector2(-5, s / z * .8) * z, p + Vector2(5, s / z * .8) * z, p + Vector2(0, 19) * z]), Color("f2a51f")); draw_circle(p, s, Color("f2a51f"), true, -1, true); draw_circle(p, s * .84, Color("fff7e6"), true, -1, true)
		for k in 3: draw_circle(p + Vector2(0, -6 + 6 * k) * z, 2.3 * z, [Color("e5483b"), Color("f2a51f"), Color("35b26a")][k], true, -1, true)
func _balloon(b: Dictionary, day: float) -> void:
	draw_texture_rect(m.puff, Rect2(b.p + Vector2(110, -18), Vector2(88, 40)), false, Color(0, .05, .1, .32)); m.sprite(self, "ba%d" % b.n, b.p + Vector2(0, -110 + sin(b.t * .6) * 6), Color(day, day, day))
