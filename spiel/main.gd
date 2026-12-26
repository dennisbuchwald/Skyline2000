extends Node2D
## World view: terrain, sprites, cars, camera and mouse input. Rules live in sim.gd, panels in ui.gd.

var N := Sim.N ## follows the size of the city
const CHUNK := 16 ## cells per side of one piece of overlay
const TW := 64.0
const TH := 32.0
const LV := 48.0
const DAY := [0.0, .5, .17, .03] ## seconds per day at each speed
const ZONE_COLOR := {1: Color("a6e85a"), 7: Color("45c23c"), 2: Color("2c8a34"), 3: Color("3a9bff"), 5: Color("ffd21f"), 10: Color("b06cf0")}
static func zone_color(z: int) -> Color: return ZONE_COLOR.get(z, Color.WHITE)
const DISTRICT_COLOR := [Color("ff7a59"), Color("5ad1c8"), Color("b78bff"), Color("ffcf4a"), Color("6fb1ff")]
const SAVE := "user://stadt.sav" ## the only slots up to 0.9, still readable
const AUTO := "user://automatisch.sav"
var shelf := "user://staedte" ## one file per city, plus one for its autosave
var playing := false ## a city is open behind the menu
var ui_scale := 1.0 ## how much bigger panels are than on a small window
const VIEWS_COARSE := {"dirt": 90.0, "value": 140.0, "crime": 90.0, "fire_cover": 160.0, "noise": 85.0, "soil": 80.0}
var autosave := true
var sound: Sound
var more := More.new(self) ## bridges, trips, lines, parties, dust
var street := Traffic.new(self) ## cars and people near the screen
var trains := []
var saved_year := 0

class Layer extends Node2D: ## a node that hands its drawing back to the view
	var job: Callable
	func _draw() -> void: job.call(self)

var light := Daylight.new(self) ## shadows, hours, seasons, weather
var air := Air.new(self) ## birds, balloons, rain and fog
var sim: Sim
var ui
var atlas: Texture2D
var art: Dictionary
var cam: Camera2D
var earth: Ground
var grounds: Array[Layer] = [] ## zones and data maps, in pieces of CHUNK cells
var dark := PackedInt32Array() ## buildings and zones that need a power sign
var dark_old := true
var top: Layer
var fixed: Array[Layer] = [] ## all pieces of the diagonals, from back to front
const PARTS := 8 ## a diagonal is cut into this many pieces, so one new house redraws little
var pieces := [] ## piece or null at diagonal * PARTS + part
var laid := [] ## the same for streets and rails, below the cars of the row behind: nothing cuts off their wheels
var stale := {} ## pieces that wait for their redraw
var stale_ground := {} ## the same for the overlay
var hung := PackedInt32Array() ## the piece every cell was drawn in
var empty_lot := PackedByteArray() ## cells whose zone colour is visible
var live: Array[Layer] = []
var live_used := {}
var decks: Array[Layer] = [] ## motorway pieces and the cars on them, above everything on their diagonal
var deck_h := PackedFloat32Array() ## motorway height at the block corners
var racers := []
var racer_used := {}
var smoke := [] ## per diagonal: [position, radius, row]
var puff: GradientTexture2D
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
const WAYS := ["road", "avenue", "quiet", "main", "rail", "line", "highway"]
var shift := false ## fills blocks and goes on from the last piece of street
var last := -1 ## where the last street ended
var messy := PackedInt32Array() ## the same for rubbish on the pavement
var dry := PackedInt32Array() ## one cell per group of buildings without water
var fx: Layer ## waves and faces after building something
var waves := [] ## {p, r, good, t, faces}
var _dropped := false
var _warm := 4

func _ready() -> void:
	var w := get_window(); var scale_ := DisplayServer.screen_get_scale(); w.content_scale_factor = scale_
	var room := DisplayServer.screen_get_usable_rect(); w.size = Vector2i(mini(int(1440 * scale_), room.size.x), mini(int(860 * scale_), room.size.y - int(30 * scale_))); w.position = room.position + (room.size - w.size) / 2
	w.min_size = Vector2i(Vector2(1180, 700) * scale_); w.size_changed.connect(func(): _fit_wait = .15; _mass = 2; _hole_view = Rect2())
	use_art(true)
	var gr := Gradient.new(); gr.set_color(0, Color(1, 1, 1, .8)); gr.set_color(1, Color(1, 1, 1, 0)); puff = GradientTexture2D.new(); puff.gradient = gr; puff.fill = GradientTexture2D.FILL_RADIAL; puff.fill_from = Vector2(.5, .5); puff.fill_to = Vector2(1, .5)
	add_child(light); add_child(air); cam = Camera2D.new(); add_child(cam); cam.make_current()
	autosave = OS.get_cmdline_user_args().is_empty(); get_tree().auto_accept_quit = false
	new_city()
	sound = Sound.new(); sound.main = self; add_child(sound)
	ui = preload("res://ui.gd").new(); ui.main = self; add_child(ui); fit()
	if autosave: ui.open_menu()
	else: playing = true

## Panels grow with the window. The city keeps its size on the screen.
func fit() -> void:
	if not ui: return
	var w := get_window(); var dpi := DisplayServer.screen_get_scale(); var room := Vector2(w.size) / dpi; var base := minf(room.x / 1440, room.y / 860); var k := base
	if base > 1 and not (ui.menu and ui.menu.visible): k = minf(base, maxf(1, pow(base, .6) * [.8, 1.0, 1.3][ui.settings.size]))
	if is_equal_approx(k, ui_scale) and is_equal_approx(w.content_scale_factor, dpi * k): return
	cam.zoom *= ui_scale / k; ui_scale = k; _mass = 2; _hole_view = Rect2(); w.content_scale_factor = dpi * k; top.queue_redraw() # the engine now draws everything again
func lens() -> float: return cam.zoom.x * ui_scale ## real size of the city on the screen

func _stack() -> void: # all layers from back to front, again whenever the size changes
	for l in [earth, top, fx] + grounds + fixed + laid + live + decks:
		if l: remove_child(l); l.free()
	N = Sim.N; grounds.clear(); fixed.clear(); pieces.clear(); laid.clear(); stale.clear(); live.clear(); decks.clear(); smoke.clear(); climb.clear(); live_used = {}; racer_used = {}; burning = {}; was_burning = {}
	earth = Ground.new(); add_child(earth)
	for c in (N / CHUNK) ** 2: grounds.append(_layer(_draw_ground.bind(c)))
	for e in PARTS: laid.append(_layer(_draw_laid.bind(0, e)) if _span(0, e).x < _span(0, e).y else null)
	for k in 2 * N - 1:
		for e in PARTS: pieces.append(_layer(_draw_fixed.bind(k, e)) if _span(k, e).x < _span(k, e).y else null)
		if k < 2 * N - 2: for e in PARTS: laid.append(_layer(_draw_laid.bind(k + 1, e)) if _span(k + 1, e).x < _span(k + 1, e).y else null)
		live.append(_layer(_draw_live.bind(k))); decks.append(_layer(_draw_deck.bind(k))); smoke.append([])
	for l in pieces:
		if l: fixed.append(l)
	laid_all = laid.filter(func(l): return l != null); stale_laid.clear(); _holes.clear()
	top = _layer(_draw_top); fx = _layer(_draw_fx); waves.clear(); set_view(view); light.stack()
	for l in grounds + fixed + laid_all + live: l.material = light.skin
	for l in decks: l.material = light.sky
func _paint() -> void:
	dark_old = true; if view == "cover": more.find_cover()
	for g in grounds: g.queue_redraw()

func _layer(job: Callable) -> Layer:
	var l := Layer.new(); l.job = job; add_child(l); return l

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit()
func quit() -> void:
	if autosave and store(true): await get_tree().create_timer(.3).timeout # time for the picture
	get_tree().quit()

# --- cities on disk -----------------------------------------------------

