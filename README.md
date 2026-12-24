# Clipboard

Ein moderner Zwischenablage-Verlauf für Linux (GTK4 / Libadwaita) mit Live-Vorschau für Bilder,Text, Videos und Links.
![Clipboard Vorschau](screenshot.png)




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
- **Sofort startklar:** Kein manuelles Einrichten von Icons oder Shortcuts nötig – bestehende GNOME-Tastenkombinationen bleiben unberührt.
- **Live-Vorschau:** Automatische Thumbnails für Bilder & Videos (`ffmpeg`), Link-Karten mit Browser-Button und Textvorschau.
- **Filter & Suche:** Schnellfilter (*Alle*, *Text*, *Bilder*, *Videos*, *Links*, *Gepinnt*) und Echtzeit-Suchleiste.

## Installation (Fedora / RPM – Empfohlen)
Lade die fertige Datei `clipboard-1.0.0-1.x86_64.rpm` herunter und installiere sie per Doppelklick oder im Terminal:

```bash
sudo dnf install ./clipboard-1.0.0-1.x86_64.rpm
```

*(Alle Abhängigkeiten wie `python3-gobject`, `python3-evdev`, `gtk4`, `libadwaita` und `wl-clipboard` sowie Icon und der Hintergrunddienst `clipboard.service` für `Super + .` werden automatisch installiert und eingerichtet. Bitte nach der ersten Installation einmal kurz **ab- und wieder anmelden**, damit der globale Hotkey `Super + .` aktiv wird.)*

### Status des Hintergrunddienstes prüfen
```bash
systemctl --user status clipboard.service --no-pager
```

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