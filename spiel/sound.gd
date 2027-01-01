class_name Sound extends Node
## Music, effects and ambience. Classic mode plays the originals of the player's own copy (see alte_toene.gd); the repository never holds them.

const FILE := "user://klang.cfg"
const OWN := "user://klang_frueher" ## what the player read in from an own copy
const MODERN_SONGS := ["musik_morgen", "musik_stadt", "musik_abend"]
const CLASSIC_SONGS := ["10001", "10003", "10004", "10007", "10008", "10011", "10012", "10013", "10018"]
const LOOPS := ["natur", "verkehr", "fabrik", "wasser", "feuer", "sturm", "ufo", "kinder", "moewen", "grillen", "regen"]
const MILD := ["natur", "verkehr", "fabrik", "wasser", "kinder", "moewen", "grillen", "regen"]
const PLAY := ["park", "bigpark", "school", "zoo"] ## where children play
## our name -> original number; what is missing here stays silent in classic mode
const CLASSIC := {"klick": "505", "strasse": "503", "zone": "503", "bauen": "500", "abriss": "508", "fehler": "501", "zurueck": "503", "meilenstein": "513", "buh": "512", "sirene": "520", "zug": "524", "beben": "504", "flut": "511", "feuer": "507", "sturm": "502", "ufo": "527",
	"strom": "514", "police": "506", "fire": "509", "school": "523", "college": "523", "prison": "522", "harbor": "517", "airport": "518", "arc": "526", "stau": "521", "neu": "529"}
const NAMES := {"music": "Musik", "effects": "Geräusche", "ambience": "Umgebung"}

var main
var volume := {"music": .6, "effects": .8, "ambience": .6}
var classic := false
var folder := ""
var cache := {}
var music: AudioStreamPlayer
var pause := 2.0
var last_song := ""
var loops := {}
var voices: Array[AudioStreamPlayer] = []
var next_voice := 0
var heard = null ## newest feed entry already played
var wait := 0.0
var last_play := {}
var mix := {}

func _ready() -> void:
	find_classic()
	for b in volume:
		if AudioServer.get_bus_index(b) < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	var c := ConfigFile.new()
	if main.autosave and c.load(FILE) == OK:
		for b in volume: volume[b] = clampf(float(c.get_value("volume", b, volume[b])), 0, 1)
		classic = bool(c.get_value("sound", "classic", false)) and has_classic()
	for b in volume: set_volume(b, volume[b], false)
	music = _player("music"); music.finished.connect(func(): pause = randf_range(6, 16))
	for n in 10: voices.append(_player("effects"))
	for n in LOOPS: loops[n] = _player("ambience" if n in MILD else "effects"); loops[n].volume_db = -80.0; mix[n] = 0.0

func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new(); p.bus = bus; add_child(p); return p
func find_classic() -> void:
	var here := OS.get_executable_path().get_base_dir() # a built game may carry them beside itself
	for p in [ProjectSettings.globalize_path(OWN), ProjectSettings.globalize_path("res://").path_join("../Original-Assets/klang"), here.path_join("klang_frueher"), here.path_join("../Resources/klang_frueher")]:
		folder = p.simplify_path()
		if p.is_absolute_path() and has_classic(): return
func own() -> bool: return folder == ProjectSettings.globalize_path(OWN).simplify_path() and has_classic()
func forget_own() -> void: # only files this game wrote itself
	set_classic(false); var d := DirAccess.open(OWN)
	if d:
		for f in d.get_files(): if f.get_extension() in ["wav", "res"] and f.get_basename().get_basename().is_valid_int(): d.remove(f)
	cache.clear(); find_classic()
func has_song(n: String) -> bool: return ["ogg", "res"].any(func(e): return FileAccess.file_exists(folder.path_join(n + "." + e)))
func has_classic() -> bool: return FileAccess.file_exists(folder.path_join("505.wav"))

