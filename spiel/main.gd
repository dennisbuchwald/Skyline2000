extends Node2D
## World view: terrain, sprites, cars, camera and mouse input. Rules live in sim.gd, panels in ui.gd.

const N := Sim.N
const TW := 64.0
const TH := 32.0
const LV := 48.0
const DAY := [0.0, .5, .17, .03] ## seconds per day at each speed
const ZONE_COLOR := [Color("35d45f"), Color("3a9bff"), Color("ffd21f")]
const DISTRICT_COLOR := [Color("ff7a59"), Color("5ad1c8"), Color("b78bff"), Color("ffcf4a"), Color("6fb1ff")]
const SAVE := "user://stadt.sav"
const AUTO := "user://automatisch.sav"
const VIEWS_COARSE := {"dirt": 90.0, "value": 140.0, "crime": 90.0, "fire_cover": 160.0}
var autosave := true
var sound: Sound
var trains := []
var saved_year := 0

class Layer extends Node2D: ## a node that hands its drawing back to the view
	var job: Callable
	func _draw() -> void: job.call(self)

var sim: Sim
var ui
var atlas: Texture2D
var art: Dictionary
var cam: Camera2D
var earth: Ground
var ground: Layer
var top: Layer
var fixed: Array[Layer] = []
var live: Array[Layer] = []
var live_used := {}
var smoke := [] ## per diagonal: [position, radius]
var puff: GradientTexture2D
var cars := []
var tool := "look"
var opt := {}
var view := ""
var speed := 1
var clock := 0.0
var drag_from := -1
var panning := false
var plan := {}
var picked := -1
var hover := -1
var time := 0.0

func _ready() -> void:
	var w := get_window(); var scale_ := DisplayServer.screen_get_scale(); w.content_scale_factor = scale_
	var room := DisplayServer.screen_get_usable_rect(); w.size = Vector2i(mini(int(1440 * scale_), room.size.x), mini(int(860 * scale_), room.size.y - int(30 * scale_))); w.position = room.position + (room.size - w.size) / 2
	w.min_size = Vector2i(Vector2(1180, 700) * scale_)
	atlas = load("res://grafik/atlas.png"); art = JSON.parse_string(FileAccess.get_file_as_string("res://daten/atlas.json"))
	earth = Ground.new(); add_child(earth)
	ground = _layer(_draw_ground)
	for k in 2 * N - 1:
		fixed.append(_layer(_draw_fixed.bind(k))); live.append(_layer(_draw_live.bind(k))); smoke.append([])
	top = _layer(_draw_top)
	var gr := Gradient.new(); gr.set_color(0, Color(1, 1, 1, .8)); gr.set_color(1, Color(1, 1, 1, 0)); puff = GradientTexture2D.new(); puff.gradient = gr; puff.fill = GradientTexture2D.FILL_RADIAL; puff.fill_from = Vector2(.5, .5); puff.fill_to = Vector2(1, .5)
	cam = Camera2D.new(); add_child(cam); cam.make_current()
	autosave = OS.get_cmdline_user_args().is_empty(); get_tree().auto_accept_quit = false
	new_city()
	sound = Sound.new(); sound.main = self; add_child(sound)
	ui = preload("res://ui.gd").new(); ui.main = self; add_child(ui)

func _layer(job: Callable) -> Layer:
	var l := Layer.new(); l.job = job; add_child(l); return l

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if autosave and sim and sim.history.size() + sim.residents() > 0: sim.save(AUTO)
		get_tree().quit()

func new_city(level := "easy", map := {}) -> void:
	sim = Sim.new(map if map else JSON.parse_string(FileAccess.get_file_as_string("res://daten/karte.json")))
	sim.game_level = level; sim.money = Sim.LEVELS[level][1]; trains.clear(); saved_year = 0
	if sound: sound.forget(); sound.play("neu")
	picked = -1; cars.clear(); cam.position = pos_i(sim.start); cam.zoom = Vector2.ONE * .55; redraw_all()

# --- geometry -----------------------------------------------------------

