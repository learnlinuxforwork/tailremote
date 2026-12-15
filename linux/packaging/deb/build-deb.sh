#!/usr/bin/env bash
# Build, test and package the TailRemote Linux host as a .deb for
# Ubuntu 26.04 LTS and later LTS releases.
#
# Usage: linux/packaging/deb/build-deb.sh [output-dir]   (default: dist/)
# Env:   TAILREMOTE_VERSION  override the version (default: CHANGELOG.md)
#        SKIP_TESTS=1        skip ctest
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
OUT="$(mkdir -p "${1:-$ROOT/dist}" && cd "${1:-$ROOT/dist}" && pwd)"
VERSION="$("$ROOT/linux/packaging/package-version.sh")"
DEB_VERSION="${VERSION//-/\~}-1"
ARCH="$(dpkg --print-architecture)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

"$ROOT/linux/packaging/install-deps.sh" --check

GEN=Ninja
command -v ninja >/dev/null 2>&1 || GEN="Unix Makefiles"
# Distro hardening flags (stack protector, _FORTIFY_SOURCE, PIE, RELRO/BIND_NOW).
# CMake ignores CPPFLAGS, so fold them into CFLAGS.
if command -v dpkg-buildflags >/dev/null 2>&1; then
    eval "$(DEB_BUILD_MAINT_OPTIONS=hardening=+all dpkg-buildflags --export=sh)"
    export CFLAGS="${CFLAGS:-} ${CPPFLAGS:-}"
fi
LDFLAGS="${LDFLAGS:-} -Wl,-z,relro -Wl,-z,now" \
    cmake -S "$ROOT/linux" -B "$WORK/build" -G "$GEN" -DCMAKE_BUILD_TYPE=Release -DTAILREMOTE_VERSION="$VERSION"
cmake --build "$WORK/build" --parallel
[ "${SKIP_TESTS:-0}" = 1 ] || ctest --test-dir "$WORK/build" --output-on-failure

PKG="$WORK/pkg"
"$ROOT/linux/packaging/stage-install.sh" "$WORK/build" "$PKG"
install -Dm644 "$ROOT/LICENSE" "$PKG/usr/share/doc/tailremote/copyright"
gzip -9n "$PKG/usr/share/man/man1/tailremote.1"
cat > "$WORK/changelog.Debian" <<EOF
tailremote ($DEB_VERSION) unstable; urgency=medium

  * Package TailRemote $VERSION for Ubuntu (.deb).
    See CHANGELOG.md in the source repository for release notes.

 -- SheasTech <shea@sheastech.io>  $(date -R)
EOF
gzip -9nc "$WORK/changelog.Debian" > "$PKG/usr/share/doc/tailremote/changelog.Debian.gz"
# Not uploaded to the Debian archive, so there is no ITP bug to close.
install -Dm644 /dev/stdin "$PKG/usr/share/lintian/overrides/tailremote" <<'EOF'
tailremote: initial-upload-closes-no-bugs
EOF

# Runtime Depends from the binary's linked libraries.
mkdir -p "$WORK/shlibs/debian"
cat > "$WORK/shlibs/debian/control" <<EOF
Source: tailremote

Package: tailremote
Architecture: any
EOF
SHLIBS="$(cd "$WORK/shlibs" && dpkg-shlibdeps -O "$PKG/usr/bin/tailremote" 2>/dev/null | sed -n 's/^shlibs:Depends=//p')"
[ -n "$SHLIBS" ] || { echo "build-deb: dpkg-shlibdeps produced no dependencies" >&2; exit 1; }

install -dm755 "$PKG/DEBIAN"
SIZE="$(du -sk --exclude=DEBIAN "$PKG" | cut -f1)"
cat > "$PKG/DEBIAN/control" <<EOF
Package: tailremote
Version: $DEB_VERSION
Section: net
Priority: optional
Architecture: $ARCH
Maintainer: SheasTech <shea@sheastech.io>
Installed-Size: $SIZE
Depends: $SHLIBS
Recommends: wl-clipboard, curl
Suggests: tailscale, hyprland, libnotify-bin, waybar, ufw
Homepage: https://github.com/learnlinuxforwork/tailremote
Description: Pure-C11 remote desktop host for Wayland over Tailscale and LAN
 TailRemote streams a Hyprland or Sway Wayland desktop to any browser with
 hardware HEVC/H.264 over peer-to-peer WebRTC, via Tailscale or LAN/VPN.
EOF
cat > "$PKG/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = configure ]; then
    if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q '^Status: active' \
        && ! ufw status 2>/dev/null | grep -Eq '^Anywhere[[:space:]]+on[[:space:]]+tailscale0[[:space:]]+ALLOW'; then
        ufw allow in on tailscale0 comment 'TailRemote' >/dev/null 2>&1 || true
    fi
    echo "==> Enable the user service with: systemctl --user enable --now tailremote-host.service"
fi
exit 0
EOF
chmod 755 "$PKG/DEBIAN/postinst"

DEB="$OUT/tailremote_${DEB_VERSION}_${ARCH}.deb"
dpkg-deb --root-owner-group --build "$PKG" "$DEB" >/dev/null
echo "build-deb: wrote $DEB"
