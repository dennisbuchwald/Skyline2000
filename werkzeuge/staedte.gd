extends SceneTree
## Builds the ready-made cities from a plan (water, quarters, landmarks) and lets them live for a while, by the rules of the game.
## godot --headless --path spiel --script werkzeuge/staedte.gd -- CITY OUT_DIR [MONTHS]
const P := 7 ## a street every seven cells, blocks of 6 x 6 in between
const K := 36 ## blocks per side
const MAINS := 4 ## every fourth street is a main street
var s: Sim; var c: Dictionary; var r := RandomNumberGenerator.new(); var noise := FastNoiseLite.new()
var kind := {} ## block -> what grows there
var area := {} ## block -> number of its quarter
var bad := {}
var strip := {} ## rows and columns of blocks below the motorway

func _init() -> void:
	var a := OS.get_cmdline_user_args(); var plans = load(get_script().resource_path.get_base_dir() + "/staedte_plan.gd"); c = plans.get_plan(a[0]) if a[0] in plans.DRAWN else from_map(a[0]); var t := Time.get_ticks_msec()
	r.seed = hash(a[0]); seed(hash(a[0])); noise.seed = r.seed & 0xffff; noise.frequency = .02; noise.fractal_octaves = 3
	s = Sim.new(ground(), r.seed); s.rich = true; s.money = Sim.RICH; s.all_unlocked = true; s.disasters = false; s.title = c.title; s.founded = true
	quarters(); streets(); motorway(); rails(); landmarks(); services(); pumps(); nature(); fill(); transit()
	print("built in ", Time.get_ticks_msec() - t, " ms  problems ", bad); report("neu")
	var months := int(a[2]) if a.size() > 2 else 36
	for m in months:
		for d in 25: s.tick()
		if m == 3: for g in s.wits.size(): s.wits[g] = maxf(s.wits[g], 105) # people who went to school long before
		if m == 1: for d in s.doors: s.sign_treaty(d, ["people", "guests", "goods"][d % 3])
		if m % 12 == 11 or m < 3: report("Monat %d" % (m + 1))
		if m == 1 and s.power_use < s.residents() * .08: print("DUNKEL: the power plant has no street")
	finish(); report("fertig"); picture(a[1] + "/" + a[0] + ".png"); s.save(a[1] + "/" + a[0] + ".sav"); pack(a[1] + "/" + a[0]); print("fertig nach ", (Time.get_ticks_msec() - t) / 1000, " s"); quit()

## Where the view starts: the middle, a little towards the best known sight.
func look() -> Array:
	if c.has("look"): return c.look
	if not c.has("grid") or s.names.is_empty(): return c.view.slice(0, 2)
	var i: int = s.names.keys()[0]; for k in s.names: if s.names[k][1] == c.marks[0][3]: i = k
	var p := Vector2(i / 256, i % 256); var far := p.distance_to(c.center); p = p.lerp(c.center, clampf((far - 10) / 34, .1, .85)); return [int(p.x), int(p.y)]
## The small file for the game and what the start menu says about it.
func pack(path: String) -> void:
	var raw := FileAccess.get_file_as_bytes(path + ".sav"); var f := FileAccess.open_compressed(path + ".stadt", FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); f.store_buffer(raw); f.close()
	FileAccess.open(path + ".json", FileAccess.WRITE).store_string(JSON.stringify({"people": s.residents(), "at": look(), "zoom": c.view[2]}))

## A plan that werkzeuge/karten.py made from map data.
## Towns with little industry shrink, so houses at the edge turn into work until every seventh block has jobs.
func work_for_all(d: Dictionary) -> void:
	var homes := []; var all := 0; var work := 0
	for x in d.grid.size(): for y in d.grid[x].length(): var g: String = d.grid[x][y]; all += int(g in "octhwi"); work += int(g == "i"); if g == "w": homes.append(Vector2i(x, y))
	while work < all * .145 and homes:
		var best := 0; var most := -INF
		for n in homes.size():
			var b: Vector2i = homes[n]; var near := 0
			for w in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: var o: Vector2i = b + w; near += int(o.x >= 0 and o.y >= 0 and o.x < d.grid.size() and o.y < d.grid[0].length() and d.grid[o.x][o.y] == "i")
			var score := minf((Vector2(b) * P + Vector2(3, 3)).distance_to(d.center), 90) + near * 30
			if score > most: most = score; best = n
		var q: Vector2i = homes[best]; var l: String = d.grid[q.x]; d.grid[q.x] = l.left(q.y) + "i" + l.substr(q.y + 1); homes.remove_at(best); work += 1
