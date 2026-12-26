extends SceneTree
## A player with a character runs a city for decades on any map: -- STYLE MAP(0-9) LEVEL YEARS SEED SIZE [OUTDIR]
## Styles: careful, miser, green, industry, lazy (stops acting after 8 years), wild (tears down, strikes, flips laws)
var s: Sim; var spots := []; var used := {}; var service := []; var style: String; var r := RandomNumberGenerator.new(); var acts := {}; var bad := {}; var acted := 0; var made := []; var out := ""
const W := 12
const H := 6
func c(a: int, b: int) -> int: return Sim.at(a, b)
func note(k: String) -> void: acts[k] = acts.get(k, 0) + 1; acted += 1
func fail(n: String, info = "") -> void:
	if not bad.has(n): bad[n] = [0, "%s | day %d" % [info, s.day]]
	bad[n][0] += 1
func buy(t: String, a: int, b: int, x := -1, y := -1, opt := {}) -> bool:
	if x < 0: x = a; y = b
	if c(a, b) < 0 or c(x, y) < 0: return false
	var had := s.money; var p := s.plan(t, c(a, b), c(x, y), opt)
	if p.cost > s.money - 200: return false
	var ok := s.apply(p)
	if ok: note(t); if s.money > had: fail("building pays money", [t, had, s.money])
	return ok
func block() -> Vector2i:
	for n in spots.size():
		if used.has(n): continue
		var q: Vector2i = spots[n]; var near := used.is_empty(); var land := 0; var steep := 0; var full := 0
		if c(q.x, q.y) < 0 or c(q.x + W, q.y + H) < 0: used[n] = true; continue
		for x in W + 1:
			for y in H + 1:
				var i := c(q.x + x, q.y + y); land += int(not s.wet[i]); steep += int(s.slope[i] > 0); full += int(s.anchor[i] >= 0); near = near or (y in [0, H] or x in [0, W]) and Sim.is_road(s.tile[i])
		if land < 55 or full > 12: used[n] = true; continue
		if steep > 45 and used.size() < spots.size() * .7: continue # hills come last
		if not near:
			var way := bridge(q)
			if way < 0: continue
			if not buy("road", q.x, q.y, way / Sim.N, way % Sim.N): continue
		used[n] = true
		made.append(q); streets(q); return q
	return Vector2i(-1, -1)
func streets(q: Vector2i) -> void:
	for e in [[0, 0, W, 0], [0, H, W, H], [0, 0, 0, H], [W, 0, W, H]]:
		var gap := false
		for x in range(e[0], e[2] + 1): for y in range(e[1], e[3] + 1): var i := c(q.x + x, q.y + y); gap = gap or not Sim.is_road(s.tile[i]) and s.anchor[i] < 0
		if gap: buy("road", q.x + e[0], q.y + e[1], q.x + e[2], q.y + e[3])
func bridge(q: Vector2i) -> int: # a road straight ahead, over water or a gap
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		for k in range(1, 26):
			var i := c(q.x + d.x * k, q.y + d.y * k)
			if i < 0: break
			if Sim.is_road(s.tile[i]): return i
	return -1
func place(t: String) -> bool:
	if s.money < Sim.THINGS[t].price + 300 or not s.has(t): return false
	for try_ in 3:
		if service.is_empty():
			var q := block()
			if q.x < 0: return false
			for n in 2: service.append(Vector2i(q.x + 3 + n * 6, q.y + 3))
		var o: Vector2i = service.pop_front(); var way := false
		for x in range(-3, 4): for y in range(-3, 4): var j := c(o.x + x, o.y + y); way = way or j >= 0 and Sim.is_road(s.tile[j])
		if not way: continue
		if buy(t, o.x, o.y): return true
	return false
func empty(k: int) -> int: # dead corners count for a while, then they are given up
	var n := 0; var dead := 0
	for i in Sim.N * Sim.N:
		if s.zone[i] == k and s.anchor[i] < 0 and not s.lots.has(i):
			if s.powered[i] and s.road_near(i) >= 0: n += 1
			else: dead += 1
	return n if s.month() % 24 == 0 else n + dead
func widen() -> void:
	for n in 3:
		if s.money < 2500: return
		var best := -1; var most := 60
		for i in Sim.N * Sim.N: if s.tile[i] >= Sim.ROAD and s.tile[i] < Sim.MAIN and Sim.is_road(s.tile[i]) and s.traffic[i] > most: most = s.traffic[i]; best = i
		if best < 0: return
		var a := best / Sim.N; var b := best % Sim.N; var o := Vector2i(s.start / Sim.N, s.start % Sim.N); var x0 := a - posmod(a - o.x, W); var y0 := b - posmod(b - o.y, H)
		if posmod(b - o.y, H) == 0: buy("main", maxi(0, x0), b, mini(x0 + W, Sim.N - 1), b)
		else: buy("main", a, maxi(0, y0), a, mini(y0 + H, Sim.N - 1))
