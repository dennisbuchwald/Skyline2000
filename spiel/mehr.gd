class_name More extends RefCounted
## Everything on the map that moves or shows off: bridges, tunnels, real trips, lines, parties, growing houses, dust and the picture album.

const RED := Color("b5392a")
const DEEP := Color("7f2219")
const TOP := 139.0 ## height of a pylon in pixels
var m ## main.gd
func _init(main_) -> void: m = main_
func forget() -> void: trips.clear(); growing.clear(); by_k.clear(); bits.clear(); flashes.clear(); stops = []; ends = -1; m.sim.fresh.clear(); _late.clear(); rides.clear(); tracks = {}; _seen_net = null; _party = {}

# --- bridges --------------------------------------------------------------

func _way_axis(i: int) -> int: # 0 along a, 1 along b, for a street or rail over water
	if i < 0 or not m.sim.wet[i]: return -1
	var t: int = m.sim.tile[i]
	return m._way_name(i, t).right(1).to_int() if t and (Sim.is_road(t) or Sim.is_rail(t)) and not m.sim.over(i) else -1
func span(i: int) -> Array: # [axis, cells before this one, cells in all]
	var x := _way_axis(i)
	if x < 0: return []
	var before := 0; var after := 0; var j := Sim.step(i, 1 if x == 0 else 2)
	while _way_axis(j) == x: before += 1; j = Sim.step(j, 1 if x == 0 else 2)
	j = Sim.step(i, 0 if x == 0 else 3)
	while _way_axis(j) == x: after += 1; j = Sim.step(j, 0 if x == 0 else 3)
	return [x, before, before + after + 1]
static func pylons(n: int) -> PackedInt32Array:
	var first := clampi(roundi(n * .2), 1, 4); var last := n - 1 - first; var parts := maxi(1, roundi((last - first) / 11.0)); var out := PackedInt32Array()
	for k in parts + 1: out.append(roundi(lerpf(first, last, k / float(parts))))
	return out
static func cable(n: int, t: float) -> float: # height over the deck, t in cells from the shore
	if n < 8: return minf(19.0 * n, 104) * 4 * t / n * (1 - t / n)
	var p := pylons(n); var from := 0.0; var h0 := 6.0
	for k in p:
		var x := k + .5
		if t <= x:
			if from == 0: return lerpf(h0, TOP, pow(t / x, 1.25))
			var u := (t - from) / (x - from) * 2 - 1; return lerpf(22.0, TOP, u * u)
		from = x
	var u := (n - t) / (n - from); return lerpf(h0, TOP, pow(u, 1.25))
func bridge(l: Node2D, i: int, front: bool) -> void:
	var q := span(i)
	if q.is_empty() or q[2] < 4: return
	var n: int = q[2]; var x: int = q[0]; var side := .97 if front else .03; var g: float = m.sim.land[i] * 48.0; var a := i / Sim.N; var b := i % Sim.N
	var at_ := func(t: float, w: float, h: float) -> Vector2: var u := a + t if x == 0 else a + w; var v := b + w if x == 0 else b + t; return Vector2((u - v) * 64, (u + v) * 32 - g - h)
	var rope := PackedVector2Array()
	for k in 7: rope.append(at_.call(k / 6.0, side, cable(n, q[1] + k / 6.0) + 3))
	for t in [.17, .5, .83]: var h := cable(n, q[1] + t); if h > 12: l.draw_line(at_.call(t, side, 3), at_.call(t, side, h), Color(RED, .8), 1.6, true)
	if n < 8:
		l.draw_polyline(rope, DEEP, 9, true); var shine := rope.duplicate(); for k in 7: shine[k].y -= 2
		l.draw_polyline(shine, RED.lightened(.08), 4.5, true)
		if front and cable(n, q[1] + .5) > 46: var h := cable(n, q[1] + .5); l.draw_line(at_.call(.5, .03, h), at_.call(.5, .97, h), DEEP, 5, true); l.draw_line(at_.call(.5, .03, h + 2), at_.call(.5, .97, h + 2), RED, 2.5, true)
	else: l.draw_polyline(rope, DEEP, 4.2, true); l.draw_polyline(rope, RED.lightened(.15), 2, true)
	l.draw_line(at_.call(0, side, 5), at_.call(1, side, 5), RED, 2.5, true)
	if n >= 8 and q[1] in pylons(n): m.sprite(l, "py%d%s" % [x, "f" if front else "b"], m.pos_i(i))

