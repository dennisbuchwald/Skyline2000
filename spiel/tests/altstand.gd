extends SceneTree
## An old city goes on under the new rules: -- SAVE YEARS
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var s := Sim.new(); print(s.restore(a[0]))
	for y in int(a[1]) + 1:
		print("%d: %d Einw. Strom %d/%d Wasser %d/%d Kasse %d Jahr %+d Zufr. %d" % [y, s.residents(), s.power_use, s.power_max, s.water_use, s.water_max, s.money, s.forecast().total, s.approval])
		for i in 300: s.tick()
	quit()