## Writes the open city, with a picture and the facts for the list. Each city has its own files.
func store(auto := false) -> bool:
	if not playing or auto and (sim.history.size() + sim.residents() == 0 or not autosave and shelf == "user://staedte"): return false # tests leave no cities behind
	DirAccess.make_dir_recursive_absolute(shelf)
	if not sim.slot: sim.slot = "stadt-%d" % int(Time.get_unix_time_from_system() * 10)
	var path := "%s/%s%s" % [shelf, sim.slot, "-auto" if auto else ""]
	if not sim.save(path + ".neu") or DirAccess.rename_absolute(path + ".neu", path + ".sav") != OK: return false # a crash never leaves half a file
	var f := FileAccess.open(path + ".json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"title": sim.title, "people": sim.residents(), "month": sim.month(), "rank": sim.rank(), "x": cam.position.x, "y": cam.position.y, "zoom": lens()})); f.close()
	_picture(path + ".jpg"); return true
func _picture(path: String) -> void:
	if DisplayServer.get_name() == "headless": return
	var v := SubViewport.new(); v.size = Vector2i(480, 300); v.world_2d = get_world_2d(); v.render_target_update_mode = SubViewport.UPDATE_ONCE; var c := Camera2D.new(); v.add_child(c); add_child(v)
	c.position = cam.position; c.zoom = Vector2.ONE * maxf(480 / seen().size.x, 300 / seen().size.y); c.make_current()
	await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_jpg(path, .85); v.queue_free()
## All saved cities, the newest first.
func cities() -> Array:
	var out := []; var files := []
	for n in DirAccess.get_files_at(shelf) if DirAccess.dir_exists_absolute(shelf) else PackedStringArray(): if n.ends_with(".sav"): files.append(shelf + "/" + n)
	for n in [SAVE, AUTO]: if FileAccess.file_exists(n): files.append(n)
	for n: String in files:
		var o := {"title": "Stadt aus einer alten Version", "people": -1}; var info := n.get_basename() + ".json"
		if FileAccess.file_exists(info): var j = JSON.parse_string(FileAccess.get_file_as_string(info)); if j is Dictionary: o.merge(j, true)
		o.path = n; o.time = FileAccess.get_modified_time(n); o.auto = n.ends_with("-auto.sav") or n == AUTO; out.append(o)
	out.sort_custom(func(a, b): return a.time > b.time); return out
func load_city(o: Dictionary) -> bool:
	store(true)
	if not sim.restore(o.path): return false
	playing = true; picked = -1; last = -1; trains.clear(); street.forget(); air.forget(); racers.clear(); more.forget(); saved_year = sim.month() / 12; sound.forget(); light.jump(); redraw_all(); ui.fresh()
	cam.position = Vector2(o.x, o.y) if o.has("x") else pos_i(sim.start); cam.zoom = Vector2.ONE * float(o.get("zoom", .55)) / ui_scale; zoom(1, get_viewport_rect().size / 2); return true
func drop_city(o: Dictionary) -> void: # into the trash, so it can come back
	for e in ["sav", "json", "jpg"]:
		var n: String = o.path.get_basename() + "." + e
		if FileAccess.file_exists(n): OS.move_to_trash(ProjectSettings.globalize_path(n))

func new_city(level := "easy", map := {}, o := {}) -> void:
	sim = Sim.new(map if map else JSON.parse_string(FileAccess.get_file_as_string("res://daten/karte.json")))
	for k in o: sim.set(k, o[k])
	sim.begin(level); trains.clear(); more.forget(); saved_year = 0
	if sound: sound.forget(); sound.play("neu")
	picked = -1; last = -1; street.forget(); air.forget(); racers.clear(); light.jump(); redraw_all(); cam.position = pos_i(sim.start); cam.zoom = Vector2.ONE * .55 / ui_scale
	if ui: ui.fresh()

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
func pick_top(p: Vector2) -> int: # like pick, but the motorway hides what is behind it
	var best := -1
	for n in range(earth.low * 4, earth.high * 4 + 10):
		var h := n / 4.0; var u := (p.y + h * LV) / TH; var v := p.x / TW; var a := (u + v) / 2; var b := (u - v) / 2; var i := Sim.at(floori(a), floori(b))
		if i >= 0 and sim.over(i) and absf(deck_at(a, b) - h) < .13: best = i
	return best if best >= 0 else pick(p)
func deck_at(a: float, b: float) -> float:
	var W := Sim.M + 1; var x := clampi(int(a) >> 1, 0, Sim.M - 1); var y := clampi(int(b) >> 1, 0, Sim.M - 1); var u := a / 2 - x; var v := b / 2 - y; var k := x * W + y
	return lerpf(lerpf(deck_h[k], deck_h[k + W], u), lerpf(deck_h[k + 1], deck_h[k + W + 1], u), v)
func _find_decks() -> void:
	var W := Sim.M + 1; deck_h.resize(W * W)
	for k in W * W: deck_h[k] = sim.deck(k / W * 2, k % W * 2)
func deck_pos(a: float, b: float) -> Vector2: return Vector2((a - b) * TW, (a + b) * TH - deck_at(a, b) * LV)
func seen() -> Rect2:
	var s := get_viewport_rect().size / cam.zoom; return Rect2(cam.position - s / 2, s)

# --- drawing ------------------------------------------------------------

## Two sets of pictures: the fine one has twice the pixels per cell, the classic one is the look up to 0.11.
var fine := false
var den := 1.0 ## pixels in the atlas per pixel of the map
var inset := .985 ## how much of the surface is laid over slopes, without its edge
func use_art(new_: bool) -> void:
	if new_ and not ResourceLoader.exists("res://grafik/atlas_neu_d.webp"): new_ = false
	fine = new_; den = 2.0 if fine else 1.0; inset = .965 if fine else .985; art = {}
	for k in LOOK: set(k, LOOK[k][int(fine)])
	for k in SHEETS: # its own pictures first, then those that both sets share
		var n: String = k if k else "neu" if fine else "alt"
		if k and coats.has(SHEETS[k]): pass
		else: _coat(SHEETS[k], load("res://grafik/atlas_%s.webp" % n), n)
		var add: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/atlas_%s.json" % n))
		for q in add: if not art.has(q): add[q].z = SHEETS[k]; art[q] = add[q]
	for q in PLAIN: if not art.has(q): art[q] = art[PLAIN[q]]
	atlas = coats[0].diffuse_texture; light.tops = load("res://grafik/hoehe_%s.png" % ("neu" if fine else "alt")); light.tops_extra = load("res://grafik/hoehe_zusatz.png")
const PLAIN := {"b395": "b358", "b396": "b359", "b397": "b155"} ## towers the classic set does not have
const SHEETS := {"": 0, "zusatz": 1, "leben": 2}
var coats := {} ## the sheets together with their heights and lights
func coat(q: Dictionary) -> Texture2D: return coats[q.z]
func _coat(k: int, sheet_: Texture2D, n: String) -> void:
	var c := CanvasTexture.new(); c.diffuse_texture = sheet_; c.normal_texture = load("res://grafik/atlas_%s_d.webp" % n); coats[k] = c
func sheet(q: Dictionary) -> Texture2D: return coats[q.z].diffuse_texture
func dense(q: Dictionary) -> float: return den if q.z == 0 else 2.0 if q.z == 1 else 4.0
func surface(n: String, points: Array) -> PackedVector2Array: ## where these points of a tile, seen from its middle, are in the sheet
	var m: Dictionary = art[n]; var e := dense(m); var c := Vector2(m.r[0] - m.o[0] * e, m.r[1] - m.o[1] * e); var full := sheet(m).get_size(); var part := .965 if m.z else inset; var uv := PackedVector2Array()
	for d in points: uv.append((c + d * part * e) / full)
	return uv
const TILE := [Vector2(0, -32), Vector2(64, 0), Vector2(0, 32), Vector2(-64, 0)]
const LOOK := {"walk": [Color("cfd1d1"), Color("ccc8c6")], "tar": [Color("747e8a"), Color("7b8089")], "lawn": [Color("6d9147"), Color("6d9147")]} ## what the game paints itself
var walk: Color; var tar: Color; var lawn: Color
func _look(n: String, i: int) -> String: # four versions of a straight street, so that nothing repeats
	var v := (i * 7 + i / N * 5) % 4; var q := "%s_%d" % [n, v]; return q if v and art.has(q) else n
func _flat(n: String) -> String: return n + "_f" if art.has(n + "_f") else n ## without lamps and people, for slopes

const BIG := 1.3 ## cars and people are a little larger than life, or nobody would see them
func sprite(l: Node2D, n: String, p: Vector2, tint := Color.WHITE) -> void:
	if not art.has(n): return
	var m: Dictionary = art[n]; var e := dense(m)
	if m.z == 2: e /= BIG; l.draw_texture_rect_region(coat(m), Rect2(p.x + m.o[0] * BIG, p.y + m.o[1] * BIG, m.r[2] / e, m.r[3] / e), Rect2(m.r[0], m.r[1], m.r[2], m.r[3]), tint); return
	l.draw_texture_rect_region(coat(m), Rect2(p.x + m.o[0], p.y + m.o[1], m.r[2] / e, m.r[3] / e), Rect2(m.r[0], m.r[1], m.r[2], m.r[3]), tint)

func mask(i: int, f: Callable) -> int:
	var a := i / N; var b := i % N; var m := 0; var o := [Sim.at(a + 1, b), Sim.at(a - 1, b), Sim.at(a, b - 1), Sim.at(a, b + 1)]
	for k in 4:
		if o[k] >= 0 and f.call(sim.tile[o[k]]): m |= 1 << k
	return m

func _span(k: int, e: int) -> Vector2i: return Vector2i(maxi(maxi(0, k - N + 1), e * N / PARTS), mini(mini(N, k + 1), (e + 1) * N / PARTS))
var laid_all := []
## When all pieces are drawn at once, those out of sight stay empty at first and follow bit by bit.
var _mass := 0 ## frames for which this holds
var _holes := {} ## the empty pieces
var _hole_view := Rect2()
var _fit_wait := 0.0 ## the window has a new size, wait until it rests
func _near(k: int, e: int, r := seen().grow(300)) -> bool:
	var w := _span(k, e); return Rect2((2 * w.x - k) * TW, (k - 14) * TH, (w.y - w.x) * 2 * TW, 28 * TH).intersects(r)
func _fill_holes() -> void:
	var r := seen().grow(300); var some := []
	if _hole_view.encloses(r): some = _holes.keys().slice(0, 8)
	else: _hole_view = r.grow(500); some = _holes.keys().filter(func(q): return _near(q / PARTS, q % PARTS, _hole_view))
	for q in some:
		_holes.erase(q)
		for l in [pieces[q] if q < pieces.size() else null, laid[q]]: if l: l.queue_redraw()
var stale_laid := {} ## pieces of street whose parked cars are old, no hurry
var _top_old := false ## the signs may come a quarter of a second later
var _top_wait := 0.0
func _is_laid(i: int, t: int) -> bool: return t >= 14 and sim.anchor[i] < 0 and not sim.wet[i] and (Sim.is_road(t) or Sim.is_rail(t) or t == Sim.ROUND + 4) and not Sim.is_gate(t)
func _draw_laid(l: Layer, k: int, e: int) -> void:
	if _mass and not _near(k, e): _holes[k * PARTS + e] = true; return
	for a in range(_span(k, e).x, _span(k, e).y):
		var i := a * N + k - a; var t := sim.tile[i]
		if not _is_laid(i, t): continue
		_draw_cell(l, i, t)
		if sim.lane[i]: more.lane(l, i)
		if more.tracks.has(i): more.track(l, i)
	street.draw_parked(l)
func _draw_fixed(l: Layer, k: int, e: int) -> void:
	if _mass and not _near(k, e): _holes[k * PARTS + e] = true; return
	var from := e * N / PARTS; var to := from + N / PARTS
	if smoke[k]: smoke[k] = smoke[k].filter(func(x): return x[2] < from or x[2] >= to)
	for a in range(maxi(from, k - N + 1), mini(to, k + 1)): # single cells
		var i := a * N + k - a; var t := sim.tile[i]
		if not t or _is_laid(i, t): continue
		if sim.anchor[i] < 0:
			_draw_cell(l, i, t)
			if sim.wet[i]: more.bridge(l, i, false)
			if sim.lane[i]: more.lane(l, i)
			if more.tracks.has(i): more.track(l, i)
		elif sim.anchor[i] == i and sim.side(i) == 1: _draw_building(l, i, 1, k)
	for s in [2, 3, 4, 6]: # bigger ones hang on their centre diagonal
		var q: int = k - s + 1
		for a in range(maxi(from, q - N + 1), mini(to, q + 1)):
			var i := a * N + q - a
			if sim.anchor[i] == i and sim.side(i) == s: _draw_building(l, i, s, k)

func _draw_cell(l: Layer, i: int, t: int) -> void:
	var p := pos_i(i); climb.erase(i)
	if not sim.wet[i] and _axis(i) >= 0 and _lifted(i): _draw_climb(l, i, t); return
	if sim.slope[i] and not sim.wet[i]:
		if not Sim.is_ramp(t) and Sim.is_road(t) or Sim.is_rail(t):
			var n := _flat(_way_name(i, t))
			var h := sim.corners_of(i); var light: float = 1 + .07 * (h[1] - h[3]) - .05 * (h[2] - h[0])
			l.draw_polygon(quad(i), PackedColorArray([Color(light, light, light)]), surface(n, TILE), coat(art[n])); return
		if t == Sim.PARK: _plinth(l, i, 1)
		else: p = Vector2(p.x, p.y + sim.ground(i, 1).y * LV - height(i / N + .5, i % N + .5) * LV)
	if Sim.is_ramp(t): _draw_ramp(l, i, t - Sim.RAMP); return
	if Sim.is_tunnel(t): sprite(l, "tu%d" % (t - Sim.TUNNEL), p); more.mound(l, i, t - Sim.TUNNEL); return
	if Sim.is_round(t):
		if t == Sim.ROUND: _draw_round(l, i)
		elif t == Sim.ROUND + 4: _draw_island(l, i)
		return
	if Sim.is_tree(t): sprite(l, "t%d_%d" % [t - 5, (i * 7) % 4], p)
	elif t == Sim.PARK: sprite(l, "b13", p)
	elif Sim.is_road(t) or Sim.is_rail(t):
		sprite(l, _look(_way_name(i, t), i), p)
		if t == Sim.ROAD: street.parked(i, p)
	elif Sim.is_rubble(t): sprite(l, "q%d" % t, p)
	elif t == Sim.LINE:
		var m := mask(i, func(q): return q == Sim.LINE); sprite(l, "p1" if m & 3 else "p0", p)
		for d in [[1, 1, 0], [8, 0, 1]]:
			if m & d[0]:
				var q := pos(i / N + d[1], i % N + d[2])
				for e in [-9, 0, 9]:
					var o := Vector2(-e if d[1] else e, e / 2.0 - 46); var mid := (p + q) / 2 + o + Vector2(0, 5)
					l.draw_polyline(PackedVector2Array([p + o, (p + o).lerp(mid, .5) + Vector2(0, 2), mid, (q + o).lerp(mid, .5) + Vector2(0, 2), q + o]), Color("1c1f22"), 1.4, true)

# Streets climb evenly: the height at every line across the street is the mean of the lines around it.
# Bends, crossings, bridges and ramps keep the height of the ground.
func _axis(i: int) -> int: # 0 straight along a, 1 along b, -1 anything else
	if i < 0 or sim.wet[i]: return -1
	var t := sim.tile[i]; var m := 0
	if t == Sim.RAIL: m = mask(i, Sim.is_rail)
	elif Sim.is_street(t):
		for d in 4:
			if sim.linked(i, d): m |= 1 << d
	return 0 if m and not m & 12 else 1 if m and not m & 3 else -1
func _line(i: int, x: int, end: int) -> float: # ground at the near (0) or far (1) line of cell i
	var c := sim.corners_of(i); return (c[0] + c[3] if not end else c[1] + c[2]) / 2.0 if x == 0 else (c[0] + c[1] if not end else c[3] + c[2]) / 2.0
func _even(i: int, x: int, end: int) -> float: # smoothed height there
	var go := N if x == 0 else 1; var near := i - go if end == 0 else i; var far := near + go; var sum := _line(i, x, end); var n := 1
	for k in 3:
		var p := near - k * go; var q := far + k * go
		if not _joins(p, x, p + go) or not _joins(q, x, q - go): break
		sum += _line(p, x, 0) + _line(q, x, 1); n += 2
	return sum / n
func _joins(i: int, x: int, other: int) -> bool:
	return i >= 0 and i < N * N and other >= 0 and other < N * N and (x == 0 or i / N == other / N) and _axis(i) == x and _axis(other) == x
func _lifted(i: int) -> bool:
	var x := _axis(i)
	for e in 2:
		if absf(_even(i, x, e) - _line(i, x, e)) > .01: return true
	return false
var climb := {} ## cell -> [axis, height at the near line, at the far line], filled while drawing
func way_height(a: float, b: float) -> float: # where wheels touch the ground
	var e = climb.get(Sim.at(int(a), int(b)))
	if e == null: return height(a, b)
	return lerpf(e[1], e[2], a - int(a) if e[0] == 0 else b - int(b))
func _draw_climb(l: Layer, i: int, t: int) -> void:
	var x := _axis(i); var h0 := _even(i, x, 0); var h1 := _even(i, x, 1); climb[i] = [x, h0, h1]; var a := i / N; var b := i % N; var q := PackedVector2Array(); var low := quad(i); var h := [h0, h1, h1, h0] if x == 0 else [h0, h0, h1, h1]; var o := [[0, 0], [1, 0], [1, 1], [0, 1]]
	for k in 4: q.append(Vector2((a + o[k][0] - b - o[k][1]) * TW, (a + b + o[k][0] + o[k][1]) * TH - h[k] * LV))
	var u := 3 if x == 0 else 1; var j := Sim.step(i, 3 if x == 0 else 0)
	if j < 0 or not Sim.is_road(sim.tile[j]) and sim.anchor[j] < 0: # the bank on the visible side
		var foot := Vector2(-10, 5) if x == 0 else Vector2(10, 5)
		var p := low[u]; var r := low[2]; var up := q[u]; var vp := q[2]
		if p.y - up.y > .5 or r.y - vp.y > .5:
			var w := PackedVector2Array([up, vp]); if r.y - vp.y > .5: w.append(r + foot * minf(1, (r.y - vp.y) / 12))
			if p.y - up.y > .5: w.append(p + foot * minf(1, (p.y - up.y) / 12))
			if w.size() > 2: l.draw_colored_polygon(w, Color("a79c88") if x else Color("857b69"))
	var n := _flat(_way_name(i, t))
	var light: float = 1 + (.07 if x == 0 else -.05) * (h1 - h0); l.draw_polygon(q, PackedColorArray([Color(light, light, light)]), surface(n, TILE), coat(art[n]))

func _way_name(i: int, t: int) -> String:
	if t == Sim.CROSS_A: return "x0"
	if t == Sim.CROSS_B: return "x1"
	var m := 0
	if t == Sim.RAIL: m = mask(i, Sim.is_rail)
	else:
		for d in 4:
			if sim.linked(i, d): m |= 1 << d
	if sim.wet[i]: return ("sb" if t == Sim.RAIL else "br") + ("0" if m & 3 else "1")
	return {Sim.RAIL: "s%d", Sim.AVENUE: "a%d", Sim.QUIET: "wo%d", Sim.MAIN: "ha%d"}.get(t, "r%d") % m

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

## Light homes: which house stands here and which way it looks. The rules know one kind, the picture follows the street, and neighbours differ.
const MIX := ["lh1", "lh5", "b112", "lh9", "lh3", "lh6", "lh10", "lh11", "b113", "lh5", "lh2", "lh9", "lh1", "lh7", "b114", "lh3", "lh8"]
var homes := {} ## cell -> picture, so that a house does not turn when a street is built beside it
func _front(i: int) -> bool: # true = towards the right
	for d in range(1, 4):
		for e in [[0, d, false], [d, 0, true], [0, -d, false], [-d, 0, true]]:
			var j := Sim.at(i / N + e[0], i % N + e[1]); if j >= 0 and Sim.is_road(sim.tile[j]): return e[2]
	return false
func home(i: int) -> String: ## the picture of any building
	var t: int = sim.tile[i]
	if not fine or t < 112 or t > 123 or sim.zone[i] != 1: return ("u%d" if sim.level[i] else "b%d") % t
	if not homes.has(i):
		var a := i / N; var b := i % N; var right := _front(i); var row := hash([(b if right else a) / 3, a if right else b, right]) % 100 # three cells along the street
		var n: String = "lh4" if row < 9 else "lh12" if row < 14 else MIX[posmod(a * 4 + b * 7 + hash([a / 5, b / 5]) % 17, 17)]
		homes[i] = n.replace("lh", "lg") if right else n
	return homes[i]

func _draw_building(l: Layer, i: int, s: int, k: int) -> void:
	_plinth(l, i, s)
	var p := pos_i(i, s); var n := home(i)
	if more.growing.has(i): return # it rises in the layer above
	sprite(l, n, p, Color(.45, .43, .42) if sim.state[i] == Sim.ABANDONED and s == 1 else Color.WHITE)
	if sim.trash[i] >= 50 and sim.state[i] != Sim.BUILDING:
		for q in [Vector2(-30, 17), Vector2(26, 19)] if sim.trash[i] >= 85 else [Vector2(-30, 17)]: sprite(l, "sack", p + q * s)
	if sim.powered[i] and sim.state[i] == Sim.OK:
		for e in art[n].e: smoke[k].append([p + Vector2(e[0], e[1]), 11.0 if s > 3 else 6.0, i / N])

func _disc(l: Layer, p: Vector2, r: float, c: Color) -> void: # a circle lying on the ground, r in cells
	var q := PackedVector2Array()
	for k in 48: var w := k * TAU / 48; q.append(p + Vector2(cos(w) * r * TW * sqrt(2), sin(w) * r * TH * sqrt(2)))
	l.draw_colored_polygon(q, c); q.append(q[0]); l.draw_polyline(q, c, 1.5, true)
func _draw_round(l: Layer, o: int, a_ := 1.0) -> void: # the whole roundabout, from its back cell
	var c := Vector2(o / N + 1.5, o % N + 1.5); var h: float = sim.land[o] * LV; var at_ := func(u: float, v: float) -> Vector2: return Vector2((c.x + u - c.y - v) * TW, (c.x + u + c.y + v) * TH - h)
	var mid: Vector2 = at_.call(0, 0); var fade := Color(1, 1, 1, a_); _disc(l, mid, 1.47, walk * fade)
	for d in 4:
		var e := Vector2(DIR[d]); var n := Vector2(-e.y, e.x); var j := Sim.at(int(c.x + e.x * 2), int(c.y + e.y * 2))
		if j < 0 or not Sim.is_road(sim.tile[j]) or Sim.is_ramp(sim.tile[j]): continue
		for w in [[.5, walk], [.36, tar]]:
			var q := PackedVector2Array()
			for z in [[1.2, -1], [1.5, -1], [1.5, 1], [1.2, 1]]: var x: Vector2 = e * z[0] + n * z[1] * w[0]; q.append(at_.call(x.x, x.y))
			l.draw_colored_polygon(q, w[1] * fade)
	_disc(l, mid, 1.33, tar * fade); _disc(l, mid, .64, walk * fade); _disc(l, mid, .55, lawn * fade)
	for d in 4: # give way lines
		var e := Vector2(DIR[d]); var n := Vector2(-e.y, e.x); var j := Sim.at(int(c.x + e.x * 2), int(c.y + e.y * 2))
		if j < 0 or not Sim.is_road(sim.tile[j]) or Sim.is_ramp(sim.tile[j]): continue
		for k in 4:
			var x := e * 1.38 + n * (-.3 + k * .165); var y := x + n * .09; l.draw_line(at_.call(x.x, x.y), at_.call(y.x, y.y), Color(1, 1, 1, .9 * a_), 4)
func _draw_island(l: Layer, i: int) -> void:
	var p := pos_i(i)
	for q in [[-2, -13, 1], [-26, 0, 0], [24, 2, 0], [0, 12, 0]]: sprite(l, "t%d_%d" % [2 + q[2], (i + q[0]) & 3], p + Vector2(q[0], q[1]))

const CONC := Color("b9b3a6")
func _tex(l: Layer, n: String, q: PackedVector2Array, uv: Array, size_: float, tint: Color) -> void: # part of a sprite, laid over any four points
	l.draw_polygon(q, PackedColorArray([tint]), surface(n, uv.map(func(e): return Vector2((e.x - e.y) * TW, (e.x + e.y - size_) * TH))), coat(art[n]))

func _draw_ramp(l: Layer, i: int, d: int, tint := Color.WHITE) -> void:
	var a := i / N; var b := i % N; var g: float = sim.land[i]; var top_ := sim.ramp_top(i, d); var h := [g, g, g, g] # back, right, front, left
	match d:
		0: h[1] = top_[0]; h[2] = top_[1]
		1: h[0] = top_[0]; h[3] = top_[1]
		2: h[0] = top_[0]; h[1] = top_[1]
		3: h[3] = top_[0]; h[2] = top_[1]
	var q := PackedVector2Array(); var low := PackedVector2Array(); var o := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in 4: var p := Vector2((a + o[k].x - b - o[k].y) * TW, (a + b + o[k].x + o[k].y) * TH); low.append(p - Vector2(0, g * LV)); q.append(p - Vector2(0, h[k] * LV))
	for e in [[1, 2, .86], [3, 2, 1.0]]: # visible side walls
		var w := PackedVector2Array([q[e[0]], q[e[1]]])
		if q[e[1]].distance_to(low[e[1]]) > 1: w.append(low[e[1]])
		if q[e[0]].distance_to(low[e[0]]) > 1: w.append(low[e[0]])
		if w.size() > 2: l.draw_colored_polygon(w, CONC * Color(e[2], e[2], e[2]) * tint)
	_tex(l, "h3" if d < 2 else "h12", q, [Vector2(.1, .1), Vector2(.9, .1), Vector2(.9, .9), Vector2(.1, .9)] if d < 2 else [Vector2(.1, .1), Vector2(.9, .1), Vector2(.9, .9), Vector2(.1, .9)], 2, tint)
	for e in [[0, 1], [3, 2]] if d < 2 else [[0, 3], [1, 2]]: l.draw_line(q[e[0]] - Vector2(0, 3), q[e[1]] - Vector2(0, 3), Color("e4dfd3") * tint, 5)

func _ramp_at(i: int, d: int) -> bool: # does a ramp join the motorway cell i from side d?
	var j := Sim.step(i, d); return j >= 0 and sim.tile[j] == Sim.RAMP + (d ^ 1)

func _draw_deck(l: Layer, k: int) -> void:
	for a in range(maxi(0, k - N + 1), mini(N, k + 1)):
		var i := a * N + k - a
		if sim.over(i): _draw_piece(l, i)
		elif sim.tile[i] and sim.wet[i]: more.bridge(l, i, true)
		if sim.lines and Sim.is_road(sim.tile[i]) and more.has_stop(i): more.stop_sign(l, i)
	for c in racer_used.get(k, []): sprite(l, c[0], c[1])

func _draw_piece(l: Layer, i: int, ghost := false) -> void: # one cell of motorway
	var a := i / N; var b := i % N; var t := sim.tile[i]; var c := sim.corners_of(i); var k := Sim.block(i); var m := 0; var tint := Color(1, 1, 1, .7 if ghost else 1.0)
	for d in 4:
		var j := Sim.step_block(k, d)
		if j >= 0 and (sim.high[j] or ghost and j in plan.blocks): m |= 1 << d
	var o := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]; var q := PackedVector2Array(); var low := PackedVector2Array()
	for e in 4: q.append(deck_pos(a + o[e].x, b + o[e].y)); low.append(Vector2((a + o[e].x - b - o[e].y) * TW, (a + b + o[e].x + o[e].y) * TH - c[e] * LV))
	if not ghost: l.draw_colored_polygon(low, Color(.02, .05, .09, .34)) # its shadow
	var along: bool = not m or m & 3; var u := a % 2; var v := b % 2
	if (u if along else v) == 0 and not Sim.is_road(t) and not Sim.is_rail(t): # pillars, never on a road
		var p := (low[0] + low[2]) / 2; var top_ := (q[0] + q[2]) / 2 + Vector2(0, 6)
		if sim.slope[i]: p.y = (a + b + 1) * TH - height(a + .5, b + .5) * LV
		for s in [[-1, CONC.darkened(.12)], [1, CONC.darkened(.32)]]: l.draw_colored_polygon(PackedVector2Array([top_ + Vector2(13 * s[0], 0), top_ + Vector2(0, 7), p + Vector2(0, 7), p + Vector2(13 * s[0], 0)]), s[1] * tint)
	var light := 1 + .1 * clampf((deck_at(a + 1, b + .5) - deck_at(a, b + .5)) - (deck_at(a + .5, b + 1) - deck_at(a + .5, b)), -1, 1)
	for e in [[0, 1, 2, .8], [3, 3, 2, 1.0]]: # front faces of the slab: towards +a, then +b
		var d: int = e[0]; var last: bool = u == 1 if d == 0 else v == 1; var j := Sim.step(i, d)
		if last and not (m >> d & 1) and j >= 0 and not _ramp_at(i, d): l.draw_colored_polygon(PackedVector2Array([q[e[1]], q[e[2]], q[e[2]] + Vector2(0, 9), q[e[1]] + Vector2(0, 9)]), CONC * Color(e[3], e[3], e[3]) * tint)
	_tex(l, "h%d" % m, q, [Vector2(u, v), Vector2(u + 1, v), Vector2(u + 1, v + 1), Vector2(u, v + 1)], 2, Color(light, light, light, tint.a))
	for e in [[1, 0, 3, u == 0], [2, 0, 1, v == 0], [0, 1, 2, u == 1], [3, 3, 2, v == 1]]: # railings where nothing joins
		var j := Sim.step(i, e[0])
		if not e[3] or m >> e[0] & 1 or j < 0 or _ramp_at(i, e[0]): continue
		var up := Vector2(0, -6); l.draw_colored_polygon(PackedVector2Array([q[e[1]], q[e[2]], q[e[2]] + up, q[e[1]] + up]), Color("d8d3c7") * (Color(.86, .86, .86) if e[0] in [0, 1] else Color.WHITE) * tint); l.draw_line(q[e[1]] + up, q[e[2]] + up, Color("f3efe6") * tint, 2)

