class_name Traffic extends RefCounted
## Everybody on the street: cars that keep their distance, people on the pavements, blue lights. Only what is near the
## screen exists. Nothing here changes the numbers of the city, it only shows them.

const CARS := 420 ## at most
const FOLK := 340
const LONG := {"lk": .55, "mu": .55, "bu": .70, "sb": .60, "tr": .94, "bk": .17, "mo": .20, "feu": .57, "ret": .44, "umz": .55, "eis": .44, "post": .42, "pol": .35}
var m ## main.gd

class Car extends RefCounted:
	var id := "c0" ## picture without its direction
	var p := PackedInt32Array() ## street cells of the way
	var j := 0
	var f := 0.0 ## how far through cell j
	var v := 0.0 ## cells per second
	var top := 1.0
	var o := .15 ## how far right of the middle
	var side := 0.0 ## where on a wide street, 0 inside, 1 outside
	var len := .35
	var d := -1 ## where it came from and where it goes
	var e := -1
	var a := 0.0 ## how visible
	var wait := 0.0
	var stay := 0.0 ## seconds at the kerb
	var blue := 0 ## 1 patrol, 2 on duty
	var keep := false ## also exists off the screen
	var dead := false
	var at := Vector2.INF
	var goal := -1
	var who := ""
	var head := 0
	var line := {} ## the transit line it belongs to
class Man extends RefCounted:
	var id := "m0"
	var way := PackedVector2Array() ## corners of the pavement
	var cell := PackedInt32Array() ## cell * 4 + arm if the leg to that corner crosses a street, else -1
	var k := 0
	var p := Vector2.ZERO
	var v := .24
	var a := 0.0
	var wait := 0.0
	var beat := 0.0
	var head := 0
	var dead := false
	var at := Vector2.INF
	var goal := -1
	var who := ""
	var dog := -1
	var rain := 15

var cars: Array[Car] = []
var folk: Array[Man] = []
var clock := 0.0
var follow = null ## the car or person the camera goes with
var _names := {} ## picture -> its names in all directions, building them each time would be slow
func _name(id: String, k: int) -> String:
	var l: Array = _names.get(id, [])
	if not l:
		if id[0] == "m" and id[1] != "o" and id[1] != "u" or id[0] == "h": for h in 8: for s in 4: l.append("%s_%d_%d" % [id, h, s])
		else: for h in 16: l.append("%s_%d" % [id, h])
		_names[id] = l
	return l[k]
var _on := {} ## cell * 4 + direction -> cars that came this way
var _zebra := {} ## cell * 4 + arm -> frame in which somebody walked there
var _tick := 0
var _cells := PackedInt32Array() ## streets near the screen
var _heavy := PackedFloat32Array() ## running sum of their traffic
var _rim := PackedInt32Array() ## those just outside the screen, where cars may appear unseen
var _look := 0.0
var _want := 0
var _want_folk := 0
var _seen := Vector3.INF
var _full := false ## fill at once, the view has jumped
var _known := {} ## fires that somebody drives to
var _next_ret := 12.0

func _init(main_) -> void: m = main_
func forget() -> void: cars.clear(); folk.clear(); follow = null; _known.clear(); _seen = Vector3.INF; _on.clear()

# --- who is needed -------------------------------------------------------------

func _survey(r: Rect2) -> void: # which streets are near, and how busy
	var s: Sim = m.sim; var n := Sim.N; _cells.clear(); _heavy.clear(); _rim.clear(); var inner := r.grow(-240); var sum := 0.0; var walk := 0.0
	var c := PackedFloat32Array(); var h: float = 4.0 * 48; var x0 := r.position.x / 64; var x1 := r.end.x / 64; var y0 := (r.position.y + h) / 32; var y1 := (r.end.y + h + 100) / 32
	for a in range(maxi(0, int((x0 + y0) / 2)), mini(n, int((x1 + y1) / 2) + 1)):
		for b in range(maxi(0, int(maxf(a - x1, y0 - a))), mini(n, int(minf(a - x0, y1 - a)) + 1)):
			var i := a * n + b; var t := s.tile[i]
			if t < Sim.ROAD or not Sim.is_road(t) or Sim.is_gate(t): continue
			var w := .15 + minf(s.traffic[i] / 50.0, 2.2); sum += w; _cells.append(i); if not inner.has_point(m.pos_i(i)): _rim.append(i)
			_heavy.append(sum); walk += minf(s.traffic[i] / 40.0, 1.2)
	var busy: float = lerpf(1.0, .45, m.light.night); _want = 0 if _cells.is_empty() else clampi(int(sum * .9 * busy), 1, CARS)
	_want_folk = clampi(int(walk * .75 * lerpf(1.0, .3, m.light.night) * (1 - .45 * m.light.rain)), 0, FOLK) if m.lens() > .42 else 0