func _load(n: String) -> AudioStream:
	var old := classic and not n in MODERN_SONGS; var key := ("alt/" if old else "") + n
	if cache.has(key): return cache[key]
	var s: AudioStream = null
	if not old: s = load("res://klang/%s.ogg" % n) if ResourceLoader.exists("res://klang/%s.ogg" % n) else null
	else:
		var id: String = CLASSIC.get(n, n); var path := folder.path_join(id)
		if FileAccess.file_exists(path + ".wav"): s = AudioStreamWAV.load_from_file(path + ".wav")
		elif FileAccess.file_exists(path + ".ogg"): s = AudioStreamOggVorbis.load_from_file(path + ".ogg")
		elif FileAccess.file_exists(path + ".res"): s = ResourceLoader.load(path + ".res", "AudioStreamWAV", ResourceLoader.CACHE_MODE_IGNORE) as AudioStreamWAV
	if s and n in LOOPS:
		s = s.duplicate()
		if s is AudioStreamOggVorbis: s.loop = true
		elif s is AudioStreamWAV: s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate)
	cache[key] = s; return s

func play(n: String, gain := 1.0, gap := .04) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_play.get(n, -9.0) < gap: return
	var s := _load(n)
	if not s: return
	last_play[n] = now; var v := voices[next_voice]; next_voice = (next_voice + 1) % voices.size()
	v.stream = s; v.volume_db = linear_to_db(gain * (.8 if classic else 1.0)); v.pitch_scale = 1.0 if classic else randf_range(.97, 1.03); v.play()

func built(tool: String) -> void:
	if classic:
		if tool in ["police", "fire", "school", "college", "prison", "harbor", "airport"]: play(tool); return
		if tool.begins_with("arc"): play("arc"); return
		if tool == "line" or Sim.THINGS.get(tool, {}).has("power"): play("strom"); return
	play({"doze": "abriss", "grid": "strasse", "round": "strasse", "road": "strasse", "quiet": "strasse", "main": "strasse", "avenue": "strasse", "highway": "strasse", "ramp": "strasse", "raise": "abriss", "lower": "abriss", "level": "abriss", "water": "strasse", "dry": "strasse", "rail": "strasse", "line": "strasse", "zone": "zone", "district": "zone", "tree": "zone", "park": "zone"}.get(tool, "bauen"))

func set_volume(b: String, v: float, keep := true) -> void:
	volume[b] = v; var i := AudioServer.get_bus_index(b); AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v * v, .0001))); AudioServer.set_bus_mute(i, v < .01)
	if keep: store()
func store() -> void:
	if not main.autosave: return
	var c := ConfigFile.new()
	for b in volume: c.set_value("volume", b, volume[b])
	c.set_value("sound", "classic", classic); c.save(FILE)

func set_classic(on: bool) -> void:
	classic = on and has_classic(); store(); music.stop(); pause = .5; last_song = ""
	for v in voices: v.stop()
	for n in loops: loops[n].stop(); loops[n].stream = null; mix[n] = 0.0
	if classic: play("neu")
func skip() -> void: music.stop(); pause = .2

func forget() -> void: heard = main.sim.feed[0] if main.sim.feed else null

func _process(dt: float) -> void:
	if not main.sim: return
	if not music.playing:
		pause -= dt
		if pause <= 0:
			var list: Array = CLASSIC_SONGS.filter(has_song) if classic else MODERN_SONGS
			if list.is_empty(): list = MODERN_SONGS # the Windows edition brings no music this game can read
			var n: String = list.pick_random()
			while n == last_song and list.size() > 1: n = list.pick_random()
			last_song = n; music.stream = _load(n); pause = 20.0
			if music.stream: music.play()
	_news(); wait -= dt
	if wait <= 0: wait = .3; _listen()
	for n in loops:
		var p: AudioStreamPlayer = loops[n]; var want: float = mix[n]; var now := db_to_linear(p.volume_db); now = move_toward(now, want, dt * .9)
		if want > .01 and not p.playing:
			if not p.stream: p.stream = _load(n)
			if p.stream: p.play(randf() * p.stream.get_length() if not classic else 0.0)
		p.volume_db = linear_to_db(maxf(now, .0001))
		if p.playing and now < .002 and want < .01: p.stop()

