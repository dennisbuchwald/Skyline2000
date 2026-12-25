extends SceneTree
## Longest frame while a street is built for real: drag and let go. -- SAVE
func _init() -> void: play.call_deferred()
func play() -> void:
	change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; var s: Sim = m.sim; s.restore(OS.get_cmdline_user_args()[0]); s.money = 900000; s.all_unlocked = true; m.redraw_all(); m.ui.set_speed(2); m.set_process(true); m.direct = true
	for i in 200: await process_frame
	m.ui.choose("roads")
	for tool in ["road", "oneway", "doze", "zone"]:
		for n in 3:
			var a := -1
			for i in Sim.N * Sim.N: if a < 0 and i > 3000 + n * 1700 and not s.plan("road", i, i + 12 * Sim.N if i + 12 * Sim.N < Sim.N * Sim.N else i).msg and i % Sim.N < 110: a = i
			if a < 0: continue
			m.cam.position = m.pos_i(a); m.set_tool(tool, {"zone": 1} if tool == "zone" else {}); m.set_process(false); for i in 30: await process_frame
			var spot := func(i: int) -> Vector2: return (m.pos_i(i) + Vector2(0, 16) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2
			m._ask_mouse(false, spot.call(a)); await process_frame; var t := []; var last := Time.get_ticks_usec(); m._ask_mouse(true, spot.call(a))
			for k in 13: m._ask_mouse(true, spot.call(a + k * Sim.N)); await process_frame; var u := Time.get_ticks_usec(); t.append(snappedf((u - last) / 1000.0, .1)); last = u
			var cells: int = m.plan.get("cells", []).size(); m._ask_mouse(false, spot.call(a + 12 * Sim.N)); var r := []
			for k in 8: await process_frame; var u := Time.get_ticks_usec(); r.append(snappedf((u - last) / 1000.0, .1)); last = u
			print(tool, " cells ", cells, " drag worst ", t.max(), " ms, after letting go worst ", r.max(), " ms"); m.set_process(true)
	quit()
