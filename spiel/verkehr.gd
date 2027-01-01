class_name Flow extends RefCounted
## Real ways through the city: commuters, lorries and transit lines find their way with A*, and avoid what is jammed.
## Points of the graph are road cells; motorway blocks follow behind them as N * N + block.

const KINDS := {
	"bus": {"name": "Buslinie", "stop": 50, "way": 0, "upkeep": 12, "ride": .5, "sign": "halt"},
	"tram": {"name": "Straßenbahn", "stop": 150, "way": 12, "upkeep": 25, "ride": .7, "sign": "halt2"},
	"metro": {"name": "U-Bahn-Linie", "stop": 600, "way": 40, "upkeep": 60, "ride": .85, "sign": "metro"},
}
const COLORS := ["e5483b", "2f8fe0", "35b26a", "f2a51f", "a45be0", "16b8b0", "ef6fae", "9a7448"]
const JAM := 110 ## from here on a street counts as jammed
const REACH := 4 ## how far people walk to a stop

var net := AStar2D.new()
var dirty := true
var builds := 0
var _mark := 0 ## of the streets the net was made from
func look_again(mark: int) -> void: # a new house or zone needs no new net
	if mark != _mark: _mark = mark; dirty = true
var homes := PackedInt32Array()
var works := PackedInt32Array()
var shops := PackedInt32Array()
var plants := PackedInt32Array()
var near := {} ## road cell -> indexes of the lines that stop close to it
var friends := {} ## line -> lines one can change to
var routes := [] ## the latest trips, the view sends real cars along them: {p, k}
var seed_ := 0

func _road_cost(s: Sim, i: int) -> float:
	var t := s.tile[i]; return (1.55 if t == Sim.AVENUE else 1.15 if t == Sim.MAIN else 4.0 if t == Sim.QUIET else 2.0 if not s.lane[i] else 2.3 if s.lane[i] == 8 else 1.7) * (1 + pow(s.traffic[i] / 80.0, 2))

func build(s: Sim) -> void:
	if s.goals_dirty: s._find_goals()
	dirty = false; builds += 1; net.clear(); var n := Sim.N; var size := n * n; var cells := PackedInt32Array(); net.reserve_space(4096)
	for i in size:
		if s.tile[i] >= Sim.ROAD and Sim.is_road(s.tile[i]): cells.append(i); net.add_point(i, Vector2(i / n + .5, i % n + .5), _road_cost(s, i))
	for i in cells:
		var t := s.tile[i]
		if Sim.is_gate(t):
			var low := s.foot(i)
			if low >= 0 and s.links[low] & 1 << ((s.heading(i))): net.connect_points(i, low, false); net.connect_points(low, i, false)
			if s.tunnels.has(i): net.connect_points(i, s.tunnels[i], false)
			continue
		var ways := s.links[i]
		for d in 4:
			if ways & 1 << d:
				var j := Sim.step(i, d)
				if not Sim.is_gate(s.tile[j]) and (not Sim.is_round(t) or not Sim.is_round(s.tile[j]) or d == ring_way(t)): net.connect_points(i, j, false)
	for k in Sim.M * Sim.M:
		if s.high[k]: net.add_point(size + k, Vector2(k / Sim.M * 2 + 1, k % Sim.M * 2 + 1), 1.0 + s.way_traffic[k] / 255.0)
	for k in Sim.M * Sim.M:
		if s.high[k]:
			for d in 4:
				var j := Sim.step_block(k, d)
				if j >= 0 and s.high[j]: net.connect_points(size + k, size + j, false)
	for k in s.ramps:
		for r in s.ramps[k]: net.connect_points(r, size + k, true)
	_lines(s)
static func ring_way(t: int) -> int: # around to the right
	var x := (t - Sim.ROUND) / 3 - 1; var y := (t - Sim.ROUND) % 3 - 1
	return Sim.STEP.find(Vector2i(y, -x) if x == 0 or y == 0 else Vector2i(y, 0) if y == -x else Vector2i(0, -x))
