#!/bin/bash
# DeepCool Digital for Linux - installer
# Downloads the latest .deb release and installs it with apt.
set -euo pipefail

REPO="philling-dev/deepcool-digital-linux"

if ! command -v apt-get >/dev/null 2>&1; then
    echo "This installer supports Debian/Ubuntu based systems (apt)." >&2
    exit 1
fi
if [ "$(uname -m)" != "x86_64" ]; then
    echo "Only x86_64 is supported." >&2
    exit 1
fi

echo "==> Looking for the latest release"
URL=$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" \
    | grep -o '"browser_download_url": *"[^"]*\.deb"' | head -1 | cut -d'"' -f4)
if [ -z "$URL" ]; then
    echo "Could not find a .deb in the latest release." >&2
    exit 1
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
DEB="$TMP/$(basename "$URL")"

echo "==> Downloading $(basename "$URL")"
curl -fsSL "$URL" -o "$DEB"
chmod 0644 "$DEB"

echo "==> Installing (sudo password may be requested)"
sudo apt-get install -y "$DEB"

echo
echo "Done! The cooler display is running."
echo "Open \"DeepCool Digital\" from the app menu to show the tray icon."