func _some() -> int: return _cells[mini(_heavy.bsearch(randf() * _heavy[-1]), _cells.size() - 1)]

func _spawn(r: Rect2) -> void:
	var have := 0
	for q in cars: if not q.keep: have += 1
	if _cells.is_empty() or have >= _want: return
	var s: Sim = m.sim; var inner := r.grow(-240); var hide_: bool = not _full and not _rim.is_empty(); var routes: Array = s.flow.routes; var n := mini(_want - have, 60 if _full else 2); var size := Sim.N * Sim.N
	for t in n:
		var q := Car.new(); var kind := "car"
		if routes and randf() < .62: # somebody who really goes this way
			var w: Dictionary = routes.pick_random(); var p: PackedInt32Array = w.p; kind = w.k
			if kind == "waste" and randf() < .86: kind = "car"
			for u in 6:
				var j := randi() % p.size()
				if p[j] < size and r.has_point(m.pos_i(p[j])) and not (hide_ and inner.has_point(m.pos_i(p[j]))): q.p = _road_part(p, j); break
		if q.p.size() < 3: q.p = wander(_rim[randi() % _rim.size()] if hide_ else _some(), 26); if kind == "schule": kind = "car"
		if q.p.size() < 3: continue
		dress(q, kind); q.j = 0; q.f = randf_range(.1, .6)
		if _close(q): continue
		q.a = 1.0; q.v = q.top * .6; _aim(q)
		if not _full and not hide_: q.a = 0.0; q.v = 0.0; q.o = .3 # the whole town is on the screen: it pulls out from the kerb
		cars.append(q); _on.get_or_add(q.p[0] * 4 + maxi(q.d, 0), []).append(q)
func _close(q: Car) -> bool:
	for d in 4: for o in _on.get(q.p[0] * 4 + d, []): if absf(o.f - q.f) < .5: return true
	return false
func _road_part(p: PackedInt32Array, j: int) -> PackedInt32Array: # from j on, as long as it is an open street
	var s: Sim = m.sim; var out := PackedInt32Array(); var size := Sim.N * Sim.N
	for k in range(j, p.size()):
		if p[k] >= size or not Sim.is_road(s.tile[p[k]]) or Sim.is_gate(s.tile[p[k]]): break
		if out.size() > 1 and out[-2] == p[k]: out.resize(out.size() - 1); continue # nobody turns on the spot
		out.append(p[k])
	return out
func wander(i: int, n: int, d := -1) -> PackedInt32Array:
	var s: Sim = m.sim; var out := PackedInt32Array([i])
	for k in n:
		var t := s.tile[i]; var ways := []
		if Sim.is_round(t):
			var way := Flow.ring_way(t); var out_ := Sim.step(i, way)
			for e in 4: if (d < 0 or e != (d ^ 1)) and s.links[i] & 1 << e and not Sim.is_round(s.tile[Sim.step(i, e)]) and randf() < .5: out_ = Sim.step(i, e); way = e
			if out_ < 0 or not Sim.is_road(s.tile[out_]): break
			i = out_; d = way; out.append(i); continue
		for e in 4:
			if e == (d ^ 1) and d >= 0 or not s.links[i] & 1 << e: continue
			var j := Sim.step(i, e); if j >= 0 and Sim.is_road(s.tile[j]) and not Sim.is_gate(s.tile[j]): ways.append(e)
		if ways.is_empty(): break
		var w: int = d if d in ways and randf() < .66 else ways.pick_random()
		if ways.size() > 1 and s.tile[Sim.step(i, w)] == Sim.QUIET and randf() < .6: w = ways.pick_random()
		i = Sim.step(i, w); d = w; out.append(i)
	return out
func dress(q: Car, kind: String) -> void:
	match kind:
		"van": q.id = "lk%d" % (randi() % 3)
		"waste": q.id = "mu"
		"bike": q.id = "bk%d" % (randi() % 3)
		"schule": q.id = "sb"
		"car":
			var w := randf(); q.id = "c%d" % (randi() % 18)
			if w < .02: q.id = "post"
			elif w < .045: q.id = "mo%d" % (randi() % 2)
			elif w < .055 and m.sim.month() % 12 in [4, 5, 6, 7, 8] and m.light.rain < .3: q.id = "eis"
			elif w < .09: q.id = "bk%d" % (randi() % 3)
			elif w < .14: q.id = "lk%d" % (randi() % 3)
		_: q.id = kind
	q.len = LONG.get(q.id.rstrip("0123456789"), .35); q.top = randf_range(.95, 1.3) * (.52 if q.id.begins_with("bk") else .85 if q.len > .35 else 1.0); q.side = 0.0 if randf() < .5 else 1.0; q.o = .15