func from_map(k: String) -> Dictionary:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir() + "/karten/%s.json" % k)); d.erase("ring") if d.ring == null else null
	d.center = Vector2(d.center[0], d.center[1]); d.metro = d.metro.map(func(q): return q.map(func(p): return Vector2(p[0], p[1]))); d.areas = d.areas.map(func(q): return [q[0], q[1], q[2], 30, "", q[3]]); d.parks = []; d.people = 4000
	work_for_all(d)
	for l in d.grid: for g in l: d.people += {"o": 250, "c": 300, "t": 370, "h": 560, "w": 190}.get(g, 0)
	if d.get("small", false): d.people = d.people * 3 / 5
	d.plants = ["fusion", "fusion"] if d.people > 110000 else ["fusion"]; d.airports = 2 if d.people > 90000 else 1; d.pumps = d.people / 850
	return d

func report(w: String) -> void:
	var jam := 0; var ways := 0; var ruin := 0; var houses := 0
	for i in Sim.N * Sim.N:
		if s.tile[i] >= Sim.ROAD and Sim.is_road(s.tile[i]): ways += 1; jam += int(s.traffic[i] > 110)
		if s.anchor[i] == i and s.stage[i]: houses += 1; ruin += int(s.state[i] == Sim.ABANDONED)
	print("%s: %d Einw. Jobs %s Grenzen %s Nachfrage %s Wunsch %s Zufr. %d %s Strom %d/%d Wasser %d/%d Stau %d%% von %d, leer %d von %d, Haushalt %s Muell %.2f Bildung %d Gaeste %d" % [w, s.residents(), s.units, s.caps, s.demand.map(func(q): return int(q)), s.wish.map(func(q): return int(q)), s.approval, s.complaints, s.power_use, s.power_max, s.water_use, s.water_max, 100 * jam / maxi(ways, 1), ways, ruin, houses, s.forecast().total, s.litter, s.eq, s.guests])

# --- the ground -----------------------------------------------------------

func ground() -> Dictionary:
	if c.has("water"): return ground_of_map()
	var n := 256; var e := n + 1; MapMaker.N = n; MapMaker.E = e; var wet := PackedByteArray(); wet.resize(n * n); var corner := PackedByteArray(); corner.resize(e * e); var tree := PackedByteArray(); tree.resize(n * n); var fine := FastNoiseLite.new(); fine.seed = 7; fine.frequency = .09
	for x in n:
		for y in n:
			var p := Vector2(x + .5, y + .5); var w := false; var shake := noise.get_noise_2d(x * 3, y * 3) * 1.2; var bent := p + Vector2(noise.get_noise_2d(x * 2, y * 2 + 500), noise.get_noise_2d(x * 2 + 500, y * 2)) * 11
			for q in c.get("rivers", []): # [width, points]
				if w: break
				for k in q[1].size() - 1:
					if Geometry2D.get_closest_point_to_segment(p, q[1][k], q[1][k + 1]).distance_to(p) < q[0] / 2.0 + (shake if q[0] > 3 else 0.0): w = true; break
			for q in c.get("lakes", []): w = w or Vector2((x - q[0]) / q[2], (y - q[1]) / q[3]).length() < 1 + shake * .12 # [x, y, half width, half height]
			for q in c.get("waters", []): w = w or Geometry2D.is_point_in_polygon(bent, q)
			for q in c.get("land", []): if Vector2((bent.x - q[0]) / q[2], (bent.y - q[1]) / q[3]).length() < 1: w = false
			wet[x * n + y] = int(w)
	for x in e:
		for y in e:
			var h := 0.0
			for q in c.get("hills", []): h = maxf(h, q[3] * clampf(1.15 - Vector2(x - q[0], y - q[1]).length() / q[2] + noise.get_noise_2d(x * 2, y * 2) * .35, 0, 1))
			corner[x * e + y] = 4 + int(h)
	corner = MapMaker._spread(MapMaker._spread(MapMaker._spread(MapMaker._spread(corner, false), true), true), false); MapMaker._settle(corner, wet)
	for i in n * n:
		if wet[i]: continue
		var v := noise.get_noise_2d(i / n * 1.5 + 900, i % n * 1.5) + fine.get_noise_2d(i / n, i % n) * .4 + (corner[i / n * e + i % n] - 4) * .04
		if v > .12: tree[i] = clampi(1 + int((v - .12) * 16), 1, 7)
		elif r.randf() < .02: tree[i] = 1
	return {"corner": corner, "wet": wet, "tree": tree, "size": n}

