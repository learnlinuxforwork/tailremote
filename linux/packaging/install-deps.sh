#!/usr/bin/env bash
# Install TailRemote Linux host build dependencies for the running distro.
#
# Supported by package format, not by release:
#   .deb  Debian, Ubuntu and derivatives (ID / ID_LIKE contains debian or ubuntu)
#   .rpm  RHEL, Rocky, AlmaLinux, CentOS Stream, Fedora and derivatives
#         (ID / ID_LIKE contains rhel, fedora or centos)
#   Arch Linux / Omarchy (pacman)
# Requirements checked after install: CMake >= 3.20 and OpenSSL >= 3.0.
#
# Usage: sudo ./linux/packaging/install-deps.sh [--check] [--with-packaging]
#   --check           only detect the distro family, install nothing
#   --with-packaging  also install the .deb / .rpm packaging tools
set -euo pipefail

CHECK_ONLY=0
WITH_PACKAGING=0
for arg in "$@"; do
    case "$arg" in
        --check) CHECK_ONLY=1 ;;
        --with-packaging) WITH_PACKAGING=1 ;;
        -h|--help) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "install-deps: unknown option: $arg" >&2; exit 2 ;;
    esac
done

die() { echo "install-deps: $*" >&2; exit 1; }

OS_RELEASE="${TAILREMOTE_OS_RELEASE:-/etc/os-release}"
[ -r "$OS_RELEASE" ] || die "cannot read $OS_RELEASE"
# shellcheck disable=SC1090
. "$OS_RELEASE"

ID="${ID:-unknown}"
VERSION_ID="${VERSION_ID:-}"
MAJOR="${VERSION_ID%%.*}"

FAMILY=""
for id in $ID ${ID_LIKE:-}; do
    case "$id" in
        debian|ubuntu) FAMILY=deb; break ;;
        rhel|fedora|centos) FAMILY=rpm; break ;;
        arch) FAMILY=arch; break ;;
    esac
done
[ -n "$FAMILY" ] || die "unsupported distribution '${PRETTY_NAME:-$ID}': TailRemote packages for .deb (Debian/Ubuntu family), .rpm (RHEL/Fedora family) and Arch Linux"

echo "install-deps: detected ${PRETTY_NAME:-$ID $VERSION_ID} ($FAMILY)"
[ "$CHECK_ONLY" -eq 1 ] && exit 0

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
    command -v sudo >/dev/null 2>&1 || die "run as root or install sudo"
    SUDO=sudo
fi

case "$FAMILY" in
deb)
    export DEBIAN_FRONTEND=noninteractive
    pkgs=(build-essential cmake ninja-build pkg-config libwayland-dev wayland-protocols
          libpipewire-0.3-dev libssl-dev python3 file)
    [ "$WITH_PACKAGING" -eq 1 ] && pkgs+=(dpkg-dev lintian)
    $SUDO apt-get update
    $SUDO apt-get install -y --no-install-recommends "${pkgs[@]}"
    ;;
rpm)
    # On EL rebuilds, ninja-build and wayland-protocols-devel live in CRB.
    # RHEL needs an active subscription for AppStream and CodeReady Builder.
    $SUDO dnf install -y dnf-plugins-core
    case "$ID" in
        fedora) ;;
        rhel)
            $SUDO dnf config-manager --set-enabled "codeready-builder-for-rhel-${MAJOR}-$(uname -m)-rpms" \
                || $SUDO subscription-manager repos --enable "codeready-builder-for-rhel-${MAJOR}-$(uname -m)-rpms" \
                || echo "install-deps: could not enable CodeReady Builder; is this system subscribed?" >&2 ;;
        *)
            $SUDO dnf config-manager --set-enabled crb 2>/dev/null \
                || $SUDO dnf config-manager --set-enabled powertools 2>/dev/null || true ;;
    esac
    pkgs=(gcc cmake ninja-build pkgconf-pkg-config wayland-devel wayland-protocols-devel
          pipewire-devel openssl-devel python3 file)
    [ "$WITH_PACKAGING" -eq 1 ] && pkgs+=(rpm-build systemd-rpm-macros)
    if ! $SUDO dnf install -y "${pkgs[@]}"; then
        [ "$ID" = rhel ] && die "missing RHEL packages: register the system (subscription-manager register) so AppStream and CodeReady Builder are available, or build the RPM on a matching RHEL rebuild such as Rocky Linux"
        die "dnf could not install the build dependencies"
    fi
    ;;
arch)
    pkgs=(cmake ninja gcc pkgconf wayland wayland-protocols libpipewire curl openssl python)
    $SUDO pacman -Syu --noconfirm --needed "${pkgs[@]}"
    ;;
esac

# Functional requirements instead of release numbers.
ver_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]; }
cmake_ver="$(cmake --version | sed -n 's/^cmake version \([0-9.]*\).*/\1/p')"
ssl_ver="$(pkg-config --modversion openssl 2>/dev/null || echo 0)"
ver_ge "$cmake_ver" 3.20 || die "CMake $cmake_ver is too old; 3.20 or newer is required"
ver_ge "$ssl_ver" 3.0 || die "OpenSSL $ssl_ver is too old; OpenSSL 3.0 or newer is required"

echo "install-deps: build dependencies installed (CMake $cmake_ver, OpenSSL $ssl_ver)"