const RUN := .95
func mound(l: Node2D, i: int, d: int) -> void: # grass over the back of a portal that looks away
	if d == 1 or d == 2: return
	var a := i / Sim.N; var b := i % Sim.N; var g: float = m.sim.land[i] * 48.0; var at_ := func(t: float, w: float, h: float) -> Vector2: var u := a + t if d == 0 else a + w; var v := b + w if d == 0 else b + t; return Vector2((u - v) * 64, (u + v) * 32 - g - h)
	var top_ := PackedVector2Array(); var edge := PackedVector2Array(); var steps := 6
	for k in steps + 1: var f := k / float(steps); edge.append(at_.call(1 + f * RUN, 1.03, 43 * (1 - f * f)))
	for k in steps + 1: var f := 1 - k / float(steps); top_.append(at_.call(1 + f * RUN, -.03, 43 * (1 - f * f)))
	var c: Color = m.lawn.lightened(.06) if d == 3 else m.lawn; var side_ := m.lawn.darkened(.3 if d == 3 else .2) as Color
	for k in steps: # soft at the foot, so that it melts into the meadow
		var f := k / float(steps); var g2 := (k + 1) / float(steps); var fade := func(x: float, q: Color) -> Color: q.a = 1 - smoothstep(.45, 1, x); return q
		l.draw_polygon(PackedVector2Array([edge[k], edge[k + 1], top_[steps - k - 1], top_[steps - k]]), PackedColorArray([fade.call(f, c), fade.call(g2, c), fade.call(g2, c.lightened(.05)), fade.call(f, c.lightened(.05))]))
		l.draw_polygon(PackedVector2Array([edge[k], edge[k + 1], at_.call(1 + g2 * RUN, 1.03, -.5), at_.call(1 + f * RUN, 1.03, 0)]), PackedColorArray([fade.call(f, side_), fade.call(g2, side_), fade.call(g2, side_), fade.call(f, side_)]))

# --- one way arrows, bus lanes and tram tracks -----------------------------------

func lane(l: Node2D, i: int) -> void:
	var a := i / Sim.N; var b := i % Sim.N; var c := Vector2(a + .5, b + .5); var g := func(p: Vector2) -> Vector2: return ground(p.x, p.y)
	if m.sim.lane[i] == 8:
		for d in 4:
			if not m.sim.linked(i, d): continue
			var e := Vector2(Sim.STEP[d]); var s := Vector2(-e.y, e.x) * .27; var w := Vector2(-e.y, e.x) * .055
			l.draw_colored_polygon(PackedVector2Array([g.call(c + s - w), g.call(c + s + w), g.call(c + e * .5 + s + w), g.call(c + e * .5 + s - w)]), Color("c2473a", .85))
			l.draw_colored_polygon(PackedVector2Array([g.call(c - s - w), g.call(c - s + w), g.call(c + e * .5 - s + w), g.call(c + e * .5 - s - w)]), Color("c2473a", .85))
	elif m.sim.lane[i]:
		var e := Vector2(Sim.STEP[m.sim.lane[i] - 1]); var s := Vector2(-e.y, e.x)
		l.draw_colored_polygon(PackedVector2Array([g.call(c - e * .26 - s * .035), g.call(c - e * .26 + s * .035), g.call(c + e * .04 + s * .035), g.call(c + e * .04 - s * .035)]), Color(1, 1, 1, .92))
		l.draw_colored_polygon(PackedVector2Array([g.call(c + e * .02 - s * .12), g.call(c + e * .3), g.call(c + e * .02 + s * .12)]), Color(1, 1, 1, .92))
var tracks := {} ## cell -> bits of directions with tram rails
func track(l: Node2D, i: int) -> void:
	var c := Vector2(i / Sim.N + .5, i % Sim.N + .5)
	for d in 4:
		if tracks[i] >> d & 1:
			var e := Vector2(Sim.STEP[d]); var s := Vector2(-e.y, e.x)
			for w in [-.2, -.13, .13, .2]: var p: Vector2 = c + s * w; var q := p + e * .5; l.draw_line(ground(p.x, p.y), ground(q.x, q.y), Color("3b4148"), 1.8, true)
func ground(a: float, b: float) -> Vector2: return Vector2((a - b) * 64, (a + b) * 32 - m.way_height(clampf(a, 0, Sim.N - .01), clampf(b, 0, Sim.N - .01)) * 48)

# --- trips: cars, lorries, bikes and coaches from door to door ------------------------

var trips := [] ## {p, j, f, v, k, n}
func spawn() -> void:
	var list: Array = m.sim.flow.routes; var want := mini(280, list.size() * 3)
	while trips.size() < want: trips.append(_trip(list.pick_random(), true))
	if trips.size() > want: trips.resize(want)
