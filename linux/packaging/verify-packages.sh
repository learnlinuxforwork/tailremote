#!/usr/bin/env bash
# Verify that TailRemote .deb / .rpm packages (and SHA256SUMS.txt) are signed
# by the Learn Linux for Work key pinned in SIGNING-KEY-FINGERPRINT.
#
# Anything that was modified after signing fails, and anything rebuilt or
# re-signed is reported as signed by someone else (with that key's ID), so a
# fork's packages are never mistaken for Learn Linux for Work builds.
#
# Usage: verify-packages.sh [--key FILE] [--fingerprint FPR] <file|dir>...
#   --key          public key to trust (default: RPM-GPG-KEY-learnlinuxforwork
#                  next to this script); its fingerprint must equal the pin
#   --fingerprint  expected fingerprint (default: SIGNING-KEY-FINGERPRINT)
# Exit: 0 all verified as Learn Linux for Work; 1 otherwise.
# Needs: gpg, ar (binutils) for .deb, rpmkeys (rpm) for .rpm, sha256sum or shasum
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
KEY="$HERE/RPM-GPG-KEY-learnlinuxforwork"
PIN="$(grep -E '^[0-9A-F]{40}$' "$HERE/SIGNING-KEY-FINGERPRINT" 2>/dev/null || true)"
args=()
while [ $# -gt 0 ]; do
    case "$1" in
        --key) KEY="$2"; shift 2 ;;
        --fingerprint) PIN="$(printf '%s' "$2" | tr -d ' ' | tr '[:lower:]' '[:upper:]')"; shift 2 ;;
        -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
        *) args+=("$1"); shift ;;
    esac
done
[ "${#args[@]}" -gt 0 ] || { sed -n '9,13p' "$0" >&2; exit 2; }
[ -n "$PIN" ] || { echo "verify: no pinned fingerprint" >&2; exit 2; }
[ -f "$KEY" ] || { echo "verify: public key not found: $KEY" >&2; exit 2; }
command -v gpg >/dev/null || { echo "verify: gpg is required (apt install gnupg / dnf install gnupg2)" >&2; exit 2; }

WORK="$(mktemp -d)"; trap 'gpgconf --homedir "$WORK/gnupg" --kill all >/dev/null 2>&1 || true; rm -rf "$WORK"' EXIT
export GNUPGHOME="$WORK/gnupg"; mkdir -m 700 "$GNUPGHOME"
gpg --batch --quiet --import "$KEY" 2>/dev/null
KEY_FPRS="$(gpg --batch --with-colons --list-keys | awk -F: '/^fpr:/ {print $10}')"
if [ "$KEY_FPRS" != "$PIN" ]; then
    echo "FAIL  $KEY is not (only) the pinned key $PIN"; exit 1
fi

fail=0
ok()   { printf 'OK    %s  (Learn Linux for Work, %s)\n' "$1" "$PIN"; }
bad()  { printf 'FAIL  %s  %s\n' "$1" "$2"; fail=1; }

# gpg --verify with only the pinned key: VALIDSIG <fpr> means ours, NO_PUBKEY
# <keyid> means another signer, BADSIG means modified after signing.
gpg_check() { # <label> <sigfile> <datafile or ->
    local st; st="$(gpg --batch --status-fd 1 --verify "$2" "$3" 2>/dev/null)"
    if grep -q "^\[GNUPG:\] VALIDSIG $PIN " <<< "$st"; then ok "$1"
    elif grep -q '^\[GNUPG:\] BADSIG' <<< "$st"; then bad "$1" "signature does not match contents (modified after signing)"
    elif id="$(printf '%s\n' "$st" | awk '/^\[GNUPG:\] (NO_PUBKEY|ERRSIG)/ {print $3; exit}')" && [ -n "$id" ]; then
        bad "$1" "signed by someone else (key ID $id), not Learn Linux for Work"
    else bad "$1" "not signed"; fi
}