func pos(a: float, b: float, s := 1.0) -> Vector2:
	var i := Sim.at(int(a), int(b)); return Vector2((a - b) * TW, (a + b + s) * TH - (4.0 if i < 0 else height(a + .5, b + .5) if sim.slope[i] else float(sim.land[i])) * LV)
func pos_i(i: int, s := 1) -> Vector2: # centre of a footprint, on top of its plinth
	var a := i / N; var b := i % N; return Vector2((a - b) * TW, (a + b + s) * TH - sim.ground(i, s).y * LV)
func height(a: float, b: float) -> float: # terrain height anywhere
	var i := Sim.at(int(a), int(b))
	if i < 0: return 4.0
	if not sim.slope[i]: return sim.land[i]
	var c := sim.corners_of(i); var u := a - int(a); var v := b - int(b)
	return lerpf(lerpf(c[0], c[1], u), lerpf(c[3], c[2], u), v)
func quad(i: int) -> PackedVector2Array: # one cell lying on the terrain: back, right, front, left
	var a := i / N; var b := i % N; var c := sim.corners_of(i); var o := [[0, 0], [1, 0], [1, 1], [0, 1]]; var q := PackedVector2Array()
	for k in 4: q.append(Vector2((a + o[k][0] - b - o[k][1]) * TW, (a + b + o[k][0] + o[k][1]) * TH - c[k] * LV))
	return q
func diamond(i: int, s := 1) -> PackedVector2Array:
	if s == 1 and sim.slope[i] and sim.anchor[i] < 0: return quad(i)
	var p := pos_i(i, s); return PackedVector2Array([p + Vector2(0, -TH * s), p + Vector2(TW * s, 0), p + Vector2(0, TH * s), p + Vector2(-TW * s, 0)])
func pick(p: Vector2) -> int:
	var best := -1
	for n in range(earth.low * 4, earth.high * 4 + 1):
		var h := n / 4.0; var u := (p.y + h * LV) / TH; var v := p.x / TW; var a := (u + v) / 2; var b := (u - v) / 2; var i := Sim.at(floori(a), floori(b))
		if i >= 0 and absf(height(a, b) - h) < .13: best = i
	return best
func seen() -> Rect2:
	var s := get_viewport_rect().size / cam.zoom; return Rect2(cam.position - s / 2, s)

# --- drawing ------------------------------------------------------------

func sprite(l: Node2D, n: String, p: Vector2, tint := Color.WHITE) -> void:
	var m: Dictionary = art[n]; l.draw_texture_rect_region(atlas, Rect2(p.x + m.o[0], p.y + m.o[1], m.r[2], m.r[3]), Rect2(m.r[0], m.r[1], m.r[2], m.r[3]), tint)

func mask(i: int, f: Callable) -> int:
	var a := i / N; var b := i % N; var m := 0; var o := [Sim.at(a + 1, b), Sim.at(a - 1, b), Sim.at(a, b - 1), Sim.at(a, b + 1)]
	for k in 4:
		if o[k] >= 0 and f.call(sim.tile[o[k]]): m |= 1 << k
	return m

func _draw_fixed(l: Layer, k: int) -> void:
	smoke[k] = []
	for a in range(maxi(0, k - N + 1), mini(N, k + 1)): # single cells
		var i := a * N + k - a; var t := sim.tile[i]
		if not t: continue
		if sim.anchor[i] < 0: _draw_cell(l, i, t)
		elif sim.anchor[i] == i and sim.side(i) == 1: _draw_building(l, i, 1, k)
	for s in [2, 3, 4, 6]: # bigger ones hang on their centre diagonal
		var q: int = k - s + 1
		for a in range(maxi(0, q - N + 1), mini(N, q + 1)):
			var i := a * N + q - a
			if sim.anchor[i] == i and sim.side(i) == s: _draw_building(l, i, s, k)

