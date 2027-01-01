class_name AlteToene extends RefCounted
## Reads the sounds of the player's own copy of the 1990s classic and turns them into files in the player's own folder.
## The game ships none of them. DOS edition: SC2000.DAT with VOC sounds and XMI music. Windows edition: a folder with 500.WAV and so on, sounds only.

const RATE := 44100
const STEP := 32 ## samples between two looks at the envelopes
const DEPTH := 6
const MOST := 6000 ## folders looked at before giving up
const PLACES := ["/Applications", "~/Applications", "~/Games", "~/Downloads", "C:/GOG Games", "C:/Games", "C:/MAXIS", "C:/SC2000", "C:/Program Files/Maxis", "C:/Program Files (x86)/Maxis", "C:/Program Files (x86)/GOG Galaxy/Games", "C:/Program Files/EA Games", "C:/Program Files (x86)/Origin Games", "C:/Program Files (x86)/Steam/steamapps/common"]

var out := ""
var songs := []
var state := "" ## "", "search", "sounds", "music", "done", "nothing", "broken"
var done := 0
var stop := false
var thread: Thread

func begin(places: Array, out_: String, songs_: Array) -> void:
	halt(); out = out_; songs = songs_; state = "search"; done = 0; stop = false; thread = Thread.new(); thread.start(_work.bind(places), Thread.PRIORITY_LOW)
func halt() -> void:
	stop = true
	if thread: thread.wait_to_finish(); thread = null
func busy() -> bool: return state in ["search", "sounds", "music"]
static func places() -> Array:
	var home := OS.get_environment("USERPROFILE" if OS.get_name() == "Windows" else "HOME")
	return PLACES.map(func(p): return p.replace("~", home)).filter(func(p): return DirAccess.dir_exists_absolute(p))

func _work(list: Array) -> void:
	var found := {}
	for p in list:
		found = look(p)
		if found: break
	if stop: return
	if not found: state = "nothing"; return
	state = "sounds"; DirAccess.make_dir_recursive_absolute(out); var n := 0; var files := {}
	if found.has("waves"):
		for id in found.waves:
			var s := AudioStreamWAV.load_from_file(found.waves[id])
			if s and s.save_to_wav(out.path_join(id + ".wav")) == OK: n += 1
	else:
		files = archive(found.data)
		for k in files:
			if k.ends_with(".VOC"):
				var s := voc(files[k])
				if s and s.save_to_wav(out.path_join(k.substr(0, 3) + ".wav")) == OK: n += 1
	if n < 10 or not FileAccess.file_exists(out.path_join("505.wav")): state = "broken"; return
	if files.has("GM.AD") and songs:
		state = "music"; var bank := patches(files["GM.AD"])
		var group := WorkerThreadPool.add_group_task(func(i): _song(files, bank, songs[i]), songs.size(), clampi(OS.get_processor_count() / 2, 1, 4), false)
		WorkerThreadPool.wait_for_group_task_completion(group)
	if not stop: state = "done"

func _song(files: Dictionary, bank: Dictionary, id: String) -> void:
	if stop or not files.has(id + ".XMI"): return
	var s := render(files[id + ".XMI"], bank)
	if not s or stop: return
	var raw := out.path_join(id + ".roh.wav"); s.save_to_wav(raw); s = AudioStreamWAV.load_from_file(raw, {"compress/mode": 2}) # a quarter of the size
	if s: ResourceSaver.save(s, out.path_join(id + ".res"))
	DirAccess.remove_absolute(raw); done += 1

## {"data": bytes} for the DOS edition, {"waves": {id: path}} for the Windows edition, {} for neither
func look(start: String) -> Dictionary:
	if FileAccess.file_exists(start):
		if start.get_extension().to_lower() == "zip": return _zip(start)
		return {"data": FileAccess.get_file_as_bytes(start)} if start.get_file().to_upper() == "SC2000.DAT" else look(start.get_base_dir())
	var queue := [[start, 0]]; var seen := 0
	while queue and seen < MOST and not stop:
		var at: Array = queue.pop_front(); seen += 1; var d := DirAccess.open(at[0])
		if not d: continue
		d.include_hidden = false; var waves := {}
		for f in d.get_files():
			var u := f.to_upper()
			if u == "SC2000.DAT":
				var b := FileAccess.get_file_as_bytes(at[0].path_join(f))
				if archive(b).has("505.VOC"): return {"data": b}
			elif u.length() == 7 and u.ends_with(".WAV") and u[0] == "5" and u.substr(0, 3).is_valid_int(): waves[u.substr(0, 3)] = at[0].path_join(f)
		if waves.size() >= 10 and waves.has("505"): return {"waves": waves}
		if at[1] < DEPTH:
			for f in d.get_directories():
				if not d.is_link(f): queue.append([at[0].path_join(f), at[1] + 1])
	return {}
func _zip(p: String) -> Dictionary:
	var z := ZIPReader.new()
	if z.open(p) != OK: return {}
	for f in z.get_files():
		if f.get_file().to_upper() == "SC2000.DAT":
			var b := z.read_file(f); z.close(); return {"data": b} if archive(b).has("505.VOC") else {}
	z.close(); return {}