func _draw_live(l: Layer, k: int) -> void:
	for c in live_used.get(k, []):
		if c.size() > 3 and c[3]: street.glow(l, c[3])
		sprite(l, c[0], c[1], c[2] if c.size() > 2 else Color.WHITE)
	more.draw_growing(l, k); more.draw_party(l, k)
	for i in burning.get(k, []): _flames(l, i)
	if lens() < .22 or view: return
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

func _draw_ground(l: Layer, part: int) -> void:
	var a0 := part / (N / CHUNK) * CHUNK; var b0 := part % (N / CHUNK) * CHUNK
	var strong := tool in ["zone", "road", "avenue", "quiet", "main", "rail", "highway", "ramp", "grid", "round", "tunnel", "oneway", "buslane"]
	if view in VIEWS_COARSE:
		var src: PackedInt32Array = sim.get(view)
		for e in CHUNK * CHUNK / 4:
			var i := (a0 + e / (CHUNK / 2) * 2) * N + b0 + e % (CHUNK / 2) * 2; var c := Sim.block(i)
			if sim.wet[i] or src[c] < 3: continue
			var f := minf(1, src[c] / VIEWS_COARSE[view]); var good := view in ["value", "fire_cover"]; l.draw_colored_polygon(diamond(i, 2), Color.from_hsv((f if good else 1 - f) * .36, .8, .85, .3 + f * .4))
		return
	var edges := {}; var rings := {}
	for z in ZONE_COLOR: edges[z] = PackedVector2Array(); rings[z] = PackedVector2Array()
	for e in CHUNK * CHUNK:
		var i := (a0 + e / CHUNK) * N + b0 + e % CHUNK; var c := Color.TRANSPARENT
		match view:
			"power":
				if sim.anchor[i] >= 0 or sim.zone[i]: c = Color(.3, .85, .45, .6) if sim.powered[i] else Color(.95, .25, .2, .75)
			"water":
				if sim.anchor[i] >= 0 or sim.zone[i]: c = Color(.2, .6, 1, .65) if sim.watered[i] else Color(.95, .45, .2, .7)
			"traffic":
				if sim.traffic[i] > 2: c = Color.from_hsv(.36 * (1 - minf(1, sim.traffic[i] / 130.0)), .85, .95, .8)
			"cover":
				if more.cover[i] and not sim.wet[i]: c = [Color(.95, .22, .18), Color(1, .75, .1), Color(.2, .82, .4)][more.cover[i] % 4 - 1]; c.a = .72 if more.cover[i] > 3 else .26
			"trash":
				var q := sim.trash_mark(i)
				if q and not sim.wet[i]: c = [Color(.95, .22, .18), Color(1, .75, .1), Color(.2, .82, .4)][q % 4 - 1]; c.a = .74 if q > 3 else .5
			"district":
				if sim.district[i]: c = Color(DISTRICT_COLOR[sim.district[i] - 1], .55)
			_:
				if sim.zone[i] and sim.anchor[i] < 0: c = Color(zone_color(sim.zone[i]), .5 if strong else .3)
		if not c.a: continue
		var d := diamond(i); l.draw_colored_polygon(d, c)
		if view or not sim.zone[i] or sim.anchor[i] >= 0: continue
		var k := sim.zone[i]; var mid := (d[0] + d[2]) / 2 # the borders of the real cell, and one ring in it per density
		for n in 4: edges[k].append(d[n]); edges[k].append(d[(n + 1) % 4])
		for g in Sim.grade_of(k) if k < 10 else 0:
			for n in 4: rings[k].append(mid.lerp(d[n], .3 + .22 * g)); rings[k].append(mid.lerp(d[(n + 1) % 4], .3 + .22 * g))
	for k in edges:
		if edges[k]: l.draw_multiline(edges[k], Color(ZONE_COLOR[k], .55), 1.5)
		if rings[k]: l.draw_multiline(rings[k], Color(ZONE_COLOR[k], .9), 2.5)