func ground_of_map() -> Dictionary:
	var n := 256; var e := n + 1; MapMaker.N = n; MapMaker.E = e; var wet := PackedByteArray(); wet.resize(n * n); var corner := PackedByteArray(); corner.resize(e * e); var tree := PackedByteArray(); tree.resize(n * n)
	for i in n * n: wet[i] = int(c.water[i / n][i % n] == "~")
	for i in e * e: corner[i] = 4 + c.hills[i / e].unicode_at(i % e) - 97
	corner = MapMaker._spread(MapMaker._spread(MapMaker._spread(MapMaker._spread(corner, false), true), true), false); MapMaker._settle(corner, wet)
	for i in n * n:
		if wet[i]: continue
		var w: String = c.wood[i / n][i % n]; var v := noise.get_noise_2d(i / n * 1.5 + 900, i % n * 1.5)
		if w == "5": tree[i] = clampi(4 + int((v + .3) * 5), 2, 7)
		elif w == "6": tree[i] = 1 if i % n % 2 else 0 # rows of vines
		elif v > .26: tree[i] = clampi(1 + int((v - .2) * 9), 1, 5)
		elif r.randf() < .02: tree[i] = 1
	return {"corner": corner, "wet": wet, "tree": tree, "size": n}

func quarters() -> void:
	s.districts = []
	for q in c.areas: s.districts.append({"name": q[0], "quiet": false, "relief": false}); if q.size() > 5 and q[5]: s.districts.back().look = q[5]
	for x in K:
		for y in K:
			var p := Vector2(x * P + 3.5, y * P + 3.5); var best := 1.0 + noise.get_noise_2d(p.x, p.y) * .22; var found := -1
			for n in c.areas.size():
				var q: Array = c.areas[n]; var d: float = p.distance_to(Vector2(q[1], q[2])) / q[3]
				if d < best: best = d; found = n
			var b := Vector2i(x, y); kind[b] = "field" if found < 0 else c.areas[found][4]
			if c.has("grid"):
				var far := 34.0; found = -1; kind[b] = {".": "field", "p": "park", "o": "old", "c": "core", "t": "town", "h": "tall", "w": "home", "i": "work"}[c.grid[x][y]]
				if kind[b] != "field": for n in c.areas.size(): var g: float = p.distance_to(Vector2(c.areas[n][1], c.areas[n][2])); if g < far and (c.areas[n][5] != "alt" or g < 16 or kind[b] == "old"): far = g; found = n # the old town stays small
			if found >= 0: area[b] = found
			for q in c.get("parks", []): if Vector2((p.x - q[0]) / q[2], (p.y - q[1]) / q[3]).length() < 1: kind[b] = "park"
			var dry := 0
			for k in 36: dry += int(not s.wet[cell(b) + k / 6 * 256 + k % 6] and not s.slope[cell(b) + k / 6 * 256 + k % 6])
			if dry < 8: kind[b] = "field"
func cell(b: Vector2i) -> int: return (b.x * P + 1) * 256 + b.y * P + 1
func built(x: int, y: int) -> bool: return kind.get(Vector2i(x, y), "field") not in ["field", "park"]
func what(x: int, y: int) -> String: return kind.get(Vector2i(x, y), "field")

# --- streets --------------------------------------------------------------

func streets() -> void:
	var n := 256
	for k in K + 1: # k is the number of the street, e the piece along it
		for e in K:
			for way in 2:
				var one := what(k, e) if way else what(e, k); var two := what(k - 1, e) if way else what(e, k - 1); var some := one not in ["field", "park"] or two not in ["field", "park"]; var big := k % MAINS == 0
				if not (some or big and "park" in [one, two]): continue
				if not big and way == 0 and k % 2 and one in ["home", "work"] and two in ["home", "work"]: continue # longer blocks on the outskirts
				var t := Sim.MAIN if big else Sim.AVENUE if one in ["core", "old", "tall"] or two in ["core", "old", "tall"] else Sim.QUIET if one == "home" and two == "home" else Sim.ROAD
				for f in P + 1: var i := (k * P) * n + e * P + f if way else (e * P + f) * n + k * P; way_on(i, t)
	for d in 4: # the roads to the neighbours
		var at_ := int(c.exits[d]) * P
		for f in n:
			var i: int = [(n - 1 - f) * n + at_, f * n + at_, at_ * n + f, at_ * n + n - 1 - f][d]
			if s.tile[i] >= Sim.ROAD: break
			way_on(i, Sim.MAIN)
	country(); bridges(); prune()
	for b: Vector2i in kind:
		if kind[b] != "field" and not range(36).any(func(k): return s.road_near(cell(b) + k / 6 * 256 + k % 6, 2) >= 0): kind[b] = "field" # no street ever came here
