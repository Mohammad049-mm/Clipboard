# Clipboard

Ein moderner Zwischenablage-Verlauf für Linux (GTK4 / Libadwaita) mit Live-Vorschau für Bilder,Text, Videos und Links.
![Clipboard Vorschau](screenshot.png)


# Clipboard

Ein moderner Zwischenablage-Verlauf für Linux (GTK4 / Libadwaita) mit Live-Vorschau für Bilder, Text, Videos und Links.

![Clipboard Vorschau](https://github.com)

## Bedienung
- **App-Menü oder Terminal:** Starte **Clipboard** bequem über deine Anwendungsübersicht oder mit dem Befehl `Clipboard`.
- **Einzelklick:** Wählt einen Eintrag aus und zeigt rechts die Live-Vorschau an (Bild, Video-Thumbnail, Link-Karte oder Textauszug).
- **Doppelklick oder `Enter`:** Kopiert den ausgewählten Eintrag wieder in die Zwischenablage (das Fenster bleibt dabei offen).
- **Pin-Symbol:** Hält wichtige Einträge dauerhaft oben in der Liste fest.
- **Papierkorb-Symbol (pro Zeile):** Löscht einen einzelnen Eintrag aus dem Verlauf.
- **Papierkorb-Symbol (oben rechts):** Löscht alle ungepinnten Einträge auf einmal.
- **`Pfeiltasten ↑ / ↓`:** Navigiert schnell durch die Liste.
- **`Esc`:** Schließt das Fenster (die Überwachung läuft unsichtbar im Hintergrund weiter).

## Eigenes Tastenkürzel einrichten (Optional)
Falls du **Clipboard** per Tastenkombination öffnen möchtest, kannst du in GNOME ganz einfach selbst ein Kürzel anlegen:
1. Öffne **Einstellungen** → **Tastatur** → **Tastenkombinationen anzeigen und anpassen**.
2. Scrolle ganz nach unten zu **Eigene Tastenkombinationen** und klicke auf **+**.
3. Trage folgende Werte ein:
   - **Name:** `Clipboard`
   - **Befehl:** `Clipboard`
   - **Tastenkombination:** Deine gewünschte Taste (z. B. `Super + V` oder `Super + .`)

## Highlights
- **Sofort startklar:** Kein automatischer Eingriff in bestehende GNOME-Tastenkombinationen oder Hintergrunddienste.
- **Live-Vorschau:** Automatische Thumbnails für Bilder & Videos (`ffmpeg`), Link-Karten mit Browser-Button und Textvorschau.
- **Filter & Suche:** Schnellfilter (*Alle*, *Text*, *Bilder*, *Videos*, *Links*, *Gepinnt*) und Echtzeit-Suchleiste.

## Installation (Fedora / RPM – Empfohlen)
Lade die fertige Datei `clipboard-1.0.0-1.x86_64.rpm` herunter und installiere sie per Doppelklick oder im Terminal:

```bash
sudo dnf install ./clipboard-1.0.0-1.x86_64.rpm
```

*(Alle benötigten Abhängigkeiten wie `python3-gobject`, `gtk4`, `libadwaita` und `wl-clipboard` sowie das App-Icon werden automatisch installiert.)*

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
