"""Synthesises all music and sounds from scratch: python3 werkzeuge/klang.py OUTDIR [PART ...]. No samples, no third party material."""
import sys, os, subprocess, tempfile, wave, numpy as np
from concurrent.futures import ProcessPoolExecutor
SR = 44100; OUT = sys.argv[1] if len(sys.argv) > 1 else 'spiel/klang'
hz = lambda n: 440*2**((n-69)/12)
T = lambda d: np.arange(int(d*SR))/SR
def band(x, lo, hi, loop=False): # soft FFT band filter; on loops it keeps the seam silent
    n = len(x) if loop else len(x)+SR//4; f = np.fft.rfftfreq(n, 1/SR); X = np.fft.rfft(x, n)
    g = 1/np.sqrt(1+(f/hi)**6)*(1/np.sqrt(1+(lo/np.maximum(f, 1e-3))**6) if lo else 1); return np.fft.irfft(X*g, n)[:len(x)]
def env(t, a, d): return np.minimum(1, t/a)*np.exp(-np.maximum(0, t-a)/d)
def fade(x, a=.004, b=.03): i, j = int(a*SR), int(b*SR); x = x.copy(); x[:i] *= np.linspace(0, 1, i); x[-j:] *= np.linspace(1, 0, j); return x
def room(x, wet=.25, size=1.6, seed=1, loop=False): # stereo reverb by noise convolution
    r = np.random.default_rng(seed); t = T(size); n = x.shape[-1]; x = x if x.ndim == 2 else np.stack([x, x]); m = n if loop else n+len(t); y = []
    for c in range(2):
        h = band(r.standard_normal(len(t))*np.exp(-t*5/size), 180, 4200); h /= np.sqrt((h**2).sum()); H = np.zeros(max(m, len(h))); H[:len(h)] = h
        y.append(np.fft.irfft(np.fft.rfft(x[c], m)*np.fft.rfft(H[:m]), m)*wet+np.pad(x[c], (0, m-n)))
    return np.stack(y)
def save(name, x, peak=.7, rms=None):
    x = np.stack([x, x]) if x.ndim == 1 else x; x = x-x.mean(1, keepdims=True); x = x*peak/np.abs(x).max()
    if rms: x = np.tanh(x*rms/np.sqrt((x**2).mean())*1.05); x *= min(1, peak/np.abs(x).max())
    w = tempfile.mktemp('.wav'); f = wave.open(w, 'wb'); f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x.T*32767).astype('<i2').tobytes()); f.close()
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '5', f'{OUT}/{name}.ogg'], check=True); os.remove(w); return name, x.shape[1]/SR
# --- instruments
def keys(n, d, v=1): # soft electric piano
    t = T(d+1.2); f = hz(n); e = env(t, .004, .9+30/f)*np.where(t < d, 1, np.exp(-(t-d)*7)); return v*e*np.sin(2*np.pi*f*t+(.9*v*np.exp(-t*5)+.18)*np.sin(2*np.pi*f*t))+v*.12*e*np.exp(-t*9)*np.sin(2*np.pi*f*7*t)
