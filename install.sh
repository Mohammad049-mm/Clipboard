#!/usr/bin/env bash
set -e

APP_ID="io.github.mohammad049.Clipboard"
BIN_DIR="$HOME/.local/bin"
ICON_BASE="$HOME/.local/share/icons/hicolor"
DESKTOP_DIR="$HOME/.local/share/applications"

mkdir -p "$BIN_DIR" "$DESKTOP_DIR" \
    "$ICON_BASE/512x512/apps" \
    "$ICON_BASE/256x256/apps" \
    "$ICON_BASE/128x128/apps"

# Alte Namen aufräumen
rm -f "$DESKTOP_DIR/org.local.ClipboardApp.desktop" \
      "$ICON_BASE/128x128/apps/org.local.ClipboardApp.png" \
      "$ICON_BASE/scalable/apps/org.local.ClipboardApp.svg"

cp "./clipboard" "$BIN_DIR/clipboard"
chmod +x "$BIN_DIR/clipboard"
ln -sf "$BIN_DIR/clipboard" "$BIN_DIR/Clipboard"

# Icon in voller Auflösung (512x512 + 256x256 + 128x128) installieren
cp "./icon.png" "$ICON_BASE/512x512/apps/$APP_ID.png"
cp "./icon.png" "$ICON_BASE/256x256/apps/$APP_ID.png"
cp "./icon.png" "$ICON_BASE/128x128/apps/$APP_ID.png"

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

gtk-update-icon-cache -f -t "$ICON_BASE" 2>/dev/null || true
update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true

echo "Fertig! Starte Clipboard über das App-Menü oder mit dem Befehl 'Clipboard'."
