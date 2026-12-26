extends SceneTree
## Pictures of maps seen from above, and a city without any buttons. -- OUT [FIRST]
const MENU := preload("res://menue.gd")
const VIEW := {12: [88, 60, .32], 13: [64, 64, .3], 14: [64, 64, .32]} ## where to look: a, b, zoom
func _init() -> void: play.call_deferred()
func play() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; m.ui.set_speed(0); var info := []
	for n in range(int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 0, MENU.MAPS.size()):
		var q: Array = [MENU.MAPS[n][1]] + MENU.MAPS[n].slice(3); var d := MapMaker.make(q[0], q[1], q[2], q[3], q[4], 128); m.new_city("easy", d); var s: Sim = m.sim; s.day = 25 * 6; m.light.weather = "klar"; m.light._weather_left = 9999; m.light.clock = .5; m.light.jump(); var im := Image.create(128, 128, false, Image.FORMAT_RGB8); var dry := 0; var trees := 0; var top := 0; var flat := 0
		for i in 128 * 128:
			var h: int = s.land[i]; var c: Color
			if s.wet[i]: c = Color("0f4a55")
			else:
				dry += 1; top = maxi(top, h); flat += int(not s.slope[i]); c = Color("5b7a3a").lerp(Color("b89a62"), clampf((h - 5) / 8.0, 0, 1))
				if Sim.is_tree(s.tile[i]): trees += s.tile[i] - 5; c = c.lerp(Color("2c4a22"), .55)
				var e: int = s.land[i - 1] if i % 128 else h; c = c.lightened(clampf((h - e) * .13, 0, .3)) if h > e else c.darkened(clampf((e - h) * .16, 0, .4))
			im.set_pixel(i % 128, i / 128, c)
		im.save_png("%s/karte%d.png" % [out, n]); m.ui.relief(d).save_png("%s/relief%d.png" % [out, n]); m.ui.root.hide(); m.redraw_all(); var v: Array = VIEW.get(n, [64, 64, .44]); m.cam.zoom = Vector2.ONE * v[2]; m.cam.position = m.pos(v[0], v[1]); m.ui.set_process(false); m.top.hide()
		for e in 4: await process_frame
		root.get_texture().get_image().save_png("%s/blick%d.png" % [out, n]); info.append({"land": roundi(dry / 163.84), "flach": roundi(flat / 163.84), "baum": trees, "hoch": top - 4})
	print(JSON.stringify(info)); quit()