func shore() -> int:
	for q in 300:
		var i := r.randi() % (Sim.N * Sim.N)
		if s.wet[i] or s.tile[i] or s.zone[i]: continue
		if s.road_near(i) >= 0: for d in [c(i / Sim.N + 1, i % Sim.N), c(i / Sim.N - 1, i % Sim.N), c(i / Sim.N, i % Sim.N + 1), c(i / Sim.N, i % Sim.N - 1)]: if d >= 0 and s.wet[d]: return i
	return -1
func busline() -> void:
	var o := s.flow.homes; var st := []
	for n in 60:
		if o.is_empty() or st.size() == 4: break
		var e := s.road_near(o[r.randi() % o.size()])
		if e >= 0 and e not in st: st.append(e)
	if s.add_line("bus", st): note("line")
func outside() -> void: # a street to the edge of the map and a treaty
	var a: int = s.start / Sim.N; var b: int = s.start % Sim.N
	for e in [[a, 0], [a, Sim.N - 1], [0, b], [Sim.N - 1, b]]: if s.doors.size() < 2 and s.money > 9000: buy("road", a, b, e[0], e[1])
	s.find_exits()
	for d in s.doors: if not s.treaties.has(d) and s.money > 5000: if s.sign_treaty(d, ["goods", "people", "guests"][r.randi() % 3]): note("treaty")
