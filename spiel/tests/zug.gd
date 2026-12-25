extends SceneTree
## How fast does dragging answer? Real mouse events on a saved city: ... --script res://tests/zug.gd -- OUT SAVE
var m
func _init() -> void: play.call_deferred()
func ev(p: Vector2, down) -> void:
	var f: float = root.content_scale_factor; var e
	if down == null: e = InputEventMouseMotion.new(); e.button_mask = 1
	else: e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = down
	e.position = p * f; e.global_position = p * f; Input.parse_input_event(e)
func play() -> void:
	var args := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	m = current_scene; m.autosave = false
	if args.size() > 1: m.sim.restore(args[1]); m.redraw_all(); m.cam.position = m.pos_i(m.sim.start); m.cam.zoom = Vector2.ONE * .55
	m.sim.money = 9999999; m.ui.set_speed(1); for i in 60: await process_frame
	var idle := []
	for i in 120: var t := Time.get_ticks_usec(); await process_frame; idle.append((Time.get_ticks_usec() - t) / 1000.0)
	idle.sort(); print("idle frame ms: median %.1f p95 %.1f worst %.1f  fps %d residents %d" % [idle[60], idle[114], idle[119], Engine.get_frames_per_second(), m.sim.residents()])
	for q in [["roads", 0], ["homes", 0], ["shops", 1]]:
		m.ui.choose(q[0]); for i in 5: await process_frame
		var mid: Vector2 = m.get_viewport_rect().size / 2 + Vector2(60, 60); var times := []; var plans := []; var seen_ := -1
		ev(mid, null); await process_frame; ev(mid, true)
		for i in 60:
			ev(mid + Vector2(i * 5, i * 2.5), null); var t := Time.get_ticks_usec(); await process_frame; times.append((Time.get_ticks_usec() - t) / 1000.0)
			if seen_ < 0 and m.plan and m.plan.cells.size() > 1: seen_ = i
			var a := Time.get_ticks_usec(); m._mark = []; m._replan(mid + Vector2(i * 5, i * 2.5)); plans.append((Time.get_ticks_usec() - a) / 1000.0)
		var first: Array = times.slice(0, 6).map(func(x): return snappedf(x, .1)); times.sort(); plans.sort()
		print("%s: first frames %s median %.1f p95 %.1f worst %.1f | replan median %.2f worst %.2f | more than one cell at frame %d, cells %d %s" % [q[0], first, times[30], times[57], times[59], plans[30], plans[59], seen_, m.plan.cells.size(), m.plan.msg])
		m.ui.let_go(); m.drag_from = -1; ev(mid, false); await process_frame
	quit()
