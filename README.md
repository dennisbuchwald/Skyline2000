# Skyline 2000

### Nur noch eine Straße. Und plötzlich ist es drei Uhr nachts.

Du kennst das Gefühl aus SimCity 2000: Straße ziehen, Zone malen, und die ersten Häuser wachsen. Du kennst auch das Gefühl aus Cities: Skylines: Die Stadt lebt, und jede Entscheidung hat Folgen.

**Skyline 2000 ist beides. So leicht wie damals, so lebendig wie heute.**

Deine Bürger ziehen ein, werden älter und sagen dir ehrlich, was sie stört. Stell ihnen eine Schule hin, und sie strahlen. Stell ihnen ein Kraftwerk vor die Tür, und du siehst es in ihren Gesichtern.

Kein Handbuch, kein Studium der Verkehrsplanung. Nur du, eine leere Karte und die Frage: Was baust du zuerst?

![Eine Stadt in Skyline 2000](docs/stadt-0.20.0.jpg)

**Stand:** Beta 0.30.0, spielbar, in Entwicklung. Was sich wann geändert hat, steht im [Changelog](CHANGELOG.md).

## Herunterladen und spielen

Die Beta gibt es kostenlos unter [Releases](https://github.com/dennisbuchwald/Skyline2000/releases/latest).

**Mac** (ab macOS 11, Apple Silicon und Intel)

1. `Skyline-2000-Mac.zip` laden und doppelt klicken.
2. „Skyline 2000“ in den Ordner „Programme“ ziehen und öffnen.
3. Der Mac blockiert den ersten Start, weil das Spiel nicht bei Apple angemeldet ist. Klicke auf „Fertig“.
4. Öffne Systemeinstellungen, dann „Datenschutz & Sicherheit“. Klicke ganz unten auf „Dennoch öffnen“.

Das ist nur beim ersten Mal nötig.

**Windows** (ab Windows 10, 64 Bit)

1. `Skyline-2000-Windows.zip` laden, mit Rechtsklick auf „Alle extrahieren“ entpacken.
2. `Skyline 2000.exe` doppelt klicken.
3. Erscheint „Der Computer wurde durch Windows geschützt“, klicke auf „Weitere Informationen“ und „Trotzdem ausführen“.

**Neue Versionen:** Das Startmenü sagt Bescheid. Lade das neue Paket und ersetze das alte, deine Städte bleiben erhalten. Dafür fragt das Spiel beim Start einmal bei GitHub nach. Das lässt sich in den Einstellungen abschalten.

**Klang von früher:** Hast du SimCity 2000 auf deinem Rechner? Dann spielt Skyline 2000 die alten Töne aus deinem eigenen Exemplar.

1. Öffne im Spiel „Einstellungen“, dann „Klang von früher einrichten“.
2. Drücke auf „Automatisch suchen“ oder wähle den Ordner selbst. Auch ein Zip geht.

Die DOS-Fassung bringt Geräusche und Musik, die Windows-Fassung nur Geräusche. Die Töne sind nicht im Spiel enthalten und bleiben auf deinem Rechner. SimCity ist eine Marke von Electronic Arts, Skyline 2000 hat mit Electronic Arts nichts zu tun.

**Fehler gefunden?** Schreib ihn in die [Issues](https://github.com/dennisbuchwald/Skyline2000/issues), am besten mit Bild.

## Ist deine Stadt dabei?

57 echte Städte aus allen 16 Bundesländern liegen fertig im Spiel. Flüsse, Berge, Stadtteile und bekannte Orte folgen echten Karten. Dazu kommt eine erfundene Traumstadt.

| Bundesland | Städte |
| --- | --- |
| Baden-Württemberg | Freiburg, Heidelberg, Heilbronn, Karlsruhe, Konstanz, Mannheim, Neckarsulm, Stuttgart, Tübingen, Ulm |
| Bayern | Augsburg, Bamberg, München, Nürnberg, Passau, Regensburg, Rothenburg, Würzburg |
| Berlin | Berlin |
| Brandenburg | Cottbus, Potsdam |
| Bremen | Bremen, Bremerhaven |
| Hamburg | Hamburg |
| Hessen | Frankfurt, Kassel, Wiesbaden |
| Mecklenburg-Vorpommern | Rostock, Schwerin, Stralsund |
| Niedersachsen | Braunschweig, Göttingen, Hannover, Oldenburg |
| Nordrhein-Westfalen | Aachen, Bonn, Dortmund, Düsseldorf, Essen, Köln, Münster |
| Rheinland-Pfalz | Koblenz, Mainz, Trier |
| Saarland | Saarbrücken |
| Sachsen | Chemnitz, Dresden, Leipzig |
| Sachsen-Anhalt | Halle, Magdeburg, Wernigerode |
| Schleswig-Holstein | Flensburg, Kiel, Lübeck |
| Thüringen | Erfurt, Jena, Weimar |

[Alle Städte mit Bild](docs/staedte.md). Deine fehlt? [Wünsch sie dir](https://github.com/dennisbuchwald/Skyline2000/issues/new?template=stadt.yml).

## Aus dem Quellcode starten

1. [Godot 4.8](https://godotengine.org) installieren.
2. Im Projektordner starten:

```bash
~/Applications/Godot.app/Contents/MacOS/Godot --path spiel
```

Beim allerersten Start liest Godot die Grafiken ein. Das dauert einige Minuten.

Die Pakete baut `werkzeuge/ausliefern.sh`, dafür braucht Godot seine Export-Vorlagen.

## Was das Spiel kann

- **Gebiete:** Einfamilienhäuser, Stadthäuser, Hochhäuser, Gewerbe, Industrie und Büro. Neue öffnen sich, wenn die Stadt wächst, und jedes zeigt seinen eigenen Bedarf
- **Zwei Grafiksets:** Neu mit vielen Details oder Klassisch, umschaltbar in den Einstellungen
- **Versorgung:** Strom und Wasser laufen über die Straßen mit
- **Verkehr:** Autos und Lieferwagen mit echtem Ziel, Brücken, Tunnel, Einbahnstraßen, Autobahnen und Bahn
- **Eigene Linien:** Bus, Straßenbahn und U-Bahn, Halt für Halt angeklickt
- **Hilfe beim Platzieren:** Grün und Rot zeigen, wo eine Schule oder Feuerwehr fehlt
- **Stadtleben:** Feste, Aufgaben der Bürger, Besucher, eine Zeitung mit Titelbild, Fortsetzungsgeschichten und Satire und ein Zeitraffer der Stadt
- **Lebendige Straßen:** Autos halten Abstand, Leute gehen von Tür zu Tür, die Feuerwehr kommt mit Blaulicht. Klick auf jemanden und geh mit
- **Stimmung:** Jahreszeiten, Tag und Nacht und Wetter, einzeln einschaltbar
- **Europäische Skyline:** Türme nach Vorbildern aus London und Frankfurt, mit Dachgärten, Stein und Backstein
- **Fertige Städte:** 57 echte deutsche Städte und eine Traumstadt, zum Anschauen und Weiterbauen
- **Wahrzeichen:** 15 berühmte Bauwerke aus Europa, vom Kolosseum bis zum Kölner Dom. Jedes hat ein Ziel, und jedes hilft der ganzen Stadt
- **Stadtviertel:** Altstadt, Öko-Viertel, High-Tech oder Fahrradstadt
- **Bürger:** Bedürfnisse je Haus, Lebensläufe, Bildung, Gesundheit
- **Nachbarstädte:** beliebig viele Straßen zum Kartenrand, jede mit eigenem Vertrag
- **Geld:** Steuern, Kredite, Gesetze, drei Schwierigkeitsgrade
- **Gelände:** 16 Karten, eigene Karten, Berge formen, Seen anlegen, zwei Kartengrößen
- **Spielstände:** beliebig viele Städte, jede mit Name und Bild
- **Katastrophen:** Feuer, Tornado, Erdbeben, Hochwasser und Ufo

**Was ist neu gegenüber dem Klassiker?** Alle Unterschiede stehen in der [Funktionsliste](docs/funktionen.md).

![Die Traumstadt, eine der fertigen Städte](docs/traumstadt-0.30.0.jpg)

![Köln mit dem Dom am Rhein](docs/koeln-0.30.0.jpg)

![Das Sammelalbum mit den Wahrzeichen](docs/wahrzeichen-0.30.0.jpg)

![Die Zeitung mit Titelbild, Stadtgespräch, Satire und Leserbrief](docs/zeitung-0.25.0.jpg)

![Das Startmenü mit den fertigen Städten](docs/start-0.30.0.jpg)

![Eine neue Stadt gründen, mit Karte und Namen](docs/neue-stadt-0.26.0.jpg)

![Bürger zeigen, was sie von einem neuen Gebäude halten](docs/smileys-0.20.0.jpg)

![Eine Siedlung aus Einfamilienhäusern](docs/siedlung-0.19.0.jpg)

## Tasten

| Taste | Wirkung |
| --- | --- |
| W A S D | Karte bewegen |
| Q / E | Raus und rein zoomen |
| Shift + Klick | Ganzen Block füllen |
| Shift bei Straßen | Am letzten Ende weiterbauen |
| Tab | Nächste Auswahl im Werkzeug |
| Esc, Rechtsklick | Werkzeug und Auswahl loslassen |
| L | Übersichtskarte |
| Leertaste, 1 bis 3 | Pause und Tempo |
| Shift + 1 bis 9 | Ansichten wie Strom, Wasser, Verkehr |
| ⌘Z, ⇧⌘Z, ⌘S | Zurück, vor, speichern. Auf Windows Strg statt ⌘ |
| F1 | Alle Tasten im Spiel zeigen |

Die Taste für jedes Werkzeug erscheint, wenn du mit der Maus darauf zeigst.

## Aufbau

| Ort | Inhalt |
| --- | --- |
| `spiel/sim.gd` | Alle Regeln der Stadt, ohne Grafik |
| `spiel/main.gd` | Zeichnen, Kamera, Maus und Tastatur |
| `spiel/ui.gd` | Oberfläche der laufenden Stadt |
| `spiel/menue.gd` | Startmenü, neue Stadt, Spielstände |
| `spiel/verkehr.gd` | Wege, Linien und Lieferungen |
| `spiel/leben.gd` | Besucher, Aufgaben, Feste und Zeitung |
| `spiel/kurier.gd` | Satire-Seiten der Zeitung |
| `spiel/morgen.gd` | Zeitungsmeldungen aus der seltsamen Zukunft |
| `spiel/ki.gd` | Zeitungsmeldungen über künstliche Intelligenz, in fünf Akten |
| `spiel/amt.gd` | Zeitungsmeldungen über Glasfaser, Formulare und Masken |
| `spiel/gerede.gd` | Stadtgespräch, Leserbriefe und Titelbild |
| `spiel/mehr.gd` | Zeichnet Brücken, Linien, Effekte und Versorgung |
| `spiel/karten.gd` | Erzeugt neue Karten |
| `spiel/boden.gd`, `boden.gdshader` | Gelände und Wasser |
| `spiel/neues.gd` | Fragt bei GitHub nach neuen Versionen |
| `spiel/sound.gd` | Musik und Geräusche |
| `spiel/mac/` | Kleiner Helfer für schnelle Klicks auf dem Mac |
| `spiel/tests/` | Prüfungen und Test-Spieler |
| `werkzeuge/` | Baut Gebäude (Blender), Symbole und Klänge (Python) |

## Prüfen

```bash
~/Applications/Godot.app/Contents/MacOS/Godot --headless --path spiel --script res://tests/test_sim.gd
```

Am Ende muss `ALL PASSED` stehen. Das gilt für jede Datei, die mit `test_` beginnt.

## Rechte

Kartendaten der fertigen Städte: © [OpenStreetMap-Mitwirkende](https://www.openstreetmap.org/copyright), ODbL.

Grafiken, Klänge und Code sind selbst gemacht. Alle Rechte bei Dennis Buchwald.

Skyline 2000 ist ein unabhängiges Projekt. Es steht in keiner Verbindung zu den Machern von SimCity oder Cities: Skylines. Die Namen gehören ihren jeweiligen Inhabern und dienen hier nur dem Vergleich.