# --- driving -------------------------------------------------------------------

func _aim(q: Car) -> void: # directions into and out of the cell it is in
	var i := q.p[q.j]; q.e = _dir(i, q.p[q.j + 1]) if q.j + 1 < q.p.size() else -1; q.d = _dir(q.p[q.j - 1], i) if q.j else q.e
	if q.e < 0: q.e = q.d
	if q.d < 0: q.d = q.e
static func _dir(i: int, j: int) -> int:
	var x := j - i; return 0 if x == Sim.N else 1 if x == -Sim.N else 3 if x == 1 else 2 if x == -1 else -1
func _arms(i: int) -> int: var w: int = m.sim.links[i]; return (w & 1) + (w >> 1 & 1) + (w >> 2 & 1) + (w >> 3 & 1)
func _lane(q: Car, t: int) -> float:
	if q.id[0] == "b" and q.id[1] == "k": return .31 if t in [Sim.AVENUE, Sim.MAIN] else .25
	if t == Sim.QUIET: return .11
	return lerpf(.12, .29, q.side) if t in [Sim.AVENUE, Sim.MAIN] else .15

func _may_enter(q: Car, i: int, j: int, after: int) -> bool: # is there room and does nobody else come first?
	var s: Sim = m.sim; var d := q.e
	if _zebra.get(j * 4 + (d ^ 1), -9) > _tick - 3: return false
	if q.wait > 7: return true
	if Sim.is_round(s.tile[j]):
		if Sim.is_round(s.tile[i]): return true
		var way := Flow.ring_way(s.tile[j])
		for e in 4:
			if e != d: for o in _on.get(j * 4 + e, []): if o.f < .8: return false
			var u := Sim.step(j, e)
			if u >= 0 and u != i and Sim.is_round(s.tile[u]) and Flow.ring_way(s.tile[u]) == (e ^ 1): for w in 4: for o in _on.get(u * 4 + w, []): if o.f > .35 and o.e == (e ^ 1): return false
		return way >= 0
	if _arms(j) < 3: return true
	var x := d >> 1; var e := _dir(j, after) if after >= 0 else d
	if after >= 0:
		if _zebra.get(j * 4 + e, -9) > _tick - 3: return false
		for o in _on.get(after * 4 + e, []): if o.f < .12 + q.len * .5 and o.v < .15: return false # do not block the crossing
	var turn := (1 - x) * 2
	for c in 2: for o in _on.get(j * 4 + turn + c, []): if o.f < .85: return false
	if e >= 0 and e >> 1 != x: # turning: left ones wait for those who come towards them
		var left: bool = e == [2, 3, 1, 0][d]
		if left:
			for o in _on.get(j * 4 + (d ^ 1), []): if o.e != (e): return false
			var u := Sim.step(j, d); if u >= 0: for o in _on.get(u * 4 + (d ^ 1), []): if o.f > .55 and o.v > .2: return false
	if int(clock / 4.2 + j * .37) % 2 != x: # the others have the green light
		for c in 2: var u := Sim.step(j, (turn + c) ^ 1); if u >= 0: for o in _on.get(u * 4 + turn + c, []): if o.f > .35: return false
	return true

func _move(q: Car, dt: float) -> void:
	var s: Sim = m.sim; var i := q.p[q.j]; var t := s.tile[i]
	if not Sim.is_road(t): q.dead = true; return
	if q.stay > 0:
		q.stay -= dt; q.v = 0; q.a = minf(1, q.a + dt * 2)
		if q.stay <= 0: q.goal = -1; q.blue = mini(q.blue, 1) if q.id == "pol" else 0 # done, back into the traffic
		return
	var most := q.top * (1.35 if t == Sim.AVENUE or t == Sim.MAIN else .55 if t == Sim.QUIET else 1.0) * (1.6 if q.blue == 2 else clampf(1.2 - s.traffic[i] / 330.0, .5, 1.0))
	if q.d != q.e: most *= .62
	var room := 9.0
	for o in _on.get(i * 4 + q.d, []): if o != q and o.f > q.f and absf(o.o - q.o) < .09: room = minf(room, o.f - q.f - (o.len + q.len) * .5)
	if q.j >= q.p.size() - 2 and not q.keep and q.goal > -2: _go_on(q)
	var last := q.j + 1 >= q.p.size()
	if not last:
		var j := q.p[q.j + 1]
		if room > 8: for o in _on.get(j * 4 + q.e, []): if absf(o.o - q.o) < .09: room = minf(room, 1 - q.f + o.f - (o.len + q.len) * .5)
		if q.f > .35 and (_arms(j) > 2 or Sim.is_round(s.tile[j])):
			var line := .93 - q.len * .5 - q.f
			if line > -.08 and (q.blue < 2 or q.wait > 9) and not _may_enter(q, i, j, q.p[q.j + 2] if q.j + 2 < q.p.size() else -1): room = minf(room, line)
	if q.blue == 2: room = maxf(room, .25) # they are let through
	var goal := minf(most, maxf(0, room - .05) * 3.4); q.v = move_toward(q.v, goal, dt * (1.5 if goal > q.v else 5.5))
	if q.v < .05: q.wait += dt; q.v = 0.0 if goal < .05 else q.v
	else: q.wait = 0
	if q.wait > 8 and q != follow and (q.wait > 45 or not m.seen().has_point(m.pos_i(i))): q.goal = -2 # gives up, nobody looks
	q.o = move_toward(q.o, _lane(q, t), dt * .22 * minf(1, q.v * 2)); q.f += q.v * dt * (1.0 if q.d == q.e else 1.7 if q.e == [3, 2, 0, 1][q.d] else 1.05)
	if q.f >= 1:
		if last: q.dead = true; return
		q.f -= 1; q.j += 1; _aim(q)
	var end := q.goal == -2 or q.j >= q.p.size() - 1 and q.f > .35 and q.stay == 0 and not q.keep
	if end and q == follow: m.ui.arrived()
	q.a = move_toward(q.a, 0.0 if end else 1.0, dt * 2.2)
	if end and q.a <= 0: q.dead = true