func _news() -> void:
	var f: Array = main.sim.feed
	if f.is_empty() or is_same(f[0], heard): return
	heard = f[0]; var k: String = f[0].get("key", "")
	if k == "fire": play("sirene", .8, 6)
	elif k == "quake": play("beben")
	elif k == "flood": play("flut")
	elif k == "year": play("geld", .7) if not classic else (play("buh") if main.sim.approval < 35 and main.sim.residents() > 500 else null)
	elif k == "jam" and classic: play("stau", .7)
	elif k.begins_with("m") and k.substr(1).is_valid_int() or k.begins_with("gift_") or k in ["mark", "prize"]: play("meilenstein", .8)
	elif k != "storm": play("meldung", .45, 4)

## Looks at what is on screen and sets the ambience to match.
func _listen() -> void:
	var s: Sim = main.sim; var size: Vector2 = main.get_viewport_rect().size; var near := clampf((main.cam.zoom.x - .1) / .7, 0, 1); var c := {"natur": 0.0, "verkehr": 0.0, "fabrik": 0.0, "wasser": 0.0}; var seen := 0; var kids := 0
	for x in 14:
		for y in 9:
			var i: int = main.pick(main._world(Vector2((x + .5) / 14, (y + .5) / 9) * size))
			if i < 0: continue
			seen += 1
			if s.over(i): c.verkehr += .5 + minf(s.way_traffic[Sim.block(i)] / 40.0, 2)
			elif s.wet[i]: c.wasser += 1.0
			elif Sim.is_road(s.tile[i]): c.verkehr += .5 + minf(s.traffic[i] / 40.0, 2)
			elif s.anchor[i] >= 0 and s.kind(i) == 2 and s.state[i] == Sim.OK: c.fabrik += 1.0
			elif s.tile[i] == Sim.PARK: kids += 1; c.natur += 1.0
			elif s.anchor[i] < 0: c.natur += 1.0
			elif s.thing_at(i) in PLAY: kids += 1; c.natur += .6
	for n in c: mix[n] = 0.0 if classic or not seen else clampf(sqrt(c[n] / seen) * {"natur": .9, "verkehr": 1.2, "fabrik": .8, "wasser": .9}[n], 0, 1) * (.15 + .85 * near) * (1.0 if n in ["natur", "wasser"] or main.speed else .25)
	var night: float = main.light.night; var rain: float = main.light.rain; var cold: float = main.light.season.y; var calm: float = 0.0 if classic or not seen else 1.0
	mix.natur *= 1 - .75 * night; mix.kinder = calm * clampf(sqrt(kids / maxf(seen, 1)) * 1.4, 0, .8) * smoothstep(.4, .9, near) * (1 - night) * (1 - rain) * (1.0 if main.speed else 0.0)
	mix.moewen = calm * clampf(mix.wasser * 1.1 - .25, 0, .6) * (1 - night) * (1 - rain); mix.grillen = calm * clampf(sqrt(c.natur / maxf(seen, 1)), 0, 1) * night * (1 - cold) * (1 - rain) * .7
	mix.regen = calm * rain * (1 - smoothstep(.2, .5, cold)) * .8
	var fire := 0.0
	var view: Rect2 = main.seen().grow(200)
	for i in s.fires: if view.has_point(main.pos_i(i)): fire += .35
	mix.feuer = minf(fire, 1) * (.3 + .7 * near)
	mix.sturm = .9 if s.storm and s.storm.kind == "tornado" and main.speed else 0.0
	mix.ufo = .6 if s.storm and s.storm.kind == "ufo" and main.speed else 0.0
	if main.trains and near > .4 and randf() < .012 and main.speed: play("zug", .5, 25)
