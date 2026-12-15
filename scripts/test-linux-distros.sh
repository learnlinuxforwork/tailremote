#!/usr/bin/env bash
# Build, test, lint, package and install-test the TailRemote Linux host in
# Docker for the .deb and .rpm package families.
#
#   .deb  ubuntu   build on ubuntu:26.04,  install on a fresh ubuntu:26.04
#         debian   build on debian:13,     install on a fresh debian:13
#   .rpm  rocky-9  build on Rocky 9,       install on a fresh Rocky 9
#         rocky-10 build on Rocky 10,      install on a fresh Rocky 10
#         rhel-9   install the Rocky 9 RPM on a fresh RHEL UBI 9
#         rhel-10  install the Rocky 10 RPM on a fresh RHEL UBI 10
#         fedora   build on fedora:latest, install on a fresh fedora:latest
#
# RHEL: UBI images lack the -devel packages needed to build without a
# subscription, so the RPM built on the matching Rocky release is installed
# instead; pipewire-libs and its dependencies come from the matching Rocky
# BaseOS/AppStream because UBI omits them (full RHEL BaseOS/AppStream ships them).
#
# Every package is linted: lintian (--fail-on error,warning) for .deb and
# rpmlint (errors fail) for .rpm.
#
# Usage: scripts/test-linux-distros.sh [target ...]   (default: all)
# Env:   PLATFORM=linux/amd64  force an architecture (default: host's)
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT:-$ROOT/dist/distro-test}"
LOGS="$OUT/logs"
rm -rf "$LOGS"
mkdir -p "$OUT" "$LOGS"
PLAT=()
[ -n "${PLATFORM:-}" ] && PLAT=(--platform "$PLATFORM")
drun() { docker run --rm ${PLAT[@]+"${PLAT[@]}"} "$@"; }

ALL=(ubuntu debian rocky-9 rocky-10 rhel-9 rhel-10 fedora)
TARGETS=("${@:-${ALL[@]}}")

# target -> package built by (build key)
build_key() { case "$1" in rhel-*) echo "rocky-${1#rhel-}" ;; *) echo "$1" ;; esac; }
build_image() {
    case "$1" in
        ubuntu) echo ubuntu:26.04 ;;
        debian) echo debian:13 ;;
        rocky-9) echo rockylinux/rockylinux:9 ;;
        rocky-10) echo rockylinux/rockylinux:10 ;;
        fedora) echo fedora:latest ;;
        *) return 1 ;;
    esac
}
install_image() {
    case "$1" in
        rhel-9) echo registry.access.redhat.com/ubi9/ubi ;;
        rhel-10) echo registry.access.redhat.com/ubi10/ubi ;;
        *) build_image "$1" ;;
    esac
}

build_one() {  # $1 = build key
    local dir="$OUT/$1"
    rm -rf "$dir" && mkdir -p "$dir"
    drun -v "$ROOT":/ro:ro -v "$dir":/out "$(build_image "$1")" bash -c '
        set -e; cp -a /ro /src; cd /src; rm -rf dist
        ./linux/packaging/install-deps.sh --with-packaging
        if command -v dpkg-deb >/dev/null; then ./linux/packaging/deb/build-deb.sh /out
        else ./linux/packaging/rpm/build-rpm.sh /out; fi'
}

