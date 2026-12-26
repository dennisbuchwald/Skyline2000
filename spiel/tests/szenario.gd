extends "res://tests/langzeit.gd"
## Special situations: -- SCENARIO SAVE
func check(n: String, ok: bool, info = "") -> void: print("PASS " if ok else "FAIL ", n, "  ", info)
func months(n: int, f := Callable()) -> void:
	for m in n:
		for d in 25: s.tick()
		if f.is_valid(): f.call()
		if m % 6 == 0: sound()
func _play() -> void:
	var a := OS.get_cmdline_user_args(); s = Sim.new({}, 3); seed(3); r.seed = 3; style = "careful"
	if a[1] != "-": s.restore(a[1])
	var p0 := s.residents()
	match a[0]:
		"pleite": # money runs out: help, then the end, and the way back
			s.money = -5000; s.tax = [0, 0, 0, 0]; s.game_level = "hard"; months(36); check("bankruptcy is noticed", s.broke, [s.money, s.aid]); s.fresh_start(); s.tax = [7, 7, 7, 7]; months(24); check("the way back works", not s.broke, [s.money, s.residents()])
		"blackout":
			var gone := []
			for i in Sim.N * Sim.N: if s.anchor[i] == i and Sim.THINGS.get(s.thing_at(i), {}).has("power"): gone.append([s.thing_at(i), i])
			for g in gone: var z := s.side(g[1]); s.apply(s.plan("doze", g[1], g[1] + (z - 1) * Sim.N + z - 1))
			months(12); var low := s.residents(); check("dark city empties", low < p0 * .6, [p0, low]); s.money = 1000000; s.all_unlocked = true
			for g in gone: var z: int = Sim.THINGS[g[0]].size; s.apply(s.plan(g[0], g[1], g[1] + z / 2 * Sim.N + z / 2))
			months(72); check("light brings them back", s.residents() > p0 * .8, [p0, low, s.residents()])
		"serie":
			s.money = 1000000; var worst := p0; var had := []
			for i in Sim.N * Sim.N: if s.anchor[i] == i and not s.stage[i] and s.thing_at(i): had.append([s.thing_at(i), i])
			for n in 40: s.strike(["fire", "tornado", "quake", "flood", "ufo"][n % 5]); months(2); worst = mini(worst, s.residents())
			check("disasters hurt", worst < p0 * .97, [p0, worst]); s.disasters = false; s.all_unlocked = true
			for g in had: if s.thing_at(g[1]) != g[0]: var z: int = Sim.THINGS[g[0]].size; s.apply(s.plan(g[0], g[1], g[1] + z / 2 * Sim.N + z / 2))
			months(60); check("city recovers", s.residents() > p0 * .85, [p0, worst, s.residents()]); check("no fire burns for ever", s.fires.is_empty(), s.fires.size()); check("streets are back", s.wrecks.size() < 12, s.wrecks.size())
		"insel": # all links to the world cut, all streets gone
			for i in Sim.N * Sim.N: if Sim.is_road(s.tile[i]): s.apply(s.plan("doze", i, i))
			months(24); check("without streets nobody stays", s.residents() < p0 * .3, [p0, s.residents()])
		"weltstadt":
			s.money = 100000000; s.all_unlocked = true; var f := 0
			for x in range(2, Sim.N - 6, 5): for y in range(2, Sim.N - 6, 5):
				var i := Sim.at(x, y); var road := false
				for u in 4: for v in 4: road = road or Sim.is_road(s.tile[Sim.at(x + u, y + v)])
				if f < 6 and not road: s.apply(s.plan("doze", i, i + 3 * Sim.N + 3)); f += int(s.apply(s.plan("arc1", i + 2 * Sim.N + 2, i + 2 * Sim.N + 2)))
			months(36); check("world city", s.reached == Sim.MILESTONES.size(), [f, p0, s.residents(), s.reached]); check("numbers stay sane", s.forecast().total > -5000000 and s.forecast().total < 5000000, s.forecast())
		"ewig":
			s.money = 100000; for y in 100: months(12, func(): if s.money < 50000: s.money = 100000)
			check("100 more years", s.residents() > p0 * .5, [p0, s.residents(), s.day, s.approval, s.feed.size(), s.papers.size()]); check("ages stay sane", s.lifespan > 40 and s.lifespan < 100 and s.eq > 20 and s.eq < 150, [s.lifespan, s.eq])
		"leer": # founding without anything, then one house
			s = Sim.new(MapMaker.make("coast", 7, .4, .5, .4, 128), 3); s.begin("normal"); months(24); check("empty land stays quiet", s.residents() == 0 and s.money == 10000, [s.residents(), s.money]); for k in s.funds: s.funds[k] = 0
			var o := s.start; s.apply(s.plan("road", o, o + 3)); s.apply(s.plan("zone", o + Sim.N, o + Sim.N, {"zone": 1})); s.apply(s.plan("gas", o + 6, o + 6)); months(24); check("one house", s.residents() <= 20, s.residents())
		"schulden":
			var n := 0
			while s.borrow(): n += 1
			months(24); while s.repay(): pass
			check("loans have a limit", n <= 20 and n > 0, [n, s.loans.size(), s.money]); months(12)
		"gesetze":
			for k in Sim.LAWS: s.laws[k] = true
			for t in [0, 20, 7]: s.tax = [t, t, t, t]; months(12); check("tax %d" % t, s.residents() >= 0, [s.residents(), s.approval, s.forecast().total])
	sound(); reload(); check("sound", bad.is_empty(), bad); quit()
