extends SceneTree
## Pictures of the money panels: ... --script res://tests/geld.gd -- OUTDIR
var m; var out: String
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func shot(n: String) -> void: await create_timer(.7).timeout; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; var ui = m.ui; ui.guide_off = true; var s: Sim = m.sim; s.begin("hard"); s.money = 60000; s.disasters = false; s.all_unlocked = true; var a: int = s.start / 128; var b: int = s.start % 128
	for q in [["road", a - 12, b, a + 12, b], ["coal", a - 9, b + 3, a - 9, b + 3], ["zone", a - 6, b + 1, a + 3, b + 3, 2], ["zone", a - 6, b - 3, a, b - 1, 3], ["zone", a + 4, b + 1, a + 12, b + 3, 5], ["police", a + 3, b - 2, a + 3, b - 2], ["school", a + 7, b - 2, a + 7, b - 2]]: s.apply(s.plan(q[0], Sim.at(q[1], q[2]), Sim.at(q[3], q[4]), {"zone": q[5]} if q.size() > 5 else {}))
	for i in 25 * 40: s.tick()
	s.laws["parking"] = true; s.money = 3200; m.redraw_all(); ui.set_speed(0); ui.toggle("budget"); await shot("g-haushalt"); s.tax = [2, 2, 2, 2]; ui.toggle("budget", true); await shot("g-minus"); ui.toggle("laws"); await shot("g-gesetze"); ui.toggle("laws")
	s.money = -21000; s.broke = true; await shot("g-pleite"); ui.close_founding(); s.fresh_start(); ui.found(); await shot("g-neu"); quit()
