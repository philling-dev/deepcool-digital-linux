#!/bin/bash
# Builds the deepcool-digital .deb package.
#
# The driver binary is the official release of Nortank12/deepcool-digital-linux
# (GPL-3.0), downloaded at a pinned version and verified by SHA-256.
#
# Usage: packaging/build-deb.sh [output-dir]
set -euo pipefail

VERSION="2.0.0"
UPSTREAM_TAG="v0.11.0-alpha"
UPSTREAM_SHA256="9365c604831738a5a30128084b7821e01cea16c96ca2f5cbed51b9c0336dabce"
UPSTREAM_URL="https://github.com/Nortank12/deepcool-digital-linux/releases/download/${UPSTREAM_TAG}/deepcool-digital-linux"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FILES="$ROOT/packaging/files"
OUT_DIR="${1:-$ROOT/dist}"
PKG_NAME="deepcool-digital"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
P="$WORK/pkg"

echo "==> Downloading driver ${UPSTREAM_TAG}"
curl -fsSL "$UPSTREAM_URL" -o "$WORK/deepcool-digital-linux"
echo "${UPSTREAM_SHA256}  $WORK/deepcool-digital-linux" | sha256sum -c --quiet -

echo "==> Assembling package tree"
install -Dm0755 "$WORK/deepcool-digital-linux"            "$P/usr/sbin/deepcool-digital-linux"
install -Dm0755 "$ROOT/gui/deepcool-digital-tray"          "$P/usr/bin/deepcool-digital-tray"
install -Dm0755 "$FILES/apply-config"                      "$P/usr/libexec/deepcool-digital/apply-config"
install -Dm0644 "$FILES/default-config"                    "$P/usr/share/deepcool-digital/default-config"
install -Dm0644 "$FILES/deepcool-digital.service"          "$P/usr/lib/systemd/system/deepcool-digital.service"
install -Dm0644 "$FILES/99-deepcool-digital.rules"         "$P/usr/lib/udev/rules.d/99-deepcool-digital.rules"
install -Dm0644 "$FILES/io.github.philling-dev.deepcool-digital.policy" \
                "$P/usr/share/polkit-1/actions/io.github.philling-dev.deepcool-digital.policy"
install -Dm0644 "$FILES/deepcool-digital-tray.desktop"     "$P/usr/share/applications/deepcool-digital-tray.desktop"
install -Dm0644 "$FILES/deepcool-digital-tray.desktop"     "$P/etc/xdg/autostart/deepcool-digital-tray.desktop"
install -Dm0644 "$FILES/deepcool-digital.svg"              "$P/usr/share/icons/hicolor/scalable/apps/deepcool-digital.svg"
install -Dm0644 "$FILES/deepcool-digital-symbolic.svg"     "$P/usr/share/icons/hicolor/symbolic/apps/deepcool-digital-symbolic.svg"

DOC="$P/usr/share/doc/$PKG_NAME"
install -d "$DOC"
cat > "$DOC/copyright" <<EOF
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: deepcool-digital-linux
Source: https://github.com/philling-dev/deepcool-digital-linux

Files: usr/sbin/deepcool-digital-linux
Copyright: Nortank12 and contributors
License: GPL-3.0
Comment: Unmodified binary of release ${UPSTREAM_TAG}.
 Corresponding source: https://github.com/Nortank12/deepcool-digital-linux/tree/${UPSTREAM_TAG}

Files: *
Copyright: philling-dev
License: GPL-3.0

License: GPL-3.0
 On Debian systems, the full text of the GNU General Public License
 version 3 can be found in /usr/share/common-licenses/GPL-3.
EOF

chmod 0644 "$DOC/copyright"
install -d "$P/DEBIAN"
cat > "$P/DEBIAN/control" <<EOF
Package: $PKG_NAME
Version: $VERSION
Section: utils
Priority: optional
Architecture: amd64
Depends: systemd, udev, libc6, pkexec | policykit-1, python3, python3-gi, gir1.2-gtk-3.0, gir1.2-ayatanaappindicator3-0.1
Recommends: gnome-shell-extension-appindicator
Provides: deepcool-ak500s-digital
Replaces: deepcool-ak500s-digital
Conflicts: deepcool-ak500s-digital
Installed-Size: $(du -sk "$P" | cut -f1)
Maintainer: philling-dev <21064020+philling-dev@users.noreply.github.com>
Homepage: https://github.com/philling-dev/deepcool-digital-linux
Description: Display driver and tray app for DeepCool Digital coolers
 Shows CPU temperature, usage and other data on the built-in display of
 DeepCool Digital coolers and AIOs (AK, AG, LS, LD, LP, LQ, CH series),
 like the DeepCool Digital software on Windows.
 .
 Includes a systemd service that starts on boot and a system tray icon to
 change the display mode, temperature unit, alarm and refresh interval.
 The driver is deepcool-digital-linux by Nortank12.
EOF

cat > "$P/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = "configure" ]; then
    if [ ! -e /etc/default/deepcool-digital ]; then
        cp /usr/share/deepcool-digital/default-config /etc/default/deepcool-digital
    fi
    udevadm control --reload-rules || true
    udevadm trigger --subsystem-match=hidraw || true
    gtk-update-icon-cache -q /usr/share/icons/hicolor 2>/dev/null || true
    systemctl daemon-reload || true
    systemctl enable deepcool-digital.service || true
    systemctl restart deepcool-digital.service || true
    echo "DeepCool Digital installed. The display service is running."
    echo "Open \"DeepCool Digital\" from the app menu to show the tray icon"
    echo "(it starts automatically on the next login)."
fi
exit 0
EOF
cat > "$P/DEBIAN/prerm" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = "remove" ] || [ "$1" = "purge" ]; then
    systemctl stop deepcool-digital.service 2>/dev/null || true
    systemctl disable deepcool-digital.service 2>/dev/null || true
fi
exit 0
EOF
cat > "$P/DEBIAN/postrm" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = "purge" ]; then
    rm -f /etc/default/deepcool-digital
fi
if [ "$1" = "remove" ] || [ "$1" = "purge" ]; then
    systemctl daemon-reload 2>/dev/null || true
    udevadm control --reload-rules 2>/dev/null || true
fi
exit 0
EOF
chmod 0755 "$P/DEBIAN/postinst" "$P/DEBIAN/prerm" "$P/DEBIAN/postrm"
find "$P" -type d -exec chmod 0755 {} +

mkdir -p "$OUT_DIR"
DEB="$OUT_DIR/${PKG_NAME}_${VERSION}_amd64.deb"
dpkg-deb --root-owner-group --build "$P" "$DEB" >/dev/null
echo "==> Built $DEB"