func way_on(i: int, t: int) -> void:
	if s.wet[i] or s.slope[i] or s.tile[i] == Sim.MAIN: return
	if t == Sim.QUIET and s.tile[i] >= Sim.ROAD or t == Sim.ROAD and s.tile[i] == Sim.AVENUE: return
	s.tile[i] = t
## Main streets go on through the fields to the next quarter.
func country() -> void:
	var n := 256
	for k in range(0, K + 1, MAINS):
		for way in 2:
			var from := -1
			for f in n:
				var i := k * P * n + f if way else f * n + k * P
				if s.tile[i] < Sim.ROAD: continue
				if from >= 0 and f - from > 1 and f - from < maxi(52, c.get("bridge", 20) + 20):
					var gap := range(from + 1, f).map(func(g): return k * P * n + g if way else g * n + k * P); var run := 0; var ok := true
					for j in gap: run = run + 1 if s.wet[j] else 0; ok = ok and not s.slope[j] and run <= c.get("bridge", 20)
					if ok: for j in gap: way_on(j, Sim.MAIN)
				from = f
func bridges() -> void:
	var n := 256; var most: int = c.get("bridge", 20)
	for k in K + 1:
		for way in 2:
			var from := -1
			for f in n:
				var i := k * P * n + f if way else f * n + k * P
				if s.tile[i] >= Sim.ROAD and not s.wet[i]:
					if from >= 0 and f - from > 1 and f - from - 1 <= most and (k % MAINS == 0 or k % 2 == 0 and f - from < 8):
						var ok := true; var gap := []
						for g in range(from + 1, f): var j := k * P * n + g if way else g * n + k * P; ok = ok and s.wet[j] > 0 and s.tile[j] < Sim.ROAD; gap.append(j)
						for j in gap: for d in [2, 3] if not way else [0, 1]: var q := Sim.step(j, d); ok = ok and (q < 0 or s.tile[q] < Sim.ROAD or not s.wet[q])
						if ok: for j in gap: s.tile[j] = Sim.MAIN if k % MAINS == 0 else Sim.ROAD
					from = f
func prune() -> void: # no dead ends and no streets without a way to the rest
	var n := 256; var ends := []
	for i in n * n: if s.tile[i] >= Sim.ROAD: ends.append(i)
	while ends:
		var i: int = ends.pop_back()
		if s.tile[i] < Sim.ROAD or i / n in [0, n - 1] or i % n in [0, n - 1]: continue
		var near := []
		for d in 4: var j := Sim.step(i, d); if j >= 0 and s.tile[j] >= Sim.ROAD: near.append(j)
		if near.size() < 2: s.tile[i] = 0; ends.append_array(near)
	var seen := {}; var best := {}
	for i in n * n:
		if s.tile[i] < Sim.ROAD or seen.has(i): continue
		var part := {i: true}; var queue := [i]; seen[i] = true
		while queue:
			var q: int = queue.pop_back()
			for d in 4: var j: int = Sim.step(q, d); if j >= 0 and s.tile[j] >= Sim.ROAD and not seen.has(j): seen[j] = true; part[j] = true; queue.append(j)
		if part.size() > best.size(): best = part
	for i in seen: if not best.has(i): s.tile[i] = 0

func motorway() -> void:
	if not c.has("ring"): return
	var g: Array = c.ring.map(func(q): return int(q)); var n := 256; var spots_ := [] # [left, top, right, bottom] in odd block numbers
	var line := func(way: int, k: int, from: int, to: int):
		strip[[way, k]] = [from, to]
		for f in range(from, to, 2):
			for u in 2:
				for v in 2: var i := (k * P + 3 + u) * n + f + v if way else (f + u) * n + k * P + 3 + v; if s.tile[i] < Sim.ROAD: s.tile[i] = 0
			s.high[((k * P + 3) / 2) * Sim.M + f / 2 if way else f / 2 * Sim.M + (k * P + 3) / 2] = 1
		for m in range(0, K + 1, MAINS / 2): if m * P > from and m * P < to: spots_.append([way, k, m * P])
	line.call(1, g[0], 0, g[3] * P + 5); line.call(1, g[2], g[1] * P + 3, n); line.call(0, g[1], g[0] * P + 3, n); line.call(0, g[3], 0, g[2] * P + 5)
	s.goals_dirty = true; var last := {}
	for q in spots_: # ramps next to the streets that pass below
		for side_ in [[2, -1], [5, 1]]:
			var a: int = q[1] * P + side_[0]; var b: int = q[2] + side_[1]; var i: int = a * n + b if q[0] else b * n + a; var j: int = a * n + q[2] if q[0] else q[2] * n + a
			if s.tile[j] >= Sim.ROAD and absi(last.get([q[0], q[1], side_[0]], -99) - q[2]) > 20: if do("ramp", i, i): last[[q[0], q[1], side_[0]]] = q[2]