def bass(n, d, v=1): t = T(d+.15); f = hz(n); return v*env(t, .008, .8)*np.where(t < d, 1, np.exp(-(t-d)*30))*(np.sin(2*np.pi*f*t)+.35*np.sin(4*np.pi*f*t)*np.exp(-t*4)+.1*np.sin(6*np.pi*f*t)*np.exp(-t*8))
def mallet(n, d, v=1): t = T(1.6); f = hz(n); return v*(env(t, .002, .45)*np.sin(2*np.pi*f*t)+.22*env(t, .001, .09)*np.sin(2*np.pi*f*3.93*t))
def flute(n, d, v=1): t = T(d+.25); f = hz(n); p = 2*np.pi*f*t+.12*np.minimum(1, t*2)*np.sin(2*np.pi*4.8*t)*f/200; return v*np.minimum(1, t/.07)*np.where(t < d, 1, np.exp(-(t-d)*14))*(np.sin(p)+.22*np.sin(2*p)+.06*np.sin(3*p))*.7
def pad(n, d, v=1): t = T(d+1.5); f = hz(n); return v*np.minimum(1, t/1.2)*np.where(t < d, 1, np.exp(-(t-d)*2.2))*sum(np.sin(2*np.pi*f*q*t+k) for k, q in enumerate((.997, 1, 1.004)))/3
def hat(r, v=1, d=.03): t = T(.12); return v*band(r.standard_normal(len(t)), 6000, 13000)*np.exp(-t/d)
def brush(r, v=1): t = T(.3); return v*band(r.standard_normal(len(t)), 900, 5000)*env(t, .012, .07)
def kick(v=1): t = T(.3); return v*np.sin(2*np.pi*(48*t+38*.035*(1-np.exp(-t/.035))))*env(t, .002, .09)
# --- songs: chords as (root, tones), one per bar; notes wrap around so every song loops without a gap
def song(name, bpm, swing, bars, lead, beat, seed, scale, key):
    r = np.random.default_rng(seed); b = 60/bpm; L = int(len(bars)*4*b*SR); mix = {k: np.zeros((2, L)) for k in ('dry', 'wet')}
    def put(x, at, pan=0, bus='dry', g=1):
        i = np.arange(len(x)); k = (int((at+(swing*b if at/b % 1 > .4 and at/b % 1 < .6 else 0))*SR)+i) % L
        np.add.at(mix[bus][0], k, x*g*np.sqrt(.5-pan/2)); np.add.at(mix[bus][1], k, x*g*np.sqrt(.5+pan/2))
    last = 72
    for n, (root, tones) in enumerate(bars):
        at = n*4*b; part = n/len(bars)
        for k, q in enumerate(tones): put(pad(q-12, 4*b, .05), at, (k-1.5)*.4, 'wet')
        comp = [(0, 1.6), (2.5, .8)] if n % 2 == 0 else [(.5, 1), (2, 1.5)]
        for s, d in comp:
            for k, q in enumerate(tones): put(keys(q, d*b, r.uniform(.1, .15)), at+s*b+k*.008, -.25+k*.1, 'wet')
        line = [(0, root, 1.4), (1.5, root+7, .4), (2, root+(12 if n % 3 else 7), 1.2), (3.5, bars[(n+1) % len(bars)][0]-1, .4)]
        for s, q, d in line if beat else line[:1]: put(bass(q, d*b, .34 if beat else .24), at+s*b)
        if beat:
            put(kick(.45), at); put(kick(.32), at+2.5*b); [put(brush(r, .17), at+s*b, .1) for s in (1, 3)]
            for s in range(8): put(hat(r, .05 if s % 2 else .028, .025), at+s*b/2, .35)
        if n % 8 in (0, 1, 2, 4, 5, 6) and part > .1: # phrases with room to breathe
            s = r.choice([0, .5, 1])
            while s < 3.6:
                d = r.choice([.5, .5, 1, 1.5]); good = [q for q in range(64, 86) if (q-key) % 12 in scale and abs(q-last) <= 5 and (q != last)]; chord = [q for q in good if q % 12 in [w % 12 for w in tones]]
                last = int(r.choice(chord if s % 1 == 0 and chord else good))
                if r.random() < .8: put(lead(last, d*b*.9, r.uniform(.13, .19)), at+s*b, .2, 'wet')
                s += d
    y = mix['dry']+room(mix['wet'], .3, 2.2, seed, True); return save(name, y, .8, .13)
