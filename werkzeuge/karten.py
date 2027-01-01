"""Turns real places into plans for the ready-made cities: python3 werkzeuge/karten.py CACHE_DIR [KEY ...]
Map data (c) OpenStreetMap contributors, ODbL, openstreetmap.org/copyright. Heights: terrain tiles on AWS (SRTM, EU-DEM and others).
Writes werkzeuge/karten/KEY.json: 256 x 256 cells of ground, 36 x 36 blocks, quarters, sights and heights."""
import sys, os, json, math, time, urllib.request, urllib.parse, hashlib, io
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from staedte_liste import CITIES
TOWERS = 'stuttgart mannheim frankfurt duesseldorf essen dortmund leipzig bremen hannover nuernberg karlsruhe dresden augsburg bonn'.split() # cities with a skyline
SPONSOR = ('Sparkasse', 'Energie', 'Merkur', 'GmbH', 'AG', 'Bank', 'Wohninvest', 'Jahn') # names that change with the contract
HERE = os.path.dirname(os.path.abspath(__file__)); N, P, K, Q = 256, 7, 36, 4 # cells, street every P, blocks per side, pixels per cell while drawing
CACHE = sys.argv[1]; os.makedirs(CACHE, exist_ok=True)
def get(url, data=None, ext='json'):
    f = os.path.join(CACHE, hashlib.md5((url+(data or '')).encode()).hexdigest()+'.'+ext)
    if os.path.exists(f): return open(f, 'rb').read()
    if data: time.sleep(40)
    for turn in range(7):
        try:
            r = urllib.request.Request(url, urllib.parse.urlencode({'data': data}).encode() if data else None, {'User-Agent': 'city-plan-tool/1.0'}); b = urllib.request.urlopen(r, timeout=120).read()
            if data: json.loads(b)
            open(f, 'wb').write(b); return b
        except Exception as e: print('  again:', str(e)[:80], flush=True); time.sleep(900 if 'refused' in str(e) else 120*(turn+1)) # refused means: stay away for a while
    raise SystemExit('no data')

WATER = 'wr[natural=water];wr[waterway=riverbank];way[waterway~"^(river|canal)$"];way[natural=coastline];'
USE = 'wr[landuse~"^(residential|commercial|retail|industrial|railway|port|forest|cemetery|allotments|education|institutional|construction|vineyard|recreation_ground|village_green|garages|depot|military)$"];wr[natural~"^(wood|scrub|heath)$"];wr[leisure~"^(park|garden|nature_reserve|golf_course|stadium)$"];wr[amenity~"^(university|hospital|school)$"];'
PLACES = 'node[place~"^(suburb|quarter|neighbourhood|village|town|city|borough)$"][name];nwr[railway=station][name][station!~"subway|light_rail|monorail|funicular"];way[railway=rail][usage=main];nwr[leisure=stadium][name][wikidata];nwr[tourism=zoo][name][wikidata];nwr[aeroway=aerodrome][iata][name];nwr[landuse=port];nwr[industrial=port];'
HOUSES = 'way[building][building!~"^(garage|garages|shed|roof|hut|greenhouse|carport)$"]'
def frame(c): # the edges of the map and of the middle of the town: south, west, north, east
    lat, lon = c['at']; a = 111320/c['m']; b = a*math.cos(math.radians(lat)); f = lambda r: (lat-r/a, lon-r/b, lat+r/a, lon+r/b); return f(N/2), f(c['town']*1.5/c['m'])
def everything(key, box, names, inner): # one request per city: the service is free and its time is short
    cut = f'{CACHE}/{key}.osm.json' # from werkzeuge/karten_auszug.py
    if os.path.exists(cut): return json.load(open(cut))
    q = '[out:json][timeout:100][bbox:%f,%f,%f,%f];(%s%s%s%s);out tags geom;way[building]["building:levels"~"^([89]|[1-6][0-9])$"];out center tags;%s(%f,%f,%f,%f);out skel center;' % (*box, WATER, USE, PLACES, names, HOUSES, *inner)
    return json.loads(get('https://overpass-api.de/api/interpreter', q))['elements']

