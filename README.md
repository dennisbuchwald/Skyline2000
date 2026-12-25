# Skyline 2000

Ein eigenes Städtebauspiel für den Mac. Es spielt sich wie die Klassiker der 90er und sieht modern aus.

![Eine Stadt in Skyline 2000](docs/stadt.jpg)

**Stand:** Version 0.8.0, spielbar, in Entwicklung. Was sich wann geändert hat, steht im [Changelog](CHANGELOG.md).

## Starten

1. [Godot 4.8](https://godotengine.org) installieren.
2. Im Projektordner starten:

```bash
~/Applications/Godot.app/Contents/MacOS/Godot --path spiel
```

Beim allerersten Start liest Godot die Grafiken ein. Das dauert kurz.

## Was das Spiel kann

- **Zonen:** Wohnen, Gewerbe und Industrie, leicht oder dicht
- **Versorgung:** Strom und Wasser laufen über die Straßen mit
- **Verkehr:** Straßen, Alleen, Kreisverkehre, Autobahnen, Bahn, Bus und U-Bahn
- **Bürger:** Bedürfnisse je Haus, Lebensläufe, Bildung, Gesundheit
- **Nachbarstädte:** Straße zum Kartenrand bauen, Vertrag wählen
- **Geld:** Steuern, Kredite, Gesetze, drei Schwierigkeitsgrade
- **Gelände:** eigene Karten, Berge formen, Seen anlegen, zwei Kartengrößen
- **Katastrophen:** Feuer, Tornado, Erdbeben, Hochwasser und Ufo

![Bürger zeigen, was sie von einem neuen Gebäude halten](docs/smileys.jpg)

## Tasten

| Taste | Wirkung |
| --- | --- |
| W A S D | Karte bewegen |
| Q / E | Raus und rein zoomen |
| Shift + Klick | Ganzen Block füllen |
| Shift bei Straßen | Am letzten Ende weiterbauen |
| Tab | Nächste Auswahl im Werkzeug |
| Esc, Rechtsklick | Werkzeug und Auswahl loslassen |
| Leertaste, 1 bis 3 | Pause und Tempo |
| Shift + 1 bis 9 | Ansichten wie Strom, Wasser, Verkehr |
| ⌘Z, ⇧⌘Z, ⌘S | Zurück, vor, speichern |
| F1 | Alle Tasten im Spiel zeigen |

Die Taste für jedes Werkzeug steht auf seinem Knopf.

## Aufbau

| Ort | Inhalt |
| --- | --- |
| `spiel/sim.gd` | Alle Regeln der Stadt, ohne Grafik |
| `spiel/main.gd` | Zeichnen, Kamera, Maus und Tastatur |
| `spiel/ui.gd` | Knöpfe und Fenster |
| `spiel/karten.gd` | Erzeugt neue Karten |
| `spiel/boden.gd`, `boden.gdshader` | Gelände und Wasser |
| `spiel/sound.gd` | Musik und Geräusche |
| `spiel/tests/` | Prüfungen und Test-Spieler |
| `werkzeuge/` | Baut Grafiken (Blender) und Klänge (Python) |

## Prüfen

```bash
~/Applications/Godot.app/Contents/MacOS/Godot --headless --path spiel --script res://tests/test_sim.gd
```

Am Ende muss `ALL PASSED` stehen. Das gilt für jede Datei, die mit `test_` beginnt.

## Rechte

Grafiken, Klänge und Code sind selbst gemacht. Alle Rechte bei Dennis Buchwald, dbw media.