func _trip(q: Dictionary, middle := false) -> Dictionary: return {"p": q.p, "k": q.k, "n": randi() % (5 if q.k == "car" else 3), "j": randi() % maxi(1, q.p.size() - 1) if middle else 0, "f": 0.0, "v": randf_range(.85, 1.25) * (.5 if q.k == "bike" else 1.0)}
func _run(dt: float, r: Rect2, small: bool) -> void:
	var s: Sim = m.sim; var size := Sim.N * Sim.N
	for q in trips:
		var i: int = q.p[q.j]
		if i < size and not Sim.is_road(s.tile[i]): q.dead = true; continue
		q.f += dt * q.v * (1.3 if i >= size or q.f < 0 else clampf(1.25 - s.traffic[i] / 170.0, .22, 1.1))
		if q.f >= 1:
			q.f -= 1; q.j += 1
			if q.j >= q.p.size() - 1: q.dead = true; continue
			var u: int = q.p[q.j - 1]; var v: int = q.p[q.j]
			if u < size and v < size and Sim.is_tunnel(s.tile[u]) and s.tunnels.get(u) == v: q.f = -.6 * (absi(u / Sim.N - v / Sim.N) + absi(u % Sim.N - v % Sim.N))
			i = v
		if small or i >= size or q.f < 0: continue
		var w := spot(q.p, q.j, q.f, .27 if q.k == "bike" else .17)
		if w and r.has_point(w[0]): m.live_used.get_or_add(w[2], []).append([_name(q.k, w[1], q.n), w[0]])
	trips = trips.filter(func(q): return not q.has("dead"))
	if trips.size() < s.flow.routes.size() * 2 and s.flow.routes: trips.append(_trip(s.flow.routes.pick_random()))
func _name(k: String, d: int, n: int) -> String:
	var a := 0 if d < 2 else 1; var back := "_b" if d in m.BACK else ""
	match k:
		"car": return m._car(d, n)
		"van": return "lk%d_%d%s" % [a, n, back]
		"waste": return "mu%d%s" % [a, back]
		"bike": return "bk%d_%d%s" % [a, n, back]
		"schule": return "sb_%d" % a
		"tram": return "tr%d" % a
	return "bu%d" % a
## Where a wheel is: along path p at cell j, f of the way through it. Gives [place, direction, diagonal].
func spot(p: PackedInt32Array, j: int, f: float, o: float) -> Array:
	var n := Sim.N; var size := n * n; var i := p[j]; var c := Vector2(i / n + .5, i % n + .5); var e := Vector2.ZERO; var d := Vector2.ZERO; var hole := Sim.is_tunnel(m.sim.tile[i])
	if j + 1 < p.size() and p[j + 1] < size: e = Vector2(p[j + 1] / n + .5, p[j + 1] % n + .5) - c
	if j and p[j - 1] < size: d = c - Vector2(p[j - 1] / n + .5, p[j - 1] % n + .5)
	if hole:
		var into := Vector2(Sim.STEP[m.sim.heading(i)])
		if e.length() > 1.1 or e == into: e = into; if f > .35: return []
		elif f < .65: return []
		else: d = e
	if e.length() > 1.1 or not e: e = d if d.length() < 1.1 else Vector2.ZERO
	if d.length() > 1.1 or not d: d = e
	if not e: return []
	var nd := Vector2(-d.y, d.x) * o; var ne := Vector2(-e.y, e.x) * o; var from := c - d / 2 + nd; var to := c + e / 2 + ne
	var at_ := from.lerp(to, f) if d == e else from.lerp(c + nd + ne, f).lerp((c + nd + ne).lerp(to, f), f)
	var way := Sim.STEP.find(Vector2i(d if f < .5 else e)); i = Sim.at(int(at_.x), int(at_.y))
	if i < 0 or way < 0: return []
	if Sim.is_round(m.sim.tile[i]): at_ = m._ring_pos(at_.x, at_.y, i)
	var h: float = m.way_height(at_.x, at_.y)
	if Sim.is_ramp(m.sim.tile[i]): var k: int = m.sim.tile[i] - Sim.RAMP; var u := at_.x - int(at_.x); var v := at_.y - int(at_.y); var q: Array = m.sim.ramp_top(i, k); h = lerpf(h, (q[0] + q[1]) / 2, [u, 1 - u, 1 - v, v][k])
	return [Vector2((at_.x - at_.y) * 64, (at_.x + at_.y) * 32 - h * 48), way, int(at_.x) + int(at_.y)]

# --- transit lines ----------------------------------------------------------