func under(b: Vector2i) -> bool:
	for q in strip: if (b.x if q[0] else b.y) == q[1] and (b.y if q[0] else b.x) * P + 6 >= strip[q][0] and (b.y if q[0] else b.x) * P < strip[q][1]: return true
	return false

func rail_rows() -> Array: return c.get("rails", []).map(func(q): return q.map(func(v): return int(v)))
func rails() -> void:
	var n := 256
	for q: Array in rail_rows(): # [along a or b, block row, first, last block]
		for f in range(q[2] * P, mini(n, q[3] * P + 4)):
			var i: int = f * n + q[1] * P + 3 if q[0] == 0 else (q[1] * P + 3) * n + f; var t := s.tile[i]
			if s.slope[i]: continue
			s.tile[i] = (Sim.CROSS_B if q[0] == 0 else Sim.CROSS_A) if t >= Sim.ROAD and Sim.is_road(t) else Sim.RAIL
	for q: Array in rail_rows():
		var stop := -99
		for k in range(q[2], q[3]):
			var b := Vector2i(k, q[1]) if q[0] == 0 else Vector2i(q[1], k)
			if built(b.x, b.y) and k - stop >= 4 and some("station", b, 2, 4 if q[0] == 0 else 0): stop = k

# --- buildings ------------------------------------------------------------

func do(t: String, from: int, to: int, o := {}) -> bool:
	var p := s.plan(t, from, to, o); var ok := s.apply(p); s.history.clear()
	if not ok: var w := t + ": " + str(p.get("msg", "")); bad[w] = bad.get(w, 0) + 1
	return ok
## The first place in this block where it fits.
func some(t: String, b: Vector2i, x0 := 0, y0 := 0, near := 9, front := false) -> bool:
	var z: int = Sim.THINGS[t].size; var rows := range(x0, 7 - z)
	if front: rows.reverse() # the corner that faces the player
	for x: int in rows:
		for y in range(y0, 7 - z):
			var free := true; var o := cell(b) + x * 256 + y
			for u in z: for v in z: var j := o + u * 256 + v; free = free and s.anchor[j] < 0 and not s.wet[j] and not s.over(j) and (s.tile[j] == 0 or Sim.is_tree(s.tile[j]))
			if free and near < 9 and not range(z * z).any(func(k): return s.road_near(o + k / z * 256 + k % z, near) >= 0 and not s.slope[o + k / z * 256 + k % z]): free = false
			if free: var i := o + z / 2 * 256 + z / 2; if do(t, i, i): last_at = s.anchor[i]; return true
	return false
var last_at := -1
const LOW := ["kirche", "schloss", "burg", "gabel", "statue", "museum", "hall", "brandenburg", "kolosseum", "windmuehle", "neuschwanstein", "elphi", "zoo", "college"] ## sights that towers would hide
var calm := {} ## blocks around them where houses stay low
func landmarks() -> void:
	for q in c.marks: # [what, x, y], in the nearest block with room
		var b := Vector2i(int(q[1]) / P, int(q[2]) / P); var done := false
		for far in 9:
			for x in range(-far, far + 1):
				for y in range(-far, far + 1):
					if done or maxi(absi(x), absi(y)) != far: continue
					var g := b + Vector2i(x, y)
					if g.x < 0 or g.y < 0 or g.x >= K or g.y >= K or under(g): continue
					done = some(q[0], g, 0, 0, 1, c.has("grid")); if done and q[0] in LOW and c.has("grid"): calm[g] = q[0]; for w in [Vector2i(1, 0), Vector2i(0, -1), Vector2i(1, -1)]: if not calm.has(g + w): calm[g + w] = ""
			if done: break
		if not done: print("kein Platz: ", q)
		elif q.size() > 3 and q[3]: s.names[last_at] = [q[0], q[3]]
	for q in c.get("parks", []): # meadows and big parks inside the green
		for b: Vector2i in kind: if kind[b] == "park" and not under(b) and Vector2((b.x * P + 3.5 - q[0]) / q[2], (b.y * P + 3.5 - q[1]) / q[3]).length() < .8 and r.randf() < .3: some("bigpark", b)