func weigh(s: Sim) -> void: # once a month drivers learn where the jams are
	if dirty or s.goals_dirty: build(s); return
	var size := Sim.N * Sim.N
	for i in net.get_point_ids(): net.set_point_weight_scale(i, _road_cost(s, i) if i < size else 1.0 + s.way_traffic[i - size] / 255.0)

func way(s: Sim, from: int, to: int) -> PackedInt32Array:
	if dirty or s.goals_dirty: build(s)
	return PackedInt32Array(Array(net.get_id_path(from, to))) if from >= 0 and to >= 0 and net.has_point(from) and net.has_point(to) else PackedInt32Array()
static func front(s: Sim, o: int) -> int: # the street a building stands on
	var h: int = s.side(o) / 2; return s.road_near(Sim.at(o / Sim.N + h, o % Sim.N + h), 3 if s.side(o) < 3 else 4)
func _nearest(s: Sim, from: int, list: PackedInt32Array, tries: int) -> int: # people take one of the closer places
	var best := -1; var far := INF
	if list.is_empty(): return -1
	for n in tries:
		var j := list[s.rng.randi_range(0, list.size() - 1)]; var e := absf(j / Sim.N - from / Sim.N) + absf(j % Sim.N - from % Sim.N)
		if e < far and e > 2: far = e; best = j
	return best

## Everybody who lays down traffic on a real way goes through here.
func drive(s: Sim, p: PackedInt32Array, load: int, kind: String) -> void:
	var size := Sim.N * Sim.N
	for i in p:
		if i >= size: s.way_traffic[i - size] = mini(255, s.way_traffic[i - size] + load)
		elif not s.calm[i] or s.rng.randf() > .45:
			var more := float(load) * (.6 if s.lane[i] in [1, 2, 3, 4] else 1.2 if s.lane[i] == 8 else 1.0) * (1 - .5 * s.fund("transit") if s.bus_near[i] else 1.0) * (.5 if s.tile[i] == Sim.MAIN or Sim.is_round(s.tile[i]) else 1.2 if s.tile[i] == Sim.QUIET else 1.0); s.traffic[i] = mini(255, s.traffic[i] + int(more + s.rng.randf()))
	if p.size() > 3: show_route(p, kind)
func show_route(p: PackedInt32Array, kind: String) -> void:
	routes.push_front({"p": p, "k": kind})
	if routes.size() > 150: routes.pop_back()

## How many people one of the n trips of a day stands for. It grows with the town: a small one never drowns in cars.
static func commuters(people: int, n: int, luck := .5) -> int: return clampi(int(people / (n * 170.0) * (1 + minf(people / 60000.0, 1)) + luck), 0, MOST)
const MOST := 90
## A few people a day stand for all the others.
func commute(s: Sim) -> void:
	if homes.is_empty() or works.is_empty(): return
	var n := clampi(s.units[0] / 120 + 1, 1, 5) + mini(s.units[0] / 10000, 7); var load := commuters(s.units[0], n, s.rng.randf())
	for k in n:
		var o := homes[s.rng.randi_range(0, homes.size() - 1)]
		if s.anchor[o] != o or not s.stage[o]: continue
		var to := _nearest(s, o, works, 4)
		if to < 0 or s.anchor[to] != to: continue
		var a := front(s, o); var b := front(s, to)
		if a < 0 or b < 0: continue
		if dirty or s.goals_dirty: build(s)
		var line := ride(s, a, b)
		if line >= 0: s.riders += s.crowd(o) * 4; s.lines[line].load = s.lines[line].get("load", 0) + s.crowd(o) * 4; continue
		var p := way(s, a, b)
		if stuck(s, p) > 3: # who stands in a jam every day looks for work closer to home
			var other := _nearest(s, o, works, 8); var c := front(s, other) if other >= 0 and s.anchor[other] == other else -1
			var q := way(s, a, c) if c >= 0 else PackedInt32Array()
			if q and stuck(s, q) < stuck(s, p): p = q
		if p.is_empty(): continue
		if s.look(o) == "rad" and p.size() < 40 and s.rng.randf() < .5: show_route(p, "bike"); continue
		if load: drive(s, p, load, "car")
		else: show_route(p, "car")