var stops := [] ## of the line that is being drawn
var ends := -1 ## road cell under the pointer
var rides := {} ## number of a line -> places of its vehicles
var _seen_net = null
var _count := -1
func _sync() -> void: # after the streets or lines have changed
	var s: Sim = m.sim
	if s.goals_dirty or s.flow.dirty:
		if not s.lines and not tracks: return
		s.flow.build(s)
	elif is_same(_seen_net, s.flow) and _count == s.flow.builds: return
	_seen_net = s.flow; _count = s.flow.builds; var now := {}
	for l in s.lines:
		if l.kind != "tram": continue
		for k in range(1, l.way.size()):
			var d := Sim.STEP.find(Vector2i(l.way[k] / Sim.N - l.way[k - 1] / Sim.N, l.way[k] % Sim.N - l.way[k - 1] % Sim.N))
			if d >= 0: now[l.way[k - 1]] = now.get(l.way[k - 1], 0) | 1 << d; now[l.way[k]] = now.get(l.way[k], 0) | 1 << (d ^ 1)
	for i in now: if tracks.get(i, 0) != now[i]: s.changed[i] = true
	for i in tracks: if not now.has(i): s.changed[i] = true
	tracks = now
	var alive := {}
	for l in s.lines: alive[l.nr] = true; if l.way: for i in l.stops: s.changed[i] = true
	for k in rides.keys(): if not alive.has(k): rides.erase(k)
	m.top.queue_redraw()
func _ride(dt: float, r: Rect2, small: bool) -> void:
	for l in m.sim.lines:
		if l.get("way", PackedInt32Array()).size() < 2: continue
		var p: PackedInt32Array = l.way; var ring: bool = l.stops[0] == l.stops[-1]
		if not ring: p = p + l.get("back", p).slice(1)
		var n := clampi(p.size() / 16 + 1, 1, 8); var list: Array = rides.get_or_add(l.nr, [])
		while list.size() < n: list.append({"s": p.size() * list.size() / float(n), "wait": 0.0})
		if list.size() > n: list.resize(n)
		for q in list:
			if q.wait > 0: q.wait -= dt
			else:
				var old := int(q.s); q.s = fposmod(q.s + dt * (2.4 if l.kind == "metro" else 1.0 if l.get("free") or l.kind == "tram" else clampf(1.1 - m.sim.traffic[p[mini(old, p.size() - 1)]] / 220.0, .3, 1.0)), p.size() - 1.0)
				if int(q.s) != old and p[int(q.s)] in l.stops: q.wait = .9
			if small or l.kind == "metro": continue
			var w := spot(p, int(q.s), q.s - int(q.s), .17)
			if w and r.has_point(w[0]): m.live_used.get_or_add(w[2], []).append([_name(l.kind, w[1], 0), w[0], Color.WHITE.lerp(Color(l.color), .45)])
func stop_sign(l: Node2D, i: int) -> void: # called for cells that have a stop
	for q in m.sim.lines:
		if i in q.stops: m.sprite(l, Flow.KINDS[q.kind].sign, m.pos_i(i)); return
func has_stop(i: int) -> bool:
	for q in m.sim.lines: if i in q.stops: return true
	return false
func _path(l: Node2D, p: PackedInt32Array, c: Color, o: float, dash: bool) -> void:
	if p.size() < 2: return
	var q := PackedVector2Array(); var z := 1 / maxf(m.cam.zoom.x, .3)
	for i in p: q.append(m.pos_i(i) + Vector2(0, o * z))
	if dash:
		for w in [[Color.WHITE, 8.5], [c, 5.5]]: for k in q.size() - 1: l.draw_dashed_line(q[k], q[k + 1], w[0], w[1] * z, 34 * z, true, true)
	else: l.draw_polyline(q, Color.WHITE, 8.5 * z, true); l.draw_polyline(q, c, 5.5 * z, true)
func _shown(kind: String, at_: Array, way: PackedInt32Array) -> PackedInt32Array: return PackedInt32Array(at_) if kind == "metro" and way else way # the metro runs straight
func draw_lines(l: Node2D) -> void:
	var on: bool = m.view == "lines"; var z := 1 / maxf(m.cam.zoom.x, .3); var n := 0; var f: Font = m.ui.strong
	if on:
		for q in m.sim.lines: _path(l, _shown(q.kind, q.stops, q.get("way", PackedInt32Array())), Color(q.color), (n % 3 - 1) * 4.0, q.kind == "metro"); n += 1
		for q in m.sim.lines:
			for i in q.stops: _dot(l, m.pos_i(i), Color(q.color), z, q.name, f)
	if m.tool == "lines":
		var c := Color(Flow.COLORS[_next() % Flow.COLORS.size()]); var list := stops.duplicate()
		if ends >= 0 and (not stops or stops[-1] != ends): list.append(ends)
		if list.size() > 1:
			var way: PackedInt32Array = m.sim.flow.course(m.sim, m.opt.kind, list)
			if way: _path(l, _shown(m.opt.kind, list, way), c, 0, m.opt.kind == "metro")
			elif stops.size() > 1: _path(l, _shown(m.opt.kind, stops, m.sim.flow.course(m.sim, m.opt.kind, stops)), c, 0, m.opt.kind == "metro")
		for k in list.size(): _dot(l, m.pos_i(list[k]), c, z, str(k + 1), f)
