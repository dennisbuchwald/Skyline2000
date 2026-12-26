extends SceneTree
## A computer player builds whole cities to measure money and difficulty: ... --script res://tests/spieler.gd -- LEVEL STYLE YEARS SEED
var s: Sim; var spots := []; var next := 0; var service := []; var style: String; var spent := {}; var used := {}
const W := 12
const H := 6
func buy(tool: String, a: int, b: int, c := -1, d := -1, opt := {}) -> bool:
	if c < 0: c = a; d = b
	if Sim.at(a, b) < 0 or Sim.at(c, d) < 0: return false
	var p := s.plan(tool, Sim.at(a, b), Sim.at(c, d), opt); var ok := s.apply(p)
	if ok: var k := "Bau" if tool in ["road", "zone", "main"] else "Strom" if Sim.THINGS[tool].has("power") else "Dienste"; spent[k] = spent.get(k, 0) + p.cost
	return ok
func block() -> Vector2i: # next free block, with its roads
	for n in spots.size():
		var q: Vector2i = spots[n]; var free := true; var joined := n == 0 or used.is_empty()
		if used.has(n): continue
		for x in W + 1:
			for y in [0, H]: var e := Sim.at(q.x + x, q.y + y); joined = joined or e >= 0 and Sim.is_road(s.tile[e])
		if not joined: continue
		for x in W + 1:
			for y in H + 1:
				var i := Sim.at(q.x + x, q.y + y); free = free and i >= 0 and not s.wet[i] and not s.slope[i]
		used[n] = true; next += 1
		if not free: continue
		buy("road", q.x, q.y, q.x + W, q.y); buy("road", q.x, q.y + H, q.x + W, q.y + H); buy("road", q.x, q.y, q.x, q.y + H); buy("road", q.x + W, q.y, q.x + W, q.y + H); return q
	return Vector2i(-1, -1)
func place(tool: String) -> bool:
	if s.money < Sim.THINGS[tool].price + 300: return false
	if tool == "airport":
		while next < spots.size():
			var w: Vector2i = spots[next]; next += 1
			if buy("airport", w.x + 6, w.y + 4): return true
		return false
	if service.is_empty():
		var q := block()
		if q.x < 0: return false
		for n in 2: service.append(Vector2i(q.x + 3 + n * 5, q.y + 3))
	var o: Vector2i = service.pop_front(); return buy(tool, o.x, o.y)
func empty(k: int) -> int:
	var n := 0
	for i in Sim.N * Sim.N:
		if s.zone[i] and s.zone[i] == k and s.anchor[i] < 0 and not s.lots.has(i): n += 1 # cleared lots refill like ruins
	return n
func reasons() -> Dictionary: # why zones stay empty
	var d := {}
	for i in Sim.N * Sim.N:
		if s.zone[i] and s.anchor[i] < 0: for w in s.why(i): d[w] = d.get(w, 0) + 1
	return d
func rubbish() -> void: # a place outside, one more when it is full
	if s.residents() > 1200 and s.waste_room() < s.residents() * 1.25 and s.has("dump"): place("dump")
func widen() -> void: # the fullest stretches become main streets
	for n in 3:
		if s.money < 2500: return
		var best := -1; var most := 60
		for i in Sim.N * Sim.N: if s.tile[i] >= Sim.ROAD and s.tile[i] < Sim.MAIN and Sim.is_road(s.tile[i]) and s.traffic[i] > most: most = s.traffic[i]; best = i
		if best < 0: return
		var a := best / 128; var b := best % 128; var o := Vector2i(s.start / 128, s.start % 128)
		var x0 := a - posmod(a - o.x, W); var y0 := b - posmod(b - o.y, H)
		if posmod(b - o.y, H) == 0: buy("main", x0, b, x0 + W, b)
		else: buy("main", a, y0, a, y0 + H)