func _draw_top(l: Layer) -> void:
	if not view or view == "power":
		var z := 1.0 / maxf(cam.zoom.x, .25); var r := seen().grow(50)
		for i in dark:
			var p := pos_i(i, sim.side(i)) + Vector2(0, -44 - 22 * sim.side(i)) if sim.anchor[i] == i else pos_i(i) + Vector2(0, -10)
			if r.has_point(p): _bolt(l, p, z)
	if not view or view == "water":
		var z := 1.0 / maxf(cam.zoom.x, .25); var r := seen().grow(50)
		for i in dry:
			var p := pos_i(i, sim.side(i)) + Vector2(0, -44 - 22 * sim.side(i))
			if r.has_point(p): _drop(l, p, z)
	if not view and sim.bare:
		var z := 1.0 / maxf(cam.zoom.x, .25); var r := seen().grow(50)
		var done := {}
		for i in sim.bare:
			var g: int = i / N / 6 * N + i % N / 6; if done.has(g): continue
			done[g] = true; var p := pos_i(i, sim.side(i)) + Vector2(0, -44 - 22 * sim.side(i))
			if r.has_point(p): _crate(l, p, z)
	if (not view or view == "trash") and sim.litter_at >= 0:
		var z := 1.0 / maxf(cam.zoom.x, .25); var r := seen().grow(50)
		for i in messy:
			var p := pos_i(i, sim.side(i)) + Vector2(0, -44 - 22 * sim.side(i))
			if r.has_point(p): _can(l, p, z)
	for d in sim.doors: _door(l, d, sim.doors[d])
	if view == "lines" or tool == "lines": more.draw_lines(l)
	if sim.storm: _draw_storm(l)
	if view == "traffic":
		for k in Sim.M * Sim.M:
			if sim.high[k]: var x := k / Sim.M * 2; var y := k % Sim.M * 2; l.draw_colored_polygon(PackedVector2Array([deck_pos(x, y), deck_pos(x + 2, y), deck_pos(x + 2, y + 2), deck_pos(x, y + 2)]), Color.from_hsv(.36 * (1 - minf(1, sim.way_traffic[k] / 255.0)), .85, .95, .8))
	if plan.get("blocks") and not plan.msg:
		for i in plan.cells: _draw_piece(l, i, true)
		return
	if plan.has("ring") and not plan.msg: _draw_round(l, plan.ring, .75)
	if plan.has("dir"): _draw_ramp(l, plan.cells[0], plan.dir, Color(1, 1, 1, .8))
	if plan.has("shape"): # the land as it will be
		for i in plan.touched:
			var a: int = i / N; var b: int = i % N; var q := PackedVector2Array()
			for o in [[0, 0], [1, 0], [1, 1], [0, 1]]: q.append(Vector2((a + o[0] - b - o[1]) * TW, (a + b + o[0] + o[1]) * TH - plan.shape[(a + o[0]) * (N + 1) + b + o[1]] * LV))
			q.append(q[0]); l.draw_polyline(q, Color("ff5a47") if plan.msg else Color("ffe9a8", .4 if plan.tool in WAYS or plan.tool == "grid" else 1.0), 2.5)
	if picked >= 0: var d := _outline(picked) if sim.over(picked) else diamond(picked, sim.side(picked) if sim.anchor[picked] == picked else 1); d.append(d[0]); l.draw_polyline(d, Color.WHITE, 4, true)
	if picked >= 0 and plan.is_empty() and Sim.MOOD.has(sim.thing_at(picked)): _reach(l, sim.thing_at(picked), picked)
	if plan.is_empty(): return
	if plan.has("mood"):
		_reach(l, plan.mood_of, plan.mood_at)
		for q in _some(plan.mood): _face(l, _over(q[0]), q[1], 1.0 / maxf(cam.zoom.x, .35))
	var c: Color = Color("ff5a47") if plan.msg and plan.msg != "Liegt schon" else (zone_color(plan.opt.zone) if plan.tool == "zone" else Color("ff9a6b") if plan.tool == "doze" else Color.WHITE)
	if plan.has("origin") and not plan.msg: var th: Dictionary = Sim.THINGS[plan.get("thing", plan.tool)]; sprite(l, ("u%d" if plan.has("old") and sim.level[plan.old] else "b%d") % th.tile, pos_i(plan.origin, th.size), Color(1, 1, 1, .75))
	if plan.has("row") and Sim.THINGS.has(plan.tool):
		for i in plan.cells: sprite(l, "b%d" % Sim.THINGS[plan.tool].tile, pos_i(i), Color(1, 1, 1, .75))
	if plan.has("raze") and not plan.msg: # houses that will go
		for i in plan.raze: var d := diamond(i, sim.side(i)); l.draw_colored_polygon(d, Color(1, .6, .42, .35)); d.append(d[0]); l.draw_polyline(d, Color("ff9a6b"), 2)
	for i in plan.cells:
		if plan.has("ring") and not plan.msg and Sim.at(plan.ring / N + 1, plan.ring % N + 1) >= 0 and i / N - plan.ring / N in [0, 1, 2] and i % N - plan.ring % N in [0, 1, 2]: continue
		var d := _outline(i) if plan.tool == "doze" and sim.over(i) else diamond(i, sim.side(i) if plan.tool == "doze" and sim.anchor[i] == i else 1); l.draw_colored_polygon(d, Color(c, .4)); d.append(d[0]); l.draw_polyline(d, c, 2)
	if plan.cells.is_empty() and hover >= 0: var d := diamond(hover); d.append(d[0]); l.draw_polyline(d, c, 2)