func _draw_cell(l: Layer, i: int, t: int) -> void:
	var p := pos_i(i)
	if sim.slope[i] and not sim.wet[i]:
		if Sim.is_road(t) or Sim.is_rail(t):
			var n := _way_name(i, t); var m: Dictionary = art[n]; var c := Vector2(m.r[0] - m.o[0], m.r[1] - m.o[1]); var size_ := atlas.get_size(); var uv := PackedVector2Array()
			for d in [Vector2(0, -32), Vector2(64, 0), Vector2(0, 32), Vector2(-64, 0)]: uv.append((c + d * .985) / size_)
			var h := sim.corners_of(i); var light: float = 1 + .07 * (h[1] - h[3]) - .05 * (h[2] - h[0])
			l.draw_polygon(quad(i), PackedColorArray([Color(light, light, light)]), uv, atlas); return
		if t == Sim.PARK: _plinth(l, i, 1)
		else: p = Vector2(p.x, p.y + sim.ground(i, 1).y * LV - height(i / N + .5, i % N + .5) * LV)
	if Sim.is_tree(t): sprite(l, "t%d_%d" % [t - 5, (i * 7) % 4], p)
	elif t == Sim.PARK: sprite(l, "b13", p)
	elif Sim.is_road(t) or Sim.is_rail(t): sprite(l, _way_name(i, t), p)
	elif Sim.is_rubble(t): sprite(l, "q%d" % t, p)
	elif t == Sim.LINE:
		var m := mask(i, func(q): return q == Sim.LINE); sprite(l, "p1" if m & 3 else "p0", p)
		for d in [[1, 1, 0], [8, 0, 1]]:
			if m & d[0]:
				var q := pos(i / N + d[1], i % N + d[2])
				for e in [-9, 0, 9]:
					var o := Vector2(-e if d[1] else e, e / 2.0 - 46); var mid := (p + q) / 2 + o + Vector2(0, 5)
					l.draw_polyline(PackedVector2Array([p + o, (p + o).lerp(mid, .5) + Vector2(0, 2), mid, (q + o).lerp(mid, .5) + Vector2(0, 2), q + o]), Color("1c1f22"), 1.4, true)

func _way_name(i: int, t: int) -> String:
	if t == Sim.CROSS_A: return "x0"
	if t == Sim.CROSS_B: return "x1"
	var m := mask(i, Sim.is_rail if t == Sim.RAIL else Sim.is_road)
	if sim.wet[i]: return ("sb" if t == Sim.RAIL else "br") + ("0" if m & 3 else "1")
	return {Sim.RAIL: "s%d", Sim.AVENUE: "a%d"}.get(t, "r%d") % m

## Retaining walls from the building's level down to the slope.
func _plinth(l: Layer, i: int, s: int) -> void:
	var g := sim.ground(i, s)
	if g.x == g.y: return
	var a := i / N; var b := i % N; var top_ := g.y * LV
	for side_ in 2:
		var up := PackedVector2Array(); var low := PackedVector2Array()
		for k in s + 1:
			var x: float = a + (s if side_ == 0 else k); var y: float = b + (k if side_ == 0 else s); var h := INF
			for e in [k - 1, k]: # height of the ground just inside the footprint
				if e < 0 or e >= s: continue
				var j := Sim.at(a + (s - 1 if side_ == 0 else e), b + (e if side_ == 0 else s - 1)); h = minf(h, _corner_height(j, int(x) - j / N, int(y) - j % N))
			var q := Vector2((x - y) * TW, (x + y) * TH); up.append(q - Vector2(0, top_)); low.append(q - Vector2(0, h * LV))
		var c := Color("a79c88") if side_ == 0 else Color("857b69")
		for k in s:
			if up[k].distance_to(low[k]) + up[k + 1].distance_to(low[k + 1]) < 2: continue
			var w := PackedVector2Array([up[k], up[k + 1], low[k + 1]])
			if low[k].distance_to(up[k]) > .5: w.append(low[k])
			if low[k + 1].distance_to(up[k + 1]) < .5: w.remove_at(2)
			l.draw_colored_polygon(w, c); l.draw_line(up[k], up[k + 1], c.lightened(.35), 3)
func _corner_height(j: int, u: int, v: int) -> float:
	var c := sim.corners_of(j); return c[0] if not u and not v else c[1] if u and not v else c[2] if u and v else c[3]

