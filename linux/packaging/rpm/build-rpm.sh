#!/usr/bin/env bash
# Build, test and package the TailRemote Linux host as an RPM for
# Rocky Linux 9/10+ and RHEL 9/10+.
#
# Usage: linux/packaging/rpm/build-rpm.sh [output-dir]   (default: dist/)
# Env:   TAILREMOTE_VERSION  override the version (default: CHANGELOG.md)
#        SKIP_TESTS=1        skip %check
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
OUT="$(mkdir -p "${1:-$ROOT/dist}" && cd "${1:-$ROOT/dist}" && pwd)"
VERSION="$("$ROOT/linux/packaging/package-version.sh")"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

"$ROOT/linux/packaging/install-deps.sh" --check

args=(--define "_topdir $WORK" --define "_tailremote_src $ROOT"
      --define "tr_version ${VERSION//-/_}")
[ "${SKIP_TESTS:-0}" = 1 ] && args+=(--nocheck)
rpmbuild -bb "${args[@]}" "$ROOT/linux/packaging/rpm/tailremote.spec"

find "$WORK/RPMS" -name 'tailremote-*.rpm' -exec cp {} "$OUT/" \; -exec sh -c 'echo "build-rpm: wrote '"$OUT"'/$(basename "$1")"' _ {} \;
