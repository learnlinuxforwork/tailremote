#!/usr/bin/env bash
# Install a built TailRemote Linux host into a staging root (DESTDIR) using the
# same file layout as the Arch package. Shared by the .deb and .rpm builders.
#
# Usage: linux/packaging/stage-install.sh <cmake-build-dir> <destdir>
set -euo pipefail

BUILD_DIR="${1:?usage: stage-install.sh <cmake-build-dir> <destdir>}"
DEST="${2:?usage: stage-install.sh <cmake-build-dir> <destdir>}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

install -Dm755 "$BUILD_DIR/tailremote" "$DEST/usr/bin/tailremote"
# Removing .note.* sections makes strip drop the GNU_RELRO segment; keep them.
strip --strip-all -R .comment "$DEST/usr/bin/tailremote"

install -Dm644 "$ROOT/linux/packaging/tailremote-host.service" "$DEST/usr/lib/systemd/user/tailremote-host.service"
install -Dm755 "$ROOT/linux/packaging/waybar-tailremote.sh" "$DEST/usr/share/tailremote/waybar-tailremote.sh"
install -Dm644 "$ROOT/linux/packaging/tailremote.desktop" "$DEST/usr/share/applications/tailremote.desktop"

install -dm755 "$DEST/usr/share/tailremote/web"
cp -a "$ROOT/web/." "$DEST/usr/share/tailremote/web/"
python3 "$ROOT/scripts/minify-web.py" "$DEST/usr/share/tailremote/web"

install -dm755 "$DEST/usr/share/icons/hicolor/scalable/apps" "$DEST/usr/share/icons/hicolor/180x180/apps"
ln -sf ../../../../tailremote/web/icon.svg "$DEST/usr/share/icons/hicolor/scalable/apps/tailremote.svg"
ln -sf ../../../../tailremote/web/icon-180.png "$DEST/usr/share/icons/hicolor/180x180/apps/tailremote.png"

install -Dm644 "$ROOT/linux/packaging/tailremote.1" "$DEST/usr/share/man/man1/tailremote.1"

install -Dm644 "$ROOT/LICENSE" "$DEST/usr/share/licenses/tailremote/LICENSE"