func _draw_building(l: Layer, i: int, s: int, k: int) -> void:
	_plinth(l, i, s)
	var p := pos_i(i, s); var n := ("u%d" if sim.level[i] else "b%d") % sim.tile[i]
	sprite(l, n, p, Color(.45, .43, .42) if sim.state[i] == Sim.ABANDONED and s == 1 else Color.WHITE)
	if sim.powered[i] and sim.state[i] == Sim.OK:
		for e in art[n].e: smoke[k].append([p + Vector2(e[0], e[1]), 11.0 if s > 3 else 6.0])

func _draw_live(l: Layer, k: int) -> void:
	for c in live_used.get(k, []): sprite(l, c[0], c[1])
	for i in burning.get(k, []): _flames(l, i)
	if cam.zoom.x < .22 or view: return
	var r := seen().grow(120)
	for e in smoke[k]:
		if not r.has_point(e[0]): continue
		for j in 5:
			var f := fposmod(time / 4.0 + j / 5.0 + e[0].x * .013, 1.0); var q: float = e[1] * (1 + f * 2.2)
			l.draw_texture_rect(puff, Rect2(e[0] + Vector2(f * 42, -f * 66) - Vector2(q, q), Vector2(q, q) * 2), false, Color(.93, .95, .95, .55 * (1 - f)))

var burning := {}
func _flames(l: Layer, i: int) -> void:
	var s := sim.side(i) if sim.anchor[i] == i else 1; var p := pos_i(i, s)
	for j in 5 + 4 * s:
		var x := (fposmod(j * .618, 1.0) - .5) * TW * 1.5 * s; var y := (fposmod(j * .37, 1.0) - .5) * TH * s - 14 * s; var h := (34 + 12 * s) * (.7 + .3 * sin(time * 9 + j * 2.1)); var w := 9.0 + 3 * s; var sway := sin(time * 6 + j) * 6; var o := p + Vector2(x, y)
		for q in [[1.0, Color("e8431c")], [.72, Color("ff9a1f")], [.42, Color("ffe36b")]]:
			l.draw_primitive(PackedVector2Array([o + Vector2(-w * q[0], 0), o + Vector2(sway * q[0], -h * q[0]), o + Vector2(w * q[0], 0)]), PackedColorArray([q[1], q[1], q[1]]), PackedVector2Array()); l.draw_circle(o, w * q[0], q[1])
	for j in 4:
		var f := fposmod(time * .3 + j * .25, 1.0); var q := 20.0 * s * (.6 + f); l.draw_texture_rect(puff, Rect2(p + Vector2(f * 60, -60 - 30 * s - f * 130) - Vector2(q, q), Vector2(q, q) * 2), false, Color(.1, .1, .11, .8 * (1 - f)))

func _draw_storm(l: Layer) -> void:
	var p := pos(clampf(sim.storm.x, 0, N - 1), clampf(sim.storm.y, 0, N - 1))
	if sim.storm.kind == "tornado":
		for j in 26:
			var f := j / 25.0; var w := 14 + f * f * 120; var x := sin(time * 7 + f * 5) * 10 + sin(time * 2 + f * 3) * 26 * f
			l.draw_set_transform(p + Vector2(x, -f * 380), 0, Vector2(1, .32)); l.draw_circle(Vector2.ZERO, w, Color(.36 + f * .16, .35 + f * .16, .34 + f * .17, .5)); l.draw_arc(Vector2.ZERO, w * .85, time * 9 + j, time * 9 + j + 2.4, 12, Color(.8, .78, .74, .55), 5)
		l.draw_set_transform(Vector2.ZERO)
		for j in 9: var f := fposmod(j * .3 + time * .8, 1.0); l.draw_circle(p + Vector2(cos(time * 5 + j * 2.0) * 70 * (.4 + f), -f * 150), 4, Color("5b4636"))
	else:
		var u := p + Vector2(0, -300 + sin(time * 2) * 10); l.draw_colored_polygon(PackedVector2Array([u + Vector2(-26, 8), u + Vector2(26, 8), p + Vector2(60, 0), p + Vector2(-60, 0)]), Color(.5, 1, .8, .28))
		l.draw_set_transform(u, 0, Vector2(1, .34)); l.draw_circle(Vector2.ZERO, 92, Color("8d99a6")); l.draw_circle(Vector2(0, -20), 84, Color("c3ccd4")); l.draw_set_transform(u + Vector2(0, -18), 0, Vector2(1, .7)); l.draw_circle(Vector2.ZERO, 36, Color("7fe3d0")); l.draw_set_transform(u, 0, Vector2.ONE)
		for j in 7: l.draw_circle(Vector2(cos(j * .9 + time * 2) * 76, 6 + sin(j * .9 + time * 2) * 22), 5, Color("ffe27a"))
		l.draw_set_transform(Vector2.ZERO)