static func archive(b: PackedByteArray) -> Dictionary: # 12 letters name, 4 bytes offset, the first offset ends the list
	var names := []; var i := 0; var first := b.size()
	while i + 16 <= first:
		var o := b.decode_u32(i + 12)
		if o < i or o > b.size(): return {}
		first = mini(first, o) if o else first; names.append([b.slice(i, i + 12).get_string_from_ascii().strip_edges(), o]); i += 16
	var files := {}
	for k in names.size(): if names[k][0]: files[names[k][0]] = b.slice(names[k][1], names[k + 1][1] if k + 1 < names.size() else b.size())
	return files

static func voc(b: PackedByteArray) -> AudioStreamWAV:
	if b.size() < 26: return null
	var p := b.decode_u16(20); var pcm := PackedByteArray(); var rate := 11025
	while p + 4 <= b.size() and b[p]:
		var n := b[p + 1] | b[p + 2] << 8 | b[p + 3] << 16; var q := p + 4
		if b[p] == 1 and n > 2: rate = 1000000 / (256 - b[q]); pcm.append_array(b.slice(q + 2, q + n))
		elif b[p] == 2: pcm.append_array(b.slice(q, q + n))
		elif b[p] == 3:
			var s := PackedByteArray(); s.resize(b.decode_u16(q) + 1); s.fill(128); pcm.append_array(s)
		p = q + n
	if pcm.is_empty(): return null
	var d := PackedByteArray(); d.resize(pcm.size() * 2); var fade := mini(75, pcm.size() / 2)
	for i in pcm.size(): d.encode_s16(i * 2, int((pcm[i] - 128) * 256 * minf(1, float(pcm.size() - 1 - i) / fade if fade else 1.0)))
	return _wave(d, rate, false)
static func _wave(d: PackedByteArray, rate: int, stereo: bool) -> AudioStreamWAV:
	var s := AudioStreamWAV.new(); s.format = AudioStreamWAV.FORMAT_16_BITS; s.mix_rate = rate; s.stereo = stereo; s.data = d; return s

static func patches(g: PackedByteArray) -> Dictionary: # instruments for the FM chip: bank * 256 + number -> 12 bytes
	var t := {}; var p := 0
	while p + 6 <= g.size() and g[p + 1] != 255:
		var o := g.decode_u32(p + 2); t[g[p + 1] * 256 + g[p]] = g.slice(o + 2, o + 14); p += 6
	return t

static func _var(b: PackedByteArray, p: int) -> Array: # number of variable length, place behind it
	var v := 0
	while b[p] & 128: v = v << 7 | b[p] & 127; p += 1
	return [v << 7 | b[p], p + 1]
static func events(b: PackedByteArray) -> Array: # [notes, seconds]; a note: start, length, channel, key, strength, instrument, volume, side, bend
	var p := 0
	while p + 8 < b.size() and b.slice(p, p + 4).get_string_from_ascii() != "EVNT": p += 1
	p += 8; var t := 0; var prog := []; var vol := []; var ex := []; var pan := []; var bend := []; var notes := []
	for c in 16: prog.append(0); vol.append(100.0); ex.append(127.0); pan.append(.5); bend.append(0.0)
	while p < b.size():
		var c := b[p]
		if c < 128: t += c; p += 1; continue
		var ch := c & 15
		if c == 255:
			if b[p + 1] == 0x2f: break
			var q := _var(b, p + 2); p = q[1] + q[0]
		elif c == 240 or c == 247: var q := _var(b, p + 1); p = q[1] + q[0]
		else:
			match c >> 4:
				9:
					var q := _var(b, p + 3); notes.append([t / 120.0, q[0] / 120.0, ch, b[p + 1], b[p + 2], prog[ch], vol[ch] * ex[ch] / 127.0, pan[ch], bend[ch]]); p = q[1]
				11:
					var v := float(b[p + 2])
					match b[p + 1]:
						7: vol[ch] = v
						11: ex[ch] = v
						10: pan[ch] = .2 + .6 * v / 127.0
					p += 3
				14: bend[ch] = ((b[p + 2] << 7 | b[p + 1]) - 8192) / 8192.0 * 2; p += 3
				12: prog[ch] = b[p + 1]; p += 2
				13: p += 2
				_: p += 3
	return [notes, t / 120.0]

