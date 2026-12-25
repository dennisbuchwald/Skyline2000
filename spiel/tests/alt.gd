extends SceneTree
## Old saves of the player, read only: they must load and go on.
func _init() -> void:
	for f in ["stadt", "automatisch"]:
		var s := Sim.new()
		if not s.restore("user://%s.sav" % f): print(f, " none"); continue
		var r := s.residents(); var e := s.eq
		for i in 25 * 24: s.tick()
		print(f, ": size ", Sim.N, " residents ", r, " -> ", s.residents(), " education ", int(e), " -> ", int(s.eq), " money ", s.money, " ages ", s.ages.size())
	quit()