func _draw_ground(l: Layer) -> void:
	var strong := tool in ["zone", "road", "avenue", "rail"]
	if view in VIEWS_COARSE:
		var src: PackedInt32Array = sim.get(view)
		for c in Sim.M * Sim.M:
			var i := (c / Sim.M * 2) * N + c % Sim.M * 2
			if sim.wet[i] or src[c] < 3: continue
			var f := minf(1, src[c] / VIEWS_COARSE[view]); var good := view in ["value", "fire_cover"]; l.draw_colored_polygon(diamond(i, 2), Color.from_hsv((f if good else 1 - f) * .36, .8, .85, .3 + f * .4))
		return
	for i in N * N:
		var c := Color.TRANSPARENT
		match view:
			"power":
				if sim.anchor[i] >= 0 or sim.zone[i]: c = Color(.3, .85, .45, .6) if sim.powered[i] else Color(.95, .25, .2, .75)
			"water":
				if sim.anchor[i] >= 0 or sim.zone[i]: c = Color(.2, .6, 1, .65) if sim.watered[i] else Color(.95, .45, .2, .7)
			"traffic":
				if sim.traffic[i] > 2: c = Color.from_hsv(.36 * (1 - minf(1, sim.traffic[i] / 130.0)), .85, .95, .8)
			"district":
				if sim.district[i]: c = Color(DISTRICT_COLOR[sim.district[i] - 1], .55)
			_:
				if sim.zone[i] and sim.anchor[i] < 0: c = Color(ZONE_COLOR[sim.kind(i)], .5 if strong else .3)
		if c.a: l.draw_colored_polygon(diamond(i), c)
		if not view and sim.zone[i] and sim.anchor[i] < 0 and sim.zone[i] % 2 == 0: var d := diamond(i); l.draw_line(d[3].lerp(d[0], .5), d[1].lerp(d[2], .5), Color(ZONE_COLOR[sim.kind(i)], .8), 2)