var _dark_part := 0
var _dark_new := []
var _dark_wait := 0.0
func _find_dark() -> void: # a part of the map per frame
	var turns := N * N / 2048; var size := 2048; var from := _dark_part * size
	if not _dark_part: dark_old = false; _dark_wait = 0; _dark_new = [[], [], {}, {}, [], {}]
	var dark_: Array = _dark_new[0]; var dry_: Array = _dark_new[1]; var seen_: Dictionary = _dark_new[2]; var seen_dry: Dictionary = _dark_new[3]
	_dark_part = (_dark_part + 1) % turns
	for i in range(from, from + size):
		if sim.trash[i] >= 85:
			var g := i / N / 6 * N + i % N / 6
			if not _dark_new[5].has(g): _dark_new[5][g] = true; _dark_new[4].append(i)
		if sim.powered[i]:
			if sim.anchor[i] == i and not sim.watered[i] and sim.state[i] == Sim.OK and sim.tile[i] not in Sim.DRY:
				var g := i / N / 4 * N + i % N / 4
				if not seen_dry.has(g): seen_dry[g] = true; dry_.append(i)
			continue
		if sim.anchor[i] == i:
			if sim.state[i] != Sim.BUILDING and sim.tile[i] not in [Sim.PARK, 213, 218, 219, 235, 304]: dark_.append(i)
		elif sim.zone[i] and sim.anchor[i] < 0: # one sign per 4 x 4 empty cells
			var k := i / N / 4 * N + i % N / 4
			if not seen_.has(k): seen_[k] = true; dark_.append(i)
	if not _dark_part: dark = PackedInt32Array(dark_); dry = PackedInt32Array(dry_); messy = PackedInt32Array(_dark_new[4]); top.queue_redraw()

func _outline(i: int) -> PackedVector2Array: var a := i / N; var b := i % N; return PackedVector2Array([deck_pos(a, b), deck_pos(a + 1, b), deck_pos(a + 1, b + 1), deck_pos(a, b + 1)])
func _bolt(l: Layer, p: Vector2, z: float) -> void:
	l.draw_circle(p, 12 * z, Color("d63a2f")); var b := PackedVector2Array([Vector2(2, -8), Vector2(-5, 1.5), Vector2(-.5, 1.5), Vector2(-2, 8), Vector2(5, -1.5), Vector2(.5, -1.5)])
	for j in b.size(): b[j] = p + b[j] * z
	l.draw_colored_polygon(b, Color.WHITE)

func _drop(l: Layer, p: Vector2, z: float) -> void: # no water here
	l.draw_circle(p, 12 * z, Color("2f7fd6")); var b := PackedVector2Array([p + Vector2(0, -8.5) * z])
	for k in 13: var w := -.45 + k * (PI + .9) / 12; b.append(p + Vector2(cos(w) * 5, 2.2 + sin(w) * 5) * z)
	l.draw_colored_polygon(b, Color.WHITE); l.draw_line(p + Vector2(-7, 7) * z, p + Vector2(7, -7) * z, Color("2f7fd6"), 4 * z); l.draw_line(p + Vector2(-7, 7) * z, p + Vector2(7, -7) * z, Color.WHITE, 1.8 * z)
func _crate(l: Layer, p: Vector2, z: float) -> void: # no goods
	l.draw_circle(p, 13 * z, Color.WHITE); l.draw_circle(p, 12 * z, Color("e0821f")); l.draw_rect(Rect2(p + Vector2(-6, -4.5) * z, Vector2(12, 10) * z), Color.WHITE); l.draw_rect(Rect2(p + Vector2(-7, -6.5) * z, Vector2(14, 3) * z), Color.WHITE)
	l.draw_line(p + Vector2(-3, -.5) * z, p + Vector2(3, 4) * z, Color("e0821f"), 2 * z); l.draw_line(p + Vector2(3, -.5) * z, p + Vector2(-3, 4) * z, Color("e0821f"), 2 * z)
func _can(l: Layer, p: Vector2, z: float) -> void: # nobody collects the rubbish
	var c := Color("7a5a3a"); l.draw_circle(p, 13 * z, Color.WHITE); l.draw_circle(p, 12 * z, c); var b := PackedVector2Array([Vector2(-5.5, -3), Vector2(5.5, -3), Vector2(4.2, 7.5), Vector2(-4.2, 7.5)])
	for j in 4: b[j] = p + b[j] * z
	l.draw_colored_polygon(b, Color.WHITE); l.draw_rect(Rect2(p + Vector2(-6.8, -6) * z, Vector2(13.6, 2) * z), Color.WHITE); l.draw_rect(Rect2(p + Vector2(-2, -8) * z, Vector2(4, 2.2) * z), Color.WHITE)
	for x in [-1.8, 1.8]: l.draw_line(p + Vector2(x, -.8) * z, p + Vector2(x, 5.4) * z, c, 1.4 * z)
