class_name MapMaker
## Makes new landscapes: heights at the cell corners, water and trees.

static var N := 128
static var E := 129
const SEA := 4
const KINDS := {"river": ["Flusstal", "Ein Fluss mündet in eine Bucht"], "coast": ["Küste", "Strand auf einer Seite, Hügel dahinter"], "mountains": ["Bergland", "Hohe Berge, Täler und Seen"], "islands": ["Inseln", "Viel Wasser, Brücken helfen"], "plain": ["Ebene", "Flaches Land, viel Platz"]}

## hills, water and trees go from 0 to 1.
static func make(kind: String, seed_: int, hills := .5, water := .5, trees := .5, size := 128) -> Dictionary:
	N = size; E = N + 1; var f := N / 128.0
	var rng := RandomNumberGenerator.new(); rng.seed = seed_; var swap := rng.randf() < .5; var flip := rng.randf() < .5; var turn := rng.randf() < .5
	var big := _noise(seed_, .011, 3); var mid := _noise(seed_ + 1, .02, 4); var line := _noise(seed_ + 2, .013, 2); var wood := _noise(seed_ + 3, .06, 3)
	var shore := PackedFloat32Array(); shore.resize(E * E) # rough distance to the water, below 0 = wet
	var relief := shore.duplicate()
	for a in E:
		for b in E:
			var p := b if swap else a; var q := a if swap else b
			if flip: p = N - p
			if turn: q = N - q
			var m := mid.get_noise_2d(a, b); var g := big.get_noise_2d(a, b); var d := 99.0; var h := 0.0
			match kind:
				"river":
					var bay := clampf((p - N + 40) / 40.0, 0, 1); d = absf(q - N / 2.0 - 34 * f * line.get_noise_2d(p, 0)) - 1.6 - water * 3.6 - bay * bay * (12 + 50 * water) + m * 3; h = .5 + g * .9 + m * .5
				"coast": d = q - (16 + water * 42) * f + 26 * line.get_noise_2d(p, 0) + m * 14; h = .35 + g * .8 + m * .5 + clampf(d / 110, 0, .5)
				"mountains": d = (g * .75 + m * .45 + .62 - water * .5) * 26; h = .55 + absf(g) * 1.3 + m * .6
				"islands":
					var rim := maxf(absf(a - N / 2.0), absf(b - N / 2.0)) / (N / 2.0); d = (g * 1.1 + m * .5 + .52 - water * .72 - .8 * pow(rim, 5)) * 26; h = .3 + g * .8 + m * .5
				_: d = (g * .55 + m * .6 + .72 - water * .62) * 26; h = .25 + g * .6 + m * .4
			shore[a * E + b] = d
			relief[a * E + b] = maxf(h, 0) * clampf((d - 4) / 18, 0, 1) * lerpf(1.2, .65, (a + b) / (2.0 * N)) # lower in front, so hills hide less
	var wet := PackedByteArray(); wet.resize(N * N)
	for a in N:
		for b in N: wet[a * N + b] = 1 if shore[a * E + b] + shore[(a + 1) * E + b + 1] < 0 else 0
	for i in N * N: # no lone puddles
		var n := 0
		if i / N == N - 1 or wet[i + N]: n += 1
		if i < N or wet[i - N]: n += 1
		if i % N == N - 1 or wet[i + 1]: n += 1
		if i % N == 0 or wet[i - 1]: n += 1
		if n < 2: wet[i] = 0
	var top: float = {"river": 9.0, "coast": 9.0, "mountains": 13.0, "islands": 7.0}.get(kind, 4.0) * (.15 + 1.35 * hills); var corner := PackedByteArray(); corner.resize(E * E)
	for try_ in 5:
		for c in E * E: corner[c] = SEA + clampi(int(relief[c] * top), 0, 10)
		corner = _spread(_spread(_spread(_spread(corner, false), true), true), false); _settle(corner, wet)
		var flat := 0
		for i in N * N:
			var c := i / N * E + i % N
			if not wet[i] and corner[c] == corner[c + 1] and corner[c] == corner[c + E] and corner[c] == corner[c + E + 1]: flat += 1
		if flat > (3000 if kind == "islands" else 5500) * f * f: break
		top *= .7
	var tree := PackedByteArray(); tree.resize(N * N); var least := .52 - trees * .75
	for i in N * N:
		if wet[i] or trees < .02: continue
		var w := wood.get_noise_2d(i / N, i % N) + (corner[i / N * E + i % N] - SEA) * .025 - .03
		if w > least: tree[i] = clampi(1 + int((w - least) * 14), 1, 7)
		elif rng.randf() < .05 * trees: tree[i] = 1
	return {"corner": corner, "wet": wet, "tree": tree, "size": N}

static func _noise(s: int, f: float, oct: int) -> FastNoiseLite:
	var n := FastNoiseLite.new(); n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; n.seed = s & 0x7fffffff; n.frequency = f; n.fractal_octaves = oct; return n

## Highest or lowest value of the 3 x 3 neighbourhood, one axis after the other.
static func _spread(src: PackedByteArray, up: bool) -> PackedByteArray:
	for step in [1, E]:
		var out := src.duplicate()
		for c in E * E:
			var k: int = c % E if step == 1 else c / E; var v := src[c]
			if k > 0: v = maxi(v, src[c - step]) if up else mini(v, src[c - step])
			if k < N: v = maxi(v, src[c + step]) if up else mini(v, src[c + step])
			out[c] = v
		src = out
	return src

## Water lies at sea level and no step is higher than one.
static func _settle(corner: PackedByteArray, wet: PackedByteArray) -> void:
	for i in N * N:
		if wet[i]:
			var c := i / N * E + i % N; corner[c] = SEA; corner[c + 1] = SEA; corner[c + E] = SEA; corner[c + E + 1] = SEA
	for back in 2:
		for n in E * E:
			var c := E * E - 1 - n if back else n; var a := c / E; var b := c % E; var s := 1 if back else -1; var v := corner[c]
			for d in [[s, -1], [s, 0], [s, 1], [0, s]]:
				var x: int = a + d[0]; var y: int = b + d[1]
				if x >= 0 and y >= 0 and x < E and y < E: v = mini(v, corner[x * E + y] + 1)
			corner[c] = v