func _dot(l: Node2D, p: Vector2, c: Color, z: float, t: String, f: Font) -> void:
	l.draw_circle(p, 12 * z, c, true, -1, true); l.draw_circle(p, 9 * z, Color.WHITE, true, -1, true); l.draw_set_transform(p, 0, Vector2.ONE * z); l.draw_string(f, Vector2(-9, 4.5), t, HORIZONTAL_ALIGNMENT_CENTER, 18, 12, Color("16222a")); l.draw_set_transform(Vector2.ZERO)
func _next() -> int:
	var n := 1
	while m.sim.lines.any(func(q): return q.nr == n): n += 1
	return n - 1
func aim(i: int) -> void: # the closest street to the pointer, a miss by two cells still counts
	ends = -1; var far := 9.0
	if i >= 0:
		for x in range(-2, 3):
			for y in range(-2, 3):
				var j := Sim.at(i / Sim.N + x, i % Sim.N + y)
				if j >= 0 and Sim.is_road(m.sim.tile[j]) and not Sim.is_gate(m.sim.tile[j]) and not Sim.is_round(m.sim.tile[j]) and Vector2(x, y).length() < far: far = Vector2(x, y).length(); ends = j
func tell() -> String: # the note beside the pointer
	if ends < 0: return "Klicke auf eine Straße" if not stops else "Hier ist keine Straße"
	if not stops: return "Erster Halt"
	if ends == stops[-1]: return "Nochmal klicken: Linie fertig" if stops.size() > 1 else "Jetzt den nächsten Halt"
	var list := stops + [ends]
	if m.sim.flow.course(m.sim, m.opt.kind, list).is_empty(): return "Kein Weg dorthin"
	return "Halt %d, bisher %d $" % [list.size(), m.sim.flow.line_cost(m.sim, m.opt.kind, list)] + ("\nRundlinie schließen" if ends == stops[0] and stops.size() > 2 else "")
func click() -> void:
	if ends < 0: m.ui.toast("Klicke auf eine Straße"); return
	if stops and ends == stops[-1]:
		if stops.size() > 1: finish()
		return
	if stops and m.sim.flow.course(m.sim, m.opt.kind, stops + [ends]).is_empty(): m.ui.toast("Dorthin führt kein Weg"); m.sound.play("fehler"); return
	stops.append(ends); m.sound.play("klack"); splash(ends); m.top.queue_redraw(); m.ui.line_state()
	if stops.size() > 3 and stops[0] == ends or stops.size() >= 8: finish()
func finish() -> void:
	if stops.size() < 2: m.ui.toast("Eine Linie braucht mindestens zwei Halte"); return
	if m.sim.add_line(m.opt.kind, stops):
		m.sound.play("ausbau"); m.ui.toast("%s %s fährt" % [Flow.KINDS[m.opt.kind].name, m.sim.lines[-1].name], true); _sync()
	else: m.ui.toast("Zu teuer" if m.sim.money < m.sim.flow.line_cost(m.sim, m.opt.kind, stops) else "Das geht hier nicht"); m.sound.play("fehler")
	stops = []; m.top.queue_redraw(); m.ui.line_state(true)
func back() -> bool: # takes the last stop away
	if not stops: return false
	stops.pop_back(); m.top.queue_redraw(); m.ui.line_state(); return true

# --- who has a school, a doctor, a park? ------------------------------------------------

## tool -> [what also counts, name, inhabitants per building]
const COVER := {"school": [["school"], "Schule", 8000], "college": [["college"], "Hochschule", 0], "library": [["library"], "Bücherei", 0], "museum": [["museum"], "Museum", 0], "hospital": [["hospital"], "Krankenhaus", 10000], "police": [["police"], "Polizei", 0], "fire": [["fire"], "Feuerwehr", 0],
	"park": [["park", "bigpark", "zoo", "stadium", "lookout", "museum"], "Park oder Freizeit", 0], "bigpark": [["park", "bigpark", "zoo", "stadium", "lookout", "museum"], "Park oder Freizeit", 0], "zoo": [["park", "bigpark", "zoo", "stadium", "lookout", "museum"], "Park oder Freizeit", 0], "stadium": [["park", "bigpark", "zoo", "stadium", "lookout", "museum"], "Park oder Freizeit", 0],
	"bus": [["bus", "metro", "station"], "Bus oder Bahn", 0], "metro": [["bus", "metro", "station"], "Bus oder Bahn", 0], "station": [["bus", "metro", "station"], "Bus oder Bahn", 0]}