## Spreads things evenly: always where the next one of its kind is far away.
func spread(t: String, count: int, kinds: Array, both := "") -> void:
	var list := []; var have := []
	for b: Vector2i in kind: if kind[b] in kinds and not under(b): list.append(b)
	for i in 256 * 256: if s.anchor[i] == i and not s.stage[i] and s.thing_at(i) == t: have.append(Vector2i(i / 256 / P, i % 256 / P)); count -= 1
	while count > 0:
		var best = null; var far := -1.0
		for b in list:
			var d := 99.0
			for h in have: d = minf(d, Vector2(b).distance_to(Vector2(h)))
			if have.is_empty(): d = 50 - Vector2(b).distance_to(Vector2(c.center) / P)
			if d + r.randf() * .9 > far: far = d; best = b
		if best == null: return
		if some(t, best, 0, 0, 1 if t == "fusion" else 9): have.append(best); count -= 1
		if both: some(both, best)
		list.erase(best)
func services() -> void:
	var f: float = c.get("people", 120000) / 1000.0; var town := ["town", "tall", "home", "old", "core"]
	for q in c.get("plants", ["fusion", "fusion"]): spread(q, 1 + s.sites(q).size(), ["work"])
	spread("airport", c.get("airports", 2), ["work"]); spread("clean", int(f / 20) + 2, ["work"]); spread("burn", int(f / 22) + 2, ["work"])
	spread("police", int(f / 4) + 4, town, ""); spread("fire", int(f / 9) + 3, town); spread("school", int(f / 6) + 3, town); spread("hospital", int(f / 5) + 2, town); spread("college", int(f / 20) + 1, ["town", "tall", "core"])
	spread("bus", int(f / 7), town); if c.get("subway", true): spread("metro", int(f / 5), ["core", "old", "tall", "town"])
	spread("kirche", int(f / 14) + 1, ["old", "town", "home"]); spread("bigpark", int(f / 5), town); spread("prison", 1, ["work"]); spread("library", 3, town); spread("museum", 4, ["core", "old", "town"]); spread("stadium", 2, ["town", "tall"]); spread("zoo", 2, ["town", "home"]); spread("hotel", int(f / 10), ["core", "old"]); spread("tower", int(f / (2.0 if c.has("grid") else 2.6)), ["home", "work", "town"])
func shore(i: int) -> int:
	var n := 0
	for x in range(-1, 2): for y in range(-1, 2): var j := Sim.at(i / 256 + x, i % 256 + y); n += int(j >= 0 and s.wet[j] > 0)
	return n
func bare(i: int) -> bool: return not s.wet[i] and not s.slope[i] and s.anchor[i] < 0 and not s.over(i) and (s.tile[i] == 0 or Sim.is_tree(s.tile[i]))
## Waterworks where the town ends, promenades where people stroll.
func pumps() -> void:
	var left: int = c.get("pumps", 70); var seen := 0
	for turn in 2:
		for b: Vector2i in kind:
			if under(b) or kind[b] not in (["work", "home"] if turn == 0 else ["core", "old", "town", "tall"]): continue
			for k in 49:
				var i := cell(b) + k / 7 * 256 + k % 7
				if Sim.at(b.x * P + 1 + k / 7, b.y * P + 1 + k % 7) < 0 or not bare(i) or shore(i) < 2 or s.road_near(i, 2 if turn == 0 else 4) < 0: continue
				if turn == 0: if left > 0 and shore(i) >= 3 and seen % 3 != 2 and do("pump", i, i): left -= 1
				elif do("promenade", i, i): pass
				seen += 1
func nature() -> void:
	for q in c.get("wind", []): # rows of windmills in the fields
		for k in 6: var i := Sim.at(q[0] + k * q[2], q[1] + k * q[3]); if i >= 0 and bare(i): do("wind", i, i)

const SHARE := { ## what the blocks of a quarter are for: homes, shops, offices; the rest is industry
	"core": [.16, .36, .48], "center": [.72, .28, 0.0], "low": [.8, .2, 0.0], "old": [.5, .42, .08], "town": [.66, .22, .12], "tall": [.72, .18, .1], "home": [.9, .1, 0.0], "work": [0.0, .1, .1]}