static func stuck(s: Sim, p: PackedInt32Array) -> int: # jammed cells on a way
	var n := 0; var size := Sim.N * Sim.N
	for j in p: if j < size and s.traffic[j] > JAM: n += 1
	return n

## The line that takes somebody from street a to street b, or -1 when they rather drive.
func ride(s: Sim, a: int, b: int) -> int:
	var from: Array = near.get(a, []); var to: Array = near.get(b, [])
	if from.is_empty() or to.is_empty(): return -1
	for l in from:
		var good: float = KINDS[s.lines[l].kind].ride * s.fund("transit") + (.2 if s.lines[l].get("free") else 0.0)
		if l in to: return l if s.rng.randf() < good else -1
		for e in friends.get(l, []): if e in to: return l if s.rng.randf() < good * .7 else -1
	return -1

# --- goods ----------------------------------------------------------------

## Farms, sawmills and factories send lorries to the shops once a month. A shop behind a jam stays empty.
func deliver(s: Sim, d := -1) -> void: # a few lorries a day, all at once without a day
	if d == 3 or d < 0: # who gets a lorry this month: the empty shops first, then one after the other
		for i in s.bare.keys(): if s.anchor[i] != i or not s.stage[i] or s.kind(i) != 1: s.bare.erase(i)
		if s.residents() < 500: s.bare.clear(); todo = []; return
		todo = s.bare.keys().slice(0, 16); from_ = plants.duplicate()
		for n in mini(shops.size(), 30): turn = (turn + 1) % shops.size(); if not s.bare.has(shops[turn]): todo.append(shops[turn])
		for e in s.doors: if Sim.is_road(s.tile[s.doors[e]]): from_.append(s.doors[e])
		from_.append_array(PackedInt32Array(s.sites("harbor")))
		if from_.is_empty() and shops: s.say("nogoods", "Unsere Läden bekommen keine Waren. Industrie, ein Hafen oder eine Straße zum Kartenrand hilft.", -1, 12); todo = []
	for n in 3 if d >= 0 else todo.size():
		if todo.is_empty(): return
		_lorry(s, todo.pop_front())
var todo := []
var cut_off := {} ## shops that no street leads to
var turn := 0
var from_ := PackedInt32Array()
func _lorry(s: Sim, i: int) -> void:
	if s.anchor[i] != i or not s.stage[i] or s.state[i] != Sim.OK or s.kind(i) != 1: return
	var to := front(s, i); var p := PackedInt32Array(); var jam := 0
	if to < 0: return
	for n in 3: # when the first way is jammed, other suppliers try
		var o := _nearest(s, i, from_, 5)
		if o < 0: return
		p = way(s, o if s.anchor[o] < 0 else front(s, o), to); jam = stuck(s, p)
		if p and (jam < 6 or jam * 2 <= p.size()): break
	if p.is_empty() or jam > 5 and jam * 2 > p.size():
		if not s.bare.has(i): s.bare[i] = s.month()
		if p: cut_off.erase(i)
		else: cut_off[i] = true
		if s.bare.size() > 2: s.say("bare", "Der Lieferwagen steht im Stau. Unsere Regale sind leer!" if p else "Zu uns führt keine Straße für den Lieferwagen.", i, 8)
	else: s.bare.erase(i); cut_off.erase(i); drive(s, p, 2, "van")