func _door(l: Layer, d: int, i: int) -> void: # road sign to the neighbour, just outside the map
	var z := 1.0 / maxf(cam.zoom.x, .3); var f: Font = ui.root.theme.default_font; var t: String = sim.towns[d]; var on: bool = sim.treaties.has(d); var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var e: Vector2i = DIR[d % 4]; var out := Vector2((e.x - e.y) * TW, (e.x + e.y) * TH); var p := pos_i(i) + out * (1 + .9 * z) + Vector2(0, -10 * z)
	l.draw_set_transform(p, 0, Vector2.ONE * z); l.draw_style_box(sign_[0 if on else 1], Rect2(-w / 2 - 12, -14, w + 24, 28)); l.draw_string(f, Vector2(-w / 2, 5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE); l.draw_set_transform(Vector2.ZERO)
var sign_ := [Color("23744a"), Color("4d5a63")].map(func(c): var b := StyleBoxFlat.new(); b.bg_color = c; b.set_corner_radius_all(6); b.set_border_width_all(2); b.border_color = Color(1, 1, 1, .85); return b)

# --- what the neighbours think ------------------------------------------

const GLAD := Color("37b765")
const CROSS := Color("dc4a3c")
func _ring(l: Layer, p: Vector2, r: float, c: Color, width: float) -> void: # a circle on the ground, r in cells
	if r < .05: return
	var q := PackedVector2Array()
	for k in 65: var w := k * TAU / 64; q.append(p + Vector2(cos(w) * r * TW * sqrt(2), sin(w) * r * TH * sqrt(2)))
	if width < 0: l.draw_colored_polygon(q.slice(0, 64), c)
	else: l.draw_polyline(q, c, width, true)
func _face(l: Layer, p: Vector2, mood: int, z: float, a := 1.0) -> void:
	var c: Color = [CROSS, Color("8b979d"), GLAD][mood + 1]; var ink := Color(1, 1, 1, a)
	l.draw_circle(p, 13 * z, Color(1, 1, 1, a)); l.draw_circle(p, 11.5 * z, Color(c, a))
	for x in [-4, 4]:
		l.draw_circle(p + Vector2(x, -2.5) * z, 1.7 * z, ink)
		if mood < 0: l.draw_line(p + Vector2(x * 1.7, -7.5) * z, p + Vector2(x * .5, -5) * z, ink, 1.6 * z)
	if mood == 0: l.draw_line(p + Vector2(-4, 4) * z, p + Vector2(4, 4) * z, ink, 1.8 * z)
	else: l.draw_arc(p + Vector2(0, 1.0 if mood > 0 else 8.0) * z, 5.2 * z, .15 * PI if mood > 0 else 1.18 * PI, .85 * PI if mood > 0 else 1.82 * PI, 12, ink, 1.8 * z, true)
func _over(i: int) -> Vector2: return pos_i(i, sim.side(i)) + Vector2(0, -34 - 26 * sim.side(i))
func _some(list: Array) -> Array: # not more faces than the eye can take
	var n := ceili(list.size() / 70.0); return list if n < 2 else range(0, list.size(), n).map(func(k): return list[k])
func _reach(l: Layer, k: String, o: int) -> void:
	var c := GLAD if Sim.MOOD[k][1] > 0 else CROSS; var p := pos_i(o, Sim.THINGS[k].size); _ring(l, p, Sim.MOOD[k][0], Color(c, .13), -1); _ring(l, p, Sim.MOOD[k][0], Color(c, .9), 2.5 / cam.zoom.x)
func _wave(k: String, o: int, list: Array) -> void:
	if not Sim.MOOD.has(k): return
	var p := pos_i(o, Sim.THINGS[k].size); waves.append({"p": p, "r": float(Sim.MOOD[k][0]), "good": Sim.MOOD[k][1] > 0, "t": 0.0, "faces": _some(list).map(func(q): return [_over(q[0]), q[1], pos_i(q[0]).distance_to(p) / (Sim.MOOD[k][0] * TW * sqrt(2))])})
	if waves.size() > 4: waves.pop_front()
func _draw_fx(l: Layer) -> void:
	if _warm: # draw every kind of shape once while the game starts, else the first drag waits for the graphics card
		_warm -= 1; var o := cam.position; var c := Color(1, 1, 1, .004); var q := PackedVector2Array([o, o + Vector2(9, 0), o + Vector2(9, 9)])
		l.draw_colored_polygon(q, c); l.draw_polyline(q, c, 2.5, true); l.draw_multiline(PackedVector2Array([o, o + Vector2(9, 9)]), c, 2); l.draw_line(o, o + Vector2(9, 9), c, 2); l.draw_circle(o, 9, c); l.draw_texture_rect(puff, Rect2(o, Vector2(9, 9)), false, c); fx.queue_redraw.call_deferred()
	_draw_drag(l); more.draw_fx(l)
	var z := 1.0 / maxf(cam.zoom.x, .35)
	for w in waves:
		var c := GLAD if w.good else CROSS
		for d in [0.0, .22]:
			var f: float = clampf((w.t - d) / .9, 0, 1); var e := 1 - pow(1 - f, 3)
			if f > 0 and f < 1: _ring(l, w.p, w.r * e, Color(c, .22 * (1 - f)), -1); _ring(l, w.p, w.r * e, Color(c, 1 - f), 5 / cam.zoom.x)
		for q in w.faces:
			var f: float = w.t - q[2] * .6
			if f <= 0: continue
			var pop := minf(f / .16, 1); _face(l, q[0] + Vector2(0, -26 * z * clampf((f - .9) / 1.2, 0, 1)), q[1], z * pop * (1 + .3 * sin(pop * PI)), clampf((2.1 - f) / .7, 0, 1))

func redraw_all() -> void:
	if N != Sim.N or not earth: _stack()
	if sim.goals_dirty: sim._find_goals() # which streets are open where, parked cars need it
	homes.clear(); sim.changed.clear(); stale.clear(); stale_ground.clear(); _dark_part = 0; hung.resize(N * N); empty_lot.resize(N * N); sim.find_exits(); earth.show_city(sim); light.ground(); light.all(); _find_decks(); _paint(); top.queue_redraw()
	_mass = 2; _hole_view = Rect2()
	for l in fixed + laid_all + decks: l.queue_redraw()
	for i in N * N: hung[i] = _piece_of(i); empty_lot[i] = 1 if sim.zone[i] and sim.anchor[i] < 0 else 0

func _redraw_changed() -> void:
	if sim.terrain_dirty:
		earth.show_city(sim); light.ground(); light.all(); _find_decks()
		if sim.high.has(1):
			for l in fixed + laid_all + decks: l.queue_redraw()
	if stale or stale_ground: _redraw_stale()
	if sim.changed.is_empty(): return
	var ks := {}; var parts := {}; dark_old = true; sim.find_exits()
	for i in sim.changed.keys(): # the shape of a bridge depends on its length
		if sim.changed[i] and sim.wet[i]:
			for d in 4:
				var j := Sim.step(i, d)
				while j >= 0 and sim.wet[j] and sim.tile[j] and not sim.changed.has(j): sim.changed[j] = true; j = Sim.step(j, d)
	for i in sim.changed:
		homes.erase(i); light.touch(i)
		var part: int = i / N / CHUNK * (N / CHUNK) + i % N / CHUNK; var bare := 1 if sim.zone[i] and sim.anchor[i] < 0 else 0; var was := hung[i]; hung[i] = _piece_of(i)
		if not sim.changed[i]: # one house: only the pieces it left and came to
			if empty_lot[i] != bare: stale_ground[part] = true
			empty_lot[i] = bare
			for q in [was, hung[i]]: if pieces[q]: stale.get_or_add(q, false)
			_kerbs(i); continue
		parts[part] = true; empty_lot[i] = bare
		var a: int = i / N; var last := mini(N - 1, a + 2) * PARTS / N
		for d in range(-3, 7):
			var k: int = a + i % N + d
			if k < 0 or k > 2 * N - 2: continue
			ks[k] = true
			for e in range(maxi(0, a - 6) * PARTS / N, last + 1):
				if pieces[k * PARTS + e]: stale[k * PARTS + e] = true
	for k in ks:
		decks[k].queue_redraw()
	for c in parts: grounds[c].queue_redraw(); stale_ground.erase(c)
	sim.changed.clear(); _redraw_stale()
	if parts: top.queue_redraw()
	else: _top_old = true

## Some pieces per frame, those on the screen first, so nothing stutters while the city grows.
func _piece_of(i: int) -> int: # where _draw_fixed puts what stands on this cell
	var o := sim.anchor[i] if sim.anchor[i] >= 0 else i; return (o / N + o % N + (sim.side(o) - 1 if sim.anchor[i] >= 0 else 0)) * PARTS + o / N * PARTS / N
func _redraw_stale() -> void:
	for c in stale_ground.keys().slice(0, 4): grounds[c].queue_redraw(); stale_ground.erase(c)
	var left := 12; var r := seen().grow(300); var later := []
	for q in stale.keys():
		var k: int = q / PARTS; var w := _span(k, q % PARTS)
		if Rect2((2 * w.x - k) * TW, (k - 14) * TH, (w.y - w.x) * 2 * TW, 28 * TH).intersects(r):
			_again(q); left -= 1
			if not left: return
		else: later.append(q)
	for q in later.slice(0, left / 2): _again(q)
func _again(q: int) -> void:
	pieces[q].queue_redraw()
	if stale[q] and laid[q]: laid[q].queue_redraw(); stale_laid.erase(q)
	stale.erase(q)
func _kerbs(i: int) -> void: # the streets around a house, where its cars are parked
	var o := sim.anchor[i] if sim.anchor[i] >= 0 else i; var s := sim.side(o); var a := o / N; var b := o % N
	for n in s:
		for j in [Sim.at(a - 1, b + n), Sim.at(a + s, b + n), Sim.at(a + n, b - 1), Sim.at(a + n, b + s)]:
			if j >= 0 and sim.tile[j] == Sim.ROAD: stale_laid[(j / N + j % N) * PARTS + j / N * PARTS / N] = true
func _redraw_kerbs() -> void:
	var left := 2; var r := seen().grow(100); var tries := 0
	for q in stale_laid.keys():
		var k: int = q / PARTS; var w := _span(k, q % PARTS); tries += 1
		if tries > 200: return
		stale_laid.erase(q)
		if not laid[q]: continue
		if Rect2((2 * w.x - k) * TW, (k - 14) * TH, (w.y - w.x) * 2 * TW, 28 * TH).intersects(r):
			laid[q].queue_redraw(); left -= 1
			if not left: return
		elif tries % 40 == 0: laid[q].queue_redraw() # out of sight, one now and then
		else: stale_laid[q] = true

func set_view(v: String) -> void:
	view = v
	for l in fixed + laid_all: l.modulate.a = .3 if v else 1.0
	for l in live + decks: l.modulate.a = .3 if v else 1.0
	_paint(); top.queue_redraw()

# --- cars ---------------------------------------------------------------

const DIR := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, 1)]
func _road(c: Vector2i) -> bool: var i := Sim.at(c.x, c.y); return i >= 0 and Sim.is_road(sim.tile[i])

func _way(c: Vector2i, d: int) -> bool: var i := Sim.at(c.x, c.y); return i >= 0 and sim.linked(i, d)
func _up(c: Vector2i, d: int) -> bool: var i := Sim.at(c.x, c.y); return i >= 0 and sim.tile[i] == Sim.RAMP + d
func _deck(c: Vector2i) -> bool: return c.x >= 0 and c.y >= 0 and c.x < Sim.M and c.y < Sim.M and sim.high[c.x * Sim.M + c.y] > 0
func _spawn_racers() -> void:
	var busy := PackedInt32Array()
	for k in Sim.M * Sim.M:
		if sim.high[k] and sim.way_traffic[k] > 1: busy.append(k)
	var want := mini(220, busy.size() * 3 / 2)
	for n in want - racers.size(): var k := busy[randi() % busy.size()]; var d := _next_way(Vector2i(k / Sim.M, k % Sim.M), randi() % 4); racers.append({"c": Vector2i(k / Sim.M, k % Sim.M), "d": d, "e": d, "f": randf(), "n": ["c%d" % (randi() % 18), "c%d" % (randi() % 18), "c%d" % (randi() % 18), "lk%d" % (randi() % 3), "mo%d" % (randi() % 2)].pick_random(), "o": .3 if randf() < .45 else .68, "v": randf_range(.9, 1.4)})
	if racers.size() > want: racers.resize(want)