## Nobody vanishes on the street: who has arrived drives on, turns round at a dead end and leaves the city at its edge.
func _go_on(q: Car) -> void:
	var s: Sim = m.sim; var n := q.p.size(); if n < 2: return
	if q == follow and q.goal >= 0: q.goal = -1; m.ui.arrived()
	q.goal = -1; var i := q.p[-1]; var d := _dir(q.p[-2], i); var more := wander(i, 26, d)
	if more.size() < 2:
		if s._on_edge(i) or d < 0 or Sim.is_round(s.tile[i]) or not s.links[i] & 1 << (d ^ 1): return
		more = PackedInt32Array([i]) + wander(q.p[-2], 26, d ^ 1)
	var from := maxi(0, q.j - 1); q.p = q.p.slice(from) + more.slice(1); q.j -= from; if q.j + 1 < q.p.size(): q.e = _dir(q.p[q.j], q.p[q.j + 1])
## Where wheels touch the ground: [place on the map, one of 16 headings, diagonal]
func place(i: int, d: int, e: int, f: float, o: float) -> Array:
	var c := Vector2(i / Sim.N + .5, i % Sim.N + .5); var u := Vector2(Sim.STEP[d]); var w := Vector2(Sim.STEP[e]); var from := c - u * .5 + Vector2(-u.y, u.x) * o; var to := c + w * .5 + Vector2(-w.y, w.x) * o; var p: Vector2; var g := u
	if d == e: p = from.lerp(to, f)
	elif d == (e ^ 1): # turns round
		var r := Vector2(-u.y, u.x); var t := clampf((f - .3) / .4, 0, 1) * PI
		if f < .3: p = from + u * f / .3 * .4
		elif f > .7: p = to - w * (1 - f) / .3 * .4; g = w
		else: p = c - u * .1 + r * o * cos(t) + u * o * sin(t); g = u * cos(t) - r * sin(t)
	else: var mid := c + (Vector2(-u.y, u.x) + Vector2(-w.y, w.x)) * o; p = from.lerp(mid, f).lerp(mid.lerp(to, f), f); g = (mid - from).lerp(to - mid, f)
	var s: Sim = m.sim
	if Sim.is_round(s.tile[i]):
		var t := s.tile[i] - Sim.ROUND; var z := Vector2(i / Sim.N - t / 3 + 1.5, i % Sim.N - t % 3 + 1.5); p = m._ring_pos(p.x, p.y, i); var v := (p - z).normalized(); var far := maxf(absf(p.x - z.x), absf(p.y - z.y))
		g = g.lerp(Vector2(v.y, -v.x), clampf((1.5 - far) * 2.4, 0, 1)) if far < 1.45 else g
	var h: float
	if s.slope[i] or m.climb.has(i): h = m.way_height(p.x, p.y)
	else: h = s.land[i]
	return [Vector2((p.x - p.y) * 64, (p.x + p.y) * 32 - h * 48), posmod(roundi(g.angle() / TAU * 16), 16), int(p.x) + int(p.y)]
var _kerb := []
func draw_parked(l: Node2D) -> void: # one row of the map at a time, all from the same sheet: that keeps the draw calls few
	for e in _kerb: m.sprite(l, e[0], e[1])
	_kerb.clear()
