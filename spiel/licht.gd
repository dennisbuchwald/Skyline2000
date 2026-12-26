class_name Daylight extends Node
## Sun and shadows, day and night, seasons and weather. It only changes how the city looks, never how it works.

const PIX := 16 ## height samples per cell
const PART := 16 ## cells per side of one piece
const DAY := 420.0 ## seconds from morning to morning, whatever the speed of the game
var m ## main.gd
var skin := ShaderMaterial.new() ## for everything on the ground
var sky := ShaderMaterial.new() ## the same for the motorway, far above the shadows
var bed: SubViewport
var cast: SubViewport
var _bed := Node2D.new()
var _cast := Node2D.new()
var _wait := {} ## pieces whose heights are old
var _next := {} ## pieces whose shadows are old
var _now := []
var _cast_now := []
var tops: Texture2D
var tops_extra: Texture2D
var clock := .3 ## hour of the day, 0 to 1, .5 is noon
var season := Vector3.ZERO ## how much autumn, snow and spring there is
var weather := "klar"
var rain := 0.0
var fog := 0.0
var clouds := .35
var night := 0.0
var _weather_left := 70.0
var _power_at := -1
var _lamps := PackedByteArray()
var _lamps_old := true ## all of them
var _lamps_new := false ## a few, already in the list
var _set := {}

func _init(main_) -> void:
	m = main_; name = "Licht"
	skin.shader = preload("res://stadt.gdshader"); sky.shader = skin.shader; sky.set_shader_parameter("shadows", 0.0)
	for q in mats(): q.set_shader_parameter("noise", preload("res://grafik/rauschen.png"))
func mats() -> Array: return [skin, sky, m.earth.look] if m.earth else [skin, sky]
func give(k: String, v) -> void:
	if _set.get(k) == v: return
	_set[k] = v
	for q in mats(): q.set_shader_parameter(k, v)

## A new city or another size of the map.
func stack() -> void:
	if bed: _bed.draw.disconnect(_draw_bed); _cast.draw.disconnect(_draw_cast); bed.queue_free(); cast.queue_free() # the old ones must not draw any more
	var n: int = m.N; _set.clear(); _bed = Node2D.new(); _cast = Node2D.new()
	bed = _view(n, _bed, preload("res://beet.gdshader")); cast = _view(n, _cast, preload("res://wurf.gdshader"))
	_bed.draw.connect(_draw_bed); _cast.draw.connect(_draw_cast); var q: ShaderMaterial = _cast.material; q.set_shader_parameter("bed", bed.get_texture()); q.set_shader_parameter("size", float(n))
	give("size", float(n)); give("cast", cast.get_texture()); _power_at = -1; all()
func _view(n: int, node: Node2D, code: Shader) -> SubViewport:
	var v := SubViewport.new(); v.size = Vector2i(n, n) * PIX; v.disable_3d = true; v.transparent_bg = true; v.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE; v.render_target_update_mode = SubViewport.UPDATE_DISABLED; v.gui_disable_input = true
	node.material = ShaderMaterial.new(); node.material.shader = code; node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; v.add_child(node); add_child(v); return v
func ground() -> void: # after the land has changed
	var t = m.earth.look.get_shader_parameter("heights"); for q in [skin, sky, _cast.material]: if q: q.set_shader_parameter("heights", t)
func all() -> void:
	_lamps_old = true; var k: int = m.N / PART
	for i in k * k: _wait[i] = true
func touch(i: int) -> void: # something stands or stood on cell i
	_wait[i / m.N / PART * (m.N / PART) + i % m.N / PART] = true
	if _lamps_old or _lamps.size() != m.N * m.N: return
	var on_ := 255 if m.sim.tile[i] >= Sim.ROAD and Sim.is_road(m.sim.tile[i]) else 0
	if _lamps[i] != on_: _lamps[i] = on_; _lamps_new = true

func _draw_bed() -> void:
	var s: Sim = m.sim; var n: int = m.N; var w := n / PART; var seen := {}
	for c in _now:
		var a0: int = c / w * PART; var b0: int = c % w * PART; _bed.draw_rect(Rect2(a0 * PIX, b0 * PIX, PART * PIX, PART * PIX), Color.BLACK)
		for a in range(a0, a0 + PART):
			for b in range(b0, b0 + PART):
				var i := a * n + b; var t := s.tile[i]
				if not t: continue
				var o := s.anchor[i]; var name_ := ""
				if o >= 0:
					if seen.has(o) or s.state[o] == Sim.BUILDING and false: continue
					seen[o] = true; name_ = m.home(o)
				elif Sim.is_tree(t): o = i; name_ = "t%d_%d" % [t - 5, (i * 7) % 4]
				elif t == Sim.PARK: o = i; name_ = "b13"
				else: continue
				var q = m.art.get(name_)
				if q == null or not q.has("h"): continue
				var z: float = q.s * PIX; _bed.draw_texture_rect_region(tops_extra if q.z else tops, Rect2(o / n * PIX, o % n * PIX, z, z), Rect2(q.h[0], q.h[1], z, z), Color((o / n % 16 * 16 + o % n % 16) / 255.0, 0, 0))
func _draw_cast() -> void:
	var w: int = m.N / PART; for c in _cast_now: _cast.draw_rect(Rect2(c / w * PART * PIX, c % w * PART * PIX, PART * PIX, PART * PIX), Color.WHITE)

