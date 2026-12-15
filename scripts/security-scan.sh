#!/usr/bin/env bash
# Routine security scans for the Linux host, TailRTC, web viewer, packaging and
# CI. Each tool runs in a throwaway container; results land in dist/security/.
#
#   ./scripts/security-scan.sh            # all scans
#   ./scripts/security-scan.sh gitleaks   # one scan
#
# Scans: gitleaks (secrets, full git history), semgrep (SAST: C, JS, shell,
# YAML), cppcheck + gcc -fanalyzer (C static analysis), shellcheck (scripts),
# actionlint + zizmor (GitHub Actions supply chain), checksec (binary hardening
# of built packages, needs dist/distro-test from test-linux-distros.sh),
# sanitizers (ASan/UBSan build + ctest of the Linux host), fuzz (libFuzzer +
# ASan/UBSan on the HTTP request parser and JSON parser, FUZZ_SECONDS each).
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/dist/security"; mkdir -p "$OUT"
D() { docker run --rm -v "$ROOT":/src:ro -w /src "$@"; }
pass=(); fail=()
run() { # <name> <cmd...>
    local n="$1"; shift
    echo "==> $n"
    if "$@" > "$OUT/$n.log" 2>&1; then pass+=("$n"); else fail+=("$n"); fi
    tail -n 5 "$OUT/$n.log" | sed 's/^/    /'
}

C_SRC="linux/src tailrtc/src"

scan_gitleaks()   { D ghcr.io/gitleaks/gitleaks:latest git /src --redact --no-banner -v; }
scan_semgrep()    { D semgrep/semgrep:latest semgrep scan --config p/c --config p/javascript \
                      --config p/github-actions --config p/security-audit --config p/secrets --error \
                      --metrics=off --exclude dist --exclude tailrtc/third_party --exclude macos --exclude windows .; }
scan_cppcheck()   { D ubuntu:26.04 bash -c "apt-get update -qq >/dev/null && apt-get install -y -qq cppcheck >/dev/null 2>&1 &&
                      cppcheck --error-exitcode=1 --enable=warning,portability --inline-suppr --quiet \
                      -D__linux__ -D_GNU_SOURCE -I linux/include -I tailrtc/include --suppress=missingIncludeSystem $C_SRC"; }
scan_analyzer()   { D ubuntu:26.04 bash -c "export DEBIAN_FRONTEND=noninteractive; apt-get update -qq >/dev/null &&
                      apt-get install -y -qq build-essential cmake ninja-build pkg-config libwayland-dev wayland-protocols \
                      libpipewire-0.3-dev libssl-dev python3 >/dev/null 2>&1 && cp -a /src /w && cd /w/linux &&
                      CFLAGS='-fanalyzer -Wno-analyzer-fd-leak' cmake -S . -B /b -G Ninja -DCMAKE_BUILD_TYPE=Debug >/dev/null &&
                      cmake --build /b 2>&1 | tee /tmp/an.log >/dev/null; ! grep -E 'warning: .*\[-Wanalyzer' /tmp/an.log; grep -cE '\[-Wanalyzer' /tmp/an.log || true"; }
scan_shellcheck() { D koalaman/shellcheck-alpine:stable sh -c 'shellcheck -S warning scripts/*.sh linux/packaging/*.sh linux/packaging/deb/*.sh linux/packaging/rpm/*.sh'; }
scan_actionlint() { D rhysd/actionlint:latest -no-color; }
scan_zizmor()     { D ghcr.io/zizmorcore/zizmor:latest --offline --min-severity medium .github/workflows; }
scan_checksec()   { D ubuntu:26.04 bash -c "export DEBIAN_FRONTEND=noninteractive; apt-get update -qq >/dev/null &&
                      apt-get install -y -qq checksec binutils rpm2cpio cpio >/dev/null 2>&1 && rc=0 && n=0 &&
                      for p in dist/distro-test/*/*.deb dist/distro-test/*/*.rpm; do [ -e \$p ] || continue; n=\$((n+1)); t=\$(mktemp -d);
                      case \$p in *.deb) dpkg-deb -x \$p \$t;; *.rpm) (cd \$t && rpm2cpio /src/\$p | cpio -idm 2>/dev/null);; esac;
                      r=\$(checksec --file=\$t/usr/bin/tailremote --output=csv | cut -d, -f1-4,8); echo \"\$p: \$r\";
                      [ \"\$r\" = 'Full RELRO,Canary found,NX enabled,PIE enabled,Yes' ] || rc=1; done; [ \$n -gt 0 ] && exit \$rc"; }
scan_sanitizers() { D ubuntu:26.04 bash -c "export DEBIAN_FRONTEND=noninteractive; apt-get update -qq >/dev/null &&
                      apt-get install -y -qq build-essential cmake ninja-build pkg-config libwayland-dev wayland-protocols \
                      libpipewire-0.3-dev libssl-dev python3 >/dev/null 2>&1 && cp -a /src /w && cd /w/linux &&
                      CFLAGS='-fsanitize=address,undefined -fno-omit-frame-pointer -fno-sanitize-recover=all' LDFLAGS='-fsanitize=address,undefined' \
                      cmake -S . -B /b -G Ninja -DCMAKE_BUILD_TYPE=Debug >/dev/null && cmake --build /b >/dev/null && ctest --test-dir /b --output-on-failure"; }

scan_fuzz()       { D ubuntu:26.04 bash -c "export DEBIAN_FRONTEND=noninteractive; apt-get update -qq >/dev/null &&
                      apt-get install -y -qq clang libssl-dev >/dev/null 2>&1 && S=linux/src &&
                      F='-fsanitize=fuzzer,address,undefined -g -O1 -D_GNU_SOURCE -I'\$S/tailhttp' -I'\$S' -Ilinux/include -Ishared' &&
                      clang \$F tests/fuzz/fuzz_json.c \$S/tr_json.c -o /tmp/fj &&
                      clang \$F tests/fuzz/fuzz_http.c \$S/tailhttp/tailhttp_request.c \$S/tailhttp/tailhttp_response.c \$S/tr_json.c -lssl -lcrypto -lpthread -o /tmp/fh &&
                      mkdir -p /tmp/cj /tmp/ch && cd /tmp && ./fj -max_total_time=\${FUZZ_SECONDS:-120} cj && ./fh -max_total_time=\${FUZZ_SECONDS:-120} -timeout=5 ch"; }

ALL="gitleaks semgrep cppcheck analyzer shellcheck actionlint zizmor checksec sanitizers fuzz"
if [ "$#" -eq 0 ]; then set -- $ALL; fi
for s in "$@"; do run "$s" "scan_$s"; done
echo
echo "PASS: ${pass[*]:-none}"
echo "FAIL: ${fail[*]:-none}   (logs: dist/security/<scan>.log)"
[ "${#fail[@]}" -eq 0 ]