func fill() -> void:
	var want := {}; var got := {}; var shores := []
	for b: Vector2i in kind: if kind[b] == "field" and [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].any(func(d): return built(b.x + d.x, b.y + d.y) and what(b.x + d.x, b.y + d.y) != "home"): shores.append(b)
	for b in shores: kind[b] = "park" # no bare meadow between the town and the water
	for b: Vector2i in kind: if built(b.x, b.y): want[kind[b]] = want.get(kind[b], 0) + 1
	print("Bloecke ", want)
	for b: Vector2i in kind:
		var q: String = kind[b]
		if c.has("grid") and q == "tall" and range(9).any(func(n): return kind.get(b + Vector2i(n / 3 - 1, n % 3 - 1), "") == "old"): q = "center" # no towers next to the old town
		if c.get("small", false): # a small town: no offices downtown, gardens between the houses
			if q in ["core", "tall"]: q = "center"
			if q == "home" and (b.x * 7 + b.y * 3) % 5 < 2: q = "park"
		if area.has(b): for k in 49: var i := Sim.at(b.x * P + k / 7, b.y * P + k % 7); s.district[i] = area[b] + 1 if not s.wet[i] else 0
		if q == "field": continue
		if q == "park" or under(b) or calm.get(b, "") == "gabel": green(b); continue
		if calm.has(b) and q in ["town", "core", "tall", "home"]: q = "low"
		elif c.has("grid") and (q == "town" or q == "center"): q = "low" if c.get("small", false) else "center"
		var busy := b.x % MAINS in [0, 3] and b.y % MAINS in [0, 3]; var share: Array = c.get("share", SHARE).get(q, SHARE[q]); var best := 0; var least := INF
		for k in 4: # keep the shares while going along, shops like the big crossings
			var part: float = share[k] if k < 3 else 1.0 - share[0] - share[1] - share[2]
			if part <= .001: continue
			var score: float = (got.get([q, k], 0) + r.randf() * 1.5) / part / (1.6 if k == 1 and busy else 1.0)
			if score < least: least = score; best = k
		got[[q, best]] = got.get([q, best], 0) + 1
		block_(b, [0, 1, 3, 2][best], {"home": 0, "old": 1, "town": 1, "center": 1, "low": 0}.get(q, 2), q)
func green(b: Vector2i) -> void:
	for k in 49:
		var i := Sim.at(b.x * P + k / 7, b.y * P + k % 7)
		if bare(i) and r.randf() < (.62 if kind[b] == "park" else .4): s.tile[i] = r.randi_range(6, 11)
		elif bare(i): s.tile[i] = 0
func block_(b: Vector2i, k: int, g: int, q: String) -> void:
	if c.get("small", false) and k == 3: k = 1 # offices are always towers, small towns have shops instead
	var open := {}; var d: float = Vector2(b.x * P + 3, b.y * P + 3).distance_to(Vector2(c.center)) / c.get("tall", 50.0)
	if c.has("grid") and k != 2 and (not c.towers or d < .45): g = mini(g, 1) # glass towers only where there are some, and not in the old middle
	var z := Sim.zone_for(k, g)
	for n in 49:
		var i := Sim.at(b.x * P + n / 7, b.y * P + n % 7)
		if i >= 0 and bare(i) and (n / 7 and n % 7 or true) and s.road_near(i) >= 0: open[i] = true
		elif i >= 0 and bare(i): s.tile[i] = r.randi_range(6, 9)
	for i in open: s.tile[i] = 0; s.zone[i] = z
	var top: int = 1 if k == 0 and g == 0 else 3 if k == 1 or g == 1 and k == 0 or q == "old" else 4
	for size in range(3, 0, -1):
		if size == 3 and top < 4 or size == 2 and top < 2: continue
		for x in range(0, 7): for y in range(0, 7):
			var o := Sim.at(b.x * P + x, b.y * P + y); var ok := x > 0 and y > 0 or size == 1
			for u in size: for v in size: ok = ok and open.has(o + u * 256 + v)
			if not ok or size == 3 and ((x - 1) % 3 or (y - 1) % 3 or r.randf() < .12 + d * .45) or size == 2 and r.randf() < .06 or size == 1 and r.randf() < (.16 if g == 0 and k == 0 else .3): continue
			s._put(o, 4 if size == 3 else 1 if size == 1 else 3 if r.randf() < (.75 if d < .6 else .45) else 2, Sim.OK)
			for u in size: for v in size: open.erase(o + u * 256 + v)
	for i in open:
		s.zone[i] = 0
		if r.randf() < (.35 if q in ["home", "low"] else .5): do("park", i, i)
		else: s.tile[i] = r.randi_range(6, 10)