func render(b: PackedByteArray, bank: Dictionary) -> AudioStreamWAV: # a small two operator FM synthesiser after the YM3812 data sheet
	var e := events(b); var n := int((e[1] + 1.5) * RATE); var left := PackedFloat32Array(); left.resize(n); var right := left.duplicate(); var forms := []
	for w in 4:
		var f := PackedFloat32Array(); f.resize(4096)
		for i in 4096:
			var s := sin(TAU * i / 4096); f[i] = [s, maxf(s, 0), absf(s), absf(s) if i % 2048 < 1024 else 0.0][w]
		forms.append(f)
	for a in e[0]:
		if stop: return null
		var drum: bool = a[2] == 9; var q = bank.get(127 * 256 + a[3] if drum else a[5])
		if q == null or q.size() < 12: continue
		var key: int = q[0] if drum else a[3] + (q[0] - 256 if q[0] > 127 else q[0])
		_note(left, right, forms, a[0], maxf(a[1], .03), key, a[4] / 127.0 * a[6] / 127.0, a[8], a[7], q)
	var sum := 0.0
	for i in n: sum += left[i] * left[i] + right[i] * right[i]
	var k := .13 / sqrt(sum / (2 * n) + 1e-9); var d := PackedByteArray(); d.resize(n * 4)
	for i in n: d.encode_s16(i * 4, int(tanh(left[i] * k) * 29490)); d.encode_s16(i * 4 + 2, int(tanh(right[i] * k) * 29490))
	return _wave(d, RATE, true)

const MUL := [.5, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 12, 12, 15, 15]
static func _rate(r: int, rof: int) -> float: return pow(2, (minf(r * 4 + rof, 63) - 4) / 4) if r else 0.0
static func _op(ctl: int, ksl: int, ad: int, sr: int, f: float, extra: float) -> Array: # attack, decay, sustain level, release, base level, holds, trembles
	var block := clampi(int(floor(log(f / 48.5) / log(2))), 0, 7); var code := block * 2 + int(f / 48.5 / pow(2, block) > 1.5); var rof := code if ctl & 16 else code >> 2
	return [_rate(ad >> 4, rof) / 2.826, _rate(ad & 15, rof) * 96 / 39.28, 93.0 if sr >> 4 == 15 else (sr >> 4) * 3.0, _rate(sr & 15, rof) * 96 / 39.28, (ksl & 63) * .75 + maxf(log(f / 110) / log(2), 0) * [0, 3, 1.5, 6][ksl >> 6] + extra, bool(ctl & 32), bool(ctl & 128)]
static func _env(o: Array, s: Array, on: bool, dt: float) -> void: # s: stage, loudness in dB below full
	if not on and s[0] < 3: s[0] = 3
	match s[0]:
		0:
			s[1] -= (s[1] * .9 + 6) * o[0] * dt * 5
			if o[0] > 5000 or s[1] <= 0: s[1] = 0.0; s[0] = 1
		1:
			s[1] += o[1] * dt
			if s[1] >= o[2]: s[0] = 2
		2: if not o[5]: s[1] += o[3] * dt
		_: s[1] += o[3] * dt
	s[1] = minf(s[1], 96)
func _note(left: PackedFloat32Array, right: PackedFloat32Array, forms: Array, start: float, dur: float, key: float, vel: float, bend: float, pan: float, q: PackedByteArray) -> void:
	var f := 440 * pow(2, (key + bend - 69) / 12); var quiet := -20 * log(vel) / log(10) if vel > .01 else 40.0; var both: bool = q[6] & 1; var k := q[6] >> 1 & 7; var back := pow(2, k - 6) * .5 if k else 0.0
	var oa := _op(q[1], q[2], q[3], q[4], f, quiet if both else 0.0); var ob := _op(q[7], q[8], q[9], q[10], f, quiet); var sa := [0, 96.0]; var sb := [0, 96.0]
	var fa: PackedFloat32Array = forms[q[5] & 3]; var fb: PackedFloat32Array = forms[(q[11] if q.size() > 11 else 0) & 3]; var i := int(start * RATE); var off := int((start + dur) * RATE); var n := left.size()
	var pa := 0.0; var pb := 0.0; var o1 := 0.0; var o2 := 0.0; var la := 0.0; var lb := 0.0; var gl := 1 - pan; var da: float = f * MUL[q[1] & 15] / RATE; var db: float = f * MUL[q[7] & 15] / RATE
	while i < n:
		var on := i < off; _env(oa, sa, on, STEP / float(RATE)); _env(ob, sb, on, STEP / float(RATE))
		if not on and sb[1] >= 96 and lb < 1e-5: return
		var t := i / float(RATE); var trem := pow(10, -(1 + sin(TAU * 3.7 * t)) * .5 / 20); var vib := pow(2, sin(TAU * 6.1 * t) * 7 / 1200)
		var ta := pow(10, -(sa[1] + oa[4]) / 20) * (trem if oa[6] else 1.0) if sa[1] < 96 else 0.0; var tb := pow(10, -(sb[1] + ob[4]) / 20) * (trem if ob[6] else 1.0) if sb[1] < 96 else 0.0
		var xa := da * (vib if q[1] & 64 else 1.0); var xb := db * (vib if q[7] & 64 else 1.0); var ga := (ta - la) / STEP; var gb := (tb - lb) / STEP; var end := mini(i + STEP, n)
		while i < end:
			la += ga; lb += gb; var x := la * fa[int((pa + (o1 + o2) * back) * 4096) & 4095]; o2 = o1; o1 = x
			var y := x + lb * fb[int(pb * 4096) & 4095] if both else lb * fb[int((pb + x * 4) * 4096) & 4095]
			pa += xa; pb += xb; left[i] += y * gl; right[i] += y * pan; i += 1
		la = ta; lb = tb
