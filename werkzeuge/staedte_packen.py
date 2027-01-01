"""Puts the built cities into the game: python3 werkzeuge/staedte_packen.py DIR, where DIR has KEY.stadt, KEY.json and KEY-0.jpg.
Writes spiel/staedte/, spiel/daten/staedte.json and docs/staedte.md."""
import sys, os, json, shutil
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from staedte_liste import CITIES
D = sys.argv[1]; HOME = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT = HOME+'/spiel/staedte'
DRAWN = {'traumstadt': ('Traumstadt', 'Frei erfunden', 'Bucht, Skyline und Altstadtinsel. Alle 15 Wahrzeichen stehen hier.'), 'berlin': ('Berlin', 'Berlin', 'Spree, Tiergarten, Fernsehturm und das Brandenburger Tor.'), 'hamburg': ('Hamburg', 'Hamburg', 'Alster, Elbe, viel Hafen und die Elbphilharmonie.'),
    'muenchen': ('München', 'Bayern', 'Isar, Englischer Garten, Arena und ein Schloss am Rand.'), 'koeln': ('Köln', 'Nordrhein-Westfalen', 'Der Dom am Rhein, Brücken und grüne Ringe.')}
info = dict(DRAWN); info.update({k: (c['title'], c['state'], c['text']) for k, c in CITIES.items()}); rows = []
for k, (title, state, text) in info.items():
    if not os.path.exists(f'{D}/{k}.stadt') or not os.path.exists(f'{D}/{k}-0.jpg'): print('not built:', k); continue
    d = json.load(open(f'{D}/{k}.json')); rows.append(dict(key=k, title=title, state=state, text=text, people=d['people'], at=d['at'], zoom=d['zoom']))
    shutil.copy(f'{D}/{k}.stadt', OUT); im = Image.open(f'{D}/{k}-0.jpg').convert('RGB'); w, h = im.size; q = min(w/1.6, h); im.crop((int(w/2-q*.8), int(h/2-q/2), int(w/2+q*.8), int(h/2+q/2))).resize((560, 350), Image.LANCZOS).save(f'{OUT}/{k}.jpg', quality=84, optimize=True)
sort = lambda s: s.lower().replace('ä', 'a').replace('ö', 'o').replace('ü', 'u'); rows.sort(key=lambda r: (r['state'] != 'Frei erfunden', sort(r['state']), -r['people']))
json.dump(rows, open(HOME+'/spiel/daten/staedte.json', 'w'), ensure_ascii=False, indent=1)
num = lambda n: f'{n:,}'.replace(',', '.'); real = [r for r in rows if r['state'] != 'Frei erfunden']
t = f"# Ist deine Stadt dabei?\n\n{len(real)} echte Städte aus allen 16 Bundesländern liegen fertig im Spiel, dazu eine erfundene Traumstadt.\nFlüsse, Seen, Berge, Stadtteile und bekannte Orte folgen echten Karten. Der Rest ist Spiel: Die Einwohnerzahl gilt für die Stadt im Spiel.\n\n**So geht es:** Startmenü, „Fertige Städte“, Stadt anklicken, weiterbauen. Das Original bleibt erhalten.\n\n**Deine Stadt fehlt?** [Wünsch sie dir](https://github.com/dennisbuchwald/Skyline2000/issues/new?template=stadt.yml).\n"
last = None; line = []
def flush():
    global t, line
    while line:
        part, line = line[:3], line[3:]; t += '\n<tr>'+''.join(f'<td width="33%" valign="top"><img src="../spiel/staedte/{r["key"]}.jpg" alt="{r["title"]}"><br><b>{r["title"]}</b>, {num(r["people"])} Einwohner<br>{r["text"]}</td>' for r in part)+'</tr>'
for r in real+[r for r in rows if r not in real]:
    if r['state'] != last:
        if last: flush(); t += '\n</table>\n'
        last = r['state']; t += f"\n## {last}\n\n<table>"
    line.append(r)
flush(); t += '\n</table>\n\nKartendaten: © [OpenStreetMap-Mitwirkende](https://www.openstreetmap.org/copyright), ODbL. Höhen: Terrain Tiles auf AWS.\n'; open(HOME+'/docs/staedte.md', 'w').write(t); print(len(rows), 'cities', sum(os.path.getsize(f'{OUT}/{f}') for f in os.listdir(OUT))//1024, 'KB')