func think() -> void:
	if style == "klug": rubbish(); widen()
	var p := s.residents(); var reserve := 1500 if style == "sparsam" else 200; var f: int = s.forecast().total
	if s.power_max == 0 and s.money < 2300: s.borrow() # a storm took the last plant
	if s.power_use >= s.power_max * .85: place("coal" if s.money > 6000 else "gas"); return
	if style == "spendabel" and f < 0 and s.money < 1000: s.borrow()
	if style == "sparsam" and f < 0 and s.money < 3000: s.tax = [9, 9, 9, 9]
	elif s.money > 6000: s.tax = [7, 7, 7, 7]
	var want := {"school": p / 8000 + 1 if p > 1500 else 0, "hospital": p / 10000 + 1 if p > 2500 else 0, "police": p / 5000 + 1 if p > 1000 else 0, "fire": p / 6000 + 1 if p > 1500 else 0, "bigpark": p / 6000, "tower": p / 2500, "stadium": p / 12000, "airport": 1 if s.units[1] >= s.caps[1] - 50 else 0}
	if style in ["spendabel"]: want = {"school": p / 5000 + 1 if p > 200 else 0, "hospital": p / 6000 + 1 if p > 300 else 0, "police": p / 2500 + 1 if p > 100 else 0, "fire": p / 2500 + 1 if p > 100 else 0, "bigpark": p / 2500, "tower": p / 2000, "stadium": p / 10000, "college": p / 10000, "airport": 1 if s.units[1] >= s.caps[1] - 50 else 0}
	for t in want:
		if s.has(t) and s.counts.get(t, 0) < want[t] and (f > Sim.THINGS[t].get("upkeep", 0) or style == "spendabel") and s.money > Sim.THINGS[t].price + reserve: place(t); return
	for t in ["bigpark", "stadium", "college", "airport"]: if Sim.UNLOCKS.has(t) and not s.has(t): s.unlock(t)
	var k := 0
	k = 1; var best := -9999.0
	for z in Sim.ZONES: if s.zone_open(z) and s.want(z) > best and s.units[Sim.kind_of(z)] < s.caps[Sim.kind_of(z)]: best = s.want(z); k = z
	if best > 100 and empty(k) < 25 and s.money > reserve + 800:
		var q := block()
		if q.x >= 0: buy("zone", q.x + 1, q.y + 1, q.x + W - 1, q.y + H - 1, {"zone": k})
	elif s.money > reserve + 1500 and p > 1000: # denser homes
		for i in Sim.N * Sim.N:
			if s.zone[i] == 1 and s.zone_open(7) and s.want(7) > 200: buy("zone", i / 128, i % 128, mini(i / 128 + 5, 127), mini(i % 128 + 4, 127), {"zone": 7}); break
func _init() -> void:
	var a := OS.get_cmdline_user_args(); style = a[1]; var years := int(a[2]); var nr := int(a[3]); s = Sim.new(MapMaker.make("plain", nr, .3, .3, .3), nr); seed(nr)
	if s.has_method("begin"): s.call("begin", a[0])
	else: s.game_level = a[0]; s.money = Sim.LEVELS[a[0]][1]
	if a.size() > 4 and "ruinen" in a[4]: s.tidy = false
	for x in range(-5, 6):
		for y in range(-9, 10): spots.append(Vector2i(s.start / 128 + x * W, s.start % 128 + y * H))
	spots.sort_custom(func(p, q): return Vector2(p - Vector2i(s.start / 128, s.start % 128)).length() < Vector2(q - Vector2i(s.start / 128, s.start % 128)).length())
	place("gas"); var q0 := block(); buy("zone", q0.x + 1, q0.y + 1, q0.x + 11, q0.y + 5, {"zone": 1}); q0 = block(); buy("zone", q0.x + 1, q0.y + 1, q0.x + 11, q0.y + 5, {"zone": 5})
	var red := 0; var low := s.money; var out := " ".join(a)
	for m in years * 12:
		for d in 25: s.tick()
		think(); low = mini(low, s.money); red += 1 if s.money < 0 else 0
		if (m + 1) in [12, 24, 36, 60, 120, 180, 240, 360]: out += "\n   J%d  %d Einw. %d Jobs  Kasse %d  Jahr %+d  Zufr. %d  Kredite %d  Stufe %d" % [(m + 1) / 12, s.residents(), s.jobs() * 10, s.money, s.forecast().total, s.approval, s.loans.size(), s.reached]
	var jam := 0; var ways := 0
	for i in Sim.N * Sim.N: if s.tile[i] >= Sim.ROAD and Sim.is_road(s.tile[i]): ways += 1; jam += 1 if s.traffic[i] > 80 else 0
	print("Muellanteil ", snappedf(s.litter, .01), " Hauptstrassen ", Array(s.tile).count(Sim.MAIN), " von ", ways); print("Aufgaben geschafft ", s.wins, " offen ", s.quests.size(), " Stau % ", 100 * jam / maxi(ways, 1), " Laeden ohne Ware ", s.bare.size(), " abgeschnitten ", s.flow.cut_off.size(), " kaputt ", s.wrecks.size(), " Muell ", s.share_dirty() if s.has_method("share_dirty") else "-", " Klagen ", s.complaints, " Stimmung ", s.joy)
	print(out, "\n   tiefster Stand ", low, "  Monate im Minus ", red, "  ausgegeben ", spent, "  Haushalt ", s.forecast(), " Hilfe ", s.aid, " Nachfrage ", s.demand.map(func(d): return int(d)), " Strom ", s.power_use, "/", s.power_max, " leer ", Sim.ZONES.keys().map(func(z): return empty(z)), " Bereiche ", s.units, " Wohnen ", s.homes, " Wunsch ", s.wish.map(func(d): return int(d)), " Bildung ", int(s.eq), " Deckel ", s.caps, " Bauplatz ", spots.size() - next, " Gründe ", reasons()); quit()
