extends "res://tests/neu13b.gd"
## The new streets on slopes and over water, in both sets of pictures: -- OUT
func flat() -> Dictionary:
	var row := []; row.resize(128); row.fill(4); var zero := row.duplicate(); zero.fill(0); var d := {"LAND": [], "WATER": [], "XTER": [], "BAUM": []}
	for a in 128:
		var h := row.duplicate(); h.fill(4 if a < 61 else 5); var x := zero.duplicate(); x.fill(1 if a == 60 else 0); var w := zero.duplicate(); for b in range(100, 106): w[b] = 4
		d.LAND.append(h); d.XTER.append(x); d.BAUM.append(zero); d.WATER.append(w)
	return d
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.new_city("easy", flat()); s = m.sim; s.money = 500000; s.all_unlocked = true; m.ui.hud.hide(); m.ui.set_speed(0); m.playing = true
	for q in [["quiet", 52, 88, 68, 88], ["main", 52, 92, 68, 92], ["road", 52, 96, 68, 96], ["quiet", 52, 88, 52, 92], ["main", 52, 92, 52, 110], ["main", 60, 88, 60, 96], ["quiet", 68, 88, 68, 96]]: print(q, " ", s.apply(s.plan(q[0], Sim.at(q[1], q[2]), Sim.at(q[3], q[4]))))
	for n in ["neu", "alt"]: m.ui.set_art(n == "neu"); m.redraw_all(); await shot("h-" + n, m.pos_i(Sim.at(59, 93)), .9)
	print("done"); quit()
