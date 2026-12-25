extends SceneTree
## Plays every sound on a dummy device and measures the level on each bus: Godot --audio-driver Dummy --path spiel --script res://tests/klang.gd -- OUTDIR
var bad := 0; var m
func _init() -> void: play.call_deferred()
func check(n: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", n, info]); if not ok: bad += 1
func level(bus: String, sec: float) -> float:
	# capture every sample, a meter read once per frame misses short clicks
	var i := AudioServer.get_bus_index(bus); var c: AudioEffectCapture
	if AudioServer.get_bus_effect_count(i): c = AudioServer.get_bus_effect(i, 0)
	else: c = AudioEffectCapture.new(); c.buffer_length = 3; AudioServer.add_bus_effect(i, c)
	c.clear_buffer(); var t := Time.get_ticks_msec(); var top := 0.0
	while Time.get_ticks_msec() - t < sec * 1000:
		await process_frame
		for f in c.get_buffer(c.get_frames_available()): top = maxf(top, maxf(absf(f.x), absf(f.y)))
	top = linear_to_db(maxf(top, 1e-6))
	return top
func play() -> void:
	if OS.get_cmdline_user_args().is_empty(): print("FAILED: needs an output folder"); quit(1); return # without it the game would store settings
	change_scene_to_file("res://main.tscn")
	for i in 8: await process_frame
	m = current_scene; m.autosave = false; var so: Sound = m.sound; var s: Sim = m.sim; m.ui.set_speed(0); so.wait = 1e9
	for n in so.mix: so.mix[n] = 0.0
	for mode in [false, true]:
		if mode and not so.has_classic(): print("no originals here, classic skipped"); break
		so.set_classic(mode); so.pause = 1e9; await level("effects", 1.8); var quiet := []; var tag := "classic" if mode else "modern"
		for n in ["klick", "strasse", "zone", "bauen", "abriss", "fehler", "zurueck", "meilenstein", "sirene", "zug", "beben", "flut"] + (["buh", "strom", "police", "fire", "school", "prison", "harbor", "airport", "arc", "stau", "neu"] if mode else ["meldung", "geld"]):
			for v in so.voices: v.stop()
			await level("effects", .08); so.play(n, 1, 0); var l: float = await level("effects", .45)
			if l < -40 or l > 0: quiet.append([n, l])
		check(tag + " effects audible, no clipping", quiet.is_empty(), quiet)
		for v in so.voices: v.stop()
		for n in ["feuer", "sturm", "ufo"] + ([] if mode else ["natur", "verkehr", "fabrik", "wasser"]):
			so.mix[n] = 1.0; var l: float = await level(so.loops[n].bus, 1.3); so.mix[n] = 0.0; so.loops[n].stop(); check("%s loop %s" % [tag, n], l > -45 and l < 0, l)
		for n in Sound.CLASSIC_SONGS if mode else Sound.MODERN_SONGS:
			so.music.stream = so._load(n); so.music.play(); so.music.seek(12); var l: float = await level("music", .5); if l < -45 or l > 0: check("song " + n, false, l)
		check(tag + " music plays", so.music.playing); so.music.stop()
	so.set_classic(false); so.pause = 0; await level("music", .4); check("music starts by itself", so.music.playing, so.last_song)
	m.ui.toggle("options"); await process_frame; await process_frame; var r: Rect2 = m.ui.side_panel.get_global_rect(); check("menu fits", r.end.y < m.get_viewport_rect().size.y - 100, r.end.y)
	so.wait = 0; m.cam.zoom = Vector2.ONE; await level("ambience", .8); check("nature around an empty map", so.mix.natur > .3 and so.mix.fabrik == 0, so.mix); so.set_volume("ambience", 0); check("mute", AudioServer.is_bus_mute(AudioServer.get_bus_index("ambience")))
	s.strike("quake"); await level("effects", .1); check("news trigger sounds", so.last_play.has("beben"))
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/ton.png"); print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