func _next_way(c: Vector2i, d: int) -> int: # where to leave block c when coming in direction d, -1 for a dead end
	var ways := []
	for k in 4:
		if k != (d ^ 1) and (_deck(c + DIR[k]) or not Rect2i(0, 0, Sim.M, Sim.M).has_point(c + DIR[k])): ways.append(k)
	return -1 if ways.is_empty() else d if d in ways and randf() < .7 else ways.pick_random()
func _race(dt: float, r: Rect2, small: bool) -> void:
	for q in racers:
		q.f += dt * q.v
		if q.f >= 1:
			q.f -= 1; q.c += DIR[q.e]; q.d = q.e; q.e = _next_way(q.c, q.d)
		if q.e < 0 or q.d < 0 or not _deck(q.c): q.dead = true; continue
		if small: continue
		var d: Vector2i = DIR[q.d]; var e: Vector2i = DIR[q.e]; var c := Vector2(q.c * 2 + Vector2i.ONE); var nd: Vector2 = Vector2(-d.y, d.x) * q.o; var ne: Vector2 = Vector2(-e.y, e.x) * q.o
		var from: Vector2 = c - Vector2(d) + nd; var to: Vector2 = c + Vector2(e) + ne; var at_: Vector2 = from.lerp(to, q.f) if d == e else from.lerp(c + nd + ne, q.f).lerp((c + nd + ne).lerp(to, q.f), q.f)
		var i := Sim.at(int(at_.x), int(at_.y)); var g := Vector2(d) if d == e else ((c + nd + ne) - from).lerp(to - (c + nd + ne), q.f)
		if i < 0: continue
		var p := deck_pos(at_.x, at_.y)
		if r.has_point(p): racer_used.get_or_add(int(at_.x) + int(at_.y), []).append(["%s_%d" % [q.n, posmod(roundi(g.angle() / TAU * 16), 16)], p])
	racers = racers.filter(func(q): return not q.has("dead"))

func _spawn() -> void:
	_spawn_racers()

var was_burning := {}
var _puffed := false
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
			var v := Vector2((e[0] - e[1]) * TW, (e[0] + e[1]) * TH - way_height(e[0], e[1]) * LV)
			if r.has_point(v): live_used.get_or_add(int(e[0]) + int(e[1]), []).append(["z%d_%d" % [0 if n == 0 else 1, e[2]], v])
			n += 1; next += .8
			if n == 4: q.log.resize(j + 1); break
	trains = trains.filter(func(q): return not q.has("dead"))

func _ring_pos(a: float, b: float, i: int) -> Vector2: # bends the square path into a circle
	var t := sim.tile[i] - Sim.ROUND; var c := Vector2(i / N - t / 3 + 1.5, i % N - t % 3 + 1.5); var v := Vector2(a, b) - c; var far := maxf(absf(v.x), absf(v.y))
	return c + v.normalized() * lerpf(far, .98, clampf((1.5 - far) * 2, 0, 1))

func _drive(dt: float) -> void:
	var old := live_used.keys(); live_used = {}; var r := seen().grow(60); var small := cam.zoom.x < .2
	street.step(dt, r, small)
	var before := racer_used.keys(); racer_used = {}; _race(dt, r, small)
	for k in before: decks[k].queue_redraw()
	for k in racer_used: decks[k].queue_redraw()
	_run_trains(dt, r, small); more.step(dt, r, small); burning = {}
	for i in sim.fires: burning.get_or_add(i / N + i % N + (sim.side(i) - 1 if sim.anchor[i] == i else 0), []).append(i)
	for k in old: live[k].queue_redraw()
	for k in live_used: live[k].queue_redraw()
	for k in burning: live[k].queue_redraw()
	for k in was_burning: live[k].queue_redraw()
	was_burning = burning
	if sim.storm or had_storm: top.queue_redraw()
	had_storm = not sim.storm.is_empty()
	var puffs := lens() >= .22 and not view; var wide := r.grow(120)
	if puffs or _puffed:
		for k in smoke.size():
			for e in smoke[k]:
				if not puffs or wide.has_point(e[0]): live[k].queue_redraw(); break
	_puffed = puffs

# --- loop and input -----------------------------------------------------

func _process(dt: float) -> void:
	if direct and get_window().has_focus():
		_let_through()
		var w := get_window(); _ask_mouse(DisplayServer.mouse_get_button_state() & MOUSE_BUTTON_MASK_LEFT != 0, Vector2(DisplayServer.mouse_get_position() - DisplayServer.window_get_position()) / w.content_scale_factor)
	if speed: time += dt; clock += dt; if Life.press(sim, minf(dt, .5)): ui.printed()
	if _mass: _mass -= 1
	elif _holes: _fill_holes()
	if _fit_wait > 0:
		_fit_wait -= dt
		if _fit_wait <= 0: fit()
	var budget := 4
	var began := Time.get_ticks_usec()
	while speed and clock >= DAY[speed] and budget and (budget == 4 or Time.get_ticks_usec() - began < 4000):
		var over := sim.tick_some() # a day of the biggest map takes several frames
		while not over and Time.get_ticks_usec() - began < (9000 if speed == 3 else 4000): over = sim.tick_some()
		if not over: break
		clock -= DAY[speed]; budget -= 1
		var d := sim.day % 25 # power is known on day 2, the maps on 5, water on 6
		if view and d in [2, 5, 6] or view == "noise" and d == 23: _paint(); top.queue_redraw()
		elif d == 2 or d == 6: dark_old = true
		if sim.day % 25 == 20: _spawn(); _spawn_trains()
		if autosave and sim.month() / 12 > saved_year: saved_year = sim.month() / 12; store(true)
		if sim.day % 600 == 26 and (sim.residents() > 0): more.shoot()
	more._photo -= dt
	if more._photo <= 0 or ui.open == "paper": more.photo()
	clock = minf(clock, DAY[speed] + .1) # a slow moment is not made up for
	earth.look.set_shader_parameter("clock", time)
	if street.follow and street.follow.at.is_finite() and not panning: cam.position = cam.position.lerp(street.follow.at, 1 - exp(-dt * 5)); top.queue_redraw()
	_redraw_changed(); _top_wait -= dt
	if stale_laid: _redraw_kerbs()
	if _top_old and _top_wait <= 0: _top_old = false; _top_wait = .25; top.queue_redraw()
	light.frame(dt); _drive(dt if speed else 0.0); air.frame(dt if speed else 0.0)
	var m := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	var pull := 0.0
	if not Input.is_key_pressed(KEY_META) and not Input.is_key_pressed(KEY_CTRL):
		m += Vector2(_held(KEY_D) - _held(KEY_A), _held(KEY_S) - _held(KEY_W)); pull = _held(KEY_E) - _held(KEY_Q)
	if (m or pull) and not ui.typing() and not ui.founding:
		move(m.limit_length(1) * dt * 900 / cam.zoom.x)
		if pull: zoom(pow(3.0, pull * dt), get_viewport_rect().size / 2)
		if plan: _replan(get_viewport().get_mouse_position())
	more.frame(dt)
	if _dark_part: _find_dark()
	elif dark_old: # the signs may come a moment later than the houses
		_dark_wait += dt
		if stale.is_empty() or _dark_wait > .3: _find_dark()
	if waves:
		for w in waves: w.t += dt
		waves = waves.filter(func(w): return w.t < 3); fx.queue_redraw()
func _held(k: Key) -> float: return 1.0 if Input.is_physical_key_pressed(k) else 0.0

func move(d: Vector2) -> void: cam.position = (cam.position + d).clamp(Vector2(-61 * N, -800), Vector2(61 * N, 62.5 * N)); top.queue_redraw()
func zoom(f: float, at_: Vector2) -> void:
	var before := cam.position + (at_ - get_viewport_rect().size / 2) / cam.zoom; cam.zoom = Vector2.ONE * clampf(cam.zoom.x * f, 12.8 / N / ui_scale, 1.6 / ui_scale)
	cam.position = before - (at_ - get_viewport_rect().size / 2) / cam.zoom; move(Vector2.ZERO)

func set_tool(t: String, o := {}) -> void:
	if t != "look" and picked >= 0: select(-1)
	if t == "lines" and tool != "lines" or t != "lines" and tool == "lines" or t == "lines" and o != opt: more.stops = []; more.ends = -1
	tool = t; opt = o; plan = {}; drag_from = -1; if ui: ui.auto_view(t, o)
	_paint(); top.queue_redraw()

func _world(p: Vector2) -> Vector2: return cam.position + (p - get_viewport_rect().size / 2) / cam.zoom

## Window helpers like Magnet stop every click until the game has told them which window lies there. That takes some
## 35 questions, and Godot answers one per frame: half a second. So as soon as the hardware reports a click that has not
## come through yet, all questions are answered at once.
var _counter := ClassDB.class_exists("Klickzaehler") ## native, only on the Mac
var _hard := -1 ## presses and releases the hardware has seen
var _soft := -1 ## and those that macOS has let through
var _owed := 0
var _owed_at := 0
var _moved_at := 0
func _count_clicks() -> void:
	var c: Vector4i = ClassDB.class_call_static("Klickzaehler", "read"); var hard := c.x + c.y; var soft := c.z + c.w
	if _hard >= 0:
		if hard != _hard: _owed += hard - _hard; _owed_at = Time.get_ticks_msec()
		_owed = maxi(0, _owed - (soft - _soft))
	_hard = hard; _soft = soft
func _let_through() -> void:
	if not _counter: return
	_count_clicks(); if _owed and Time.get_ticks_msec() - _owed_at > 1000: _owed = 0 # somebody else has taken that click
	var began := Time.get_ticks_usec(); var most := 14000 if _owed else 1500 if Time.get_ticks_msec() - _moved_at < 100 else 0
	while Time.get_ticks_usec() - began < most:
		DisplayServer.process_events(); OS.delay_usec(120)
		if most > 2000: _count_clicks(); if not _owed: DisplayServer.process_events(); break