func _draw_top(l: Layer) -> void:
	if not view or view == "power":
		var z := 1.0 / maxf(cam.zoom.x, .25); var r := seen().grow(50)
		for i in N * N:
			if sim.anchor[i] != i or sim.powered[i] or sim.state[i] == Sim.BUILDING or sim.tile[i] in [Sim.PARK, 213, 218, 219, 235]: continue
			var s := sim.side(i); var p := pos_i(i, s) + Vector2(0, -44 - 22 * s)
			if r.has_point(p):
				_bolt(l, p, z)
		for a in range(0, N, 4): # empty zones without power
			for b in range(0, N, 4):
				for n in 16:
					var i := (a + n / 4) * N + b + n % 4
					if sim.zone[i] and sim.anchor[i] < 0 and not sim.powered[i]:
						var p := pos_i(i) + Vector2(0, -10)
						if r.has_point(p): _bolt(l, p, z)
						break
	if sim.storm: _draw_storm(l)
	if plan.has("shape"): # the land as it will be
		for i in plan.touched:
			var a: int = i / N; var b: int = i % N; var q := PackedVector2Array()
			for o in [[0, 0], [1, 0], [1, 1], [0, 1]]: q.append(Vector2((a + o[0] - b - o[1]) * TW, (a + b + o[0] + o[1]) * TH - plan.shape[(a + o[0]) * (N + 1) + b + o[1]] * LV))
			q.append(q[0]); l.draw_polyline(q, Color("ff5a47") if plan.msg else Color("ffe9a8"), 2.5)
	if picked >= 0: var d := diamond(picked, sim.side(picked) if sim.anchor[picked] == picked else 1); d.append(d[0]); l.draw_polyline(d, Color.WHITE, 4, true)
	if plan.is_empty(): return
	var c: Color = Color("ff5a47") if plan.msg else (ZONE_COLOR[(plan.opt.zone - 1) >> 1] if plan.tool == "zone" else Color("ff9a6b") if plan.tool == "doze" else Color.WHITE)
	if plan.has("origin") and not plan.msg: sprite(l, "b%d" % Sim.THINGS[plan.tool].tile, pos_i(plan.origin, Sim.THINGS[plan.tool].size), Color(1, 1, 1, .75))
	for i in plan.cells:
		var d := diamond(i, sim.side(i) if plan.tool == "doze" and sim.anchor[i] == i else 1); l.draw_colored_polygon(d, Color(c, .4)); d.append(d[0]); l.draw_polyline(d, c, 2)
	if plan.cells.is_empty() and hover >= 0: var d := diamond(hover); d.append(d[0]); l.draw_polyline(d, c, 2)

func _bolt(l: Layer, p: Vector2, z: float) -> void:
	l.draw_circle(p, 12 * z, Color("d63a2f")); var b := PackedVector2Array([Vector2(2, -8), Vector2(-5, 1.5), Vector2(-.5, 1.5), Vector2(-2, 8), Vector2(5, -1.5), Vector2(.5, -1.5)])
	for j in b.size(): b[j] = p + b[j] * z
	l.draw_colored_polygon(b, Color.WHITE)

func redraw_all() -> void:
	sim.changed.clear(); earth.show_city(sim); ground.queue_redraw(); top.queue_redraw()
	for l in fixed: l.queue_redraw()

func _redraw_changed() -> void:
	if sim.terrain_dirty: earth.show_city(sim)
	if sim.changed.is_empty(): return
	var ks := {}
	for i in sim.changed:
		for d in range(-1, 7): ks[i / N + i % N + d] = true
	for k in ks:
		if k >= 0 and k < fixed.size(): fixed[k].queue_redraw()
	sim.changed.clear(); ground.queue_redraw(); top.queue_redraw()

func set_view(v: String) -> void:
	view = v
	for l in fixed: l.modulate.a = .3 if v else 1.0
	for l in live: l.modulate.a = .3 if v else 1.0
	ground.queue_redraw(); top.queue_redraw()

# --- cars ---------------------------------------------------------------

const DIR := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, 1)]
func _road(c: Vector2i) -> bool: var i := Sim.at(c.x, c.y); return i >= 0 and Sim.is_road(sim.tile[i])

func _spawn() -> void:
	var busy := PackedInt32Array()
	for i in N * N:
		if sim.traffic[i] > 1 and Sim.is_road(sim.tile[i]): busy.append(i)
	var want := mini(420, busy.size() * 3 / 5)
	while cars.size() < want: var i := busy[randi() % busy.size()]; cars.append({"c": Vector2i(i / N, i % N), "d": randi() % 4, "f": randf(), "n": randi() % 5, "v": randf_range(.6, 1.2)})
	if cars.size() > want: cars.resize(want)

var was_burning := {}
var had_storm := false
func _rail(c: Vector2i) -> bool: var i := Sim.at(c.x, c.y); return i >= 0 and Sim.is_rail(sim.tile[i])
func _spawn_trains() -> void:
	var rails := PackedInt32Array(); var stops := 0
	for i in N * N:
		if Sim.is_rail(sim.tile[i]): rails.append(i)
		elif sim.tile[i] == 237 and sim.anchor[i] == i and sim.powered[i]: stops += 1
	var want := mini(rails.size() / 12 + 1, 8) if stops > 1 and rails.size() > 5 else 0
	if trains.size() > want: trains.resize(want)
	if trains.size() < want: var i := rails[randi() % rails.size()]; trains.append({"c": Vector2i(i / N, i % N), "d": randi() % 4, "f": 0.0, "log": []})