lint_one() {  # $1 = build key
    local dir="$OUT/$1"
    if ls "$dir"/*.deb >/dev/null 2>&1; then
        drun -v "$dir":/pkg:ro "$(build_image "$1")" bash -c '
            set -e; export DEBIAN_FRONTEND=noninteractive
            apt-get update -qq && apt-get install -y -qq lintian >/dev/null
            lintian --version
            lintian --info --fail-on error,warning --no-tag-display-limit /pkg/*.deb
            echo "--- lintian: no errors or warnings"'
    else
        drun -v "$dir":/pkg:ro fedora:latest bash -c '
            set -e; dnf install -y -q rpmlint >/dev/null
            rpmlint --version
            rpmlint /pkg/*.rpm
            echo "--- rpmlint: no errors"'
    fi
}

install_one() {  # $1 = target
    local t="$1" dir
    dir="$OUT/$(build_key "$t")"
    local verify='
        set -e
        echo "--- tailremote --version"; tailremote --version
        tailremote --version | grep -q "^tailremote [0-9]"
        tailremote --help >/dev/null
        if ldd /usr/bin/tailremote | grep "not found"; then echo "missing libraries"; exit 1; fi
        for f in /usr/lib/systemd/user/tailremote-host.service /usr/share/applications/tailremote.desktop \
                 /usr/share/tailremote/web/index.html /usr/share/tailremote/waybar-tailremote.sh \
                 /usr/share/icons/hicolor/scalable/apps/tailremote.svg; do
            test -e "$f" || { echo "missing $f"; exit 1; }
        done
        # Minimal images skip docs on install (path-exclude / tsflags=nodocs), so check the package list.
        { dpkg -L tailremote 2>/dev/null || rpm -ql tailremote; } | grep -q "/man1/tailremote\.1"
        echo "--- installed files OK"'
    local script
    case "$t" in
        ubuntu|debian) script='set -e; . /etc/os-release; echo "$PRETTY_NAME"
            export DEBIAN_FRONTEND=noninteractive; apt-get update -qq
            apt-get install -y -qq /pkg/tailremote_*.deb >/dev/null'"$verify"'
            apt-get remove -y -qq tailremote >/dev/null; ! test -e /usr/bin/tailremote; echo "--- removed OK"' ;;
        rhel-*) script='set -e; . /etc/os-release; echo "$PRETTY_NAME"
            arch=$(uname -m); v=${VERSION_ID%%.*}
            for r in BaseOS AppStream; do
                printf "[rocky-%s]\nname=Rocky %s (stand-in for RHEL %s, absent from UBI)\nbaseurl=https://dl.rockylinux.org/pub/rocky/%s/%s/%s/os/\ngpgcheck=0\nenabled=0\n" \
                    "$r" "$r" "$r" "$v" "$r" "$arch" > "/etc/yum.repos.d/rocky-$r.repo"
            done
            dnf install -y -q --enablerepo=rocky-BaseOS --enablerepo=rocky-AppStream pipewire-libs
            dnf install -y -q /pkg/tailremote-*.rpm'"$verify"'
            dnf remove -y -q tailremote; ! test -e /usr/bin/tailremote; echo "--- removed OK"' ;;
        *) script='set -e; . /etc/os-release; echo "$PRETTY_NAME"
            dnf install -y -q /pkg/tailremote-*.rpm'"$verify"'
            dnf remove -y -q tailremote; ! test -e /usr/bin/tailremote; echo "--- removed OK"' ;;
    esac
    drun -v "$dir":/pkg:ro "$(install_image "$t")" bash -c "$script"
}

# Build each distinct build image once, in parallel, then lint it.
keys=" "
pids=()
for t in "${TARGETS[@]}"; do
    key="$(build_key "$t")"
    case "$keys" in *" $key "*) continue ;; esac
    keys="$keys$key "
    echo "==> building + linting $key on $(build_image "$key")"
    (
        if build_one "$key" > "$LOGS/build-$key.log" 2>&1; then
            echo 0 > "$LOGS/build-$key.rc"
            lint_one "$key" > "$LOGS/lint-$key.log" 2>&1; echo $? > "$LOGS/lint-$key.rc"
        else
            echo 1 > "$LOGS/build-$key.rc"
        fi
    ) &
    pids+=($!)
done
wait "${pids[@]}"

fail=0
result() { printf '%s\n' "$2" > "$LOGS/result-$1"; [ "$2" = PASS ] || fail=1; }
for t in "${TARGETS[@]}"; do
    key="$(build_key "$t")"
    if [ "$(cat "$LOGS/build-$key.rc")" != 0 ]; then
        result "$t" "FAIL (build, see $LOGS/build-$key.log)"; continue
    fi
    if [ "$(cat "$LOGS/lint-$key.rc")" != 0 ]; then
        result "$t" "FAIL (lint, see $LOGS/lint-$key.log)"; continue
    fi
    echo "==> install-testing $t on $(install_image "$t")"
    if install_one "$t" > "$LOGS/install-$t.log" 2>&1; then
        result "$t" PASS
    else
        result "$t" "FAIL (install, see $LOGS/install-$t.log)"
    fi
done

echo
printf '%-10s %-6s %-40s %s\n' TARGET FORMAT "INSTALL IMAGE" "BUILD+CTEST / LINT / INSTALL"
for t in "${TARGETS[@]}"; do
    case "$t" in ubuntu|debian) fmt=.deb ;; *) fmt=.rpm ;; esac
    printf '%-10s %-6s %-40s %s\n' "$t" "$fmt" "$(install_image "$t")" "$(cat "$LOGS/result-$t")"
done
exit "$fail"
