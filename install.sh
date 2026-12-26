#!/usr/bin/env bash
set -e

BIN_DIR="$HOME/.local/bin"
ICON_DIR="$HOME/.local/share/icons/hicolor/128x128/apps"
DESKTOP_DIR="$HOME/.local/share/applications"

mkdir -p "$BIN_DIR" "$ICON_DIR" "$DESKTOP_DIR"

cp "./clipboard" "$BIN_DIR/clipboard"
chmod +x "$BIN_DIR/clipboard"
ln -sf "$BIN_DIR/clipboard" "$BIN_DIR/Clipboard"
cp "./icon.png" "$ICON_DIR/org.local.ClipboardApp.png"

if [ "$XDG_SESSION_TYPE" = "wayland" ] && ! command -v wl-paste >/dev/null 2>&1; then
    if command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y wl-clipboard
    elif command -v apt >/dev/null 2>&1; then
        sudo apt update && sudo apt install -y wl-clipboard
    fi
fi

cat << EOD > "$DESKTOP_DIR/org.local.ClipboardApp.desktop"
[Desktop Entry]
Type=Application
Name=Clipboard
Comment=GTK4 / Libadwaita Clipboard
Exec=$BIN_DIR/clipboard
Icon=org.local.ClipboardApp
Terminal=false
Categories=Utility;
StartupWMClass=io.github.mohammad049.Clipboard
EOD

gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true
update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true

echo "Fertig! Starte Clipboard über das App-Menü oder mit dem Befehl 'Clipboard'."

