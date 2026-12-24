#!/usr/bin/env bash
set -e

WORKDIR="$(mktemp -d)"
mkdir -p "$WORKDIR"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}

mkdir -p "$WORKDIR/SOURCES/clipboard-1.0.0"
cp ./clipboard ./icon.png "$WORKDIR/SOURCES/clipboard-1.0.0/"
chmod 0755 "$WORKDIR/SOURCES/clipboard-1.0.0/clipboard"

# Separates Global-Hotkey-Skript (Super + .) für alle PCs erzeugen
cat << 'HOTKEY_END' > "$WORKDIR/SOURCES/clipboard-1.0.0/clipboard-hotkey"
#!/usr/bin/env python3
import glob
import os
import select
import signal
import subprocess
import time
import evdev
from evdev import ecodes

SUPER_KEYS = {ecodes.KEY_LEFTMETA, ecodes.KEY_RIGHTMETA}
DOT_KEYS = {ecodes.KEY_DOT, ecodes.KEY_KPDOT}

def get_gui_env():
    uid = os.getuid()
    runtime_dir = f"/run/user/{uid}"
    env = os.environ.copy()
    env["XDG_RUNTIME_DIR"] = runtime_dir
    env["DBUS_SESSION_BUS_ADDRESS"] = f"unix:path={runtime_dir}/bus"
    env["XDG_SESSION_TYPE"] = "wayland"
    env["XDG_CURRENT_DESKTOP"] = "GNOME"
    for _ in range(20):
        sockets = sorted([s for s in glob.glob(f"{runtime_dir}/wayland-[0-9]*") if not s.endswith(".lock")])
        if sockets and os.path.exists(f"{runtime_dir}/bus"):
            env["WAYLAND_DISPLAY"] = os.path.basename(sockets[-1])
            return env
        time.sleep(0.5)
    return env

def launch_clipboard(background=False):
    env = get_gui_env()
    cmd = ["/usr/bin/clipboard", "--background"] if background else ["/usr/bin/clipboard"]
    subprocess.Popen(cmd, env=env, start_new_session=True)

def main():
    signal.signal(signal.SIGCHLD, signal.SIG_IGN)
    launch_clipboard(background=True)
    super_pressed = set()
    last_trigger = 0.0
    while True:
        devices = []
        for path in evdev.list_devices():
            try:
                dev = evdev.InputDevice(path)
                if ecodes.KEY_DOT in dev.capabilities().get(ecodes.EV_KEY, []):
                    devices.append(dev)
            except Exception:
                pass
        if not devices:
            time.sleep(2)
            continue
        r, _, _ = select.select(devices, [], [], 2.0)
        for dev in r:
            try:
                for event in dev.read():
                    if event.type != ecodes.EV_KEY:
                        continue
                    if event.code in SUPER_KEYS:
                        if event.value in (1, 2):
                            super_pressed.add(event.code)
                        elif event.value == 0:
                            super_pressed.discard(event.code)
                    elif event.code in DOT_KEYS and event.value == 1 and super_pressed:
                        now = time.monotonic()
                        if now - last_trigger > 0.35:
                            last_trigger = now
                            launch_clipboard(background=False)
            except Exception:
                pass

if __name__ == "__main__":
    main()
HOTKEY_END
chmod 0755 "$WORKDIR/SOURCES/clipboard-1.0.0/clipboard-hotkey"

# Systemd User-Service für den Hotkey-Dienst
cat << 'SERVICE_END' > "$WORKDIR/SOURCES/clipboard-1.0.0/clipboard-hotkey.service"
[Unit]
Description=Clipboard Global Hotkey & Background Service (Super + .)
After=graphical-session.target

[Service]
ExecStart=/usr/bin/clipboard-hotkey
Restart=always
RestartSec=2

[Install]
WantedBy=graphical-session.target
SERVICE_END

# Desktop-Datei
printf '[Desktop Entry]\nType=Application\nName=Clipboard\nComment=GTK4 / Libadwaita Clipboard\nExec=/usr/bin/clipboard\nIcon=io.github.mohammad049.Clipboard\nTerminal=false\nCategories=Utility;\nStartupWMClass=io.github.mohammad049.Clipboard\n' > "$WORKDIR/SOURCES/clipboard-1.0.0/io.github.mohammad049.Clipboard.desktop"