M = [0, 2, 4, 5, 7, 9, 11]
C = lambda s: [{'Cmaj9': (36, (64, 67, 71, 74)), 'Am9': (33, (60, 64, 67, 71)), 'Dm9': (38, (60, 64, 65, 69)), 'G13': (31, (59, 64, 65, 69)), 'Fmaj9': (41, (60, 64, 67, 69)), 'Em7': (40, (59, 62, 67, 71)), 'Bb9': (34, (60, 62, 65, 68)), 'E7': (40, (59, 62, 68, 72)),
    'Ebmaj7': (39, (58, 62, 67, 70)), 'Abmaj7': (32, (60, 63, 67, 70)), 'Fm9': (41, (60, 63, 67, 68)), 'Bb13': (34, (60, 62, 67, 68)), 'Cm9': (36, (58, 62, 63, 67)), 'Gm7': (31, (58, 62, 65, 70))}[q] for q in s.split()]
def musik(k): return [
    lambda: song('musik_morgen', 84, .1, C('Cmaj9 Am9 Dm9 G13 Cmaj9 Em7 Fmaj9 G13 Am9 Em7 Fmaj9 Cmaj9 Dm9 Fmaj9 G13 G13')*2, mallet, False, 11, M, 0),
    lambda: song('musik_stadt', 104, .14, C('Dm9 G13 Cmaj9 Am9 Dm9 G13 Cmaj9 Cmaj9 Fmaj9 Bb9 Em7 Am9 Dm9 G13 Cmaj9 E7 Am9 Am9 Dm9 G13 Em7 Am9 Dm9 G13')*2, keys, True, 23, M, 0),
    lambda: song('musik_abend', 92, .12, C('Cm9 Fm9 Bb13 Ebmaj7 Abmaj7 Fm9 Gm7 Cm9 Abmaj7 Bb13 Gm7 Cm9 Fm9 Bb13 Ebmaj7 Ebmaj7')*2, flute, True, 37, M, 3)][k]()
# --- one shots
def noise(d, s): return np.random.default_rng(s).standard_normal(int(d*SR))
def hits(x, at, y): i = int(at*SR); x[i:i+len(y)] += y[:len(x)-i]; return x
def chime(ns, gap, g=mallet, tail=1.8): x = np.zeros(int((gap*len(ns)+tail)*SR)); [hits(x, k*gap, g(n, .5, .5)) for k, n in enumerate(ns)]; return room(x, .25, 1.2)
def siren(d, lo, hi, rate): t = T(d); f = lo+(hi-lo)*(.5-.5*np.cos(2*np.pi*rate*t)); p = 2*np.pi*np.cumsum(f)/SR; return np.sin(p)+.3*np.sin(3*p)+.12*np.sin(5*p)
def effekte():
    o = []; t = T(.16); o.append(save('klick', fade(np.sin(2*np.pi*1150*t)*np.exp(-t/.014)+.5*np.sin(2*np.pi*2300*t)*np.exp(-t/.006), .0008, .03), .5)); x = np.zeros(int(.5*SR)); [hits(x, k*.09, band(noise(.09, k), 500, 3500)*env(T(.09), .01, .03)*(1-k*.15)) for k in range(4)]; hits(x, 0, kick(.35)[:int(.25*SR)]); o.append(save('strasse', fade(x), .5))
    o.append(save('zone', chime([76, 81], .06, tail=.6), .35)); x = np.zeros(int(1.1*SR)); hits(x, 0, kick(1)); [hits(x, a, band(noise(.12, s), 700, 4500)*env(T(.12), .002, .03)*.5) for s, a in enumerate((.02, .19, .33))]; hits(x, .33, mallet(67, 1, .22)); o.append(save('bauen', room(fade(x), .15, .7), .6))
    x = band(noise(1., 5), 60, 1800)*env(T(1.), .01, .22); r = np.random.default_rng(6); [hits(x, a, band(noise(.08, int(a*999)), 300, 4000)*np.exp(-T(.08)/.02)*r.uniform(.3, .9)) for a in r.uniform(.02, .7, 16)]; o.append(save('abriss', fade(x, .004, .2), .6))
    x = np.zeros(int(.42*SR)); [hits(x, a, fade(band(np.sign(np.sin(2*np.pi*f*T(.14))), 80, 900), .005, .04)) for a, f in ((0, 196), (.16, 155))]; o.append(save('fehler', x, .35))
    o += [save('zurueck', chime([79, 74], .07, tail=.5), .35), save('meldung', chime([79, 84], .11, tail=1.), .35), save('geld', chime([84, 88, 91, 96], .06, tail=1.), .35), save('meilenstein', chime([60, 64, 67, 72, 76, 79, 84], .11, keys, 2.4), .65)]
    s = siren(4., 520, 980, .55)*np.minimum(1, T(4.)/.4)*np.minimum(1, (4-T(4.))/1.4); o.append(save('sirene', room(band(s, 300, 3200), .5, 1.8), .4))
    s = np.zeros(int(2.6*SR)); t = T(1.1)
    for a in (0, .0): hits(s, a, fade(sum(np.sin(2*np.pi*f*t)+.4*np.sin(4*np.pi*f*t) for f in (311, 370, 466)), .05, .25))
    o.append(save('zug', room(band(s, 200, 2600), .6, 2.4), .3)); d = 5.; t = T(d); o.append(save('beben', fade(band(noise(d, 8), 20, 120)*np.minimum(1, t/.5)*np.exp(-np.maximum(0, t-1.5)/1.1)*(1+.5*np.sin(2*np.pi*7*t))+.12*band(noise(d, 9), 200, 1500)*np.exp(-t/1.2), .05, .6), .85))
    d = 5.; t = T(d); o.append(save('flut', fade(band(noise(d, 10), 120, 2400)*np.minimum(1, t/1.4)*np.exp(-np.maximum(0, t-2)/1.2), .05, .8), .6)); return o
