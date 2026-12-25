extends SceneTree
## Side panels with changing text at every window height around their own length: the layout has to settle. -- SAVE PART PARTS [STEP]
const WORDS := ["Haus", "Die Feuerwehr", "Stadtrat", "braucht", "mehr", "Straßenbahnhaltestelle", "am Fluss", "seit gestern", "und", "ein neuer Park", "Wasser", "Krankenhaus", "Bürgermeister", "froh", "im Viertel"]
var m; var count := 0; var worst := 0; var rng := RandomNumberGenerator.new()
func frames(n: int) -> void: for i in n: await process_frame
func words(n: int) -> String:
	var t := ""; for i in n: t += WORDS[rng.randi() % WORDS.size()] + " "
	return t.strip_edges()
func scroll(): return m.ui.side_panel.find_children("*", "ScrollContainer", true, false)[0]
func _init() -> void: play.call_deferred()
func play() -> void:
	var a := OS.get_cmdline_user_args(); var part := int(a[1]); rng.seed = 100 + part
	change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; var s: Sim = m.sim; s.restore(a[0]); m.ui.set_speed(0)
	root.size_changed.disconnect(m.fit); root.min_size = Vector2i.ZERO; root.content_scale_factor = 1; m.set_process(false); Engine.max_fps = 0
	for l in m.get_children(): if l is CanvasItem and l != m.ui: l.hide()
	var began := Time.get_ticks_msec(); var cases := 0
	while Time.get_ticks_msec() - began < 40000:
		var c: String = ["paper", "voices", "paper", "city", "laws", "stars"][cases % 6]; cases += 1; var news := []
		for n in rng.randi_range(2, 4): news.append({"head": words(rng.randi_range(2, 9)), "text": words(rng.randi_range(4, 40)), "cell": -1})
		s.papers = [{"month": 5, "news": news}, {"month": 4, "news": news}]; s.feed = []
		for n in 7: s.feed.append({"day": n * 40, "text": words(rng.randi_range(3, 16)), "cell": -1})
		root.size = Vector2i(1440, 2400); await frames(2); printerr("open ", c, " number ", cases); m.ui.toggle(c, true); await frames(4); var want: float = scroll().size.y
		for d in range(-34, 10):
			var h := int(want) + 242 + d; if h < 560: continue
			printerr("case ", c, " seed ", rng.seed, " number ", cases, " height ", h, " want ", want); root.size = Vector2i(1440, h); await frames(1); count = 0
			m.ui._side(); scroll().get_child(0).minimum_size_changed.connect(func(): count += 1); await frames(3)
			if count > worst: worst = count; print("worst ", c, " ", h, " want ", want, " changes ", count)
	print("ALL PASSED ", cases, " worst ", worst); quit()
