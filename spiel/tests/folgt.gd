extends SceneTree
## How many frames the preview lags behind the pointer. -- SAVE
func _init() -> void: play.call_deferred()
func play() -> void:
	change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; var s: Sim = m.sim; s.restore(OS.get_cmdline_user_args()[0]); s.money = 900000; m.redraw_all(); m.ui.set_speed(2); m.direct = true; m.set_process(false)
	if OS.get_cmdline_user_args().size() > 1: for i in 60: await process_frame
	for tool in ["road", "zone", "doze"]: for n in 4:
		var a := -1
		for i in Sim.N * Sim.N: if a < 0 and i > 2500 + n * 1300 and i % Sim.N < 100 and (s.tile[i] == Sim.ROAD if n % 2 else true) and not s.plan("road", i, i + 12 * Sim.N).msg: a = i
		if a < 0: print(tool, " no place"); continue
		m.set_tool(tool, {"zone": 1} if tool == "zone" else {}); m.cam.position = m.pos_i(a); await process_frame
		var spot := func(i: int) -> Vector2: return (m.pos_i(i) + Vector2(0, 16) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2
		m._ask_mouse(false, spot.call(a)); await process_frame; var late := 0; var got := []
		for k in 13:
			m._ask_mouse(true, spot.call(a + k * Sim.N)); if m.hover != a + k * Sim.N or m.drag_from != a or k and m.plan.is_empty(): late += 1
			got.append(m.plan.get("cells", []).size()); await process_frame
		print(tool, " starts on ", s.tile[a], " late ", late, " cells ", got, " from ", m.drag_from - a, " hover ", m.hover - a - 12 * Sim.N, " world off ", m._world(spot.call(a)) - m.pos_i(a), " zoom ", m.cam.zoom.x); m.drag_from = -1; m.plan = {}; m._ask_mouse(false, Vector2(-9, -9)); await process_frame
	quit()
