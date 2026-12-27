#!/usr/bin/env bash
set -e

WORKDIR="$(mktemp -d)"
mkdir -p "$WORKDIR"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}

mkdir -p "$WORKDIR/SOURCES/clipboard-1.0.0"
cp ./clipboard ./icon.png "$WORKDIR/SOURCES/clipboard-1.0.0/"
chmod 0755 "$WORKDIR/SOURCES/clipboard-1.0.0/clipboard"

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
Requires:       gtk4
Requires:       libadwaita
Requires:       wl-clipboard

%description
Ein moderner Zwischenablage-Verlauf für GNOME (Wayland & X11) mit Live-Vorschau, Filtern und dauerhafter Speicherung.

%prep
%setup -q

%install
install -D -m 0755 clipboard %{buildroot}%{_bindir}/clipboard
ln -s clipboard %{buildroot}%{_bindir}/Clipboard
install -D -m 0644 io.github.mohammad049.Clipboard.desktop %{buildroot}%{_datadir}/applications/io.github.mohammad049.Clipboard.desktop
install -D -m 0644 icon.png %{buildroot}%{_datadir}/icons/hicolor/512x512/apps/io.github.mohammad049.Clipboard.png
install -D -m 0644 icon.png %{buildroot}%{_datadir}/icons/hicolor/256x256/apps/io.github.mohammad049.Clipboard.png
install -D -m 0644 icon.png %{buildroot}%{_datadir}/icons/hicolor/128x128/apps/io.github.mohammad049.Clipboard.png

%post
gtk-update-icon-cache -f -t /usr/share/icons/hicolor 2>/dev/null || true
update-desktop-database /usr/share/applications 2>/dev/null || true

%files
%attr(0755, root, root) %{_bindir}/clipboard
%{_bindir}/Clipboard
%{_datadir}/applications/io.github.mohammad049.Clipboard.desktop
%{_datadir}/icons/hicolor/512x512/apps/io.github.mohammad049.Clipboard.png
%{_datadir}/icons/hicolor/256x256/apps/io.github.mohammad049.Clipboard.png
%{_datadir}/icons/hicolor/128x128/apps/io.github.mohammad049.Clipboard.png

%changelog
* Sun Dec 27 2026 Mohammad <mohammad@localhost> - 1.0.0-1
- Resize app icon for GNOME and install 512x512/256x256/128x128 icons
SPEC_END

rpmbuild --define "_topdir $WORKDIR" -bb "$WORKDIR/SPECS/clipboard.spec"
rm -f ./clipboard-*.rpm
cp "$WORKDIR/RPMS/x86_64/clipboard-1.0.0-1.x86_64.rpm" .
rm -rf "$WORKDIR"
echo "Fertig: $(ls -lh clipboard-1.0.0-1.x86_64.rpm)"