func think() -> void:
	acted = 0
	if style == "lazy" and s.month() > 96: return
	var p := s.residents(); var f: int = s.forecast().total; var miser := style == "miser"; var m := s.month()
	for k in Marks.ALL: if s.earned.has(k) and not s.marks.has(k) and s.money > Sim.THINGS[k].price * 1.4 + 2000: place(k) # landmarks as soon as there is money
	if m % 3 == 0 and s.money > 600: for q in made: streets(q) # the game says where a street is missing
	for e in s.feed.slice(0, 12): if e.key == "lonely" and e.day > s.day - 30: # connect the plant
		var i: int = e.cell; var z := s.side(i); buy("road", i / Sim.N, mini(i % Sim.N + z, Sim.N - 1), s.start / Sim.N, s.start % Sim.N)
	if s.power_use < s.stat.get("all", 0) and s.power_max < 1000 and s.money < 2300 and s.stat.get("lit", 0) * 2 < s.stat.get("all", 0): if s.borrow(): note("loan")
	if s.power_use >= s.power_max * .85:
		if s.money < 2600: # first things first: save for it, or lend
			if f > 250 and s.loans.size() < 2 and s.borrow(): note("loan")
			else: return
		var plants: Array = ["solar", "wind", "gas"] if style == "green" else ["coal", "gas"] if style == "industry" or miser else ["fusion", "micro", "atom", "solar", "coal", "gas"] if s.money > 6000 else ["gas"]
		for t in plants:
			if t == "wind": for n in 6: place("wind")
			if place(t): return
	if f < 0 and s.money < 3000 and s.tax[0] < 9: s.tax = [9, 9, 9, 9]; note("tax")
	elif s.money > 8000 and f > 0 and s.tax[0] != (12 if miser else 7): s.tax = [12, 12, 12, 12] if miser else [7, 7, 7, 7]; note("tax")
	if s.money > 30000 and s.loans: if s.repay(): note("repay")
	if not miser:
		for q in s.quests: if not q.on: Life.accept(s, q); note("quest")
		for q in s.quests: # tries to solve them like a person would
			if not q.on or s.money < 1500: continue
			var i: int = q.cell
			match q.kind:
				"park", "school", "hospital", "police", "fire":
					for n in 40: if buy(q.kind, i / Sim.N + r.randi_range(-9, 9), i % Sim.N + r.randi_range(-9, 9)): break
				"trees":
					for n in 30: var j := c(s.start / Sim.N + r.randi_range(-40, 40), s.start % Sim.N + r.randi_range(-40, 40)); if j >= 0: buy("tree", j / Sim.N, j % Sim.N, mini(j / Sim.N + 2, Sim.N - 1), mini(j % Sim.N + 2, Sim.N - 1))
				"line": busline()
				"hotel": place("hotel")
				"water": place("tower")
		if s.idle_water >= 0: # the game says so: connect it
			var i := s.idle_water; var way := bridge(Vector2i(i / Sim.N, i % Sim.N))
			if way < 0 or not buy("road", i / Sim.N, i % Sim.N + 2, way / Sim.N, way % Sim.N): buy("road", i / Sim.N, i % Sim.N + 2, s.start / Sim.N, s.start % Sim.N)
		elif s.water_max < s.power_use * 1.1 and p > 700:
			var i := shore()
			if i < 0 or not buy("pump", i / Sim.N, i % Sim.N): place("tower")
		if p > 1200 and s.waste_room() < p * 1.2: place("burn" if s.money > 6000 else "dump")
		if style != "industry": widen()
		if p > 1500 and s.lines.size() < p / 4000 + 1 and s.money > 4000 and m % 6 == 0: busline()
		if p > 1500 and m % 12 == 5: outside()
		var need := {"school": p / 8000 + 1 if p > 300 else 0, "hospital": p / 10000 + 1 if p > 2000 else 0, "police": p / 5000 + 1 if p > 1500 else 0, "fire": p / 6000 + 1 if p > 1500 else 0, "college": p / 25000 + 1 if p > 3500 else 0, "library": p / 20000, "museum": p / 30000, "bigpark": p / (2500 if style == "green" else 6000), "stadium": p / 25000, "zoo": p / 40000, "hotel": mini(4, p / 15000), "harbor": 1 if s.units[2] >= s.caps[2] - 50 else 0, "airport": 1 if s.units[1] >= s.caps[1] - 50 else 0, "clean": p / 40000}
		for t in need:
			if s.counts.get(t, 0) >= need[t] or not s.has(t) or f <= Sim.THINGS[t].get("upkeep", 0) or s.money < Sim.THINGS[t].price + 1500: continue
			if t == "harbor":
				var i := shore()
				if i >= 0 and buy("harbor", i / Sim.N, i % Sim.N): return
			elif place(t): return
		for t in ["villa", "hall", "statue", "lookout"]: if s.has(t) and not s.built.has(t): place(t)
		if p > 5000 and s.money > 20000 and m % 4 == 0: for i in Sim.N * Sim.N: if s.anchor[i] == i and not s.level[i] and Sim.EXTENDABLE.has(s.thing_at(i)): if s.extend(i): note("extend"); break
		if s.money > 250000 and p > 60000 and m % 12 == 0: for t in ["arc2", "arc1"]: if place(t): break
		if style == "green" and p > 2000: for l in ["green", "beauty"]: if not s.law(l): s.laws[l] = true; note("law")
	elif m == 24: for k in s.funds: s.funds[k] = 60; note("fund")
	for t in ["bigpark", "solar", "harbor", "college", "airport", "stadium", "zoo", "atom", "micro", "fusion", "metro", "avenue", "highway", "district", "trade"]: if Sim.UNLOCKS.has(t) and not s.has(t) and s.unlock(t): note("unlock")
	if style == "wild":
		if m % 7 == 3: s.strike(["fire", "tornado", "quake", "flood", "ufo"][r.randi() % 5]); note("strike")
		if m % 5 == 1: s.laws[Sim.LAWS.keys()[r.randi() % Sim.LAWS.size()]] = r.randf() < .5; s.tax[r.randi() % 4] = r.randi_range(0, 20)
		if m % 9 == 2: var i: int = r.randi() % (Sim.N * Sim.N); buy("doze", i / Sim.N, i % Sim.N, mini(i / Sim.N + 8, Sim.N - 1), mini(i % Sim.N + 8, Sim.N - 1))
	var k := 0; var best := -9999.0
	for z in Sim.ZONES:
		if style == "green" and z == 5 and p > 3000: continue
		var w: float = s.want(z) + (400 if style == "industry" and z == 5 else 0)
		if s.zone_open(z) and w > best and s.units[Sim.kind_of(z)] < s.caps[Sim.kind_of(z)]: best = w; k = z
	for n in (3 if s.money > 20000 else 1):
		if best > 100 and empty(k) < 25 + p / 400 and s.money > 1500:
			var q := block()
			if q.x >= 0: buy("zone", q.x + 1, q.y + 1, q.x + W - 1, q.y + H - 1, {"zone": k})
			elif s.zone_open(2) and s.want(2) > 100 or s.zone_open(7) and s.want(7) > 100: # no room left: denser
				var to := 2 if s.zone_open(2) and s.want(2) > 100 else 7
				for i in Sim.N * Sim.N: if s.zone[i] in ([1, 7] if to == 2 else [1]): buy("zone", i / Sim.N, i % Sim.N, mini(i / Sim.N + 10, Sim.N - 1), mini(i % Sim.N + 4, Sim.N - 1), {"zone": to}); break