def mehr(): # building, upgrades, parties
    x = np.zeros(int(.3*SR)); hits(x, 0, kick(.8)); hits(x, 0, band(noise(.05, 31), 900, 5200)*np.exp(-T(.05)/.008)*.9); hits(x, .012, mallet(72, .2, .25)[:int(.2*SR)]); o = [save('klack', fade(x), .5)]
    o.append(save('ausbau', chime([67, 72, 76, 79, 84], .065, mallet, 1.1), .5)); d = 2.6; t = T(d); r = np.random.default_rng(41); x = band(noise(d, 40), 500, 2600)*np.minimum(1, t/.25)*np.exp(-np.maximum(0, t-.9)/.6)*.35
    for _ in range(150): y = band(noise(.03, r.integers(9999)), 900, 5200)*np.exp(-T(.03)/.005)*r.uniform(.2, .8); hits(x, r.uniform(.05, 2.1), y)
    o.append(save('jubel', room(fade(x, .02, .4), .35, 1.4), .5)); t = T(2.8); f = 98; o.append(save('horn', room(fade(band(sum(np.sin(2*np.pi*f*k*t+.3*np.sin(2*np.pi*2*t))/k for k in range(1, 9)), 60, 900)*np.minimum(1, t/.25)*np.where(t < 1.9, 1, np.exp(-(t-1.9)*6)), .02, .3), .5, 2.6), .5))
    x = np.zeros(int(.75*SR)); [hits(x, a, fade(band(sum(np.sin(2*np.pi*q*T(.16)) for q in (415, 523)), 200, 2600), .006, .05)) for a in (0, .24)]; o.append(save('hupe', x, .3)); x = np.zeros(int(1.5*SR)); t = T(.35); hits(x, 0, np.sin(2*np.pi*(500*t+1400*t*t))*np.minimum(1, t/.05)*.12*np.exp(-t*3)); hits(x, .33, band(noise(1.1, 50), 60, 1500)*env(T(1.1), .003, .16)); [hits(x, a, band(noise(.03, int(a*999)), 2500, 9000)*np.exp(-T(.03)/.006)*.35) for a in r.uniform(.5, 1.2, 24)]
    o.append(save('rakete', room(fade(x), .3, 1.6), .5)); return o