func parked(i: int, p: Vector2) -> void: # cars at the kerb of a straight street with houses
	var s: Sim = m.sim; var w: int = s.links[i] & 15
	if w != 3 and w != 12 or s.wet[i] or s.over(i) or s.lane[i]: return
	var x := 0 if w == 3 else 1
	for e in 2: # both sides
		var d := (3 if e else 2) if x == 0 else (0 if e else 1); var o := Sim.step(i, d); var h := (i * 73 + e * 31 + i / Sim.N * 17) % 100
		if o < 0 or s.anchor[o] < 0 or not s.stage[s.anchor[o]] or s.state[s.anchor[o]] != Sim.OK or h > 52: continue
		for k in 2:
			if (h * 7 + k * 5) % 10 > 5: continue
			var u := -.24 + .46 * k; var v := .305 if e else -.305; var g := Vector2(u, v) if x == 0 else Vector2(v, u); var head := (0 if e else 8) if x == 0 else (12 if e else 4); _kerb.append(["c%d_%d" % [(h * 3 + k * 7 + i) % 18, head], p + Vector2((g.x - g.y) * 64, (g.x + g.y) * 32)])
func _show(k: int, n: String, p: Vector2, c: Color, car: Car = null) -> void: # those behind first
	var l: Array = m.live_used.get_or_add(k, []); var x := l.size()
	while x and l[x - 1][1].y > p.y: x -= 1
	l.insert(x, [n, p, c, car])

# --- people --------------------------------------------------------------------

const EDGE := {Sim.QUIET: .415, Sim.MAIN: .466, Sim.AVENUE: .44}
func _corner(i: int, c: int) -> Vector2: var e: float = EDGE.get(m.sim.tile[i], .44); return Vector2(i / Sim.N + .5 + (e if c & 1 else -e), i % Sim.N + .5 + (e if c & 2 else -e))
func _is_walk(i: int) -> bool: var t: int = m.sim.tile[i]; return t >= Sim.ROAD and Sim.is_road(t) and not Sim.is_gate(t) and not Sim.is_round(t) and not m.sim.wet[i]
## Around cell i along the pavements: [corner -> corner before], in the order they were reached
func _reach(first: int, most: int) -> Array:
	var from := {first: -1}; var list := [first]; var k := 0; var s: Sim = m.sim
	while k < list.size() and list.size() < most:
		var x: int = list[k]; k += 1; var i := x >> 2; var c := x & 3; var arms: int = s.links[i]; var big := _arms(i) > 2; var next := []
		if big or not arms & (8 if c & 2 else 4): next.append(i << 2 | c ^ 1) # along a: crosses the arm towards b
		if big or not arms & (1 if c & 1 else 2): next.append(i << 2 | c ^ 2)
		for d in [0 if c & 1 else 1, 3 if c & 2 else 2]:
			var j := Sim.step(i, d); if arms & 1 << d and j >= 0 and _is_walk(j): next.append(j << 2 | (c ^ 1 if d < 2 else c ^ 2))
		if randf() < .5: next.reverse()
		for y in next: if not from.has(y): from[y] = x; list.append(y)
	return [from, list]
func _door(i: int, d: int) -> Array: # the house beside the street in direction d: [its cell, points on the way in]
	var o := Sim.step(i, d); if o < 0 or m.sim.anchor[o] < 0 and m.sim.tile[o] != Sim.PARK or m.sim.links[i] & 1 << d: return []
	var a: int = m.sim.anchor[o] if m.sim.anchor[o] >= 0 else o
	if m.sim.state[a] == Sim.BUILDING or m.sim.state[a] == Sim.ABANDONED: return []
	var c := Vector2(i / Sim.N + .5, i % Sim.N + .5); var w := Vector2(Sim.STEP[d]); var e: float = EDGE.get(m.sim.tile[i], .44); var u := Vector2(-w.y, w.x) * randf_range(-.2, .2); return [a, c + w * e + u, c + w * (e + .13) + u]
