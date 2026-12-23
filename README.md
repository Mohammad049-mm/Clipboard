# Clipboard

Ein moderner Zwischenablage-Verlauf für Linux (GTK4 / Libadwaita) mit Live-Vorschau für Bilder, Videos und Links.

**Alles ist komplett vorkonfiguriert und sofort einsatzbereit:** Nach der Installation sind App-Icon, Hintergrund-Überwachung (Wayland & X11), Autostart sowie die Tastenkombination **`Super + .`** (Windows-Taste + Punkt) automatisch eingerichtet.

![Clipboard Vorschau](https://github.com)

## Bedienung
- **`Super + .` (Windows-Taste + Punkt):** Öffnet das Clipboard-Fenster jederzeit.
- **Einzelklick:** Wählt einen Eintrag aus und zeigt rechts die Live-Vorschau an (Bild, Video-Thumbnail, Link-Karte oder Textauszug).
- **Doppelklick oder `Enter`:** Kopiert den ausgewählten Eintrag wieder in die Zwischenablage (das Fenster bleibt dabei offen).
- **Pin-Symbol:** Hält wichtige Einträge dauerhaft oben in der Liste fest.
- **Papierkorb-Symbol (pro Zeile):** Löscht einen einzelnen Eintrag aus dem Verlauf.
- **Papierkorb-Symbol (oben rechts):** Löscht alle ungepinnten Einträge auf einmal.
- **`Pfeiltasten ↑ / ↓`:** Navigiert schnell durch die Liste.
- **`Esc`:** Schließt das Fenster (die Überwachung läuft unsichtbar im Hintergrund weiter).

## Highlights
- **Sofort startklar:** Kein manuelles Einrichten von Icons, Shortcuts oder Hintergrunddiensten nötig.
- **Live-Vorschau:** Automatische Thumbnails für Bilder & Videos (`ffmpeg`), Link-Karten mit Browser-Button und Textvorschau.
- **Filter & Suche:** Schnellfilter (*Alle*, *Text*, *Bilder*, *Videos*, *Links*, *Gepinnt*) und Echtzeit-Suchleiste.

## Installation (Fedora / RPM – Empfohlen)
Lade die fertige Datei `clipboard-1.0.0-1.x86_64.rpm` herunter und installiere sie per Doppelklick oder im Terminal:

```bash
sudo dnf install ./clipboard-1.0.0-1.x86_64.rpm
```

*(Alle Abhängigkeiten wie `python3-gobject`, `gtk4`, `libadwaita` und `wl-clipboard` sowie Icon und `Super + .` werden automatisch installiert und eingerichtet.)*

## Installation (Andere Linux-Distributionen)
```bash
git clone https://github.com/Mohammad049-mm/Clipboard.git
cd Clipboard
./install.sh
```

## Eigenes RPM bauen
```bash
./build-rpm.sh
```