## macOS holds back mouse events for about half a second after a press. So the running game asks the system itself, every frame.
var direct := OS.get_cmdline_user_args().is_empty() ## tests send their own events
var _was_down := false
var _held_left := false ## what the map knows about the left button
var _early := [0, 0] ## releases and presses that were seen before their event came
var _early_at := 0
var _spot := Vector2.INF
var _open_map := false ## nothing lay over the map in the last frame
func _ask_mouse(down: bool, p: Vector2) -> void:
	var rose := down and not _was_down; var fell := _was_down and not down; _was_down = down
	if Time.get_ticks_msec() - _early_at > 1500: _early = [0, 0]
	var now := get_viewport().gui_get_hovered_control() == null and get_viewport_rect().has_point(p) and get_viewport().get_embedded_subwindows().is_empty() and DisplayServer.get_window_list().size() < 2
	var free := now and _open_map; _open_map = now # an open menu may vanish with this very click
	if rose and not _held_left and free: _tell_button(true, p)
	if p != _spot and (_held_left or panning or now):
		var e := InputEventMouseMotion.new(); e.position = p; e.relative = p - _spot if _spot.is_finite() else Vector2.ZERO; e.shift_pressed = Input.is_key_pressed(KEY_SHIFT); _handle(e)
	if p != _spot: _moved_at = Time.get_ticks_msec()
	_spot = p
	if fell and _held_left: _tell_button(false, p)
func _tell_button(down: bool, p: Vector2) -> void:
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = p; e.shift_pressed = Input.is_key_pressed(KEY_SHIFT)
	_held_left = down; _early[int(down)] += 1; _early_at = Time.get_ticks_msec(); _handle(e)

func _unhandled_input(e: InputEvent) -> void:
	if direct and e is InputEventMouseMotion and _spot.is_finite(): return
	if direct and e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if _early[int(e.pressed)]: _early[int(e.pressed)] -= 1; return
		if e.pressed == _held_left: return
		_held_left = e.pressed
	_handle(e)
func _handle(e: InputEvent) -> void:
	if ui.founding: # menu or question: the city waits
		if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE: ui.close_founding()
		return
	if ui.photo and (e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE or e is InputEventMouseButton and not e.pressed and e.button_index < 3 and not _moved): panning = false; ui.show_all(true); return
	if e is InputEventWithModifiers:
		var now: bool = e.pressed if e is InputEventKey and e.keycode == KEY_SHIFT else e.shift_pressed
		if now != shift and not e is InputEventGesture:
			shift = now
			if tool != "look" and hover >= 0: _replan(e.position if e is InputEventMouse else get_viewport().get_mouse_position())
	if tool == "lines" and _line_input(e): return
	if e is InputEventPanGesture: move(e.delta * 14 / cam.zoom.x)
	elif e is InputEventMagnifyGesture: zoom(e.factor, e.position)
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: zoom(1.1, e.position)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom(1 / 1.1, e.position)
		elif e.button_index == MOUSE_BUTTON_LEFT and tool != "look":
			if e.pressed: drag_from = _aim(e.position); _press = _floor(_world(e.position)); _replan(e.position)
			elif drag_from >= 0: _replan(e.position); _build()
		elif e.pressed:
			panning = true
			if drag_from >= 0: drag_from = -1; plan = {}; _dropped = true; fx.queue_redraw(); ui.show_cost(e.position, plan); top.queue_redraw()
		else:
			panning = false
			if e.button_index == MOUSE_BUTTON_LEFT and not _moved:
				var q = street.hit(_world(e.position)) if lens() > .4 and not view else null
				if q: select(-1); street.take(q); return
				if street.follow: ui.go_along(null)
				var i := pick_top(_world(e.position)); var same := i >= 0 and picked == (sim.anchor[i] if sim.anchor[i] >= 0 else i); select(-1 if same else i) # a second click lets go
			elif e.button_index == MOUSE_BUTTON_RIGHT and not _moved and not _dropped: ui.let_go()
			_dropped = false
		if e.pressed: _moved = false
	elif e is InputEventMouseMotion:
		if panning: move(-e.relative / cam.zoom.x); if street.follow and _moved: ui.go_along(null)
		if panning: _moved = _moved or e.relative.length() > 1.5
		elif tool != "look": _replan(e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.is_command_or_control_pressed():
			if e.keycode == KEY_Z: sound.play("zurueck" if (sim.redo if e.shift_pressed else sim.undo).call() else "fehler")
			elif e.keycode == KEY_S: ui.save_city()
		elif e.keycode == KEY_ESCAPE: ui.escape()
		elif e.keycode == KEY_M: sound.set_volume("music", 0.0 if sound.volume.music > 0 else .6)
		elif e.keycode == KEY_P: ui.pipette(pick_top(_world(get_viewport().get_mouse_position())))
		elif e.keycode == KEY_SPACE: ui.set_speed(0 if speed else 1)
		elif e.keycode == KEY_L: ui.show_map(not ui.map_box.visible)
		elif e.keycode == KEY_TAB: ui.next_choice(-1 if e.shift_pressed else 1)
		elif e.keycode == KEY_F1: ui.toggle("keys")
		elif e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_9 or e.keycode >= KEY_1 and e.keycode <= KEY_9:
			var n: int = (e.physical_keycode if e.physical_keycode else e.keycode) - KEY_1
			if e.shift_pressed: ui.show_view(ui.VIEWS[n][0])
			elif n < 3: ui.set_speed(n + 1)
		else: ui.tool_key(OS.get_keycode_string(e.keycode))
var _moved := false
func _line_input(e: InputEvent) -> bool: # every click is a stop
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: more.aim(pick(_world(e.position))); more.click(); ui.note(e.position, more.tell())
		return true
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT and not e.pressed and not _moved and more.back(): panning = false; return true
	if e is InputEventMouseMotion and not panning:
		var old: int = more.ends; more.aim(pick(_world(e.position))); if old != more.ends: top.queue_redraw()
		ui.note(e.position, more.tell()); return true
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ENTER, KEY_KP_ENTER]: more.finish(); return true
		if e.keycode in [KEY_BACKSPACE, KEY_ESCAPE] and more.back(): return true
	return false

var _mark := []
var _press := Vector2.ZERO ## where the button went down
var _tip := Vector2.ZERO ## exact place of the pointer on the map while dragging, in cells
func _floor(p: Vector2) -> Vector2:
	var i := pick(p); var h := 4.0 if i < 0 else float(sim.land[i])
	for n in 3: # slopes settle after a few steps
		var u := (p.y + h * LV) / TH; var v := p.x / TW; var q := Vector2(u + v, u - v) / 2
		if n == 2 or i < 0: return q.clamp(Vector2.ZERO, Vector2(N, N))
		h = height(clampf(q.x, 0, N - .01), clampf(q.y, 0, N - .01))
	return Vector2.ZERO
func _band(l: Layer, from: Vector2, to: Vector2) -> void: # a rectangle lying on the ground
	var q := PackedVector2Array(); var c := [from, Vector2(to.x, from.y), to, Vector2(from.x, to.y)]
	for n in 4:
		var a: Vector2 = c[n]; var b: Vector2 = c[(n + 1) % 4]; var steps := clampi(ceili(a.distance_to(b)), 1, 40)
		for s in steps: var e := a.lerp(b, s / float(steps)); q.append(Vector2((e.x - e.y) * TW, (e.x + e.y) * TH - height(clampf(e.x, 0, N - .01), clampf(e.y, 0, N - .01)) * LV))
	if from.x < to.x - .02 and from.y < to.y - .02: l.draw_colored_polygon(q, Color(1, 1, 1, .22))
	q.append(q[0]); l.draw_polyline(q, Color(1, 1, 1, .85), 2.5 / maxf(cam.zoom.x, .4), true)
func _draw_drag(l: Layer) -> void:
	if drag_from < 0 or tool in ["move", "pick", "round", "ramp", "grid", "highway", "lines"] or Sim.THINGS.has(tool) and tool != "park" or shift and tool in Sim.FILLS: return
	var o := Vector2(drag_from / N, drag_from % N); var one := Vector2.ONE
	if tool not in WAYS + ["tunnel", "oneway", "buslane"]: _band(l, o.min(_tip), (o + one).max(_tip)); return
	# the street follows the pointer from the first pixel, also on top of a street that is there already
	var h := Vector2(hover / N, hover % N) if hover >= 0 else o; var d := _tip - _press; var e := h - o if h != o else d; var x := Vector2(1, 0) if absf(e.x) >= absf(e.y) else Vector2(0, 1); var y := one - x
	var back := o if d.dot(x) >= 0 else o + one; var tip := o * y + _tip * x; var from := o * y + back * x
	_band(l, tip.min(from), tip.max(from) + y); var c := diamond(drag_from); l.draw_colored_polygon(c, Color(1, 1, 1, .3))
	var bend := h * x + o * y # the second leg
	if absf((h - o).dot(y)) >= 1: _band(l, bend.min(h), bend.max(h) + one)
func _aim(p: Vector2) -> int: return pick_top(_world(p)) if tool in ["doze", "pick"] else pick(_world(p))
func _replan(p: Vector2) -> void:
	var now := _aim(p); var mark := [now, drag_from, sim.day, sim.history.size(), shift, tool, opt]
	if drag_from >= 0: _tip = _floor(_world(p)); fx.queue_redraw()
	if plan and mark == _mark: ui.show_cost(p, plan); return
	_mark = mark; hover = now; var from := drag_from if drag_from >= 0 else hover; var o := opt
	if shift and tool in WAYS and last >= 0 and last < N * N and (sim.exit_at(last) or sim.tile[last] == Sim.LINE): from = last
	if shift and tool in Sim.FILLS and not opt.has("row"): o = opt.duplicate(); o.fill = true
	plan = sim.plan(tool, from, hover, o) if hover >= 0 and tool not in ["pick", "lines"] else {}
	var k: String = plan.get("thing", tool); var at_: int = plan.get("origin", plan.cells[0] if tool == "park" and plan and plan.cells.size() == 1 else -1)
	if at_ >= 0 and not plan.msg and Sim.MOOD.has(k) and not plan.has("hint"): plan.mood = sim.opinions(k, at_, plan.get("old", -1)).filter(func(q): return not plan.get("raze", {}).has(q[0])); plan.mood_of = k; plan.mood_at = at_
	ui.show_cost(p, plan); top.queue_redraw()

func _build() -> void:
	drag_from = -1; fx.queue_redraw()
	if tool == "pick": plan = {}; ui.pipette(hover); return
	if plan:
		if plan.has("hint"): ui.toast(plan.hint)
		if tool in WAYS and (not plan.msg or plan.msg == "Liegt schon"): last = hover
		if sim.apply(plan):
			sound.built(plan.tool); more.built(plan); sim.find_exits()
			if plan.has("mood"): _wave(plan.mood_of, plan.mood_at, plan.mood)
			var gate := sim.new_exit(plan)
			if gate >= 0: ui.offer(sim.door_of[gate])
		elif plan.msg and not (tool in WAYS and plan.msg == "Liegt schon"): ui.toast(plan.msg); sound.play("fehler")
	plan = {}; _redraw_changed()
	if view == "cover": _paint(); ui.tell_cover()

func select(i: int) -> void:
	picked = sim.anchor[i] if i >= 0 and sim.anchor[i] >= 0 else i; ui.show_info(picked); top.queue_redraw()

func jump(i: int) -> void: cam.position = pos_i(i); cam.zoom = Vector2.ONE * maxf(cam.zoom.x, .8 / ui_scale); select(i)
