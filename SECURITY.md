# Security Policy

## Security Model

TailRemote is designed around peer-to-peer, end-to-end encrypted remote access:

- **Tailscale mode (default)**: All signaling and media run directly over your private Tailscale WireGuard tailnet via Tailscale Serve HTTPS (`7443`) and WebRTC DTLS/SRTP, with no third-party relay servers and no TailRemote account.
- **LAN / VPN mode**: Uses a host-generated access token with per-IP rate limiting, HttpOnly/SameSite session cookies, and optional TLS. Do not expose the LAN / VPN port directly to the public internet.
- **Privileged input (Remote Unlock)**: Uses a minimal local-only helper (`SMAppService` LaunchDaemon on macOS, Windows Service on Windows) that accepts input only from the authenticated local host process.

## Release Integrity & Privacy

- Official upstream releases on `github.com/LewisOrton/tailremote/releases` are built directly from public source on GitHub-hosted Actions runners and ship with SHA-256 checksums (`SHA256SUMS.txt`), GitHub build provenance attestations, and OS code signatures (Apple Developer ID signing and notarization on macOS; Authenticode EV on Windows when signing is configured; unsigned CI or fork builds are for testing only).
- Releases on this fork (`github.com/learnlinuxforwork/tailremote/releases`) contain only the Ubuntu `.deb` and Rocky Linux / RHEL `.rpm` packages, built, linted and install-tested from this repository's source by `.github/workflows/release-linux.yml` and listed in the release's `SHA256SUMS.txt`. Signed macOS, Windows and Arch builds come only from the upstream release above.
- TailRemote collects zero telemetry, analytics, or user data. All video, audio, and input stays peer-to-peer on your own network.

## Supported Versions

Security fixes are released for the latest version of TailRemote.

| Version | Supported |
| :--- | :--- |
| Latest release | Yes |
| Older releases | No (please update to the latest release) |

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, use **[GitHub Private Vulnerability Reporting (Security Advisories)](https://github.com/LewisOrton/tailremote/security/advisories/new)** to send a private report directly to Lewis Orton.

For issues specific to this fork's Linux packaging (`linux/packaging/`, the `.deb` / `.rpm` packages, `scripts/test-linux-distros.sh`, or the public page), use [Private Vulnerability Reporting on learnlinuxforwork/tailremote](https://github.com/learnlinuxforwork/tailremote/security/advisories/new) instead.

Please include:
- A clear description of the vulnerability and potential impact
- Steps to reproduce or a minimal proof of concept
- Affected platform (macOS, Windows, Linux - Omarchy / Arch, Ubuntu, Rocky Linux / RHEL - or Web viewer) and distro version and TailRemote version

I aim to acknowledge reports within 48 hours and coordinate a fix before public disclosure.

## This fork: cybersecurity review

Learn Linux for Work reviewed and scanned this fork on 2026-12-15. No backdoors were found. One high-severity local-user takeover in the Linux host (Tailscale mode), a missing compiler-hardening gap in two packages, and three lower-severity CI / tooling issues were found and fixed. The full list of fixes, the checks performed (gitleaks, semgrep, cppcheck, GCC `-fanalyzer`, ASan/UBSan, libFuzzer, shellcheck, actionlint, zizmor, checksec, lintian, rpmlint, signature verification) and the known limitations are in the README's [Cybersecurity](README.md#cybersecurity) section. Re-run the scans with `./scripts/security-scan.sh`.

