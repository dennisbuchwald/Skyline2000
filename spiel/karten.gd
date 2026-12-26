class_name MapMaker
## Makes new landscapes: heights at the cell corners, water and trees.

static var N := 128
static var E := 129
const SEA := 4
const KINDS := {"river": ["Flusstal", "Ein Fluss mündet in eine Bucht"], "coast": ["Küste", "Strand auf einer Seite, Hügel dahinter"], "mountains": ["Bergland", "Hohe Berge, Täler und Seen"], "islands": ["Inseln", "Viel Wasser, Brücken helfen"], "plain": ["Ebene", "Flaches Land, viel Platz"],
	"fjord": ["Fjord", "Schmale Meeresarme zwischen steilen Bergen"], "delta": ["Flussdelta", "Ein Fluss teilt sich in viele Arme"], "spit": ["Nehrung", "Schmale Insel vor der Küste, dazwischen ein Haff"],
	"twins": ["Zwillinge", "Zwei große Berge, dazwischen ein Tal"], "lakes": ["Seenplatte", "Viele kleine Seen in flachem Land"], "strait": ["Meerenge", "Zwei Ufer, in der Mitte ganz nah"]}

## hills, water and trees go from 0 to 1.
static func make(kind: String, seed_: int, hills := .5, water := .5, trees := .5, size := 128) -> Dictionary:
	N = size; E = N + 1; var f := N / 128.0
	var rng := RandomNumberGenerator.new(); rng.seed = seed_; var swap := rng.randf() < .5; var flip := rng.randf() < .5; var turn := rng.randf() < .5
	var big := _noise(seed_, .011, 3); var mid := _noise(seed_ + 1, .02, 4); var line := _noise(seed_ + 2, .013, 2); var wood := _noise(seed_ + 3, .06, 3); var small := _noise(seed_ + 4, .034, 2)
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
				"fjord": # one long arm from the sea, three side arms, each narrower towards its end
					var u := p / f; var v := (q - N / 2.0) / f; var bend := 26 * line.get_noise_2d(p / f, 0); d = _arm(u, v - bend, 22, 5 + 7 * water)
					for k in 3:
						var from := 42.0 + 27 * k; var side := 1.0 if k % 2 else -1.0; var along := (v - 26 * line.get_noise_2d(from, 0)) * side
						if along > 0: d = minf(d, absf(u - from + along * .45 + 9 * line.get_noise_2d(along, 90 + 40 * k)) - (3.0 + 3 * water) * clampf((58 - along) / 34, -1, 1))
					d = d * f + m * 3; h = .8 + g * .8 + m * .7 + clampf(d / (60 * f), 0, .5)
				"delta": # arms leave the river one after the other
					var u := p / f; var v := (q - N / 2.0) / f; var fan := clampf((u - 34) / 94, 0, 1)
					d = absf(v - 20 * line.get_noise_2d(u, 0)) - 2.6 - 2.5 * water if u < 40 else 99.0
					if u >= 34:
						for k in 5: d = minf(d, absf(v - (k - 2) * 24 * pow(fan, .8) - (1 - fan) * 20 * line.get_noise_2d(u, 0) - fan * 16 * line.get_noise_2d(u, 60.0 * k)) - 1.2 - 1.9 * water)
					d = minf(d, 121 - 9 * water - u + 22 * line.get_noise_2d(v, 300) + m * 8) * f + m * 1.5; h = (.35 + g * .8 + m * .5) * clampf(1.25 - fan * 1.3, .1, 1)
				"spit": # open sea, a long thin island with gaps, a quiet lagoon, the mainland
					var u := p / f; var v := q / f; var middle := 27 + 16 * line.get_noise_2d(u, 0); var gap := minf(absf(u - 38 - 20 * g), absf(u - 97)) - 4.5
					d = maxf(minf(9.5 - absf(v - middle), gap), v - 48 - water * 20 - 24 * line.get_noise_2d(u, 200) + m * 10) * f + m * 2; h = .3 + g * .7 + m * .5 + (.0 if v < 42 else clampf((v - 70) / 90, 0, .4))
				"twins": # two cones, a river and a small lake in the valley between them
					var u := p / f; var v := q / f; var one := Vector2(u - 38, v - 40).length(); var two := Vector2(u - 90, v - 88).length(); var x := (u + v - 128) / 1.414; var y := (u - v) / 1.414
					d = minf(absf(x - 22 * line.get_noise_2d(y, 0)) - 1.6 - 3 * water, Vector2(x - 22 * line.get_noise_2d(y, 0), (y + 12) * .6).length() - 4 - 12 * water) * f + m * 3
					h = maxf(1.25 - one / 34, 1.1 - two / 31); h = maxf(h, 0) * 1.05 + .12 + m * .35
				"lakes": d = (small.get_noise_2d(a, b) + g * .25 + .42 - water * .5) * 24; h = .3 + g * .7 + m * .5
				"strait": # wide at both ends, narrow in the middle
					var u := p / f; var v := (q - N / 2.0) / f; var wide := absf(u - 64 - 20 * g) / 64
					d = (absf(v - 30 * line.get_noise_2d(u, 0)) - 4 - 3 * water - (14 + 26 * water) * wide * wide) * f + m * 5; h = .4 + g * .9 + m * .5 + clampf(d / (90 * f), 0, .4)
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
	if water > .1 and wet.count(1) > N * N * .85: return make(kind, seed_, hills, water - .1, trees, size) # somebody has to live here
	var top: float = {"river": 9.0, "coast": 9.0, "mountains": 13.0, "islands": 7.0, "fjord": 11.0, "delta": 5.0, "spit": 7.0, "twins": 11.0, "strait": 9.0}.get(kind, 4.0) * (.15 + 1.35 * hills); var corner := PackedByteArray(); corner.resize(E * E)
	for try_ in 5:
		for c in E * E: corner[c] = SEA + clampi(int(relief[c] * top), 0, 10)
		corner = _spread(_spread(_spread(_spread(corner, false), true), true), false); _settle(corner, wet)
		var flat := 0
		for i in N * N:
			var c := i / N * E + i % N
			if not wet[i] and corner[c] == corner[c + 1] and corner[c] == corner[c + E] and corner[c] == corner[c + E + 1]: flat += 1
		if flat > {"islands": 3000, "fjord": 3800, "twins": 5000}.get(kind, 5500) * f * f: break
		top *= .7
	var tree := PackedByteArray(); tree.resize(N * N); var least := .52 - trees * .75
	for i in N * N:
		if wet[i] or trees < .02: continue
		var w := wood.get_noise_2d(i / N, i % N) + (corner[i / N * E + i % N] - SEA) * .025 - .03
		if w > least: tree[i] = clampi(1 + int((w - least) * 14), 1, 7)
		elif rng.randf() < .05 * trees: tree[i] = 1
	return {"corner": corner, "wet": wet, "tree": tree, "size": N}

## Distance to a channel that starts at the far edge and ends at `tip`, narrower towards its end.
static func _arm(u: float, v: float, tip: float, wide: float) -> float:
	return absf(v) - wide * (.45 + .55 * u / 128) if u > tip else Vector2(tip - u, v).length() - wide * .5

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
