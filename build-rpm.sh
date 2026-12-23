#!/usr/bin/env bash
set -e

WORKDIR="$(mktemp -d)"
mkdir -p "$WORKDIR"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}

mkdir -p "$WORKDIR/SOURCES/clipboard-1.0.0"
cp ./clipboard ./icon.png "$WORKDIR/SOURCES/clipboard-1.0.0/"
chmod 0755 "$WORKDIR/SOURCES/clipboard-1.0.0/clipboard"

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
Requires:       gtk4
Requires:       libadwaita
Requires:       wl-clipboard

%description
Ein moderner Zwischenablage-Verlauf für GNOME (Wayland & X11) mit Live-Vorschau, Filtern und dauerhafter Speicherung.

%prep
%setup -q

%install
mkdir -p %{buildroot}%{_bindir}
mkdir -p %{buildroot}%{_datadir}/applications
mkdir -p %{buildroot}%{_datadir}/icons/hicolor/128x128/apps
mkdir -p %{buildroot}%{_sysconfdir}/xdg/autostart

install -m 0755 clipboard %{buildroot}%{_bindir}/clipboard
install -m 0644 io.github.mohammad049.Clipboard.desktop %{buildroot}%{_datadir}/applications/io.github.mohammad049.Clipboard.desktop
ln -s io.github.mohammad049.Clipboard.desktop %{buildroot}%{_datadir}/applications/clipboard.desktop
sed 's|Exec=/usr/bin/clipboard|Exec=/usr/bin/clipboard --background|' io.github.mohammad049.Clipboard.desktop > %{buildroot}%{_sysconfdir}/xdg/autostart/io.github.mohammad049.Clipboard.desktop
chmod 0644 %{buildroot}%{_sysconfdir}/xdg/autostart/io.github.mohammad049.Clipboard.desktop
install -m 0644 icon.png %{buildroot}%{_datadir}/icons/hicolor/128x128/apps/io.github.mohammad049.Clipboard.png

%post
gtk-update-icon-cache -f -t /usr/share/icons/hicolor 2>/dev/null || true
update-desktop-database /usr/share/applications 2>/dev/null || true

TARGET_USER="${SUDO_USER:-$(logname 2>/dev/null || true)}"
if [ -n "$TARGET_USER" ] && [ "$TARGET_USER" != "root" ]; then
    TARGET_UID=$(id -u "$TARGET_USER" 2>/dev/null || true)
    if [ -n "$TARGET_UID" ] && [ -S "/run/user/$TARGET_UID/bus" ]; then
        sudo -u "$TARGET_USER" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$TARGET_UID/bus" \
            gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings \
            "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/']" 2>/dev/null || true
        sudo -u "$TARGET_USER" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$TARGET_UID/bus" \
            gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ \
            name 'Clipboard' 2>/dev/null || true
        sudo -u "$TARGET_USER" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$TARGET_UID/bus" \
            gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ \
            command '/usr/bin/clipboard' 2>/dev/null || true
        sudo -u "$TARGET_USER" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$TARGET_UID/bus" \
            gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ \
            binding '<Super>period' 2>/dev/null || true
    fi
fi

%files
%attr(0755, root, root) %{_bindir}/clipboard
%{_datadir}/applications/io.github.mohammad049.Clipboard.desktop
%{_datadir}/applications/clipboard.desktop
%{_sysconfdir}/xdg/autostart/io.github.mohammad049.Clipboard.desktop
%{_datadir}/icons/hicolor/128x128/apps/io.github.mohammad049.Clipboard.png

%changelog
* Wed Dec 23 2026 Mohammad <mohammad@localhost> - 1.0.0-1
- Release with executable permissions, icon cache update and background autostart
SPEC_END

rpmbuild --define "_topdir $WORKDIR" -bb "$WORKDIR/SPECS/clipboard.spec"
rm -f ./clipboard-*.rpm
cp "$WORKDIR/RPMS/x86_64/clipboard-1.0.0-1.x86_64.rpm" .
rm -rf "$WORKDIR"
echo "Fertig: $(ls -lh clipboard-1.0.0-1.x86_64.rpm)"
