extends SceneTree
## Building a school or a plant on top of houses.
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info])
	if not ok: bad += 1
func flat() -> Dictionary:
	var row := []; row.resize(128); row.fill(4); var zero := row.duplicate(); zero.fill(0); var d := {"LAND": [], "WATER": [], "XTER": [], "BAUM": []}
	for a in 128: # river at b = 100, a one step hill from a = 60 on
		var h := row.duplicate(); h.fill(4 if a < 61 else 5); var x := zero.duplicate(); x.fill(1 if a == 60 else 0); var w := zero.duplicate(); w[100] = 4; w[101] = 4
		d.LAND.append(h); d.XTER.append(x); d.BAUM.append(zero); d.WATER.append(w)
	return d
func city() -> Sim: var s := Sim.new(flat(), 7); s.money = 200000; s.all_unlocked = true; s.disasters = false; return s
func put(s: Sim, tool: String, a: int, b: int, c := -1, d := -1, opt := {}) -> bool: return s.apply(s.plan(tool, Sim.at(a, b), Sim.at(c if c >= 0 else a, d if d >= 0 else b), opt))
func run(s: Sim, months: int) -> void:
	for i in months * 25: s.tick()
func broken(s: Sim) -> int:
	var n := 0
	for i in 16384:
		var o := s.anchor[i]
		if o >= 0 and (s.anchor[o] != o or s.tile[o] != s.tile[i] or s.stage[o] != s.stage[i] or s.wet[i]): n += 1
	return n
func _init() -> void:
	var s := city(); put(s, "gas", 20, 14); put(s, "road", 10, 10, 40, 10); put(s, "road", 10, 17, 40, 17); put(s, "road", 18, 10, 18, 17); put(s, "zone", 24, 11, 39, 16, {"zone": 7}); run(s, 30)
	var home := Sim.at(30, 12); print("residents after 30 months ", s.residents(), " demand ", s.demand if "demand" in s else "")
	for x in 5: for y in 4: if s.anchor[Sim.at(29 + x, 12 + y)] >= 0: s.apply(s.plan("doze", Sim.at(29 + x, 12 + y), Sim.at(29 + x, 12 + y)))
	put(s, "zone", 29, 11, 34, 16, {"zone": 7}); s._put(home, 2, Sim.OK); s._put(Sim.at(32, 13), 2, Sim.OK); s._put(Sim.at(31, 15), 1, Sim.OK)
	check("a house of 2 x 2 stands", s.anchor[home] == home and s.side(home) == 2); var w := s.side(home); var from := home + (w - 1) * Sim.N + w - 1 # the middle of the school lies one cell further
	var cell := from + Sim.N + 1; var p := s.plan("school", cell, cell); check("school may go on houses", p.msg == "" and p.has("raze") and p.raze.has(home), [p.msg, p.get("raze")])
	var area := 0; var all := {}
	for q in p.raze:
		area += s.side(q) ** 2
		for x in s.side(q): for y in s.side(q): all[q + x * Sim.N + y] = true
	check("price has the wreckers in it", p.cost == Sim.THINGS.school.price + area, p.cost); var money := s.money; var tiles := s.tile.duplicate(); var zones := s.zone.duplicate(); var anchors := s.anchor.duplicate(); var stages := s.stage.duplicate()
	check("it is built", s.apply(p) and s.thing_at(p.origin) == "school" and s.money == money - p.cost); var left := 0
	for i in all: if i not in p.cells: left += 1; check("the rest of a house is empty and keeps its zone", s.anchor[i] < 0 and s.tile[i] == 0 and s.zone[i] == zones[i])
	check("some house stood only partly in the way", left > 0, left); check("no broken buildings", broken(s) == 0)
	check("undo brings the houses back", s.undo() and s.tile == tiles and s.zone == zones and s.anchor == anchors and s.stage == stages and s.money == money); check("redo", s.redo() and broken(s) == 0)
	cell = p.cells[4]; p = s.plan("police", cell, cell); check("own buildings stay safe", p.msg == "Schon bebaut" and not s.apply(p), p.msg)
	p = s.plan("police", Sim.at(30, 10), Sim.at(30, 10)); check("streets stay safe", p.msg == "Schon bebaut", p.msg)
	var o := s.anchor[cell]; p = s.plan("move", o, o + 5 * Sim.N); check("moving onto houses works", p.msg == "" and s.apply(p) and s.thing_at(p.origin) == "school" and s.anchor[o] < 0, p.msg); check("still nothing broken", broken(s) == 0, s.residents()); run(s, 6); check("the city goes on", broken(s) == 0, s.residents())
	print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
