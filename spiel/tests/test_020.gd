extends SceneTree
## Landmarks: goals unlock, money builds, the whole city gains, and nothing is lost on saving.
var bad := 0
func check(n: String, ok: bool, info = "") -> void: bad += int(not ok); print("PASS " if ok else "FAIL ", n, "  ", info)
func _init() -> void:
	var s := Sim.new(MapMaker.make("plain", 3, 0, 0, 0, 128), 1); s.money = 900000; s.disasters = false; var p := func(a, b): return Sim.at(a, b)
	var tiles := {}
	for k in Sim.THINGS: check("tile of %s is its own" % k, not tiles.has(Sim.THINGS[k].tile)) if tiles.has(Sim.THINGS[k].tile) else null; tiles[Sim.THINGS[k].tile] = k
	var art: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/atlas_zusatz.json"))
	for k in Marks.ALL: check("%s is complete" % k, Sim.THINGS.has(k) and art.has("b%d" % Sim.THINGS[k].tile) and int(art["b%d" % Sim.THINGS[k].tile].s) == Sim.THINGS[k].size and Sim.MOOD.has(k) and Life.DRAW.has(k) and Marks.score(s, k)[1] > 0 and Sim.THINGS[k].note == Marks.ALL[k][3] and not s.has(k))
	check("locked at first", s.plan("eiffel", p.call(50, 50), p.call(50, 50)).msg != "")
	# every goal can be reached, and only by its own number
	var set_ := {"windmuehle": func(): s.counts.wind = 12, "pisa": func(): s.wins = 5, "brandenburg": func(): s.day = 7500, "bigben": func(): s.glad = 24; s.approval = 90; s.units = [100, 0, 0, 0], "kolosseum": func(): s.counts.zoo = 1; s.counts.stadium = 1, "atomium": func(): s.counts.atom = 1,
		"neuschwanstein": func(): s.guests = 250.0, "fernsehturm": func(): s.units[3] = 300, "eye": func(): s.riders = 2000, "elphi": func(): s.counts.harbor = 1; s.counts.promenade = 10, "sagrada": func(): s.money = 50000, "torso": func(): s.homes[2] = 1000, "arena": func(): s.units[0] = 2500, "eiffel": func(): s.units[0] = 5000, "dom": func(): s.old_town = 100}
	for k in set_:
		s.counts = {}; s.wins = 0; s.day = 0; s.glad = 0; s.guests = 0.0; s.units = [0, 0, 0, 0]; s.riders = 0; s.money = 100; s.homes = [0, 0, 0]; s.old_town = 0; s.earned = {}; s.approval = 60; Marks.month(s); var before := s.earned.size()
		set_[k].call(); Marks.month(s); check("goal of %s" % k, before == 0 and s.earned.has(k) and s.has(k), s.earned.keys())
	var card: Array = s.feed.filter(func(m): return m.has("marks")).map(func(m): return m.marks); check("news carries the card", card.size() > 0 and card.any(func(c): return "dom" in c), card)
	# building: once each, and the effects
	s.money = 900000; s.counts = {}; s.day = 0; for k in Marks.ALL: s.earned[k] = 0
	s.units = [500, 100, 100, 200]; s.guests = 100.0; s.apply(s.plan("wind", p.call(20, 20), p.call(20, 20))); s.apply(s.plan("coal", p.call(24, 20), p.call(24, 20))); s.apply(s.plan("police", p.call(30, 20), p.call(30, 20)))
	var coal := -1; for i in Sim.N * Sim.N: if s.thing_at(i) == "coal" and s.anchor[i] == i: coal = i
	var was := [s.supply(coal), Life.money(s), Life.pull(s), s.forecast().police if s.forecast().has("police") else 0]
	var n := 0
	for k in Marks.ALL:
		var c: int = p.call(40 + n % 5 * 8, 40 + n / 5 * 8); n += 1; var cash := s.money; var q := s.plan(k, c, c); check("build %s" % k, s.apply(q) and s.money == cash - Sim.THINGS[k].price and Marks.has(s, k), q.msg)
		check("only one %s" % k, s.plan(k, p.call(80, 100), p.call(80, 100)).msg != "")
	check("plants give more", s.supply(coal) == was[0] * 11 / 10, [was[0], s.supply(coal)]); check("guests spend double", absi(Life.money(s) - 2 * was[1]) <= 1, [was[1], Life.money(s)])
	s._census(); check("guests want to come", Life.pull(s) > was[2] + 400, Life.pull(s)); check("leisure grew", s.leisure >= 1500 + 4400, s.leisure)
	Marks.month(s); check("prizes come once", s.mark_prize == 14, s.points); var pts := s.points; Marks.month(s); check("not twice", s.points == pts)
	s.undo(); check("undo takes the last one away", s.marks.size() == 14, s.marks.size()); s.redo(); check("redo brings it back", s.marks.size() == 15)
	var o: int = s.marks.arena; s.apply(s.plan("doze", o, o)); check("torn down: effect gone, right stays", not s.marks.has("arena") and s.has("arena"))
	var f := "user://t20.sav"; s.save(f); var z := Sim.new({}, 2); check("saved and loaded", z.restore(f) and z.marks.size() == 14 and z.earned.size() == 15 and z.mark_prize == 14 and z.marks.eiffel == s.marks.eiffel); DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	for i in 700: s.tick()
	check("runs on", s.marks.size() >= 12, s.marks.size())
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit()
