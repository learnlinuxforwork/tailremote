#!/usr/bin/env bash
# Sign TailRemote .deb / .rpm packages with the Learn Linux for Work GPG key.
#
#   .rpm  embedded signature (rpmsign --addsign); verify with `rpm -K` after
#         `rpm --import RPM-GPG-KEY-learnlinuxforwork`
#   .deb  debsigs "origin" signature; verify with debsig-verify or gpg
#   all   SHA256SUMS.txt plus detached SHA256SUMS.txt.asc; verify with
#         `gpg --verify SHA256SUMS.txt.asc && sha256sum -c SHA256SUMS.txt`
#
# Usage: linux/packaging/sign-packages.sh <dir-with-packages>
# Env:   SIGNING_KEY         ASCII-armored private key (imported into a
#                            throwaway GNUPGHOME; never written to disk elsewhere)
#        SIGNING_PASSPHRASE  passphrase for that key (may be empty)
# Needs: gpg, rpmsign (rpm-sign / rpm), debsigs, sha256sum
set -euo pipefail

DIR="${1:?usage: sign-packages.sh <dir-with-packages>}"
[ -n "${SIGNING_KEY:-}" ] || { echo "sign-packages: SIGNING_KEY is not set" >&2; exit 1; }

GNUPGHOME="$(mktemp -d)"
export GNUPGHOME
chmod 700 "$GNUPGHOME"
trap 'gpgconf --kill all >/dev/null 2>&1 || true; rm -rf "$GNUPGHOME"' EXIT
printf 'allow-loopback-pinentry\n' > "$GNUPGHOME/gpg-agent.conf"
printf 'pinentry-mode loopback\n' > "$GNUPGHOME/gpg.conf"
printf '%s\n' "${SIGNING_PASSPHRASE:-}" > "$GNUPGHOME/.pass"
chmod 600 "$GNUPGHOME/.pass"

printf '%s\n' "$SIGNING_KEY" | gpg --batch --import 2>/dev/null
FPR="$(gpg --batch --with-colons --list-secret-keys | awk -F: '/^fpr:/ {print $10; exit}')"
UID_STR="$(gpg --batch --with-colons --list-secret-keys | awk -F: '/^uid:/ {print $10; exit}')"
[ -n "$FPR" ] || { echo "sign-packages: no secret key found in SIGNING_KEY" >&2; exit 1; }
echo "sign-packages: signing with $UID_STR ($FPR)"
GPG_SIGN=(gpg --batch --yes --pinentry-mode loopback --passphrase-file "$GNUPGHOME/.pass" --local-user "$FPR")

shopt -s nullglob
rpms=("$DIR"/*.rpm)
debs=("$DIR"/*.deb)

if [ "${#rpms[@]}" -gt 0 ]; then
    rpmsign --define "_gpg_name $FPR" \
        --define "_gpg_sign_cmd_extra_args --batch --pinentry-mode loopback --passphrase-file $GNUPGHOME/.pass --digest-algo sha256" \
        --addsign "${rpms[@]}" >/dev/null
    echo "sign-packages: signed ${#rpms[@]} rpm(s)"
fi

if [ "${#debs[@]}" -gt 0 ]; then
    # debsigs shells out to gpg; route it through the loopback wrapper.
    mkdir -p "$GNUPGHOME/bin"
    cat > "$GNUPGHOME/bin/gpg" <<EOF
#!/bin/sh
exec $(command -v gpg) --batch --pinentry-mode loopback --passphrase-file "$GNUPGHOME/.pass" "\$@"
EOF
    chmod 755 "$GNUPGHOME/bin/gpg"
    for d in "${debs[@]}"; do
        PATH="$GNUPGHOME/bin:$PATH" debsigs --sign=origin -k "$FPR" "$d"
    done
    echo "sign-packages: signed ${#debs[@]} deb(s)"
fi

gpg --batch --armor --export "$FPR" > "$DIR/RPM-GPG-KEY-learnlinuxforwork"
(cd "$DIR" && sha256sum -- *.deb *.rpm RPM-GPG-KEY-learnlinuxforwork 2>/dev/null > SHA256SUMS.txt)
"${GPG_SIGN[@]}" --armor --detach-sign --output "$DIR/SHA256SUMS.txt.asc" "$DIR/SHA256SUMS.txt"
echo "sign-packages: wrote SHA256SUMS.txt, SHA256SUMS.txt.asc and RPM-GPG-KEY-learnlinuxforwork"