func _shadows() -> void:
	if DisplayServer.get_name() == "headless": return
	if _next:
		_cast_now = _next.keys(); _next = {}; _cast.queue_redraw(); cast.render_target_update_mode = SubViewport.UPDATE_ONCE
	if not _wait: return
	var w: int = m.N / PART; _now = _wait.keys()
	var most := 20 if _now.size() > 60 else 6 # quick after loading, else a little per frame
	if _now.size() > most: # those on the screen first
		var i: int = m.pick(m.cam.position); if i < 0: i = m.sim.start
		var mid := Vector2(i / m.N, i % m.N) / PART; _now.sort_custom(func(x, y): return Vector2(x / w, x % w).distance_squared_to(mid) < Vector2(y / w, y % w).distance_squared_to(mid)); _now = _now.slice(0, most)
	for c in _now:
		_wait.erase(c)
		for d in [[0, 0], [1, 0], [0, -1], [1, -1]]: # shadows fall this way
			var a: int = c / w + d[0]; var b: int = c % w + d[1]; if a < w and b >= 0: _next[a * w + b] = true
	_bed.queue_redraw(); bed.render_target_update_mode = SubViewport.UPDATE_ONCE

## Grids that the lamps and windows need.
func _grids() -> void:
	var s: Sim = m.sim; var n: int = m.N
	if _power_at != s.day / 5: _power_at = s.day / 5; _grid("power", s.powered, 255)
	if _lamps_old:
		_lamps_old = false; if _lamps.size() != n * n: _lamps.resize(n * n)
		for i in n * n: _lamps[i] = 255 if s.tile[i] >= Sim.ROAD and Sim.is_road(s.tile[i]) else 0
		_lamps_new = true
	if _lamps_new: _lamps_new = false; _grid("lamps", _lamps, 1)
var _maps := {}
func _grid(k: String, bytes: PackedByteArray, f: int) -> void:
	var im := Image.create_from_data(m.N, m.N, false, Image.FORMAT_L8, bytes)
	if f > 1: im.adjust_bcs(f, 1, 1)
	if _maps.has(k) and _maps[k].get_size() == Vector2(m.N, m.N): _maps[k].update(im)
	else: _maps[k] = ImageTexture.create_from_image(im); 
	give(k, _maps[k])

func on(k: String) -> bool: return m.ui and m.ui.settings.get(k, true) or not m.ui
## What the hour does: [light, strength of the sun, windows]
const HOURS := [[0.0, Color(.33, .41, .62), .22, .55], [.17, Color(.35, .43, .63), .22, .45], [.23, Color(.80, .70, .74), .5, .5], [.29, Color(1.08, .93, .80), .85, .1], [.36, Color(1, 1, 1), 1.0, 0.0], [.68, Color(1, 1, 1), 1.0, 0.0], [.76, Color(1.12, .88, .68), .85, .18], [.82, Color(.90, .74, .74), .6, .75], [.88, Color(.38, .45, .66), .25, 1.0], [1.0, Color(.33, .41, .62), .22, .55]]
func hour() -> Array:
	for k in range(1, HOURS.size()):
		if clock <= HOURS[k][0]: var a: Array = HOURS[k - 1]; var b: Array = HOURS[k]; var f: float = (clock - a[0]) / (b[0] - a[0]); return [a[1].lerp(b[1], f), lerpf(a[2], b[2], f), lerpf(a[3], b[3], f)]
	return [Color.WHITE, 1.0, 0.0]
func frame(dt: float) -> void:
	_shadows(); _grids(); var s: Sim = m.sim; var go := dt if m.speed else 0.0
	if on("night"): clock = fposmod(clock + go / DAY * (1.5 if clock < .2 or clock > .88 else 1.0), 1.0)
	else: clock = .5
	# the seasons follow the calendar, but never faster than the eye likes it
	var y := fposmod(s.day / 25.0, 12.0); var want := Vector3.ZERO
	if on("seasons"): want = Vector3(smoothstep(8.0, 9.6, y) * (1 - smoothstep(10.8, 11.5, y)), maxf(smoothstep(11.0, 11.7, y), 1 - smoothstep(1.5, 2.4, y)), smoothstep(2.4, 3.3, y) * (1 - smoothstep(4.6, 5.6, y)))
	season = want if _fresh else season.move_toward(want, go * .12); _fresh = false
	_weather(go, y); var h := hour(); var plain: bool = m.view != ""; var grey := maxf(rain, fog * .8)
	night = 0.0 if plain else h[2]; var c: Color = Color.WHITE if plain else h[0]; c = c.lerp(Color(.80, .86, .93) * c.get_luminance(), grey * .55)
	give("tone", Vector3(c.r, c.g, c.b)); give("sun", 1.0 if plain else h[1] * (1 - .75 * grey)); give("night", maxf(night, grey * .3 if not plain else 0.0))
	give("autumn", season.x); give("snow", season.y); give("spring", season.z); give("clouds", 0.0 if plain else clouds * h[1]); give("wetness", rain if season.y < .3 else 0.0)
	_drift += Vector2(.0011, -.0007) * go * (1.6 if rain > .3 else 1.0); give("drift", _drift)
var _drift := Vector2.ZERO
var _fresh := true
func jump() -> void: _fresh = true ## another city: the season is there at once
func _weather(dt: float, y: float) -> void:
	_weather_left -= dt
	if _weather_left <= 0:
		_weather_left = randf_range(70, 150); var cold := y < 2 or y > 10.5
		weather = ["klar", "klar", "klar", "wolken", "wolken", "schnee" if cold else "regen", "nebel" if y > 8 or y < 3 else "klar"].pick_random()
	var w := weather if on("weather") else "klar"; var f := dt / 9.0
	rain = move_toward(rain, 1.0 if w in ["regen", "schnee"] else 0.0, f); fog = move_toward(fog, 1.0 if w == "nebel" else 0.0, f); clouds = move_toward(clouds, {"klar": .3, "wolken": .95, "regen": .8}.get(w, .5), f)