func _walk(some: int) -> Man:
	var s: Sim = m.sim; if not _is_walk(some): return null
	var from := []; for d in 4: var x := _door(some, d); if x: from.append(x + [d])
	if not from: return null
	var home: Array = from.pick_random(); var d: int = home[3]; var first := some << 2 | ((1 if d == 0 else 0) | (2 if randf() < .5 else 0) if d < 2 else (2 if d == 3 else 0) | (1 if randf() < .5 else 0))
	var r := _reach(first, 170); var list: Array = r[1]; var best := []; var score := 0.0
	for t in 9: # some house further on, rather one that people like to visit
		var x: int = list[randi_range(mini(12, list.size() - 1), list.size() - 1)]; var i := x >> 2; var c := x & 3; var e: int = [0 if c & 1 else 1, 3 if c & 2 else 2][randi() % 2]; var h := _door(i, e)
		if not h or h[0] == home[0]: continue
		var w := randf() * (2.2 if s.zone[h[0]] == 0 else 1.6 if s.kind(h[0]) == 1 else 1.0); if w > score: score = w; best = [x, h]
	if not best: return null
	var man := Man.new(); var x: int = best[0]; var back := []
	while x >= 0: back.append(x); x = r[0][x]
	back.reverse(); var drift := randf_range(-.022, .022); var shift_ := Vector2(drift, drift)
	man.way.append(home[2]); man.cell.append(-1); man.way.append(home[1] + shift_); man.cell.append(-1); var old := -1
	for y in back:
		var i: int = y >> 2; var arm := -1
		if old >= 0 and old >> 2 == i and _arms(i) > 2: var z: int = (old ^ y) & 3; var g: int = (3 if y & 2 else 2) if z == 1 else (0 if y & 1 else 1); if s.links[i] & 1 << g: arm = i * 4 + g
		man.way.append(_corner(i, y & 3) + shift_); man.cell.append(arm); old = y
	man.way.append(best[1][1] + shift_); man.cell.append(-1); man.way.append(best[1][2]); man.cell.append(-1); man.goal = best[1][0]; man.p = man.way[0]; man.k = 1
	var kid := randf() < (.3 if s.thing_at(man.goal) in ["school", "park", "zoo"] else .1); man.id = "m%d" % (12 + randi() % 3 if kid else randi() % 12); man.v = randf_range(.19, .27); man.rain = 15 + randi() % 3; man.beat = randf() * 4
	if not kid and randf() < .09: man.dog = randi() % 2
	return man
func _step_man(q: Man, dt: float) -> void:
	if q.k >= q.way.size(): q.dead = true; return
	var arm := q.cell[q.k]; var to := q.way[q.k]; var gap := to - q.p; var far := gap.length(); var go := q.v * dt
	if arm >= 0: # over the zebra only when it is free
		if far > .8 and q.wait < 6:
			for d in 4: for o in _on.get((arm >> 2) * 4 + d, []): if (o.e == (arm & 3) or o.d == (arm & 3 ^ 1) and o.f < .4) and o.v > .05: q.wait += dt; return
			var j := Sim.step(arm >> 2, arm & 3); if j >= 0: for o in _on.get(j * 4 + (arm & 3 ^ 1), []): if o.f > .5 and o.v > .45: q.wait += dt; return
		_zebra[arm] = _tick; go *= 1.25
	q.wait = 0; q.beat += dt * q.v * 30
	if far <= go: q.p = to; q.k += 1
	else: q.p += gap / far * go; q.head = posmod(roundi(gap.angle() / TAU * 8), 8)
	var end := q.k >= q.way.size() - 1; q.a = move_toward(q.a, 0.0 if end and far < .05 else 1.0, dt * 2.5)
	if q.k >= q.way.size(): q.dead = true; if q == follow: m.ui.arrived()

# --- blue lights and other special trips --------------------------------------------

func send(id: String, from: int, to: int, blue := 0) -> Car: # drives from house to house
	var s: Sim = m.sim; var a := s.road_near(from, 4); var b := s.road_near(to, 6)
	if a < 0 or b < 0 or a == b: return null
	if s.flow.dirty or s.goals_dirty: s.flow.build(s)
	if not s.flow.net.has_point(a) or not s.flow.net.has_point(b): return null
	var p := _road_part(PackedInt32Array(Array(s.flow.net.get_id_path(a, b))), 0)
	if p.size() < 3: return null
	var q := Car.new(); dress(q, id); q.p = p; q.goal = to; q.blue = blue; q.keep = blue > 0; q.top = 1.25; _aim(q); cars.append(q); return q
func _duty(dt: float) -> void:
	var s: Sim = m.sim
	for i in s.fires:
		if _known.has(i) or _known.size() > 7: continue
		_known[i] = true; var best := -1; var near := 1e9
		for o in s.sites("fire"): var x := s._middle(o).distance_to(Vector2(i / Sim.N, i % Sim.N)); if x < near and s.powered[o]: near = x; best = o
		if best >= 0: var q := send("feu", best, i, 2); if q: q.who = "Feuerwehr"
	for i in _known.keys(): if not s.fires.has(i): _known.erase(i)
	_next_ret -= dt
	if _next_ret < 0:
		_next_ret = randf_range(22, 50); var h := s.sites("hospital"); if h and _cells and cars.size() < CARS + 40: var q := send("ret", _some(), h.pick_random(), 2); if q: q.who = "Rettungswagen"
	var patrol := 0; for q in cars: if q.id == "pol": patrol += 1
	if patrol < mini(s.counts.get("police", 0), 4) and _cells and randf() < dt * .4:
		var p := wander(_some(), 60); if p.size() > 8: var q := Car.new(); dress(q, "pol"); q.p = p; q.blue = 1; q.who = "Streife"; q.top = .8; _aim(q); if not _close(q): cars.append(q)
	for q in cars: # at the fire they stay until it is out
		if q.keep and q.j >= q.p.size() - 2 and q.f > .3 and q.goal >= 0 and q.stay == 0: q.stay = 26.0 if q.id == "feu" else 4.0; q.keep = false
		elif q.stay > 2 and q.id == "feu" and not s.fires.has(q.goal): q.stay = 2.0
