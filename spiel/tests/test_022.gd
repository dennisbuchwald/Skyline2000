extends SceneTree
## The talk of the town: stories in parts, letters to the editor, pictures.
var bad := 0
func check(n: String, ok: bool, x = "") -> void:
	if not ok: bad += 1
	print("PASS " if ok else "FAIL ", n, " ", x)
func city(seed_: int) -> Sim:
	seed(5); var s := Sim.new(MapMaker.make("plain", 5, 0, 0, 0, 128), seed_); s.money = 900000; s.all_unlocked = true; s.disasters = false; var a := s.start / Sim.N; var b := s.start % Sim.N
	for q in [["road", a - 12, b, a + 12, b, {}], ["gas", a + 10, b + 3, -1, -1, {}], ["zone", a - 12, b + 1, a, b + 3, {"zone": 1}], ["zone", a - 12, b - 3, a, b - 1, {"zone": 5}], ["park", a + 2, b + 2, -1, -1, {}]]: s.apply(s.plan(q[0], Sim.at(q[1], q[2]), Sim.at(q[3], q[4]) if q[3] >= 0 else Sim.at(q[1], q[2]), q[5]))
	for i in 300: s.tick()
	return s
func _init() -> void:
	var wrong := []; var words := {"who": "Fatma Hoffmann", "name": "Hoffmann", "rival": "Giulia Petersen", "place": "in der Stadtmitte", "town": "Friedrichshafen", "title": "Meine Stadt"}; var parts := 0
	for k in Gossip.TALES:
		if Gossip.TALES[k].parts.size() != 5: wrong.append(k)
		for p in Gossip.TALES[k].parts:
			for q in ([p] if p.size() == 2 else [p[1], p[2]]):
				parts += 1; var h: String = q[0].format(words); var t: String = q[1].format(words)
				if h.length() > 58 or t.length() > 190 or "{" in h + t or "—" in h + t or "–" in h + t or not t[-1] in ".!?": wrong.append([k, h, h.length(), t.length()])
	check("every part is complete", wrong.is_empty(), wrong); check("there are many", Gossip.TALES.size() >= 20 and parts >= 100, [Gossip.TALES.size(), parts])
	wrong = []; var letters := 0
	for k in Gossip.LETTERS:
		if k and not k in ["later", "marks", "tax", "jam", "trash", "raze", "bridge", "ride", "extend"] and not Sim.THINGS.has(k) and not Sim.STREETS.has(k) and not k in ["tunnel", "oneway", "buslane", "doze", "tree", "rail", "round", "highway"]: wrong.append(["nobody can do this", k])
		for t in Gossip.LETTERS[k]:
			letters += 1
			if t.length() > 175 or "—" in t or "–" in t or not t[-1] in ".!?": wrong.append(t)
	check("letters are complete", wrong.is_empty(), wrong); check("many letters", letters > 100, letters)
	var s := city(1); check("town lives", s.residents() > 40, s.residents()); var state := s.rng.state; var had := s.day
	# stories with an end start inside their years, and the balcony gets its turn
	var astray := []; var balcony := 0
	for seed_ in 8:
		var g := Sim.new({}, 50 + seed_)
		for m in range(150, 1100):
			g.day = m * 25; Gossip.tale(g); var id: String = g.tale.get("id", "")
			if id and g.tale.part == 1 and m == g.printed.get("#" + id, -1):
				var y := 2000 + m / 12; balcony += int(id == "balkon"); if y < Gossip.TALES[id].get("from", 0) or y >= Gossip.TALES[id].get("to", 99999): astray.append([id, y])
	check("stories start in their years", astray.is_empty(), astray); check("the balcony sings in most towns", balcony >= 5, balcony)
	# sixty years of newspapers
	var tales := {}; var heads := {}; var last := {}; var gaps := []; var mail := 0; var months := 0; var order := []; var most := 0; var twice := 0; var tools := ["park", "round", "school", "wind", "marks"]; var seen := {}
	for m in range(12, 732):
		s.day = m * 25; months += 1
		if m % 7 == 0: s.deeds[Sim.THINGS.keys()[m % Sim.THINGS.size()]] = 1
		Life.print_paper(s); var p: Dictionary = s.papers[0]; most = maxi(most, p.news.size())
		for q in p.news:
			if q.get("part", "").begins_with("Stadtgespräch"):
				var n := int(q.part.split("Teil ")[1].left(1)); if last and n != last.n % 5 + 1: order.append([m, n])
				if last: gaps.append(m - last.m)
				last = {"n": n, "m": m}; if n == 1: tales[s.tale.get("id", "")] = tales.get(s.tale.get("id", ""), 0) + 1
			if q.get("part", "") == "Leserbrief": mail += 1; if m - seen.get(q.text.left(40), -999) < 15: twice += 1; print("again ", m - seen[q.text.left(40)], " ", q.text.left(60))
			if q.get("part", "") == "Leserbrief": seen[q.text.left(40)] = m
	check("parts come in order", order.is_empty(), order); check("with a pause between", gaps.min() >= 2 and gaps.max() <= 13, [gaps.min(), gaps.max()])
	check("all fitting stories are told", tales.size() >= 13, tales.size()); for k in Gossip.TALES: if Gossip.TALES[k].has("from"): tales.erase(k)
	check("no story twice before all were told", tales.values().max() - tales.values().min() <= 1, tales)
	check("letters now and then", mail > months * .15 and mail < months * .7, [mail, months, seen.size()]); check("no letter twice within a year", twice == 0, twice); check("an issue stays short", most <= 5, most)
	check("every issue has a picture to take", s.papers.all(func(p): return p.photo[0] >= 0 and p.photo[1].length() > 10 and not "{" in p.photo[1]), s.papers[0].photo)
	# letters fit the deeds
	var t := city(3); t.printed = {}; var hit := 0; t.lately = {}
	for m in 24: t.day = (400 + m * 12) * 25; t.lately = {"zoo": t.month()}; t.traffic.fill(0); t.litter = 0; var l := Gossip.letter(t); if l and ("Zoo" in l.text or "Löwen" in l.text): hit += 1
	check("a zoo brings letters about the zoo", hit >= 8, hit)
	# another game, another story; saved and loaded the story goes on
	var first := {}; for n in range(1, 13): var g := Sim.new({}, n); g.day = 300; Gossip.tale(g); first[g.tale.id + g.tale.who] = true
	check("every game tells another one", first.size() >= 9, first.keys())
	s.papers[0].jpg = PackedByteArray([1, 2, 3]); s.save("user://test_22.sav"); var z := Sim.new(); z.restore("user://test_22.sav"); check("saved and loaded", z.tale == s.tale and z.lately == s.lately and z.papers == s.papers)
	for k in ["ca", "cb"]: if s._w.has(k): z._w[k] = s._w[k] # the running game works out the middle of the city every month
	var a := []; var b := []
	for m in range(740, 800): for q in [[s, a], [z, b]]: q[0].day = m * 25; q[1].append(Gossip.tale(q[0])); q[1].append(Gossip.letter(q[0]))
	check("and goes on the same", a == b, range(a.size()).filter(func(i): return a[i] != b[i]).slice(0, 2).map(func(i): return [a[i].get("text", ""), b[i].get("text", "")])); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_22.sav"))
	z.tale = {"id": "gone", "part": 3, "next": 0}; check("a story of another version ends quietly", Gossip.tale(z).is_empty() and z.tale.is_empty())
	print("ALL PASSED" if bad == 0 else "FAILED %d" % bad); quit(bad)