var cover := PackedByteArray() ## per cell: 1 red, 2 yellow, 3 green, 4 more when a building stands there
var share := -1 ## per cent of all buildings that are looked after
var full := false ## enough of them, but too many people
func find_cover() -> void:
	var s: Sim = m.sim; var n := Sim.N; cover.resize(n * n); cover.fill(0); share = -1; full = false
	if not COVER.has(m.tool): return
	var q: Array = COVER[m.tool]; var near := PackedByteArray(); near.resize(n * n); var mids := []; var transit: bool = "bus" in q[0]
	for k in q[0]: for o in s.sites(k): mids.append([s._middle(o), Sim.MOOD[k][0]])
	if transit: for l in s.lines: for i in l.stops: mids.append([Vector2(i / n + .5, i % n + .5), Flow.REACH + 2])
	for e in mids:
		var p: Vector2 = e[0]; var r: float = e[1]
		for a in range(maxi(0, int(p.x - r)), mini(n, int(p.x + r) + 1)):
			for b in range(maxi(0, int(p.y - r)), mini(n, int(p.y + r) + 1)): if Vector2(a + .5, b + .5).distance_to(p) <= r: near[a * n + b] = 1
	full = q[2] > 0 and mids.size() > 0 and s.counts.get(m.tool, 0) * q[2] < s.residents(); var all := 0; var good := 0; var homes: bool = m.tool not in ["police", "fire", "bus", "metro", "station"]
	for i in n * n:
		if not s.zone[i] or homes and s.kind(i) != 0: continue
		var o := s.anchor[i]
		if o >= 0 and s.stage[o]:
			var c := s._middle(o); var on := near[int(c.x) * n + int(c.y)]; cover[i] = 4 + (1 if not on else 2 if full else 3)
			if o == i: all += 1; good += on
		else: cover[i] = 1 if not near[i] else 2 if full else 3
	share = roundi(good * 100.0 / all) if all else -1
func cover_text() -> String:
	var q: Array = COVER[m.tool]
	if share < 0: return "Grün: gut versorgt. Rot: %s fehlt." % q[1]
	return "%d %% der Häuser sind versorgt." % share + (" Gelb: zu voll, baue noch eins." if full else " Alles gut!" if share > 94 else " Rot: %s fehlt." % q[1])

# --- feeling: houses grow, dust flies ----------------------------------------------

var growing := {} ## anchor -> seconds
var by_k := {} ## diagonal -> anchors
var bits := [] ## dust, splinters and sparks {p, v, t, life, r, c, g}
var flashes := {} ## cell -> seconds, negative while waiting
const RISE := .75
func watch() -> void: # new buildings on the screen
	var s: Sim = m.sim
	if s.fresh.is_empty(): return
	var r: Rect2 = m.seen().grow(80); var near: bool = m.lens() > .24 and not m.view
	for o in s.fresh: if near and s.anchor[o] == o and growing.size() < 26 and r.has_point(m.pos_i(o, s.side(o))) and m.art.has(name_of(o)): growing[o] = 0.0
	s.fresh.clear()
func name_of(o: int) -> String: return ("u%d" if m.sim.level[o] else "b%d") % m.sim.tile[o]
func _grow(dt: float) -> void:
	for k in by_k: m.live[k].queue_redraw()
	by_k = {}
	for o in growing.keys():
		var s := 0; if m.sim.anchor[o] == o: s = m.sim.side(o)
		if s: growing[o] += dt
		if not s or growing[o] > RISE + .3:
			growing.erase(o); var a: int = o / Sim.N; var q: int = (a + o % Sim.N + maxi(s, 1) - 1) * m.PARTS + a * m.PARTS / Sim.N
			if m.pieces[q]: m.stale[q] = true
			if s: _late[o] = 3
			continue
		if growing[o] >= RISE and growing[o] - dt < RISE: puff(m.pos_i(o, s), s); m.sound.play("klack", .35, .12)
		by_k.get_or_add(o / Sim.N + o % Sim.N + s - 1, []).append(o)
	for o in _late.keys(): # stay until the layer below has drawn the house
		if not m.stale.has(m._piece_of(o)): _late[o] -= 1
		if _late[o] <= 0 or m.sim.anchor[o] != o: _late.erase(o)
		else: by_k.get_or_add(o / Sim.N + o % Sim.N + m.sim.side(o) - 1, []).append(o)
	for k in by_k: m.live[k].queue_redraw()
