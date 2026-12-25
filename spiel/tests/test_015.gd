extends SceneTree
## 0.15: connections, seasons, light, people
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info]); if not ok: bad += 1
func flat(size := 128) -> Sim:
	var s := Sim.new(MapMaker.make("plain", 5, 0, 0, 0, size), 5); s.money = 900000; s.all_unlocked = true; s.disasters = false; return s
func put(s: Sim, t: String, a: int, b: int, c := -1, d := -1, o := {}) -> Dictionary:
	var p := s.plan(t, Sim.at(a, b), Sim.at(a if c < 0 else c, b if c < 0 else d), o); p.done = s.apply(p); return p
func _init() -> void:
	var s := flat(); var a := s.start / Sim.N; var b := s.start % Sim.N; var e := Sim.N - 1; s.money = 90000
	var p1 := put(s, "road", a, b, e, b); s.find_exits(); var one: int = s.door_of[Sim.at(e, b)]
	check("first neighbour", one == 0 and s.sign_treaty(one, "goods"))
	var p2 := put(s, "road", a, b + 6, e, b + 6); s.find_exits(); var g := s.new_exit(p2); check("second road is a new one", g == Sim.at(e, b + 6), g)
	var two: int = s.door_of.get(g, -1); check("own name", two == 4 and s.towns[4] not in s.towns.slice(0, 4), s.towns); check("own treaty", s.sign_treaty(two, "people") and s.deals("") == 2 and s.money < 90000 - 2000)
	for n in 6: put(s, "road", a, b - 4 - 3 * n, e, b - 4 - 3 * n)
	s.find_exits(); check("eight on one side", s.doors.size() == 8, s.doors); check("the first keeps its number", s.door_of[Sim.at(e, b)] == 0 and s.door_of[Sim.at(e, b + 6)] == 4)
	for d in s.doors: s.sign_treaty(d, "goods")
	check("more is more, but less each", s.deals("") > 4 and s.deals("") < 8, s.deals(""))
	s.save("user://t15.sav"); var l := Sim.new(); check("saved", l.restore("user://t15.sav") and l.doors == s.doors and l.towns == s.towns and l.spots == s.spots); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://t15.sav"))
	put(s, "doze", e, b); s.find_exits(); check("one road less", not s.doors.has(0) and s.doors.size() == 7); put(s, "road", a, b + 12, e, b + 12); s.find_exits(); check("the treaty moves on", s.door_of[Sim.at(e, b + 12)] == 0)
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit(bad)