tar -czf "$WORKDIR/SOURCES/clipboard-1.0.0.tar.gz" -C "$WORKDIR/SOURCES" clipboard-1.0.0

cat > "$WORKDIR/SPECS/clipboard.spec" << 'SPEC_END'
%global debug_package %{nil}

Name:           clipboard
Version:        1.0.0
Release:        1
Summary:        Modern GTK4 / Libadwaita Clipboard
License:        MIT
Source0:        %{name}-%{version}.tar.gz

Requires:       python3
Requires:       python3-gobject
Requires:       python3-evdev
Requires:       gtk4
Requires:       libadwaita
Requires:       wl-clipboard

%description
Ein moderner Zwischenablage-Verlauf für GNOME (Wayland & X11) mit Live-Vorschau, Filtern, eigenem Global-Hotkey-Dienst (Super + .) und dauerhafter Speicherung.

%prep
%setup -q

%install
mkdir -p %{buildroot}%{_bindir}
mkdir -p %{buildroot}%{_datadir}/applications
mkdir -p %{buildroot}%{_datadir}/icons/hicolor/128x128/apps
mkdir -p %{buildroot}%{_userunitdir}

install -m 0755 clipboard %{buildroot}%{_bindir}/clipboard
install -m 0755 clipboard-hotkey %{buildroot}%{_bindir}/clipboard-hotkey
install -m 0644 io.github.mohammad049.Clipboard.desktop %{buildroot}%{_datadir}/applications/io.github.mohammad049.Clipboard.desktop
install -m 0644 icon.png %{buildroot}%{_datadir}/icons/hicolor/128x128/apps/io.github.mohammad049.Clipboard.png
install -m 0644 clipboard-hotkey.service %{buildroot}%{_userunitdir}/clipboard-hotkey.service

%post
gtk-update-icon-cache -f -t /usr/share/icons/hicolor 2>/dev/null || true
update-desktop-database /usr/share/applications 2>/dev/null || true

TARGET_USER="${SUDO_USER:-$(logname 2>/dev/null || true)}"
if [ -n "$TARGET_USER" ] && [ "$TARGET_USER" != "root" ]; then
    usermod -aG input "$TARGET_USER" 2>/dev/null || true
    TARGET_UID=$(id -u "$TARGET_USER" 2>/dev/null || true)
    if [ -n "$TARGET_UID" ] && [ -S "/run/user/$TARGET_UID/bus" ]; then
        sudo -u "$TARGET_USER" XDG_RUNTIME_DIR="/run/user/$TARGET_UID" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$TARGET_UID/bus" \
            systemctl --user daemon-reload 2>/dev/null || true
        sudo -u "$TARGET_USER" XDG_RUNTIME_DIR="/run/user/$TARGET_UID" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$TARGET_UID/bus" \
            systemctl --user enable --now clipboard-hotkey.service 2>/dev/null || true
    fi
fi

%files
%attr(0755, root, root) %{_bindir}/clipboard
%attr(0755, root, root) %{_bindir}/clipboard-hotkey
%{_datadir}/applications/io.github.mohammad049.Clipboard.desktop
%{_datadir}/icons/hicolor/128x128/apps/io.github.mohammad049.Clipboard.png
%{_userunitdir}/clipboard-hotkey.service

%changelog
* Thu Dec 24 2026 Mohammad <mohammad@localhost> - 1.0.0-1
- Release with dedicated evdev hotkey service (Super + .) without modifying GNOME custom shortcuts
SPEC_END

rpmbuild --define "_topdir $WORKDIR" -bb "$WORKDIR/SPECS/clipboard.spec"
rm -f ./clipboard-*.rpm
cp "$WORKDIR/RPMS/x86_64/clipboard-1.0.0-1.x86_64.rpm" .
rm -rf "$WORKDIR"
echo "Fertig: $(ls -lh clipboard-1.0.0-1.x86_64.rpm)"
