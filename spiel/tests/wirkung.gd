extends SceneTree
## Does each decision matter? Continues one city for some years with a single change: -- SAVE CHANGE YEARS
var s: Sim
func gone(kinds: Array) -> int:
	var n := 0
	for i in Sim.N * Sim.N:
		if s.anchor[i] == i and s.thing_at(i) in kinds: var z := s.side(i); s.apply(s.plan("doze", i, i + (z - 1) * Sim.N + z - 1)); n += 1
	return n
func _init() -> void:
	var a := OS.get_cmdline_user_args(); s = Sim.new({}, 5); s.restore(a[0]); s.rng.seed = 5; s.disasters = false; var w := a[1]; var n := 0; s.money = 10000000; s.all_unlocked = true
	match w:
		"nichts": pass
		"steuer3": s.tax = [3, 3, 3, 3]
		"steuer12": s.tax = [12, 12, 12, 12]
		"steuer20": s.tax = [20, 20, 20, 20]
		"ohne-polizei": n = gone(["police", "prison"])
		"ohne-feuerwehr": n = gone(["fire"]); s.disasters = true
		"ohne-schulen": n = gone(["school", "college", "library", "museum"])
		"ohne-klinik": n = gone(["hospital"])
		"ohne-muell": n = gone(["dump", "burn"])
		"ohne-wasser": n = gone(["pump", "tower"])
		"ohne-parks": n = gone(["park", "bigpark", "zoo", "stadium", "lookout"]); for i in Sim.N * Sim.N: if s.tile[i] == Sim.PARK: s.apply(s.plan("doze", i, i))
		"ohne-linien": n = s.lines.size(); while s.lines: s.drop_line(0)
		"ohne-hauptstrassen": for i in Sim.N * Sim.N: if s.tile[i] == Sim.MAIN: s.tile[i] = Sim.ROAD; s.goals_dirty = true; n += 1
		"halber-strom":
			for i in Sim.N * Sim.N:
				if s.anchor[i] == i and Sim.THINGS.get(s.thing_at(i), {}).has("power"):
					n += 1
					if n % 2: gone_at(i)
		"budget50": for k in s.funds: s.funds[k] = 50
		"ohne-alles": n = gone(["police", "prison", "fire", "school", "college", "library", "museum", "hospital", "dump", "burn", "pump", "tower", "bigpark", "zoo", "stadium", "lookout"])
		"alle-gesetze": for k in Sim.LAWS: s.laws[k] = true
		"ohne-vertraege": n = s.treaties.size(); s.treaties = {}; s.find_exits()
	var jam := 0.0; var smog := 0.0
	for d in int(a[2]) * 300: s.tick(); s.money = 10000000
	for i in Sim.N * Sim.N: jam += int(s.traffic[i] > 80)
	var v := 0.0; var m := 0; for i in Sim.M * Sim.M: if s.dense[i]: v += s.value[i]; m += 1
	print("W;%s;%d;%d;%d;%d;%d;%d;%d;%.2f;%d;%d;%s" % [w, n, s.residents(), s.jobs() * 10, s.forecast().total, s.approval, int(s.health), int(s.eq), s.litter, jam, int(v / maxi(m, 1)), ",".join(s.complaints)]); quit()
func gone_at(i: int) -> void: var z := s.side(i); s.apply(s.plan("doze", i, i + (z - 1) * Sim.N + z - 1))