def rings(e): # closed outer and inner lines of a way or a multipolygon
    if e['type'] == 'way': return [[(p['lon'], p['lat']) for p in e['geometry']]], []
    out = {'outer': [], 'inner': []}
    for role in out:
        parts = [[(p['lon'], p['lat']) for p in m['geometry'] if p] for m in e.get('members', []) if m['type'] == 'way' and (m.get('role') or 'outer') == role and m.get('geometry')]; parts = [p for p in parts if len(p) > 1]
        while parts:
            r = parts.pop(); go = True
            while go and r[0] != r[-1]:
                go = False
                for i, p in enumerate(parts):
                    if p[0] == r[-1]: r = r+p[1:]
                    elif p[-1] == r[-1]: r = r+p[::-1][1:]
                    elif p[-1] == r[0]: r = p[:-1]+r
                    elif p[0] == r[0]: r = p[::-1][:-1]+r
                    else: continue
                    parts.pop(i); go = True; break
            if len(r) > 2: out[role].append(r)
    return out['outer'], out['inner']
def middle(e):
    if e.get('bounds'): b = e['bounds']; return (b['minlon']+b['maxlon'])/2, (b['minlat']+b['maxlat'])/2
    g = [e] if e['type'] == 'node' else e.get('geometry') or [p for m in e.get('members', []) for p in m.get('geometry', []) or [] if p]
    g = [p for p in g if p] or [m for m in e.get('members', []) if 'lat' in m]; return sum(p['lon'] for p in g)/len(g), sum(p['lat'] for p in g)/len(g)
def size(e):
    b = e.get('bounds'); return (b['maxlon']-b['minlon'])*(b['maxlat']-b['minlat']) if b else 0

def heights(at, n=N+1): # meters above the sea at every corner
    z = 12; tiles = {}
    def one(lon, lat):
        X = (lon+180)/360*2**z; Y = (1-math.asinh(math.tan(math.radians(lat)))/math.pi)/2*2**z; t = (int(X), int(Y))
        if t not in tiles: tiles[t] = Image.open(io.BytesIO(get('https://s3.amazonaws.com/elevation-tiles-prod/terrarium/%d/%d/%d.png' % (z, *t), ext='png'))).convert('RGB').load()
        r, g, b = tiles[t][int((X-t[0])*256), int((Y-t[1])*256)]; return r*256+g+b/256-32768
    return [[one(*at(x, y)) for y in range(n)] for x in range(n)]