func moving_van(o: int) -> void: # somebody moves in
	if not _cells: return
	var q := send("umz", _some(), o); if q: q.keep = true; q.who = "Umzugswagen"

# --- going along -----------------------------------------------------------------

func hit(p: Vector2): # the car or person under the pointer
	var best = null; var near: float = 15.0 / m.cam.zoom.x / m.ui_scale
	for q in folk: if q.at.is_finite(): var x: float = q.at.distance_to(p + Vector2(0, 5)); if x < near * .8: near = x / .8; best = q
	for q in cars: if q.at.is_finite(): var x: float = q.at.distance_to(p + Vector2(0, 5)); if x < near: near = x; best = q
	return best
func take(q) -> void: # gives a real aim to somebody the player goes with
	var s: Sim = m.sim
	if q is Car and q.blue == 0 and q.goal < 0:
		if s.flow.dirty or s.goals_dirty: s.flow.build(s)
		var from: int = q.p[mini(q.j + 1, q.p.size() - 1)]; var best := PackedInt32Array(); var aims := []; aims.append_array(s.flow.shops); aims.append_array(s.flow.works); aims.append_array(s.flow.homes)
		for t in 8:
			if not aims: break
			var o: int = aims.pick_random(); var b := s.road_near(o, 4)
			if b < 0 or not s.flow.net.has_point(from) or not s.flow.net.has_point(b): continue
			var w := _road_part(PackedInt32Array(Array(s.flow.net.get_id_path(from, b))), 0)
			if w.size() > maxi(best.size(), 5) and w[1] != q.p[q.j]: best = w; q.goal = o
			if best.size() > 18: break
		if best: q.p = q.p.slice(0, q.j + 1) + (best if best[0] != q.p[q.j] else best.slice(1)); _aim_out(q)
		else: q.goal = -1
	if not q.who:
		if q is Man: q.who = Life.FIRST.pick_random() + (" mit Hund" if q.dog >= 0 else "")
		else: q.who = {"lk": "Lieferwagen", "mu": "Müllwagen", "bu": "Linienbus", "sb": "Schulbus", "eis": "Eiswagen", "post": "Post", "umz": "Umzugswagen"}.get(q.id.rstrip("0123456789"), Life.FIRST.pick_random() + " " + Life.LAST.pick_random())
	m.ui.go_along(q)
func _aim_out(q: Car) -> void: q.e = _dir(q.p[q.j], q.p[q.j + 1]) if q.j + 1 < q.p.size() else q.d; if q.e < 0: q.e = q.d
func words(q) -> Array: # who it is and where they go
	var s: Sim = m.sim; var way := "geht" if q is Man else "fährt"; var aim := ""
	if q is Car and q.id == "pol": return [q.who, "auf Streife durch die Stadt"]
	if q.goal >= 0 and s.anchor[q.goal] >= 0 or q.goal >= 0 and s.tile[q.goal] == Sim.PARK:
		var k: String = s.thing_at(q.goal); var kind := s.kind(q.goal)
		if q is Car and q.id == "feu": aim = "zum Brand"
		elif k: aim = {"park": "in den Park", "bigpark": "in den Stadtpark", "zoo": "in den Zoo", "school": "zur Schule", "hospital": "ins Krankenhaus", "library": "in die Bücherei", "museum": "ins Museum", "stadium": "ins Stadion", "station": "zum Bahnhof", "college": "zur Hochschule"}.get(k, "zum Ziel")
		else: aim = "zur Arbeit" if kind == 2 or kind == 1 and randf() < .35 else "zum Einkaufen" if kind == 1 else ["nach Hause", "zu Freunden", "zu Besuch"].pick_random()
		return [q.who, "%s %s %s" % [way, aim, Life.place(s, q.goal)]]
	return [q.who, way + " eine Runde durch die Stadt"]

# --- once per frame ------------------------------------------------------------

