"""Cuts the cities out of a big OpenStreetMap file, kinder than asking the public service for each of them.
python3 werkzeuge/karten_auszug.py CACHE GERMANY.osm.pbf   (needs: pip install osmium)
Writes CACHE/KEY.osm.json, which werkzeuge/karten.py takes instead of a request. The map: download.geofabrik.de, ODbL."""
import sys, os, json, time, collections
import osmium
from osmium import osm
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from karten import CACHE, CITIES, frame
PBF = sys.argv[2]; T0 = time.time(); say = lambda *a: print(round(time.time()-T0), *a, flush=True)
USE = {'landuse': set('residential commercial retail industrial railway port forest cemetery allotments education institutional construction vineyard recreation_ground village_green garages depot military'.split()),
    'natural': {'wood', 'scrub', 'heath', 'water'}, 'leisure': {'park', 'garden', 'nature_reserve', 'golf_course', 'stadium'}, 'amenity': {'university', 'hospital', 'school'}, 'waterway': {'riverbank'}, 'tourism': {'zoo'}, 'aeroway': {'aerodrome'}, 'industrial': {'port'}, 'railway': {'station'}}
SHED = {'garage', 'garages', 'shed', 'roof', 'hut', 'greenhouse', 'carport'}; PLACE = {'suburb', 'quarter', 'neighbourhood', 'village', 'town', 'city', 'borough'}
BOX = {}; INNER = {}; WANT = {}; NAMES = set(); near = collections.defaultdict(list)
for k, c in CITIES.items():
    BOX[k], INNER[k] = frame(c); WANT[k] = {q[1] for q in c['sights'] if isinstance(q[1], str) and len(q) < 4}; NAMES |= WANT[k]; s, w, n, e = BOX[k]
    for a in range(int(s*20)-1, int(n*20)+2):
        for b in range(int(w*20)-1, int(e*20)+2): near[a, b].append(k) # squares of 0.05 degrees
out = {k: [] for k in CITIES}; houses = collections.Counter()

def main(t, way): # does it belong on the map?
    for k, v in USE.items():
        if t.get(k) in v: return True
    if way and (t.get('waterway') in ('river', 'canal') or t.get('natural') == 'coastline' or t.get('railway') == 'rail' and t.get('usage') == 'main'): return True
    return t.get('name') in NAMES and 'highway' not in t and 'public_transport' not in t
def shape(nodes): return [(round(q.lat, 6), round(q.lon, 6)) for q in nodes if q.location.valid()]
def bounds(g): a = [p[0] for p in g]; b = [p[1] for p in g]; return dict(minlat=min(a), maxlat=max(a), minlon=min(b), maxlon=max(b))
def cities(b):
    keys = {k for x in range(int(b['minlat']*20), int(b['maxlat']*20)+1) for y in range(int(b['minlon']*20), int(b['maxlon']*20)+1) for k in near.get((x, y), ())} if (b['maxlat']-b['minlat'])*(b['maxlon']-b['minlon']) < 1 else BOX
    return [k for k in keys if b['minlat'] < BOX[k][2] and b['maxlat'] > BOX[k][0] and b['minlon'] < BOX[k][3] and b['maxlon'] > BOX[k][1]]
pts = lambda g: [dict(lat=a, lon=b) for a, b in g]

# which ways belong to an area made of several lines
rel = []; member = set(); keys = osmium.filter.KeyFilter(*USE, 'name')
for r in osmium.FileProcessor(PBF, osm.RELATION).with_filter(keys):
    t = {q.k: q.v for q in r.tags}
    if t.get('type') in ('multipolygon', 'site', 'boundary') and main(t, False): m = [(q.ref, q.role) for q in r.members if q.type == 'w']; rel.append((r.id, t, m)); member.update(q[0] for q in m)
say('relations', len(rel), 'ways in them', len(member)); line = {}

seen = 0
fp = osmium.FileProcessor(PBF, osm.NODE | osm.WAY).with_locations('sparse_mem_array').with_filter(osmium.filter.EmptyTagFilter().enable_for(osm.NODE))
for o in fp:
    if o.is_node():
        t = o.tags
        if not (t.get('place') in PLACE and 'name' in t or t.get('railway') == 'station' and t.get('station') not in ('subway', 'light_rail', 'monorail', 'funicular') or t.get('name') in NAMES or t.get('industrial') == 'port' or 'iata' in t): continue
        t = {q.k: q.v for q in o.tags}
        if 'highway' in t or 'public_transport' in t and 'railway' not in t: continue
        for k in cities(dict(minlat=o.lat, maxlat=o.lat, minlon=o.lon, maxlon=o.lon)): out[k].append(dict(type='node', id=o.id, lat=o.lat, lon=o.lon, tags=t))
        continue
    seen += 1
    if seen % 10000000 == 0: say('ways', seen)
    i = o.id; part = i in member; b = o.tags.get('building')
    if b and not part:
        p = o.nodes[0]
        if not p.location.valid() or (int(p.lat*20), int(p.lon*20)) not in near: continue
    t = {q.k: q.v for q in o.tags}; good = bool(t) and main(t, True)
    if not (part or good or b): continue
    g = shape(o.nodes)
    if len(g) < 2: continue
    if part: line[i] = g
    box = bounds(g)
    for k in cities(box):
        if good: out[k].append(dict(type='way', id=i, tags=t, bounds=box, geometry=pts(g)))
        if b:
            lat = (box['minlat']+box['maxlat'])/2; lon = (box['minlon']+box['maxlon'])/2; l = t.get('building:levels', '')
            if l.isdigit() and 8 <= int(l) <= 69: out[k].append(dict(type='way', id=i, center=dict(lat=lat, lon=lon), tags=t))
            s, w, n, e = INNER[k]
            if b not in SHED and s < lat < n and w < lon < e: out[k].append(dict(type='way', id=i, center=dict(lat=lat, lon=lon))); houses[k] += 1
say('ways', seen, 'kept', len(line))
for i, t, m in rel:
    m = [(line[q], role) for q, role in m if q in line]
    if not m: continue
    b = bounds([p for g, _ in m for p in g])
    for k in cities(b): out[k].append(dict(type='relation', id=i, tags=t, bounds=b, members=[dict(type='way', role=role, geometry=pts(g)) for g, role in m]))
for k, v in out.items(): json.dump(v, open(f'{CACHE}/{k}.osm.json', 'w'), ensure_ascii=False)
say('done', dict(houses))
