#!/usr/bin/env bash
# Print the TailRemote version for Linux packages: $TAILREMOTE_VERSION if set,
# otherwise the newest "## vX.Y.Z" heading in CHANGELOG.md.
set -euo pipefail
if [ -n "${TAILREMOTE_VERSION:-}" ]; then
    printf '%s\n' "${TAILREMOTE_VERSION#v}"
    exit 0
fi
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ver="$(sed -n 's/^## v\([0-9][0-9A-Za-z.+-]*\).*/\1/p' "$ROOT/CHANGELOG.md" | head -n1)"
[ -n "$ver" ] || { echo "package-version: no version heading in CHANGELOG.md" >&2; exit 1; }
printf '%s\n' "$ver"