func step(dt: float, r: Rect2, small: bool) -> void:
	clock += dt; _tick += 1; var now := Vector3(m.cam.position.x, m.cam.position.y, m.cam.zoom.x); var wide := r.grow(320)
	if small or m.view != "" and m.lens() < .3:
		if cars or folk: cars = cars.filter(func(q): return q == follow or q.keep); folk = folk.filter(func(q): return q == follow)
		_seen = Vector3.INF
	else:
		_look -= dt
		if _look < 0 or not _seen.is_finite() or absf(now.x - _seen.x) + absf(now.y - _seen.y) > 260 or absf(now.z / _seen.z - 1) > .15:
			_full = not _seen.is_finite() or absf(now.x - _seen.x) * now.z > 1200 or absf(now.y - _seen.y) * now.z > 800; _look = 1.0; _seen = now; _survey(wide)
		_spawn(wide); if folk.size() < _want_folk and _cells: for t in 14 if _full else 1: var x := _walk(_some()); if x: _start(x)
		if _full and cars.size() >= _want * .9 and folk.size() >= _want_folk * .8: _full = false
		elif _look < .6: _full = false
	if dt > 0: _duty(dt)
	_on.clear()
	for q in cars: _on.get_or_add(q.p[q.j] * 4 + q.d, []).append(q)
	var out := wide.grow(120); var gone := false; var tiny: bool = m.lens() < .3
	for q in cars:
		if dt > 0: _move(q, dt)
		if q.dead: gone = true; continue
		var w := place(q.p[q.j], q.d, q.e, q.f, q.o); q.at = w[0]; q.head = w[1]
		if not out.has_point(q.at): if not q.keep and q != follow: q.dead = true; gone = true; continue
		if small or tiny and q.len < .2 or not r.has_point(q.at): continue
		_show(w[2], _name(q.id, q.head), q.at, Color(1, 1, 1, q.a), q)
	if gone: cars = cars.filter(func(q): return not q.dead)
	gone = false; var wet: bool = m.light.rain > .5 and m.light.season.y < .4
	for q in folk:
		if dt > 0: _step_man(q, dt)
		if q.dead: gone = true; continue
		var i := Sim.at(int(q.p.x), int(q.p.y)); if i < 0 or m.sim.tile[i] == 0 and q.k > 1 and q.k < q.way.size() - 1: q.dead = true; gone = true; continue
		q.at = Vector2((q.p.x - q.p.y) * 64, (q.p.x + q.p.y) * 32 - (m.way_height(q.p.x, q.p.y) if m.sim.slope[i] or m.climb.has(i) else float(m.sim.land[i])) * 48)
		if not out.has_point(q.at): if q != follow: q.dead = true; gone = true; continue
		if small or not r.has_point(q.at): continue
		var foot := int(q.beat) % 4 if q.wait == 0 else 0; var c := Color(1, 1, 1, q.a); var k := int(q.p.x) + int(q.p.y)
		_show(k, _name("m%d" % q.rain if wet else q.id, q.head * 4 + foot), q.at, c)
		if q.dog >= 0: var g := Vector2.from_angle(q.head * TAU / 8 + .6) * .075; _show(k, _name("hu%d" % q.dog, q.head * 4 + (foot + 1) % 4), q.at + Vector2((g.x - g.y) * 64, (g.x + g.y) * 32), c)
	if gone: folk = folk.filter(func(q): return not q.dead)
	if follow and follow.dead: follow = null; m.ui.arrived()
func _start(x: Man) -> void:
	if _full: x.k = randi_range(1, x.way.size() - 2); x.p = x.way[x.k - 1].lerp(x.way[x.k], randf()); x.a = 1.0
	folk.append(x)

## Headlights and blue lights, drawn right before the car itself
func glow(l: Node2D, q: Car) -> void:
	var dim: float = m.light.night
	if dim < .3 and q.blue < 2: return
	var g := Vector2.from_angle(q.head * TAU / 16); var s := Vector2(-g.y, g.x); var at_ := func(x: float, y: float) -> Vector2: var u := g * x + s * y; return q.at + Vector2((u.x - u.y) * 64, (u.x + u.y) * 32)
	if dim >= .3 and not q.id.begins_with("bk") and q.stay <= 0 and m.lens() > .3:
		var c := Color(1, .84, .44, .30 * dim * q.a); var no := Color(1, .84, .44, 0); var x: float = q.len * .5
		l.draw_polygon(PackedVector2Array([at_.call(x, -.04), at_.call(x, .04), at_.call(x + .62, .17), at_.call(x + .62, -.17)]), PackedColorArray([c, c, no, no]))
	if q.blue == 2: var e := int(clock * 5) % 2; l.draw_texture_rect(m.puff, Rect2(at_.call(.04, -.06 + .12 * e) + Vector2(-26, -36), Vector2(52, 40)), false, Color(.2, .45, 1, .9 * q.a))