func transit() -> void:
	s.goals_dirty = true; s.flow.build(s)
	for q in c.get("metro", []): # points of a line, each goes to the nearest street
		var stops := []
		for p in q: var i := street(p); if i >= 0 and i not in stops: stops.append(i)
		if not s.add_line("metro", stops): print("keine U-Bahn: ", q)
	var made := 0
	for k in range(MAINS, K, MAINS): # trams and buses along the main streets
		for way in 2:
			var stops := []
			for e in range(1, K, 2): var p := Vector2i(k * P, e * P) if way else Vector2i(e * P, k * P); var i := p.x * 256 + p.y; if s.tile[i] >= Sim.ROAD and not s.wet[i] and (built(k, e) if way else built(e, k)): stops.append(i)
			if stops.size() > 3 and made < 24 - c.get("metro", []).size() and s.add_line("tram" if made % 2 == 0 else "bus", stops): made += 1
	print("Linien ", s.lines.size())
func street(p: Vector2) -> int:
	var best := -1; var far := 12.0
	for x in range(int(p.x) - 9, int(p.x) + 10): for y in range(int(p.y) - 9, int(p.y) + 10):
		var i := Sim.at(x, y)
		if i >= 0 and s.tile[i] >= Sim.ROAD and Sim.is_street(s.tile[i]) and not s.wet[i] and Vector2(x, y).distance_to(p) < far: far = Vector2(x, y).distance_to(p); best = i
	return best

## A city to take over: no scaffolding, no ruins, money in the bank.
func finish() -> void:
	for i in Sim.N * Sim.N: if s.anchor[i] == i and s.stage[i] and s.state[i] != Sim.OK: s._put(i, s.stage[i], Sim.OK)
	for i in Sim.N * Sim.N: # what never got a street or a line goes
		if s.anchor[i] == i and s.stage[i] and not s.powered[i]:
			for j in range(Sim.N * Sim.N).slice(i, mini(i + 3 * 256, 65536)) if s.side(i) > 1 else [i]: if s.anchor[j] == i and j != i: s._clear(j, false); s.zone[j] = 0; s.tile[j] = r.randi_range(6, 10)
			s._clear(i, false); s.zone[i] = 0; s.tile[i] = 8
		elif s.anchor[i] == i and not s.stage[i] and not s.powered[i] and s.thing_at(i) != "neuschwanstein":
			for x in s.side(i): for y in s.side(i): var j := i + x * 256 + y; if j != i: s._clear(j, false); s.tile[j] = r.randi_range(6, 10)
			s._clear(i, false); s.tile[i] = 8
	for i in Sim.N * Sim.N: if s.zone[i] and s.anchor[i] < 0 and not s.powered[i]: s.zone[i] = 0; s.tile[i] = r.randi_range(6, 10)
	for i: int in s.names.keys(): if s.thing_at(i) != s.names[i][0]: print("weg: ", s.names[i]); s.names.erase(i)
	s.rich = false; s.money = 500000; s.loans = []; s.start = street(Vector2(c.center)); s.slot = ""; s.history.clear(); s.fresh = {}

func picture(path: String) -> void: # the plan seen from above, three pixels per cell
	var im := Image.create(256, 256, false, Image.FORMAT_RGB8)
	for i in 256 * 256:
		var q := Color("3f7fa8") if s.wet[i] else Color("6b8f4e").darkened((s.land[i] - 4) * .05); var t := s.tile[i]
		if s.over(i): q = Color("f0a020")
		elif t == Sim.MAIN: q = Color("ffffff")
		elif t >= Sim.ROAD and Sim.is_road(t): q = Color("c9c9c9")
		elif Sim.is_rail(t): q = Color("402010")
		elif s.stage[i]: q = [Color("3a9a3a"), Color("3060d0"), Color("c8a020"), Color("20b0c0")][s.kind(i)].darkened(s.stage[i] * .09) if s.state[i] == Sim.OK else Color.RED
		elif s.anchor[i] >= 0: q = Color("e040e0")
		elif Sim.is_tree(t): q = Color("2f5a2f")
		im.set_pixel(i / 256, i % 256, q)
	im.resize(1024, 1024, Image.INTERPOLATE_NEAREST); im.save_png(path)