## The dustcarts: one round a day in a small town, more in a big one.
func collect(s: Sim) -> void:
	if homes.is_empty(): return
	var from := s.sites("dump") + s.sites("burn")
	if from.is_empty(): return
	for n in clampi(s.units[0] / 1500 + 1, 1, 3):
		var o := homes[s.rng.randi_range(0, homes.size() - 1)]
		if s.anchor[o] != o or not s.stage[o]: continue
		var to := front(s, o); var c := s.haul[to] - 1 if to >= 0 else -1; var best := -1; var far := INF
		if c < 0 or c > s.haul_max: continue
		for q in from: var e := s._middle(q).distance_squared_to(s._middle(o)); if e < far: far = e; best = q
		var p := way(s, front(s, best), to)
		if p: drive(s, p, 1, "waste")

# --- lines ------------------------------------------------------------------

## Way between two stops: along the streets and never over the motorway, the metro digs straight.
func leg(s: Sim, kind: String, a: int, b: int) -> PackedInt32Array:
	if kind != "metro":
		if dirty or s.goals_dirty: build(s)
		for k in s.ramps: for r in s.ramps[k]: if net.has_point(r): net.set_point_disabled(r, true)
		var p := way(s, a, b)
		for k in s.ramps: for r in s.ramps[k]: if net.has_point(r): net.set_point_disabled(r, false)
		return p if p else PackedInt32Array(Array(way(s, a, b)).filter(func(i): return i < Sim.N * Sim.N)) # no other way: only the streets count
	var out := PackedInt32Array(); var u := Vector2(a / Sim.N, a % Sim.N); var v := Vector2(b / Sim.N, b % Sim.N); var n := maxi(1, int(maxf(absf(u.x - v.x), absf(u.y - v.y))))
	for k in n + 1: var q := u.lerp(v, k / float(n)); out.append(Sim.at(roundi(q.x), roundi(q.y)))
	return out
## All cells of a line, there and back for circles, one way for the rest.
func course(s: Sim, kind: String, stops: Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	for n in range(1, stops.size()):
		var p := leg(s, kind, stops[n - 1], stops[n])
		if p.is_empty(): return PackedInt32Array()
		out.append_array(p if out.is_empty() else p.slice(1))
	return out
func line_cost(s: Sim, kind: String, stops: Array) -> int:
	var p := course(s, kind, stops); return stops.size() * KINDS[kind].stop + p.size() * KINDS[kind].way
func _home(s: Sim, line: Dictionary) -> PackedInt32Array:
	var r: Array = line.stops.duplicate(); r.reverse(); var p := course(s, line.kind, r)
	if p.is_empty(): p = line.way.duplicate(); p.reverse()
	return p
func _lines(s: Sim) -> void: # who can use which line, and are the streets still there?
	near = {}; friends = {}; var n := Sim.N
	for l in s.lines.size():
		var line: Dictionary = s.lines[l]; line.way = course(s, line.kind, line.stops); var lanes := 0
		if line.way.is_empty(): s.say("line%d" % l, "Die %s %s ist unterbrochen. Eine Straße fehlt." % [KINDS[line.kind].name, line.name], line.stops[0], 12); continue
		line.back = _home(s, line)
		for i in line.way: lanes += 1 if s.lane[i] == 8 else 0
		line.free = line.kind == "bus" and lanes * 2 > line.way.size()
		for i in line.stops:
			for x in range(maxi(0, i / n - REACH), mini(n, i / n + REACH + 1)):
				for y in range(maxi(0, i % n - REACH), mini(n, i % n + REACH + 1)):
					var j := x * n + y
					if s.tile[j] >= Sim.ROAD and Sim.is_road(s.tile[j]):
						var e: Array = near.get_or_add(j, [])
						if l not in e: e.append(l)
	for j in near:
		if near[j].size() > 1:
			for x in near[j]:
				for y in near[j]:
					if x != y: var e: Array = friends.get_or_add(x, []); if y not in e: e.append(y)