check_deb() {
    local d="$1" t abs; t="$(mktemp -d "$WORK/deb.XXXX")"
    abs="$(cd "$(dirname "$d")" && pwd)/$(basename "$d")"   # resolve before changing directory
    (cd "$t" && ar x "$abs") 2>/dev/null || { bad "$d" "not a valid .deb"; return; }
    [ -f "$t/_gpgorigin" ] || { bad "$d" "not signed"; return; }
    if ! ls "$t"/control.tar.* "$t"/data.tar.* >/dev/null 2>&1; then bad "$d" "not a valid .deb"; return; fi
    cat "$t"/debian-binary "$t"/control.tar.* "$t"/data.tar.* > "$t/signed"
    gpg_check "$d" "$t/_gpgorigin" "$t/signed"
}

check_rpm() {
    local r="$1" db out sig hex pin_lc
    command -v rpmkeys >/dev/null || { bad "$r" "rpmkeys not installed; cannot check .rpm signature"; return; }
    db="$WORK/rpmdb"; [ -d "$db" ] || { mkdir -p "$db"; rpmkeys --dbpath "$db" --import "$KEY"; }
    out="$(LC_ALL=C rpmkeys --dbpath "$db" --checksig -v "$r" 2>&1)"
    # rpm 4.x: "Signature, key ID ad86f3a7: OK"; rpm 6: "signature, key fingerprint: <fpr>: OK"
    sig="$(printf '%s\n' "$out" | grep -oiE 'signature, key (id|fingerprint):? [0-9a-f]+: [A-Z]+' | head -1)"
    hex="$(printf '%s' "$sig" | awk '{print $(NF-1)}' | tr -d : | tr '[:upper:]' '[:lower:]')"
    pin_lc="$(printf '%s' "$PIN" | tr '[:upper:]' '[:lower:]')"
    if grep -qiE ': (BAD|NOTTRUSTED)|digest: BAD|not OK' <<< "$out"; then
        bad "$r" "signature or digest does not match contents (modified after signing)"
    elif [ -n "$hex" ] && [ "${sig##*: }" = OK ] && [ "${pin_lc%"$hex"}" != "$pin_lc" ]; then ok "$r"
    elif [ -n "$hex" ] && [ "${sig##*: }" = NOKEY ]; then
        bad "$r" "signed by someone else (key ID $hex), not Learn Linux for Work"
    else bad "$r" "not signed"; fi
}

check_sums() { # <dir>
    local d="$1"
    gpg_check "$d/SHA256SUMS.txt" "$d/SHA256SUMS.txt.asc" "$d/SHA256SUMS.txt"
    local sum; if command -v sha256sum >/dev/null; then sum=(sha256sum); else sum=(shasum -a 256); fi
    if (cd "$d" && "${sum[@]}" -c --ignore-missing SHA256SUMS.txt >/dev/null 2>&1); then
        printf 'OK    %s  (checksums match)\n' "$d/SHA256SUMS.txt"
    else bad "$d/SHA256SUMS.txt" "a file does not match its checksum"; fi
}

files=()
for a in "${args[@]}"; do
    if [ -d "$a" ]; then
        for f in "$a"/*.deb "$a"/*.rpm; do [ -e "$f" ] && files+=("$f"); done
        [ -f "$a/SHA256SUMS.txt.asc" ] && check_sums "$a"
    else files+=("$a"); fi
done
for f in ${files[@]+"${files[@]}"}; do
    case "$f" in
        *.deb) check_deb "$f" ;;
        *.rpm) check_rpm "$f" ;;
        *) bad "$f" "not a .deb or .rpm" ;;
    esac
done

if [ "$fail" -eq 0 ]; then echo "All verified: signed by Learn Linux for Work ($PIN)."
else echo "Verification FAILED: one or more files are not unmodified Learn Linux for Work builds."; fi
exit "$fail"