func sound() -> void:
	var units := [0, 0, 0, 0]
	for i in Sim.N * Sim.N:
		var o := s.anchor[i]; var t := s.tile[i]
		if o >= 0:
			if s.anchor[o] != o: fail("anchor without building", [i, o, t]); continue
			if s.wet[i] and s.thing_at(o) == "": fail("house in water", [i, o, t])
			if o == i and s.stage[o] and not s.zone[o]: fail("house without area", [o, t])
			if o == i and s.stage[i] and s.zone[i] and s.state[i] == Sim.OK: units[s.kind(i)] += s.crowd(i)
		elif s.stage[i]: fail("stage without building", [i, t])
		if s.zone[i] and (Sim.is_road(t) or Sim.is_rail(t)): fail("area below a street", [i, t])
	for v in [s.eq, s.health, s.guests, s.joy, s.lifespan, s.purse, s.litter]: if is_nan(v) or is_inf(v): fail("not a number", [s.eq, s.health, s.guests, s.joy, s.lifespan, s.litter])
	if s.approval < 0 or s.approval > 100 or s.residents() < 0 or s.guests < 0 or s.litter < 0 or s.litter > 1.01: fail("impossible number", [s.approval, s.residents(), s.guests, s.litter])
	if absf(s.money) > 2e9: fail("money too large", s.money)
func reload() -> void:
	var f := "user://lz%d.sav" % OS.get_process_id(); s.find_exits(); s.save(f); var b := Sim.new({}, 1)
	if not b.restore(f): fail("cannot load"); return
	for k in Sim.SAVED: if s.get(k) != b.get(k): fail("lost while loading: " + k)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(f)); s = b
func _init() -> void: _play()
func _play() -> void:
	var a := OS.get_cmdline_user_args(); style = a[0]; var years := int(a[3]); var nr := int(a[4]); var size := int(a[5]); r.seed = nr; seed(nr)
	var q: Array = load("res://menue.gd").MAPS[int(a[1])]; s = Sim.new(MapMaker.make(q[1], q[3], q[4], q[5], q[6], size), nr); s.begin(a[2])
	var o := Vector2i(s.start / Sim.N, s.start % Sim.N)
	for x in range(-Sim.N / W, Sim.N / W + 1): for y in range(-Sim.N / H, Sim.N / H + 1): spots.append(Vector2i(o.x + x * W, o.y + y * H))
	spots.sort_custom(func(p, w): return Vector2(p - o).length() < Vector2(w - o).length())
	place("gas"); for z in [1, 5]: var b := block(); if b.x >= 0: buy("zone", b.x + 1, b.y + 1, b.x + W - 1, b.y + H - 1, {"zone": z})
	var name_ := "%s %s %s %d" % [style, q[0], a[2], size]; var seen := {}; var last_new := 0; var began := Time.get_ticks_msec(); var row := {"name": name_, "style": style, "map": q[0], "level": a[2], "size": size, "years": [], "news": [], "acts": [], "ms": {}, "open": {}, "broke": -1, "log": {}}
	var top := 0; var fresh := 0; var busy := 0; var limit := float(a[7]) if a.size() > 7 else 100.0
	for m in years * 12:
		for d in 25:
			s.tick()
			for e in s.feed:
				if e.day < s.day - 1: break
				row.log[e.key] = row.log.get(e.key, 0) + 1
				if not seen.has(e.key): seen[e.key] = m; fresh += 1
		for st_ in Sim.STEPS: if s.opened.has(st_[2][0]) and not row.open.has(str(st_[0])): row.open[str(st_[0])] = m
		while row.ms.size() < s.reached: row.ms[str(row.ms.size() + 1)] = m
		if s.broke and row.broke < 0: row.broke = m
		think(); busy += int(acted > 0); top = maxi(top, s.residents()); if m % 3 == 0: sound()
		if m % 120 == 60: reload()
		if m % 12 == 11:
			row.years.append([s.residents(), s.jobs() * 10, s.money, s.forecast().total, s.approval, s.reached, s.points, s.doors.size(), int(s.health), int(s.eq), s.feed.size()]); row.news.append(fresh); row.acts.append(busy); fresh = 0; busy = 0
		if Time.get_ticks_msec() - began > limit * 1000: row.stopped = m / 12; break
	row.top = top; row.did = acts; row.bad = bad; row.wins = s.wins; row.unlocked = s.unlocked.size(); row.complaints = s.complaints; row.free = spots.size() - used.size(); row.demand = s.demand.map(func(d): return int(d)); row.power = [s.power_use, s.power_max]; row.stat = s.stat
	var tag := "_".join(a.slice(0, 6)); if a.size() > 6: FileAccess.open("%s/%s.json" % [a[6], tag], FileAccess.WRITE).store_string(JSON.stringify(row)); s.save("%s/%s.sav" % [a[6], tag])
	print("DONE ", name_, " years ", row.years.size(), " people ", s.residents(), " money ", s.money, " approval ", s.approval, " reached ", s.reached, " earned ", s.earned, " stand ", s.marks.keys(), " sec ", (Time.get_ticks_msec() - began) / 1000)
	for k in bad: print("BAD ", k, " x", bad[k][0], " ", bad[k][1])
	quit()
