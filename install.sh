#!/usr/bin/env bash
set -e

APP_ID="Clipboard"
BIN_DIR="$HOME/.local/bin"
ICON_BASE="$HOME/.local/share/icons/hicolor"
DESKTOP_DIR="$HOME/.local/share/applications"
AUTOSTART_DIR="$HOME/.config/autostart"

mkdir -p "$BIN_DIR" "$DESKTOP_DIR" "$AUTOSTART_DIR" "$ICON_BASE/scalable/apps"

# Alte Namen und alte PNG-Icons aufräumen
rm -f "$DESKTOP_DIR/org.local.ClipboardApp.desktop" \
      "$DESKTOP_DIR/io.github.mohammad049.Clipboard.desktop" \
      "$ICON_BASE/128x128/apps/org.local.ClipboardApp.png" \
      "$ICON_BASE/scalable/apps/org.local.ClipboardApp.svg" \
      "$ICON_BASE/scalable/apps/io.github.mohammad049.Clipboard.svg" \
      "$ICON_BASE/512x512/apps/$APP_ID.png" \
      "$ICON_BASE/256x256/apps/$APP_ID.png" \
      "$ICON_BASE/128x128/apps/$APP_ID.png"

cp "./clipboard" "$BIN_DIR/clipboard"
chmod +x "$BIN_DIR/clipboard"
ln -sf "$BIN_DIR/clipboard" "$BIN_DIR/Clipboard"

# Skalierbares SVG-Icon installieren
cp "./icon.svg" "$ICON_BASE/scalable/apps/$APP_ID.svg"
ln -sf "$APP_ID.svg" "$ICON_BASE/scalable/apps/clipboard.svg"

if [ "$XDG_SESSION_TYPE" = "wayland" ] && ! command -v wl-paste >/dev/null 2>&1; then
    if command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y wl-clipboard
    elif command -v apt >/dev/null 2>&1; then
        sudo apt update && sudo apt install -y wl-clipboard
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --noconfirm wl-clipboard
    fi
fi

cat << EOD > "$DESKTOP_DIR/$APP_ID.desktop"
[Desktop Entry]
Type=Application
Name=Clipboard
Comment=GTK4 / Libadwaita Clipboard
Exec=$BIN_DIR/clipboard
Icon=$APP_ID
Terminal=false
Categories=Utility;
StartupWMClass=$APP_ID
EOD

# Optional: Autostart im Hintergrund einrichten
cp "$DESKTOP_DIR/$APP_ID.desktop" "$AUTOSTART_DIR/$APP_ID.desktop"
sed -i "s|^Exec=.*|Exec=$BIN_DIR/clipboard --background|" "$AUTOSTART_DIR/$APP_ID.desktop"

# Sicherstellen, dass gtk-update-icon-cache im lokalen Verzeichnis greift
[ ! -f "$ICON_BASE/index.theme" ] && cp /usr/share/icons/hicolor/index.theme "$ICON_BASE/" 2>/dev/null || true
gtk-update-icon-cache -f -t "$ICON_BASE" 2>/dev/null || true
update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true

echo "Fertig! Starte Clipboard über das App-Menü oder mit dem Befehl 'Clipboard'."