func _run_trains(dt: float, r: Rect2, small: bool) -> void:
	for q in trains:
		if not _rail(q.c): q.dead = true; continue
		q.f += dt * 2.2
		if q.f >= 1 or not _rail(q.c + DIR[q.d]):
			if q.f >= 1 and _rail(q.c + DIR[q.d]): q.f -= 1; q.c += DIR[q.d]
			var ways := []
			for k in 4:
				if k != (q.d ^ 1) and _rail(q.c + DIR[k]): ways.append(k)
			if ways.is_empty(): q.d ^= 1; q.f = 0.0
			elif q.d not in ways: q.d = ways.pick_random()
		var d: Vector2i = DIR[q.d]
		if not _rail(q.c + d): continue
		if dt > 0: q.log.push_front([q.c.x + .5 + d.x * q.f, q.c.y + .5 + d.y * q.f, 0 if q.d < 2 else 1])
		if small: q.log.resize(mini(q.log.size(), 2)); continue
		var next := 0.0; var n := 0; var way := 0.0
		for j in q.log.size():
			var e: Array = q.log[j]
			if j: way += absf(e[0] - q.log[j - 1][0]) + absf(e[1] - q.log[j - 1][1])
			if way < next: continue
			var v := Vector2((e[0] - e[1]) * TW, (e[0] + e[1]) * TH - height(e[0], e[1]) * LV)
			if r.has_point(v): live_used.get_or_add(int(e[0]) + int(e[1]), []).append(["z%d_%d" % [0 if n == 0 else 1, e[2]], v])
			n += 1; next += .8
			if n == 4: q.log.resize(j + 1); break
	trains = trains.filter(func(q): return not q.has("dead"))

func _drive(dt: float) -> void:
	var old := live_used.keys(); live_used = {}; var r := seen().grow(60); var small := cam.zoom.x < .2
	for q in cars:
		q.f += dt * q.v
		if q.f >= 1:
			q.f -= 1
			if _road(q.c + DIR[q.d]): q.c += DIR[q.d]
			var ways := []
			for k in 4:
				if k != (q.d ^ 1) and _road(q.c + DIR[k]): ways.append(k)
			if ways.is_empty(): q.d ^= 1
			elif not (q.d in ways and randf() < .7): q.d = ways.pick_random()
			if not _road(q.c): q.v = 0
		if small or q.v == 0 or not _road(q.c + DIR[q.d]): continue
		var d: Vector2i = DIR[q.d]; var a: float = q.c.x + .5 + d.x * q.f - d.y * .17; var b: float = q.c.y + .5 + d.y * q.f + d.x * .17; var i := Sim.at(int(a), int(b))
		if i < 0: continue
		var p := Vector2((a - b) * TW, (a + b) * TH - height(a, b) * LV)
		if r.has_point(p): live_used.get_or_add(int(a) + int(b), []).append(["c%d_%d" % [0 if q.d < 2 else 1, q.n], p])
	_run_trains(dt, r, small); burning = {}
	for i in sim.fires: burning.get_or_add(i / N + i % N + (sim.side(i) - 1 if sim.anchor[i] == i else 0), []).append(i)
	cars = cars.filter(func(q): return q.v > 0)
	for k in old: live[k].queue_redraw()
	for k in live_used: live[k].queue_redraw()
	for k in burning: live[k].queue_redraw()
	for k in was_burning: live[k].queue_redraw()
	was_burning = burning
	if sim.storm or had_storm: top.queue_redraw()
	had_storm = not sim.storm.is_empty()
	if not small:
		for k in smoke.size():
			if smoke[k].size(): live[k].queue_redraw()

# --- loop and input -----------------------------------------------------

