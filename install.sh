#!/usr/bin/env bash
set -e

BIN_DIR="$HOME/.local/bin"
ICON_DIR="$HOME/.local/share/icons/hicolor/128x128/apps"
DESKTOP_DIR="$HOME/.local/share/applications"

mkdir -p "$BIN_DIR" "$ICON_DIR" "$DESKTOP_DIR"

cp "./clipboard" "$BIN_DIR/clipboard"
chmod +x "$BIN_DIR/clipboard"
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
StartupWMClass=org.local.ClipboardApp
EOD

gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true
update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true

if command -v gsettings >/dev/null 2>&1; then
    # GNOME Emoji-Shortcut deaktivieren, damit Super + . nicht blockiert wird
    gsettings set org.freedesktop.ibus.panel.emoji hotkey "[]" 2>/dev/null || true

    # Nächsten freien custom-keybinding Slot suchen (oder vorhandenen Clipboard-Slot wiederverwenden)
    EXISTING=$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings 2>/dev/null || echo "@as []")
    TARGET_PATH=""

    for i in $(seq 0 20); do
        CANDIDATE="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom${i}/"
        if [[ "$EXISTING" == *"$CANDIDATE"* ]]; then
            NAME=$(gsettings get "org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${CANDIDATE}" name 2>/dev/null || echo "")
            if [[ "$NAME" == "'Clipboard'" ]]; then
                TARGET_PATH="$CANDIDATE"
                break
            fi
        else
            TARGET_PATH="$CANDIDATE"
            if [[ "$EXISTING" == "@as []" ]] || [[ "$EXISTING" == "[]" ]]; then
                NEW_LIST="['$TARGET_PATH']"
            else
                NEW_LIST="${EXISTING%]}, '$TARGET_PATH']"
            fi
            gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "$NEW_LIST" 2>/dev/null || true
            break
        fi
    done

    if [ -n "$TARGET_PATH" ]; then
        gsettings set "org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${TARGET_PATH}" name 'Clipboard' 2>/dev/null || true
        gsettings set "org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${TARGET_PATH}" command "$BIN_DIR/clipboard" 2>/dev/null || true
        gsettings set "org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${TARGET_PATH}" binding '<Super>period' 2>/dev/null || true
    fi
fi

echo "Fertig! Starte Clipboard über das App-Menü oder mit Super + ."