var _late := {}
func draw_growing(l: Node2D, k: int) -> void:
	for o in by_k.get(k, []):
		if m.sim.anchor[o] != o: continue
		var t: float = growing.get(o, 9.0); var s: int = m.sim.side(o); var p: Vector2 = m.pos_i(o, s); var n := name_of(o)
		if not m.art.has(n): continue
		if t > RISE: var u := minf((t - RISE) / .3, 1); l.draw_set_transform(p, 0, Vector2(1 - .03 * sin(u * PI), 1 + .07 * sin(u * PI))); m.sprite(l, n, Vector2.ZERO); l.draw_set_transform(Vector2.ZERO); continue
		var q: Dictionary = m.art[n]; var d: float = m.dense(q); var f := clampf(t / RISE, .02, 1); f = f * f * (3 - 2 * f); var h: float = q.r[3]; var part := h * lerpf(.18, 1, f)
		l.draw_colored_polygon(m.diamond(o, s), Color("9c8a6d"))
		l.draw_texture_rect_region(m.sheet(q), Rect2(p.x + q.o[0], p.y + q.o[1] + (h - part) / d, q.r[2] / d, part / d), Rect2(q.r[0], q.r[1] + h - part, q.r[2], part))
		var up := minf(part / d - 14 * s, 60 * s + 60); var c := Color("e0a63c", 1 - smoothstep(.75, 1, t / RISE)); var w := .8 * s # scaffold
		var feet := [Vector2(-64, 0) * w, Vector2(0, 32) * w, Vector2(64, 0) * w]
		for e in 2:
			for j in 3: var x: Vector2 = p + feet[e].lerp(feet[e + 1], j / 2.0); l.draw_line(x, x - Vector2(0, up), c, 2, true)
			for z in range(1, int(up / 20) + 1): l.draw_line(p + feet[e] - Vector2(0, z * 20), p + feet[e + 1] - Vector2(0, z * 20), c, 2, true)
func puff(p: Vector2, s := 1, c := Color("d9ccb4"), n := 7) -> void:
	for k in n + 3 * s:
		if bits.size() > 260: return
		var w := randf() * TAU; var v := Vector2(cos(w), sin(w) * .5); bits.append({"p": p + v * 40 * s, "v": v * randf_range(30, 75) + Vector2(0, -12), "t": 0.0, "life": randf_range(.5, .9), "r": randf_range(9, 17) * sqrt(s), "c": c, "g": 0.0})
func chips(p: Vector2, c: Color, n := 6) -> void:
	for k in n:
		if bits.size() > 260: return
		bits.append({"p": p, "v": Vector2(randf_range(-90, 90), randf_range(-190, -70)), "t": 0.0, "life": randf_range(.4, .75), "r": -randf_range(2, 4.5), "c": c, "g": 520.0})
func rocket(p: Vector2) -> void:
	var c := Color.from_hsv(randf(), .65, 1); p += Vector2(randf_range(-150, 150), randf_range(-330, -190))
	for k in 34: var w := k * TAU / 34; bits.append({"p": p, "v": Vector2(cos(w), sin(w)) * (120 if k % 2 else 78), "t": 0.0, "life": randf_range(.8, 1.2), "r": -3.0, "c": c, "g": 70.0})
	m.sound.play("rakete", .35, .25)
func splash(i: int, wait := 0.0) -> void: flashes[i] = -wait
func built(plan: Dictionary) -> void: # the answer of the ground to a click
	var n := 0; var some := maxi(1, plan.cells.size() / 26)
	match plan.tool:
		"doze":
			for i in plan.cells: n += 1; if n % some == 0: puff(m.pos_i(i), 1, Color("b9a98d"), 3); chips(m.pos_i(i), [Color("9b8f80"), Color("c9684a"), Color("e0d8c8")].pick_random(), 4)
		"zone", "district", "raise", "lower", "level", "water", "dry": pass
		_:
			if plan.has("origin"): return
			for i in plan.cells: flashes[i] = -minf(n * .022, .8); n += 1; if n % (some * 3) == 0: puff(m.pos_i(i), 1, Color("cfc4ad"), 1)
func upgraded(o: int) -> void:
	var s: int = m.sim.side(o); var p: Vector2 = m.pos_i(o, s); puff(p, s)
	for k in 16: bits.append({"p": p + Vector2(randf_range(-50, 50) * s, randf_range(-20, 20) * s), "v": Vector2(0, randf_range(-140, -60)), "t": 0.0, "life": randf_range(.7, 1.2), "r": -3.5, "c": Color("ffe27a"), "g": 0.0})
	m.sound.play("ausbau")