def plan(key, c):
    lat, lon = c['at']; cell = c['m']; kx = 111320*math.cos(math.radians(lat))/cell; ky = 111320/cell
    xy = lambda p: (128+(p[0]-lon)*kx, 128-(p[1]-lat)*ky); at = lambda x, y: (lon+(x-128)/kx, lat-(y-128)/ky); w, s = at(0, N); e, n = at(N, 0); box = (s, w, n, e)
    px = lambda r: [(a*Q, b*Q) for a, b in map(xy, r)]
    def paint(els, im, v, hole=0):
        d = ImageDraw.Draw(im)
        for q in sorted(els, key=size, reverse=True):
            o, i = rings(q)
            for r in o: len(r) > 2 and d.polygon(px(r), fill=v)
            for r in i: d.polygon(px(r), fill=hole)
    want = [q for q in c['sights'] if isinstance(q[1], str) and len(q) < 4]; rex = lambda t: ''.join('\\\\'+ch if ch in '.()+?' else ch for ch in t); r_ = c['town']*1.5/cell; a_, b_ = at(128-r_, 128+r_), at(128+r_, 128-r_)
    ALL = everything(key, box, 'nwr[name~"^(%s)$"][!highway][!"public_transport"];' % '|'.join(rex(q[1]) for q in want) if want else '', (a_[1], a_[0], b_[1], b_[0])); seen = set(); E = [q for q in ALL if 'tags' in q and 'center' not in q and not ((q['type'], q['id']) in seen or seen.add((q['type'], q['id'])))]
    # water
    wet = Image.new('L', (N*Q, N*Q)); W = [q for q in E if q['type'] != 'node' and (q['tags'].get('natural') in ('water', 'coastline') or q['tags'].get('waterway') in ('riverbank', 'river', 'canal'))]; sea = [q for q in W if q['tags'].get('natural') == 'coastline']
    if sea: # land lies on the left of the line, water on the right
        d = ImageDraw.Draw(wet); sides = []; M = N*Q
        for q in sea: d.line(px(rings(q)[0][0]), fill=128, width=2)
        p = wet.load()
        for q in sea:
            r = px(rings(q)[0][0])
            for (a, b), (x, y) in zip(r, r[1:]):
                l = math.hypot(x-a, y-b)
                for f in [(.5+k)*3/l for k in range(int(l/3))] or [.5]:
                    if l > .3: u, v = a+(x-a)*f, b+(y-b)*f; sides += [(int(u-(y-b)/l*2.5), int(v+(x-a)/l*2.5), 1), (int(u+(y-b)/l*2.5), int(v-(x-a)/l*2.5), -1)]
        part = [[0]*M for _ in range(M)]; parts = [[]]; votes = [0] # every patch between the lines is water or land, the longer shore decides
        for a0 in range(0, M):
            for b0 in range(0, M):
                if p[a0, b0] or part[a0][b0]: continue
                k = len(parts); todo = [(a0, b0)]; part[a0][b0] = k; parts.append(todo); votes.append(0)
                for a, b in todo:
                    for x, y in ((a+1, b), (a-1, b), (a, b+1), (a, b-1)):
                        if 0 <= x < M and 0 <= y < M and not part[x][y] and not p[x, y]: part[x][y] = k; todo.append((x, y))
        for a, b, v in sides:
            if 0 <= a < M and 0 <= b < M: votes[part[a][b]] += v
        for k in range(1, len(parts)):
            if votes[k] > 0:
                for a, b in parts[k]: p[a, b] = 255
        wet = wet.point(lambda v: 255 if v > 200 else 0)
    areas = [q for q in W if q['tags'].get('natural') == 'water' or q['tags'].get('waterway') == 'riverbank']; layer = Image.new('L', wet.size); paint(areas, layer, 255); wet = Image.composite(layer, wet, layer); d = ImageDraw.Draw(wet); named = {}
    for q in W:
        t = q['tags']
        if t.get('waterway') in ('river', 'canal') and t.get('tunnel') != 'yes' and t.get('covered') != 'yes' and t.get('name') not in c.get('dry', []):
            if t['waterway'] == 'canal' and not c.get('canals', True): continue
            r = px(rings(q)[0][0]); named[t.get('name')] = named.get(t.get('name'), 0)+len(r); d.line(r, fill=255, width=round(Q*(c.get('river', 2.3) if t['waterway'] == 'river' else 1.7)), joint='curve')
    small = wet.resize((N, N), Image.BOX).load(); water = [[small[x, y] > 118 for y in range(N)] for x in range(N)]
    for x in range(1, N-1): # no puddles
        for y in range(1, N-1):
            if water[x][y] and sum(water[x+a][y+b] for a, b in ((1,0),(-1,0),(0,1),(0,-1))) == 0: water[x][y] = False
    # sights: by name or by place
    found = {}
    if want:
        wanted = {q[1] for q in want}
        for q in [q for q in E if q['tags'].get('name') in wanted]:
            t = q['tags']['name']
            m = xy(middle(q)); better = (bool(any(k in q['tags'] for k in ('building', 'historic', 'tourism', 'leisure', 'man_made', 'amenity'))), -math.dist(m, (128, 128))) # the one nearest to the middle
            if t not in found or better > found[t][1]: found[t] = (m, better)
    core = [xy((q[3], q[2])) if len(q) >= 4 else found[q[1]][0] for q in c['sights'] if q[0] in ('hall', 'kirche') and (len(q) >= 4 or q[1] in found)]
    hx, hy = min(core, key=lambda a: sum(math.dist(a, b) for b in core)) if core else (128, 128) # the heart of the town: town hall and churches
    if math.dist((hx, hy), (128, 128)) < 8: hx = hy = 128
    hx, hy = round(hx), round(hy)
    # what the land is used for
    L = [q for q in E if q['type'] != 'node' and (q.get('geometry') or q.get('members'))]; use = Image.new('L', (N*Q, N*Q))
    G = {'residential': 1, 'garages': 1, 'commercial': 2, 'retail': 2, 'education': 2, 'institutional': 2, 'construction': 2, 'industrial': 3, 'railway': 3, 'port': 3, 'depot': 3, 'military': 3, 'cemetery': 4, 'allotments': 4, 'recreation_ground': 4, 'village_green': 4, 'forest': 5, 'vineyard': 6}
    groups = [[] for _ in range(7)]
    for q in L:
        t = q['tags']; v = G.get(t.get('landuse')) or (5 if t.get('natural') in ('wood', 'scrub', 'heath') else 4 if t.get('leisure') in ('park', 'garden', 'golf_course') else 2 if t.get('amenity') else 0)
        if v: groups[v].append(q)
    for v in (5, 6, 1, 2, 3, 4): # one layer after the other, holes stay open
        m = Image.new('L', use.size); paint(groups[v], m, 255); use.paste(v, (0, 0), m)
    u = use.load(); cells = [[max(range(7), key=[u[x*Q+a, y*Q+b] for a in range(Q) for b in range(Q)].count) for y in range(N)] for x in range(N)]
    # houses with many floors, quarters, the station
    H = [q for q in ALL if 'center' in q and 'tags' in q]; high = {}
    for q in H: x, y = xy((q['center']['lon'], q['center']['lat'])); b = (int(x)//P, int(y)//P); v = high.setdefault(b, [0, 0]); v[0] += 1; v[1] = max(v[1], int(q['tags']['building:levels']))
    dense = [[0]*K for _ in range(K)]; ha = (P*cell/100)**2 # houses per hectare, for the middle of a town often has no area on the map
    for q in [q for q in ALL if 'center' in q and 'tags' not in q]:
        x, y = xy((q['center']['lon'], q['center']['lat'])); a, b = int(x)//P, int(y)//P
        if 0 <= a < K and 0 <= b < K: dense[a][b] += 1/ha
    D = [q for q in E if q['type'] == 'node' and 'place' in q['tags'] and 'name' in q['tags']]; S = [q for q in E if q['tags'].get('railway') == 'station' and 'name' in q['tags']]; hub = min(S, key=lambda q: math.dist(xy(middle(q)), (128, 128))-(40 if 'auptbahnhof' in q['tags']['name'] or q['tags']['name'].endswith('Hbf') else 0)) if S else None
    grid = [['field']*K for _ in range(K)]; dist = lambda x, y: math.hypot(x*P+3.5-hx, y*P+3.5-hy)*cell; built = []
    for x in range(K):
        for y in range(K):
            l = [cells[x*P+1+a][y*P+1+b] if not water[x*P+1+a][y*P+1+b] else 9 for a in range(6) for b in range(6)]; dry = 36-l.count(9); town = sum(l.count(v) for v in (1, 2, 3)); town += l.count(0)*min(1, dense[x][y]/(2.2 if dist(x, y) < c['town']*1.2 else 5))
            if dry < 8: continue
            if town >= dry*.42: grid[x][y] = 'work' if l.count(3) > town*.55 else 'home'; built.append((x, y))
            elif l.count(4) >= dry*.4 or l.count(4)+l.count(5)+town >= dry*.75 and dist(x, y) < c['town']*2.5: grid[x][y] = 'park'
    for x in range(K):
        for y in range(K):
            d = dist(x, y); g = grid[x][y]; l = [cells[x*P+1+a][y*P+1+b] for a in range(6) for b in range(6)]; near = (x, y)
            if d < c['old']*1.1 and (g != 'field' or d < c['old'] and l.count(9) < 20 and not sum(water[x*P+1+a][y*P+1+b] for a in range(6) for b in range(6)) > 26) and not (g == 'park' and l.count(4) > 22): g = 'old'
            if g == 'home' and d < c['town'] or g == 'work' and l.count(3) < 24 and d < c['town']*.6: g = 'town'
            v = high.get(near)
            if v and g in ('home', 'town') and v[0] >= 2: g = 'core' if v[1] >= 15 and (d < c['town'] or l.count(2) > 12) and g != 'old' or d < c['town'] and l.count(2) > 18 and g != 'old' else 'tall'
            elif g == 'town' and l.count(2) > 20 and d < c['town']*.7: g = 'core'
            grid[x][y] = g
    lone = lambda x, y: sum(grid[a][b] not in ('field', 'park') for a in range(max(0, x-1), min(K, x+2)) for b in range(max(0, y-1), min(K, y+2)))-1
    for x, y in [(x, y) for x in range(K) for y in range(K) if grid[x][y] not in ('field', 'park') and lone(x, y) < 1]: grid[x][y] = 'field'
    if sum(r.count('work') for r in grid) < 8: # every town needs somewhere to work: at the edge, away from the middle
        edge = sorted([(x, y) for x in range(2, K-2) for y in range(2, K-2) if grid[x][y] == 'field' and lone(x, y) >= 2 and not any(water[x*P+3+a][y*P+3+b] for a in (-2, 2) for b in (-2, 2))], key=lambda q: math.dist(q, (26, 10)))[:14]
        for x, y in edge: grid[x][y] = 'work'
    names = []; rank = {'city': 0, 'town': 1, 'borough': 2, 'suburb': 2, 'village': 3, 'quarter': 4, 'neighbourhood': 5}
    for q in sorted(D, key=lambda q: (rank[q['tags']['place']], math.dist(xy(middle(q)), (128, 128)))):
        x, y = xy(middle(q)); nm = q['tags']['name'].split(' (')[0].split('/')[0]
        if nm in (c['title'], 'Kernstadt') or nm in [a[0] for a in names] or len(nm) > 22: continue
        if not any(math.hypot(a*P+3.5-x, b*P+3.5-y) < 14 for a, b in built) or any(math.hypot(a[1]-x, a[2]-y) < 17 for a in names): continue
        names.append([nm, round(x, 1), round(y, 1)])
        if len(names) >= 26: break
    if not any(math.hypot(a[1]-hx, a[2]-hy) < 14 for a in names): names.insert(0, [c.get('mitte', 'Altstadt'), hx, hy])
    for a in names: a.append('alt' if math.hypot(a[1]-hx, a[2]-hy) < 15 and c.get('fachwerk') else '')
    marks = []
    for q in c['sights']:
        if len(q) >= 4: p = xy((q[3], q[2]))
        elif q[1] in found: p = found[q[1]][0]
        else: print('  not on the map:', q); continue
        if 4 < p[0] < 252 and 4 < p[1] < 252: marks.append([q[0], round(p[0], 1), round(p[1], 1), q[2] if len(q) == 3 else q[1]])
        else: print('  outside:', q)
    have = [m[0] for m in marks]; F = [q for q in E if (q['tags'].get('leisure') == 'stadium' or q['tags'].get('tourism') == 'zoo') and 'name' in q['tags'] and 'wikidata' in q['tags'] or q['tags'].get('aeroway') == 'aerodrome' and 'iata' in q['tags'] or q['tags'].get('landuse') == 'port' or q['tags'].get('industrial') == 'port']; F.sort(key=size, reverse=True); ports = 0
    for q in F:
        t = q['tags']; k = 'stadium' if t.get('leisure') == 'stadium' else 'zoo' if t.get('tourism') == 'zoo' else 'airport' if 'aeroway' in t else 'harbor'; x, y = xy(middle(q))
        if not (6 < x < 250 and 6 < y < 250): continue
        if k == 'harbor':
            if ports < 4 and not any(m[0] == 'harbor' and math.hypot(m[1]-x, m[2]-y) < 12 for m in marks): ports += 1; marks.append([k, round(x, 1), round(y, 1), t.get('name', '')])
        elif have.count(k) < 1: have.append(k); marks.append([k, round(x, 1), round(y, 1), t['name'] if k != 'stadium' or any(w in t['name'] for w in ('stadion', 'Stadion')) and not any(w in t['name'] for w in SPONSOR) else 'Stadion'])
    # the railway runs straight through the station
    flat = set(); rails = []
    if hub:
        x, y = xy(middle(hub)); T = [q for q in E if q['tags'].get('railway') == 'rail' and q.get('geometry') and math.dist(xy(middle(q)), (x, y))*cell < 2000]; dx = dy = 0
        for q in T:
            r = [xy(p) for p in rings(q)[0][0]]
            for a, b in zip(r, r[1:]): dx += abs(a[0]-b[0]); dy += abs(a[1]-b[1])
        if 6 < x < 250 and 6 < y < 250: rails.append([0 if dx >= dy else 1, min(33, max(2, int(y if dx >= dy else x)//P)), 0, K])
    ring = None
    if c.get('ring', True): # around the town where the least water and houses are in the way
        def cost(way, k): return sum(3*water[x][y]+(grid[min(35,x//P)][min(35,y//P)] in ('old', 'town', 'core')) for f in range(N) for x, y in [((k*P+3, f) if way else (f, k*P+3))])+(900 if any(r[0] != way and r[1] == k for r in rails) else 0)
        pick = lambda way, l: min(l, key=lambda k: cost(way, k)+abs(k-l[1])*12); ring = [pick(1, (5, 7, 9)), pick(0, (5, 7, 9)), pick(1, (29, 27, 31)), pick(0, (29, 27, 31))]
    exits = []
    for side in range(4): # east or west, north or south: the dry way with the shortest walk to the town
        best = None
        for k in range(8, 32, 4):
            bad = 0
            for f in range(N):
                x, y = [(N-1-f, k*P), (f, k*P), (k*P, f), (k*P, N-1-f)][side]
                if grid[min(35, x//P)][min(35, y//P)] not in ('field', 'park'): break
                bad += 1+40*water[x][y]
            if best is None or bad+abs(k-18) < best[0]: best = (bad+abs(k-18), k)
        exits.append(best[1])
    # hills, only where nobody lives
    for x in range(K):
        for y in range(K):
            if any(0 <= x+a < K and 0 <= y+b < K and grid[x+a][y+b] != 'field' for a in (-1, 0, 1) for b in (-1, 0, 1)): flat.add((x, y))
    e_ = heights(at); low = sorted(e_[x*P+3][y*P+3] for x, y in built); base = low[int(len(low)*.6)] if low else 0; step = c.get('step', 16)
    strips = [(1, ring[0]*P+4), (0, ring[1]*P+4), (1, ring[2]*P+4), (0, ring[3]*P+4)] if ring else []; strips += [(1-r[0], r[1]*P+3) for r in rails]
    def land(x, y):
        if (min(35, x//P), min(35, y//P)) in flat or any(abs((x if w else y)-k) < 5 for w, k in strips): return 0
        if any(x > 120 and abs(y-exits[0]*P) < 3 or x < 136 and abs(y-exits[1]*P) < 3 or y < 136 and abs(x-exits[2]*P) < 3 or y > 120 and abs(x-exits[3]*P) < 3 for _ in (0,)): return 0
        return max(0, min(13, int((e_[x][y]-base)/step)))
    hills = [[land(x, y) for y in range(N+1)] for x in range(N+1)]
    people = sum({'old': 130, 'core': 170, 'town': 190, 'tall': 330, 'home': 75, 'work': 0}.get(g, 0) for r in grid for g in r)
    out = dict(title=c['title'], small=cell <= 32, center=[hx, hy], towers=key in TOWERS, people=max(12000, people), ring=ring, exits=exits, rails=rails, tall=c.get('skyline', max(30, c['town']/cell)), view=c.get('view', [128, 126, .42]), areas=names, marks=marks, subway=c.get('subway', False), metro=[], plants=['fusion'] if people < 60000 else ['fusion', 'fusion'], airports=1 if people < 60000 else 2, bridge=c.get('bridge', 22), pumps=max(24, people//1900),
        water=[''.join('~' if v else '.' for v in r) for r in water], wood=[''.join('0000567'[v] if v != 4 else '4' for v in r) for r in cells], grid=[[dict(field='.', park='p', old='o', core='c', town='t', tall='h', home='w', work='i')[g] for g in r] for r in grid], hills=[''.join(chr(97+v) for v in r) for r in hills])
    if 'look' in c: out['look'] = c['look']
    out['grid'] = [''.join(r) for r in out['grid']]
    if out['subway']: # lines from one end of the town to the other, through the middle
        far = [a for a in names if 35 < math.hypot(a[1]-128, a[2]-128) < 105]; far.sort(key=lambda a: math.atan2(a[2]-128, a[1]-128)); h = len(far)//2
        for i in range(0, h, max(1, h//3)):
            a, b = far[i], far[(i+h) % len(far)]; line = [[a[1]+(128-a[1])*t, a[2]+(128-a[2])*t] for t in (0, .33, .66)]+[[128, 128]]+[[128+(b[1]-128)*t, 128+(b[2]-128)*t] for t in (.33, .66, 1)]; out['metro'].append([[round(v, 1) for v in p] for p in line])
        out['metro'] = out['metro'][:3]
    json.dump(out, open(f'{HERE}/karten/{key}.json', 'w'), ensure_ascii=False, separators=(',', ':'))
    print(key, 'people', people, 'quarters', len(names), 'sights', [m[3] for m in marks], 'rail', rails, 'ring', ring, 'rivers', sorted(named, key=lambda k: -named[k])[:3], 'hill', max(map(max, hills)), 'sum', {g: sum(r.count(g) for r in out['grid']) for g in 'octhwip'}, flush=True)
    pic = Image.new('RGB', (N, N)); p = pic.load()
    for x in range(N):
        for y in range(N):
            g = grid[min(35, x//P)][min(35, y//P)]; p[x, y] = (60,120,190) if water[x][y] else {'field': (150,180,110), 'park': (90,160,80), 'old': (200,90,60), 'core': (90,90,200), 'town': (220,170,90), 'tall': (160,110,200), 'home': (235,220,160), 'work': (140,140,150)}[g]
            if g == 'field' and not water[x][y]: v = hills[x][y]; p[x, y] = (150-v*6, 180-v*9, 110-v*5) if cells[x][y] != 5 else (70, 120-v*5, 60)
    d = ImageDraw.Draw(pic); [d.ellipse((m[1]-2, m[2]-2, m[1]+2, m[2]+2), fill=(255, 0, 180)) for m in marks]; pic.resize((512, 512), Image.NEAREST).save(f'{CACHE}/{key}.png')
if __name__ == '__main__':
    for k in sys.argv[2:] or [k for k in CITIES if not os.path.exists(os.path.join(HERE, 'karten', k+'.json'))]: plan(k, CITIES[k]) # without names: only what is missing
