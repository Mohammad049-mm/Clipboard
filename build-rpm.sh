#!/usr/bin/env bash
set -e

WORKDIR="$(mktemp -d)"
mkdir -p "$WORKDIR"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}

mkdir -p "$WORKDIR/SOURCES/clipboard-1.0.0"
cp ./clipboard ./icon.svg "$WORKDIR/SOURCES/clipboard-1.0.0/"
chmod 0755 "$WORKDIR/SOURCES/clipboard-1.0.0/clipboard"

cat > "$WORKDIR/SOURCES/clipboard-1.0.0/Clipboard.desktop" << 'DESKTOP_END'
[Desktop Entry]
Type=Application
Name=Clipboard
Comment=GTK4 / Libadwaita Clipboard
Exec=/usr/bin/clipboard
Icon=Clipboard
Terminal=false
Categories=Utility;
StartupWMClass=Clipboard
DESKTOP_END

tar -czf "$WORKDIR/SOURCES/clipboard-1.0.0.tar.gz" -C "$WORKDIR/SOURCES" clipboard-1.0.0

cat > "$WORKDIR/SPECS/clipboard.spec" << 'SPEC_END'
%global debug_package %{nil}

Name:           clipboard
Version:        1.0.0
Release:        1
Summary:        Modern GTK4 / Libadwaita Clipboard
License:        MIT
BuildArch:      noarch
Source0:        %{name}-%{version}.tar.gz

Requires:       python3
Requires:       python3-gobject
Requires:       gtk4
Requires:       libadwaita
Requires:       xclip
Requires:       wl-clipboard

%description
Ein moderner Zwischenablage-Verlauf für GNOME (Wayland & X11) mit Live-Vorschau, Filtern und dauerhafter Speicherung.

%prep
%setup -q

%install
install -D -m 0755 clipboard %{buildroot}%{_bindir}/clipboard
ln -s clipboard %{buildroot}%{_bindir}/Clipboard

install -D -m 0644 Clipboard.desktop %{buildroot}%{_datadir}/applications/Clipboard.desktop
install -D -m 0644 Clipboard.desktop %{buildroot}/etc/xdg/autostart/Clipboard.desktop
sed -i 's|^Exec=.*|Exec=/usr/bin/clipboard --background|' %{buildroot}/etc/xdg/autostart/Clipboard.desktop

install -D -m 0644 icon.svg %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/Clipboard.svg
ln -sf Clipboard.svg %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/clipboard.svg

%post
gtk-update-icon-cache -f -t /usr/share/icons/hicolor 2>/dev/null || true
update-desktop-database /usr/share/applications 2>/dev/null || true

%files
%attr(0755, root, root) %{_bindir}/clipboard
%{_bindir}/Clipboard
%{_datadir}/applications/Clipboard.desktop
/etc/xdg/autostart/Clipboard.desktop
%{_datadir}/icons/hicolor/scalable/apps/Clipboard.svg
%{_datadir}/icons/hicolor/scalable/apps/clipboard.svg

%changelog
* Sun Dec 27 2026 <localhost> - 1.0.0-1
- Switch app icon to scalable SVG for GNOME
SPEC_END

rpmbuild --define "_topdir $WORKDIR" -bb "$WORKDIR/SPECS/clipboard.spec"
rm -f ./clipboard-*.rpm
cp "$WORKDIR/RPMS/noarch/clipboard-1.0.0-1.noarch.rpm" .
rm -rf "$WORKDIR"
echo "Fertig: $(ls -lh clipboard-1.0.0-1.noarch.rpm)"