func draw_fx(l: Node2D) -> void:
	for i in flashes:
		var t: float = flashes[i]
		if t > 0: var u := t / .45; l.draw_colored_polygon(m.diamond(i), Color(1, 1, .85, .5 * (1 - u))); var q: PackedVector2Array = m.diamond(i); var c := (q[0] + q[2]) / 2; for k in 4: q[k] = c + (q[k] - c) * (1 + .35 * u); q.append(q[0]); l.draw_polyline(q, Color(1, 1, .9, .7 * (1 - u)), 2.5)
	for b in bits:
		var u: float = b.t / b.life
		if b.r > 0: var r: float = b.r * (1 + 1.3 * u); l.draw_texture_rect(m.puff, Rect2(b.p - Vector2(r, r), Vector2(r, r) * 2), false, Color(b.c, .75 * (1 - u)))
		else: l.draw_circle(b.p, -b.r * (1 - u * .5), Color(b.c, 1 - u * u))
	if _party and _party.kind == "fest" and not m.view: var p: Vector2 = m.pos_i(_party.cell, m.sim.side(_party.cell)); m.sprite(l, "ballon", p + Vector2(190 + 24 * sin(m.time * .35), -150 - 26 * sin(m.time * .5)))

# --- parties ---------------------------------------------------------------

var _party := {}
var _bang := 0.0
func _celebrate(dt: float) -> void:
	var now: Dictionary = m.sim.party
	if now.get("cell") != _party.get("cell") or now.get("kind") != _party.get("kind"):
		for q in [_party, now]: if q: m.live[_diag(q)].queue_redraw()
		_party = now.duplicate(); m.fx.queue_redraw()
		if now and m.seen().has_point(m.pos_i(now.cell)): m.sound.play({"schiff": "horn", "schule": "hupe"}.get(now.kind, "jubel"), .6, 3)
		if now and now.kind == "schule" and m.sim.flow.homes:
			var s: Sim = m.sim
			for t in 6:
				var p := s.flow.way(s, Flow.front(s, now.cell), Flow.front(s, s.flow.homes[randi() % s.flow.homes.size()]))
				if p.size() > 8: for n in 5: trips.append({"p": p, "k": "schule", "n": 0, "j": 0, "f": -1.15 * n, "v": .9}); break
	if _party and _party.kind == "fest" and m.speed:
		_bang -= dt; m.fx.queue_redraw()
		if _bang < 0: _bang = randf_range(.5, 1.5); if m.seen().has_point(m.pos_i(_party.cell)) and m.lens() > .2 and bits.size() < 200: rocket(m.pos_i(_party.cell, 2))
func _diag(q: Dictionary) -> int: return q.cell / Sim.N + q.cell % Sim.N + (3 if q.kind == "schiff" else m.sim.side(q.cell) - 1 if q.kind == "fest" and m.sim.anchor[q.cell] == q.cell else 0)
func draw_party(l: Node2D, k: int) -> void:
	if not _party or _diag(_party) != k: return
	match _party.kind:
		"markt": m.sprite(l, "markt", m.pos_i(_party.cell))
		"schiff": m.sprite(l, "ship0", m.pos_i(_party.cell, 4))
		"fest": var o: int = _party.cell; var s: int = m.sim.side(o); m.sprite(l, "fest", m.pos_i(o, s) + Vector2(0, 32 * (s - 1)))

# --- once per frame ------------------------------------------------------------

func step(dt: float, r: Rect2, small: bool) -> void: # fills live_used, called while the cars drive
	_sync(); _run(dt, r, small); _ride(dt, r, small); _celebrate(dt)
func frame(dt: float) -> void:
	watch(); _grow(dt)
	if bits or flashes:
		for b in bits: b.t += dt; b.p += b.v * dt; b.v.y += b.g * dt; if b.g == 0: b.v *= 1 - 1.8 * dt
		bits = bits.filter(func(b): return b.t < b.life)
		for i in flashes.keys(): flashes[i] += dt; if flashes[i] > .45: flashes.erase(i)
		m.fx.queue_redraw()

# --- the album: a picture every two years ---------------------------------------------

const VIEW := Vector2i(800, 500)
func shoot() -> void:
	var s: Sim = m.sim
	if DisplayServer.get_name() == "headless" or s.residents() == 0 and s.album: return
	var v := SubViewport.new(); v.size = VIEW; v.world_2d = m.get_world_2d(); v.render_target_update_mode = SubViewport.UPDATE_ONCE; var c := Camera2D.new(); v.add_child(c); m.add_child(v)
	c.position = m.pos_i(s.start); c.zoom = Vector2.ONE * .125; c.make_current(); var top_: bool = m.top.visible; m.top.visible = false; m.fx.visible = false; var day := s.day; var people := s.residents()
	await RenderingServer.frame_post_draw
	m.top.visible = top_; m.fx.visible = true; await RenderingServer.frame_post_draw
	if is_same(s, m.sim): s.album.append({"day": day, "people": people, "jpg": v.get_texture().get_image().save_jpg_to_buffer(.8)}); if s.album.size() > 48: s.album = range(0, 48).filter(func(k): return k % 2 == 0 or k > 40).map(func(k): return s.album[k])
	v.queue_free()
