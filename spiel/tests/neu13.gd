extends SceneTree
## Pictures of everything new in 0.13: -- OUT [FINE]
var m; var s: Sim; var out: String
func _init() -> void: play.call_deferred()
func frames(n: int) -> void: for i in n: await process_frame
func shot(n: String, at_: Vector2, z := .9) -> void:
	m.cam.position = at_; m.cam.zoom = Vector2.ONE * z; m.top.queue_redraw(); await frames(14); root.get_texture().get_image().save_png(out + "/" + n + ".png")
func put(tool: String, a: int, b: int, c := -1, d := -1, opt := {}) -> bool:
	var p := s.plan(tool, Sim.at(a, b), Sim.at(c if c >= 0 else a, d if d >= 0 else b), opt); var ok := s.apply(p)
	if not ok: print("NO ", tool, " ", a, ",", b, " ", p.msg)
	return ok
func at_(a: float, b: float) -> Vector2: return m.pos(a, b)
func run(months: int) -> void: for i in months * 25: s.tick()
func play() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; m.ui.set_speed(0)
	var map := MapMaker.make("plain", 5, .0, .0, .1, 128); m.new_city("easy", map); s = m.sim; s.disasters = false; s.all_unlocked = true; s.money = 900000; m.ui.guide_off = true; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null
	if a.size() > 1: m.ui.set_art(false)
	put("water", 60, 40, 71, 66); put("water", 72, 58, 75, 66); put("water", 40, 74, 58, 79) # a wide river, a bay and a canal
	put("road", 48, 46, 84, 46); put("avenue", 48, 52, 84, 52); put("rail", 48, 43, 84, 43); put("road", 50, 70, 50, 84); put("road", 44, 70, 44, 84); put("road", 44, 70, 60, 70); put("road", 44, 84, 60, 84); put("road", 48, 46, 48, 70)
	await frames(10); await shot("n-bruecke", at_(66, 48), .62); await shot("n-bruecke2", at_(64, 47), 1.2); await shot("n-bogen", at_(47, 77), 1.0)
	# a hill with a tunnel in each direction
	put("raise", 84, 78, 94, 96); put("raise", 86, 80, 92, 94); put("road", 78, 86, 82, 86); put("road", 97, 86, 101, 86); put("tunnel", 82, 86, 97, 86); put("road", 89, 70, 89, 75); put("tunnel", 89, 75, 89, 99)
	await shot("n-tunnel", at_(89, 86), .55); await shot("n-tunnel2", at_(83, 86), 1.5); await shot("n-tunnel3", at_(97, 86), 1.5); await shot("n-tunnel4", at_(89, 76), 1.5); await shot("n-tunnel5", at_(89, 98), 1.5)
	put("road", 81, 58, 81, 68); put("harbor", 78, 62); s._find_goals(); print("ship ", Life.throw_party(s, "schiff"), s.party); if s.party: await frames(60); await shot("n-schiff", m.pos_i(s.party.cell), .9)
	put("oneway", 70, 46, 48, 46); put("buslane", 48, 52, 60, 52); put("promenade", 59, 60, 59, 66); put("dump", 54, 62); put("hotel", 80, 49); await shot("n-spuren", at_(53, 50), 1.3); await shot("n-neubau", at_(58, 62), .8); s.extend(s.anchor[Sim.at(54, 62)]); m.more.upgraded(s.anchor[Sim.at(54, 62)]); await shot("n-ausbau", at_(55, 62), 1.2)
	print("tunnels ", s.tunnels.size(), " way ", s.flow.way(s, Sim.at(78, 86), Sim.at(101, 86)).size()); quit()