# --- loops: periodic spectra, so the seam cannot click
def lfo(n, parts, seed): r = np.random.default_rng(seed); t = np.arange(n)/n; return sum(r.uniform(.4, 1)*np.sin(2*np.pi*(k*t+r.random())) for k in parts)/len(parts)
def loop2(d, lo, hi, mod, depth, seed): n = int(d*SR); return np.stack([band(noise(d, seed+c), lo, hi, True)*(1+depth*lfo(n, mod, seed+5+c)) for c in (0, 1)])
def schleifen():
    o = []; d = 24; n = d*SR; r = np.random.default_rng(3); x = loop2(d, 150, 700, (1, 2, 3, 5), .8, 1)*.5
    for _ in range(26): # birds
        a = r.uniform(0, d); pan = r.uniform(.15, .85); f0 = r.uniform(2300, 4300); v = r.uniform(.12, .4)
        for k in range(r.integers(2, 7)):
            t = T(r.uniform(.05, .13)); L = t[-1]; f = f0*(1+r.uniform(-.12, .12)+r.uniform(-.25, .25)*t/L); y = np.sin(2*np.pi*np.cumsum(f)/SR)*np.sin(np.pi*t/L)**2*v; q = (int(a*SR)+np.arange(len(t))) % n; x[0][q] += y*(1-pan)*1.4; x[1][q] += y*pan*1.4; a += L+r.uniform(.03, .12)
    o.append(save('natur', room(x, .15, 1.2, 4, True), .5, .05)); d = 20; n = d*SR; x = loop2(d, 60, 420, (1, 3, 4, 7), .5, 20)
    for _ in range(16): # passing cars
        t = T(r.uniform(2, 3.6)); L = t[-1]; y = band(noise(len(t)/SR+.001, r.integers(999))[:len(t)], 250, r.uniform(900, 1700))*np.sin(np.pi*t/L)**3*r.uniform(.4, .9); q = (int(r.uniform(0, d)*SR)+np.arange(len(t))) % n; p = t/L if r.random() < .5 else 1-t/L; x[0][q] += y*(1-p); x[1][q] += y*p
    o.append(save('verkehr', x, .6, .08)); d = 16; n = d*SR; t = np.arange(n)/SR; x = loop2(d, 50, 260, (2, 3), .3, 40)+.1*np.sin(2*np.pi*50*t)+.05*np.sin(2*np.pi*100*t)
    for k in range(8): y = band(noise(.25, 60+k), 500, 2600)*env(T(.25), .002, .05)*.35; q = (int((k*2+.3)*SR)+np.arange(len(y))) % n; x[k % 2][q] += y
    o.append(save('fabrik', room(x, .3, 1.6, 5, True), .6, .07)); x = loop2(18, 180, 1500, (3, 4), 1.2, 70); o.append(save('wasser', x, .6, .06))
    d = 10; n = d*SR; x = loop2(d, 90, 700, (5, 9, 14), .7, 80)*.6; r = np.random.default_rng(9)
    for _ in range(170): y = band(noise(.03, r.integers(9999)), 900, 7000)*np.exp(-T(.03)/.006)*r.uniform(.4, 2.2); q = (r.integers(n)+np.arange(len(y))) % n; x[r.integers(2)][q] += y
    o.append(save('feuer', x, .7, .09)); d = 12; n = d*SR; x = loop2(d, 60, 480, (3, 5, 8), .9, 90); x += loop2(d, 500, 1100, (2, 5, 7), 1., 95)*.35; o.append(save('sturm', x, .8, .13))
    d = 8; t = np.arange(d*SR)/SR; w = 2*np.pi*(220*t)+14*np.sin(2*np.pi*2*t); o.append(save('ufo', room(np.sin(w)+.5*np.sin(w*1.5)+.3*np.sin(2*np.pi*110*t), .4, 1.5, 6, True), .5, .08)); return o
