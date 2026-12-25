extends SceneTree
## Frame times while a street is dragged. -- SAVE W H
var m
func _init() -> void: play.call_deferred()
func ev(p: Vector2, down = null) -> void:
	var e
	if down == null: e = InputEventMouseMotion.new(); e.button_mask = 1 if held else 0
	else: e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = down; held = down
	e.device = 77; e.position = p * root.content_scale_factor; e.global_position = e.position; Input.parse_input_event(e)
var held := false
func run(tool_: String, o: Dictionary, from: Vector2, label: String) -> void:
	m.ui.choose("look"); for i in 20: await process_frame
	m.set_tool(tool_, o); ev(from); for i in 20: await process_frame
	var t := []; var seen := -1; var last := Time.get_ticks_usec(); var cost := []
	ev(from, true)
	for i in 40:
		ev(from + Vector2(i * 9, i * 4.5)); await process_frame
		var n := Time.get_ticks_usec(); t.append(snappedf((n - last) / 1000.0, .1)); last = n
		if i == 1 and label == "road0" or i == 14 and label.begins_with("ro"): await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/z-%s-%d.png" % [OS.get_environment("OUT"), label.replace(" ", "_"), i]); last = Time.get_ticks_usec()
		if seen < 0 and m.plan and m.plan.get("cells", []).size() > 1: seen = i
	var a := Time.get_ticks_usec(); m._mark = []; m._replan(from + Vector2(360, 180)); cost = [Time.get_ticks_usec() - a, m.plan.get("msg", "")]
	print(label, " frames ", t, " plan seen at frame ", seen, " one plan us ", cost); m.drag_from = -1; m.plan = {}; ev(from, false); for i in 5: await process_frame
func play() -> void:
	var A := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	root.add_child(preload("res://tests/nur_test.gd").new()); m = current_scene; m.autosave = false; root.size = Vector2i(int(A[1]), int(A[2])); print(m.sim.restore(A[0]), root.size, DisplayServer.window_get_size()); m.redraw_all(); m.playing = true; m.cam.position = m.pos_i(m.sim.start); m.ui.set_speed(1)
	for i in 60: await process_frame
	var c: Vector2 = m.get_viewport_rect().size / 2
	for n in 2: await run("road", {}, c + Vector2(-200, 120 + n * 60), "road%d" % n)
	await run("zone", {"zone": 1}, c + Vector2(-200, 100), "zone"); await run("doze", {}, c + Vector2(-200, 100), "doze")
	m.ui.set_speed(0); await run("road", {}, c + Vector2(-200, 150), "road paused")
	var at := -1
	for i in Sim.N * Sim.N:
		if m.sim.anchor[i] != i or not m.sim.stage[i]: continue
		var p: Dictionary = m.sim.plan("school", i, i)
		if not p.msg and p.get("raze", {}).size() > 2 and p.raze.size() < 10: at = i; break
	m.ui.choose("care"); m.set_tool("school"); m.cam.position = m.pos_i(at); for i in 10: await process_frame
	ev(((m.pos_i(at) + Vector2(0, 16) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2)); for i in 8: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_environment("OUT") + "/z-schule.png"); quit()