func _process(dt: float) -> void:
	if speed: time += dt; clock += dt
	var budget := 4
	while speed and clock >= DAY[speed] and budget:
		clock -= DAY[speed]; budget -= 1; sim.tick()
		if sim.day % 25 == 3 and view or sim.day % 25 == 1: ground.queue_redraw(); top.queue_redraw()
		if sim.day % 25 == 20: _spawn(); _spawn_trains()
		if autosave and sim.month() / 12 > saved_year: saved_year = sim.month() / 12; sim.save(AUTO)
	if budget == 0: clock = 0
	earth.look.set_shader_parameter("clock", time)
	_redraw_changed(); _drive(dt if speed else 0.0)
	var m := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	if m and not ui.typing(): move(m * dt * 900 / cam.zoom.x)

func move(d: Vector2) -> void: cam.position = (cam.position + d).clamp(Vector2(-7800, -800), Vector2(7800, 8000)); top.queue_redraw()
func zoom(f: float, at_: Vector2) -> void:
	var before := cam.position + (at_ - get_viewport_rect().size / 2) / cam.zoom; cam.zoom = Vector2.ONE * clampf(cam.zoom.x * f, .1, 1.6)
	cam.position = before - (at_ - get_viewport_rect().size / 2) / cam.zoom; move(Vector2.ZERO)

func set_tool(t: String, o := {}) -> void:
	tool = t; opt = o; plan = {}; drag_from = -1; ground.queue_redraw(); top.queue_redraw()

func _world(p: Vector2) -> Vector2: return cam.position + (p - get_viewport_rect().size / 2) / cam.zoom

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventPanGesture: move(e.delta * 14 / cam.zoom.x)
	elif e is InputEventMagnifyGesture: zoom(e.factor, e.position)
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: zoom(1.1, e.position)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom(1 / 1.1, e.position)
		elif e.button_index == MOUSE_BUTTON_LEFT and tool != "look":
			if e.pressed: drag_from = pick(_world(e.position)); _replan(e.position)
			elif drag_from >= 0: _replan(e.position); _build()
		elif e.pressed: panning = true; drag_from = -1
		else:
			panning = false
			if e.button_index == MOUSE_BUTTON_LEFT and not _moved: select(pick(_world(e.position)))
		if e.pressed: _moved = false
	elif e is InputEventMouseMotion:
		if panning: move(-e.relative / cam.zoom.x); _moved = _moved or e.relative.length() > 1.5
		elif tool != "look": _replan(e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.is_command_or_control_pressed():
			if e.keycode == KEY_Z: sound.play("zurueck" if (sim.redo if e.shift_pressed else sim.undo).call() else "fehler")
			elif e.keycode == KEY_S: ui.save_city()
		elif e.keycode == KEY_ESCAPE: ui.close_founding(); ui.choose("look"); select(-1)
		elif e.keycode == KEY_M: sound.set_volume("music", 0.0 if sound.volume.music > 0 else .6)
		elif e.keycode == KEY_SPACE: ui.set_speed(0 if speed else 1)
		elif e.keycode >= KEY_1 and e.keycode <= KEY_3: ui.set_speed(e.keycode - KEY_0)
var _moved := false

var _mark := []
func _replan(p: Vector2) -> void:
	var now := pick(_world(p)); var mark := [now, drag_from, sim.day, sim.history.size()]
	if plan and mark == _mark: ui.show_cost(p, plan); return
	_mark = mark; hover = now; plan = sim.plan(tool, drag_from if drag_from >= 0 else hover, hover, opt) if hover >= 0 else {}
	ui.show_cost(p, plan); top.queue_redraw()

func _build() -> void:
	drag_from = -1
	if plan:
		if sim.apply(plan): sound.built(plan.tool)
		elif plan.msg: ui.toast(plan.msg); sound.play("fehler")
	plan = {}; _redraw_changed()

func select(i: int) -> void:
	picked = sim.anchor[i] if i >= 0 and sim.anchor[i] >= 0 else i; ui.show_info(picked); top.queue_redraw()

func jump(i: int) -> void: cam.position = pos_i(i); cam.zoom = Vector2.ONE * maxf(cam.zoom.x, .8); select(i)