def leben(): # children at play, gulls, crickets, rain
    o = []; d = 18; n = d*SR; r = np.random.default_rng(11); put = lambda x, a, y, pan: [x[c].__setitem__(q, x[c][q]+y*g) for q in [(int(a*SR)+np.arange(len(y))) % n] for c, g in ((0, 1-pan), (1, pan))]
    x = loop2(d, 300, 1400, (2, 3, 5), .6, 110)*.05
    for _ in range(30): # a voice is a gliding buzz seen through two vowels
        a = r.uniform(0, d); pan = r.uniform(.15, .85); f0 = r.uniform(330, 560); v = r.uniform(.15, .6); vow = [(850, 1500), (500, 2400), (420, 1100), (650, 1900)][r.integers(4)]
        for k in range(r.integers(1, 5)):
            t = T(r.uniform(.1, .34)); u = t/t[-1]; f = f0*(1+r.uniform(-.1, .22)+r.uniform(-.12, .3)*np.sin(np.pi*u)); p = 2*np.pi*np.cumsum(f)/SR; y = sum(np.sin(p*h)/h**.7 for h in range(1, 9)); y = sum(band(y, q*.82, q*1.2) for q in vow)*np.sin(np.pi*u)**.7*v; put(x, a, y, pan); a += t[-1]+r.uniform(.03, .16)
    o.append(save('kinder', room(x, .5, 1.5, 12, True), .5, .045)); d = 20; n = d*SR; r = np.random.default_rng(13); x = np.zeros((2, n))
    for _ in range(7): # gulls: a falling cry, repeated
        a = r.uniform(0, d); pan = r.uniform(.1, .9); f0 = r.uniform(1050, 1450); v = r.uniform(.25, .8); m = r.integers(3, 8)
        for k in range(m): t = T(r.uniform(.2, .34)); u = t/t[-1]; f = f0*(1.05+.35*np.sin(np.pi*u**.6)-.3*u)*(1-.02*k); p = 2*np.pi*np.cumsum(f)/SR; y = (np.sin(p)+.6*np.sin(2*p)+.35*np.sin(3*p))*np.sin(np.pi*u)**.6*v*(1-.09*k); put(x, a, y, pan); a += t[-1]+r.uniform(.05, .12)
    o.append(save('moewen', room(x, .6, 2.2, 14, True), .5, .035)); d = 12; n = d*SR; r = np.random.default_rng(17); x = np.zeros((2, n))
    for k in range(6): # crickets, each with its own beat that fits the loop
        f = r.uniform(3700, 4700); beat = d/r.integers(9, 17); pan = r.uniform(.1, .9); v = r.uniform(.2, .7)
        for j in range(round(d/beat)):
            for q in range(3): t = T(.03); put(x, j*beat+q*.045+k*.37, np.sin(2*np.pi*f*t)*np.sin(np.pi*t/t[-1])*v, pan)
    o.append(save('grillen', room(x, .25, 1.2, 18, True), .4, .03)); d = 14; n = d*SR; r = np.random.default_rng(19); x = loop2(d, 500, 6500, (1, 2, 3), .25, 120)*.5
    for _ in range(900): y = band(noise(.012, r.integers(9999)), 1500, 8000)*np.exp(-T(.012)/.002)*r.uniform(.3, 1.4); put(x, r.uniform(0, d), y, r.random())
    o.append(save('regen', x, .5, .05)); return o
def run(k): return effekte() if k == 0 else schleifen() if k == 1 else mehr() if k == 5 else leben() if k == 6 else [musik(k-2)]
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    with ProcessPoolExecutor(5) as p:
        for l in p.map(run, [int(q) for q in sys.argv[2:]] or range(7)): [print('%-14s %5.1f s' % q) for q in l]
