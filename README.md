<div align="center">

<br />

<img src="docs/assets/logo.png" width="88" height="88" alt="TailRemote" />

# TailRemote

**The fastest remote desktop. 0.5 MB native host (macOS · Windows · Linux: Omarchy · Ubuntu · Rocky Linux / RHEL), ultra-low-latency, butter smooth, over Tailscale & LAN.**

[Benchmarked #1 against Parsec, Moonlight, RDP, RustDesk, TeamViewer, AnyDesk & more →](https://tailremote.com/blog/fastest-remote-desktop-benchmark)

**[Website](https://tailremote.com)** &nbsp;·&nbsp; **[Ubuntu / Rocky Linux / RHEL page](https://rdp.learnlinuxforwork.com)** &nbsp;·&nbsp; **[Docs](https://tailremote.com/docs)** &nbsp;·&nbsp; **[SKILL.md](SKILL.md)** &nbsp;·&nbsp; **[Support](https://buymeacoffee.com/lewisorton)**

<sub>
<b>English</b> ·
<a href="docs/i18n/README.zh-CN.md">简体中文</a> ·
<a href="docs/i18n/README.zh-TW.md">繁體中文</a> ·
<a href="docs/i18n/README.ja.md">日本語</a> ·
<a href="docs/i18n/README.ko.md">한국어</a> ·
<a href="docs/i18n/README.de.md">Deutsch</a> ·
<a href="docs/i18n/README.fr.md">Français</a> ·
<a href="docs/i18n/README.es.md">Español</a> ·
<a href="docs/i18n/README.pt.md">Português</a>
</sub>

<br /><br />

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/hero-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/hero-light.svg" />
  <img src="docs/assets/hero-dark.svg" width="900" alt="TailRemote: under-0.5 MB native macOS, Windows, and Linux (Omarchy / Arch Linux, Ubuntu (`.deb`), Rocky Linux / RHEL (`.rpm`)) remote desktop host streaming 120fps hardware HEVC via P2P WebRTC to any browser over Tailscale or LAN" />
</picture>

</div>

<br />

> Every modern browser already decodes hardware HEVC over WebRTC. Your devices already share an encrypted WireGuard tunnel. Yet remote desktop software still demands 100 MB Electron clients, cloud accounts, and third-party relays.
>
> **TailRemote is the missing 0.5 MB native host.** Install it on macOS, Windows, or Linux (Omarchy / Arch Linux, Ubuntu (`.deb`), Rocky Linux / RHEL (`.rpm`)), open a link or scan a QR code on any desktop, iPad, or phone, and your screen is right there - at up to 120fps, peer-to-peer.

<br />

## Quick Start

## About this fork

This is the [Learn Linux for Work](https://learnlinuxforwork.com) fork of **TailRemote**, which was created and is maintained by **[Lewis Orton](https://lewiso.com/about)** at [LewisOrton/tailremote](https://github.com/LewisOrton/tailremote) under the AGPL-3.0. TailRemote's design, its native hosts, TailRTC, TailHTTP and the web viewer are all Lewis Orton's work. This fork tracks upstream and adds Linux distribution support, contributed by [SheasTech](https://github.com/sheastech):

- **Ubuntu `.deb` and Rocky Linux / RHEL `.rpm` packages.** [`linux/packaging/deb/build-deb.sh`](linux/packaging/deb/build-deb.sh) and [`linux/packaging/rpm/`](linux/packaging/rpm/) build the packages, and both share the Arch package's file layout.
- **Dependency installer.** [`linux/packaging/install-deps.sh`](linux/packaging/install-deps.sh) detects the `.deb` / `.rpm` family and checks for CMake ≥ 3.20 and OpenSSL ≥ 3.
- **Package compliance.** The `.deb` passes `lintian` with no warnings and the `.rpm` passes `rpmlint`. Supporting additions: a `tailremote(1)` man page, a Debian changelog, relative icon symlinks and full RELRO.
- **Docker test matrix.** [`scripts/test-linux-distros.sh`](scripts/test-linux-distros.sh) builds, unit-tests, lints, installs and removes the packages on Ubuntu, Rocky Linux and RHEL, plus Debian and Fedora. A matching CI job runs the same checks.
- **Hardened-build fix.** An explicit read bound in `tr_host_generate_random_hex` lets the host build with `_FORTIFY_SOURCE=3` (GCC 14 / EL10). Behaviour is unchanged.
- **Signed packages with a pinned key.** Releases are GPG-signed by Learn Linux for Work, and [`verify-packages.sh`](linux/packaging/verify-packages.sh) accepts only packages signed by the [pinned fingerprint](linux/packaging/SIGNING-KEY-FINGERPRINT).
- **Security review and fixes.** A backdoor and vulnerability review, automated scanning ([`scripts/security-scan.sh`](scripts/security-scan.sh)), fuzzing, a fix for a local-user desktop takeover and CI hardening. See [Cybersecurity](#cybersecurity).
- **Documentation.** The Linux sections of this README, the eight translations, `SKILL.md`, `docs/DEVELOPMENT.md`, `SECURITY.md` and the TailRTC README now cover these distros, and there's a public page at **[rdp.learnlinuxforwork.com](https://rdp.learnlinuxforwork.com)**.

Everything else is upstream TailRemote. See [CHANGELOG.md](CHANGELOG.md) (*Unreleased*) for details.

> **Disclaimer:** The Ubuntu `.deb` and Rocky Linux / RHEL `.rpm` packages are built and signed by [Learn Linux for Work](https://www.learnlinuxforwork.com) and provided **as-is, without warranty or support**. Use is subject to the [Terms & Conditions](https://www.learnlinuxforwork.com/terms). For TailRemote itself, see the upstream project.

See [Cybersecurity](#cybersecurity) for the security review of this fork.

**Package signatures.** Official releases are signed with the Learn Linux for Work key, *Shea Bennett (Learn Linux for Work) &lt;shea@sheastech.io&gt;*, fingerprint `9A12 5A76 883E 5BD8 21EF  E88C E986 2746 AD86 F3A7`, pinned in [`linux/packaging/SIGNING-KEY-FINGERPRINT`](linux/packaging/SIGNING-KEY-FINGERPRINT) ([public key](linux/packaging/RPM-GPG-KEY-learnlinuxforwork), also at `https://rdp.learnlinuxforwork.com/RPM-GPG-KEY-learnlinuxforwork`). Anyone is free to fork, rebuild and sign their own packages; those verify as **signed by someone else**, and any package changed after signing fails verification:

```bash
linux/packaging/verify-packages.sh ~/Downloads/tailremote-release/   # OK only for unmodified Learn Linux for Work builds
```

Or by hand: `gpg --import RPM-GPG-KEY-learnlinuxforwork && gpg --verify SHA256SUMS.txt.asc SHA256SUMS.txt` (check the fingerprint), then `sha256sum -c SHA256SUMS.txt --ignore-missing`; for `.rpm`, `sudo rpm --import RPM-GPG-KEY-learnlinuxforwork && rpm -K tailremote-*.rpm`.

Ask your agent to install it:

```text
Read https://tailremote.com/SKILL.md and install TailRemote on this machine.
```

Or, if you prefer the traditional way:

| Platform | Requirements | Direct Download |
| :--- | :--- | :--- |
| **macOS** | macOS 13.0+ (Apple Silicon) | [TailRemote-arm64.dmg](https://github.com/LewisOrton/tailremote/releases/latest/download/TailRemote-arm64.dmg) (0.52 MB) · [R2 Mirror](https://dl.tailremote.com/releases/latest/TailRemote-arm64.dmg) |
| **Windows** | Windows 10 / 11 (x64) | [TailRemote-windows-x64-setup.exe](https://github.com/LewisOrton/tailremote/releases/latest/download/TailRemote-windows-x64-setup.exe) (0.49 MB) · [Portable .zip](https://github.com/LewisOrton/tailremote/releases/latest/download/TailRemote-windows-x64.zip) · [R2 Mirror](https://dl.tailremote.com/releases/latest/TailRemote-windows-x64-setup.exe) |
| **Omarchy** | Arch Linux · Hyprland (x86_64) | [Arch `.pkg.tar.zst`](https://github.com/LewisOrton/tailremote/releases/latest) (~293 KB) · `pacman -U tailremote-*.pkg.tar.zst` |
| **Ubuntu** (`.deb`) | x86_64 / arm64, wlroots compositor (Hyprland / Sway) | [`.deb` (amd64 / arm64)](https://github.com/learnlinuxforwork/tailremote/releases/latest) or build from source (see below) · `sudo apt install ./tailremote_*.deb` |
| **Rocky Linux / RHEL** (`.rpm`) | x86_64 / aarch64, wlroots compositor (Hyprland / Sway) | [`.rpm` (el9 / el10, x86_64 / aarch64)](https://github.com/learnlinuxforwork/tailremote/releases/latest) or build from source (see below) · `sudo dnf install ./tailremote-*.rpm` |

1. **Install the host** on the machine you want to control - on macOS, drag **TailRemote.app** to `/Applications` and grant **Screen Recording** & **Accessibility**; on Windows, run the single-file installer (see [windows/README.md](windows/README.md)); on Omarchy (Arch Linux · Hyprland), install the `.pkg.tar.zst` package with `sudo pacman -U tailremote-*.pkg.tar.zst` and enable the user service with `systemctl --user enable --now tailremote-host.service`; on Ubuntu, Rocky Linux or RHEL, install the `.deb` / `.rpm` you built and enable the same user service (screen capture and input need a wlroots-based compositor such as Hyprland or Sway; GNOME and KDE are not supported yet).
2. **Enable HTTPS Certificates** in your [Tailscale Admin Console](https://login.tailscale.com/admin/dns) - or switch TailRemote to **LAN / VPN** mode for local networks, Headscale, NetBird, ZeroTier, or custom WireGuard.
3. **Connect** by opening `https://<your-machine>.ts.net:7443` in any browser or scanning the QR code in TailRemote - no TailRemote viewer app needed (in Tailscale mode, your viewing device needs tailnet access; in LAN / VPN mode, open directly).


### Supported & tested Linux distributions

| Distribution | Package | Build · unit tests · lint · package · install test |
| :--- | :--- | :--- |
| **Omarchy / Arch Linux** | `.pkg.tar.zst` (`pacman -U`) | ✅ CI (`archlinux:base-devel`) |
| **Ubuntu** | `.deb` (`apt install ./tailremote_*.deb`) | ✅ Docker `ubuntu:26.04` (+ `debian:13`), `lintian` clean |
| **Rocky Linux / RHEL** | `.rpm` (`dnf install ./tailremote-*.rpm`) | ✅ Docker `rockylinux/rockylinux:9`, `:10`, `ubi9/ubi`, `ubi10/ubi` (+ `fedora`), `rpmlint` clean |

Every target is checked by [`scripts/test-linux-distros.sh`](scripts/test-linux-distros.sh) (also run in CI): it installs the build dependencies, builds the host, runs the `ctest` suite, builds the `.deb` / `.rpm`, lints it, installs it into a fresh container, runs `tailremote --version`, checks the installed files and shared libraries, and removes the package. Support follows the package format rather than specific releases: `install-deps.sh` detects the `.deb` (Ubuntu / Debian family) or `.rpm` (Rocky Linux / RHEL family) toolchain from `/etc/os-release` and checks the real requirements (CMake ≥ 3.20, OpenSSL ≥ 3), and every package is checked with `lintian` (`.deb`) or `rpmlint` (`.rpm`). RHEL builds need a subscribed system (AppStream + CodeReady Builder); the RHEL UBI images are install-tested with the RPM built on the matching Rocky release.

> **Desktop requirement:** screen capture and input use wlroots Wayland protocols, so on Ubuntu, Rocky Linux and RHEL run TailRemote under a wlroots compositor such as **Hyprland** or **Sway**. GNOME and KDE Plasma sessions are not supported yet. Live capture, GPU encoding and audio were not exercised inside Docker.

> **Restrictive Tailscale grants / firewalls:** the web UI uses `tcp:7443`, while WebRTC media uses ephemeral peer-to-peer UDP (`udp:*`). Allow both from viewer to host so ICE does not stall at `checking`.

<br />

## Cybersecurity

On 2026-12-15 Learn Linux for Work reviewed and scanned everything this fork builds and ships: the Linux host (C), TailRTC, TailHTTP, the web viewer, the `.deb` / `.rpm` packaging and the CI/CD workflows. The signed macOS and Windows builds come from upstream and were not part of the review.

**Result: no backdoors were found.** The code has no hidden accounts, hard-coded credentials, phone-home or telemetry calls, undisclosed network listeners, or code that skips authentication. Its only outbound URLs are localhost, WebRTC/IETF spec identifiers and upstream's help link. Two of its features open network access, and both are documented: Tailscale serve, and Direct Network mode, which is opt-in and needs a token.

The review did find real security issues, and they are fixed in this fork:

| # | Issue | Severity | Fix |
| :- | :--- | :--- | :--- |
| 1 | **Local-user desktop takeover (Linux, Tailscale mode).** The host listens on `127.0.0.1` and treats proxied requests as tailnet traffic. Any other local account on the machine could connect to that port and forge the `X-Forwarded-For` / `Host` headers, which gave it the logged-in user's screen, input, clipboard and files. This matters most on shared Rocky Linux / RHEL machines. | High | `linux/src/tailhttp/tailhttp.c` now looks up which account owns each loopback connection: it matches the exact 4-tuple in `/proc/net/tcp` and requires the `ESTABLISHED` state. It accepts only root (`tailscaled`) or the user running TailRemote, and refuses the connection if the lookup fails. Tested in a container with three users. The test included a bypass that our own review found against the first version of the fix: decoy `TIME_WAIT` sockets, which always report uid 0. With 103 decoys planted the attacker was served 0 of 20 times. |
| 2 | **Template injection in the release workflow.** `inputs.version`, `inputs.draft` and the release tag were pasted directly into shell scripts. | Low (needs write access) | Values now go through `env:`. The version must match a version pattern, and the signing policy must be one of the allowed values. |
| 3 | **CI supply chain.** `actions/checkout` left the GitHub token in `.git/config`, and some actions were referenced by tags that can be moved. | Low | `persist-credentials: false` on every checkout, and every action pinned to a full commit SHA. |
| 4 | **Signature verifier robustness.** Under `pipefail`, `printf … \| grep -q` could misreport a check. It always failed closed. | Low | It now uses here-strings. |
| 5 | **Missing compiler hardening in two packages.** checksec showed the Debian-built `.deb` and the EL9 `.rpm` had no stack canary and no `_FORTIFY_SOURCE`, because those toolchains don't add them unless the build asks. | Medium (defence in depth) | `build-deb.sh` uses `dpkg-buildflags` (`hardening=+all`) and the spec uses `%set_build_flags`. Every package now shows full RELRO, canary, NX, PIE and FORTIFY. |

### Checks performed

| Check | Tool / method | Result |
| :--- | :--- | :--- |
| Backdoor and trust-boundary review | Manual review: auth gate, Funnel rejection, Origin checks, constant-time token compare and rate limiting, process spawning, file upload/download and static file paths, wake-on-LAN, web viewer DOM sinks | 1 High (fixed, #1) |
| Independent code review of the fixes | Claude Code `security-review` skill | Found the `TIME_WAIT` bypass in the first version of #1 (fixed, re-tested) |
| Secrets in all 213 commits | gitleaks | 6 hits, all test fixtures (e.g. `0123456789abcdef…`), recorded in `.gitleaksignore` |
| Static analysis (SAST) | semgrep (`p/c`, `p/javascript`, `p/github-actions`, `p/security-audit`) | Fixed (#2); one false positive (`strcpy` after a length check) rewritten as `memcpy` |
| C static analysis | cppcheck, GCC 15 `-fanalyzer` | 0 findings |
| Memory safety at runtime | Linux host built with ASan + UBSan, full `ctest` | 7/7 pass |
| Fuzzing attacker-controlled input | libFuzzer + ASan/UBSan: HTTP request parser (23.9 M inputs), JSON parser (8.3 M inputs) | No crashes, memory errors or leaks |
| Shell scripts | shellcheck | Fixed (#4) |
| GitHub Actions | actionlint, zizmor | Fixed (#2, #3); 2 documented exceptions (`close-prs` uses `pull_request_target` but never checks out PR code; the Windows build cache is push-only) |
| Binary hardening | checksec on every built `.deb` / `.rpm` | Found #5 (fixed); all now full RELRO, canary, NX, PIE, FORTIFY |
| Package compliance | lintian (`.deb`), rpmlint (`.rpm`) | lintian clean; rpmlint 0 errors (see limitations) |
| Package integrity | GPG signatures checked against the pinned fingerprint (`verify-packages.sh`), including tampered, re-signed and unsigned packages | Only unmodified Learn Linux for Work builds pass |
| Dependencies | Build-time fetches and vendored code reviewed | No network fetches at build time; OpenSSL 3 comes from the distro, so CVE fixes arrive through normal `apt` / `dnf` updates |

Re-run all of this with `./scripts/security-scan.sh`. It runs every tool in throwaway containers, and the fuzz harnesses are in `tests/fuzz/`.

### Known limitations and residual risk

- **Your tailnet is the access control.** Any device that Tailscale ACLs allow to reach the host gets full desktop control. There is no separate per-user login, so restrict access with [Tailscale ACLs](https://tailscale.com/kb/1018/acls).
- **Direct Network (LAN / VPN) mode** is off by default. When on, it listens on all interfaces over plain HTTP unless TLS is set up, and the first-open link carries the access token in the URL. Use it only on networks you trust.
- **Root and your own account** can always reach the host. That is by design: `tailscaled`, the panel and the Waybar module need it, and root already controls the machine.
- **TailRTC sets its own TLS cipher list**, so it does not follow the system crypto policy on RHEL / Rocky (`update-crypto-policies`). rpmlint reports this as `crypto-policy-non-compliance-openssl`, and it was left unchanged to avoid altering upstream's security behaviour.
- **Not verified here:** a live Hyprland / Sway session, GPU encoders, and the macOS / Windows builds.

This review is a point-in-time assessment, not a guarantee. The packages are provided as-is, without warranty or support ([Terms & Conditions](https://www.learnlinuxforwork.com/terms)). Report fork-specific vulnerabilities privately via [Security Advisories](https://github.com/learnlinuxforwork/tailremote/security/advisories/new).

## How It Compares

| | **TailRemote** | TeamViewer / AnyDesk | RustDesk | Parsec | Moonlight + Sunshine |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Browser viewer (no viewer app)** | **Yes (any browser)** | Web (account / cloud) | Web (Pro / preview) | No | No |
| **Host package size** | **0.52 MB** macOS / **0.49 MB** Win / **~293 KB** Omarchy / **~280 KB** Ubuntu `.deb` / **~285-305 KB** Rocky · RHEL `.rpm` | ~100-200 MB+ | ~20-40 MB | ~25-70 MB | ~40-100+ MB |
| **No vendor cloud & no paywall** | **Yes** (AGPL-3.0, Tailscale / LAN) | No (paid / popups) | Self-host or relay | Account / Warp paid | **Yes** (LAN / VPN) |
| **Hardware HEVC up to 120fps** | **Yes** | No (office FPS) | Partial | **Yes** | **Yes** |
| **Virtual display + Match screen** | **Yes** (native / 1-click VDD) | Limited / paid | Manual setup | Paid (Warp) | Manual setup |
| **Remote unlock (Lock / UAC)** | **Yes** (native helper) | **Yes** | **Yes** | Limited | **Yes** |
| **Agent-ready CLI + `SKILL.md`** | **Yes** | No | No | No | No |
| **Ad-hoc support for non-tech users** | No (needs Tailscale or LAN/VPN) | **Yes** | **Yes** | Account | No (LAN / VPN) |
| **Linux host** | **Yes** (Omarchy / Arch, Ubuntu `.deb`, Rocky Linux / RHEL `.rpm`) | **Yes** | **Yes** | Client only | **Yes** |
| **HDR / 4:4:4 / Gamepad streaming** | No (4:2:0 SDR desktop focus) | No | No | **Yes** (4:4:4 paid) | **Yes** |

<br />

## Under the Hood

<div align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/arch-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/arch-light.svg" />
  <img src="docs/assets/arch-dark.svg" width="900" alt="TailRemote zero-relay P2P architecture: any browser connects directly to the macOS, Windows, or Linux (Omarchy, Ubuntu, Rocky Linux / RHEL) host via WebRTC DTLS/SRTP over Tailscale WireGuard or LAN with no cloud server" />
</picture>
<br /><br />
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/stack-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/stack-light.svg" />
  <img src="docs/assets/stack-dark.svg" width="900" alt="TailRemote zero-framework native stack: ScreenCaptureKit, DXGI, and Hyprland / wlroots capture; VideoToolbox, NVENC/AMF/QSV, and VA-API HEVC encoding; and custom TailRTC without Electron or Qt" />
</picture>
<br /><br />
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://tailremote.com/api/size-history.svg?theme=dark" />
  <source media="(prefers-color-scheme: light)" srcset="https://tailremote.com/api/size-history.svg?theme=light" />
  <img src="https://tailremote.com/api/size-history.svg?theme=dark" width="900" alt="TailRemote release binary size history chart: signed macOS .dmg, Windows setup.exe, and Omarchy .pkg.tar.zst packages tracked against the 500 KB ceiling across releases" />
</picture>
</div>

<br />

- **Custom pure-C WebRTC engine (`TailRTC`)** - Replaces Google's multi-megabyte `libwebrtc` with a small C11 stack ([`tailrtc/`](tailrtc/README.md)) supporting hardware HEVC/H.264 video (`VideoToolbox`, NVENC, AMF, QuickSync, VA-API), Opus audio (Apple `AudioToolbox` on macOS, in-tree `TailOpus` on Windows & Linux), congestion control, and data channels. Brings the signed macOS `.dmg` down to **`0.52 MB`**.
- **Zero-framework native hosts** - Written directly against OS APIs: pure AppKit and `Network.framework` on macOS, pure Win32/Direct2D and Winsock2 on Windows (`0.49 MB` installer), and pure C11 Wayland Hub UI, PipeWire audio, Wayland input/clipboard, automatic display wake & sleep inhibit, and Wake-on-LAN on Linux (Omarchy / Arch Linux `281 KB` `.pkg.tar.zst`, plus Ubuntu `.deb` and Rocky Linux / RHEL `.rpm` packages). No WebView, no FFmpeg, and no bundled runtime DLLs.
- **Built for desktop and touch** - Opens as a frameless desktop app window on macOS and Windows, or a native Wayland Hub UI on Linux (Omarchy, Ubuntu, Rocky Linux / RHEL); on phones and tablets, adds a smooth local cursor, floating touch controls with one-handed hold-and-slide drag, OS-aware modifier keys (`⌘ ⌃ ⌥ ⇧` / `Ctrl Win Alt`), **`Maxxing`** / **`Data Saver`** stream modes, and drag-and-drop file transfer (**Downloads**, **Desktop**, **Clipboard**).
- **Virtual displays & remote unlock** - Creates native HiDPI virtual displays on headless Macs, offers a 1-click signed virtual display driver on Windows, supports Hyprland headless virtual displays (`--headless`) on Linux (Omarchy, or Hyprland on Ubuntu / Rocky Linux / RHEL), and includes an optional local background helper so you can unlock the Lock Screen and answer UAC prompts remotely.

### `TailRTC` vs. Google `libwebrtc` Benchmark

Measured on Apple M3 Pro (`macOS 27.2`, `swift test -c release`, commit `55cca6c`) on a high-entropy modern desktop workload (`1440p120 HEVC`, `4K60 HEVC`, and impaired `1440p60`), driving both Google `libwebrtc` and `TailRTC` into the same black-box `libwebrtc` receiver through a seeded UDP network-impairment proxy (full details in [tailrtc/README.md](tailrtc/README.md)):

<div align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/bench-tailrtc-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/bench-tailrtc-light.svg" />
  <img src="docs/assets/bench-tailrtc-dark.svg" width="900" alt="TailRTC vs. Google libwebrtc Release benchmark on Apple M3 Pro: -87% 1440p120 HEVC steady p99 latency (11.7 vs 87.3 ms, 120.3 fps, 0 drops), -84% 4K60 HEVC full p99 (23.9 vs 151.2 ms, 60.0 fps, 0 drops), -92% congestion step p95 latency (126 vs 1,723 ms), 8.2x FPS under 3% loss + 80 ms RTT, and -96% binary footprint (0.49 MB vs 12.1 MiB)" />
</picture>
</div>

<details>
<summary>View exact TailRTC vs. libwebrtc benchmark numbers</summary>

| Workload (Apple M3 Pro, Release) | TailRTC | Google libwebrtc | Delta |
| --- | ---: | ---: | ---: |
| 1440p120 HEVC · Steady p99 (120.3 fps, 0 vs 20 drops) | **11.7 ms** | 87.3 ms | **-87%** |
| 1440p120 HEVC · Full p99 (351/351 vs 341/361 decoded) | **33.4 ms** | 159.8 ms | **-79%** |
| 4K60 HEVC · Full p99 (60.0 fps, 0 vs 11 drops) | **23.9 ms** | 151.2 ms | **-84%** |
| 1440p60 Step 20→4→15 Mbps · p95 (139 vs 2,930 drops) | **126 ms** | 1,723 ms | **-92%** |
| 1440p60 H.264 Clean LAN (0 drops) | **60.0 fps** | 0.5 fps | **120×** |
| 1440p60 · 3% Loss + 80 ms RTT (0 queue drops) | **39.6 fps** | 4.8 fps | **8.2×** |
| 79.8 KiB DataChannel Ordered Delivery (SCTP) | **26.9 ms** | 30.3 ms | **-11%** |
| Binary Footprint (signed `.dmg` vs `WebRTC.framework`) | **0.49 MB** | 12.1 MiB | **-96%** |

</details>

### `TailHTTP` Benchmark (macOS, Windows & Linux)

All three hosts replace third-party HTTP libraries (`FlyingFox 0.27.1` on macOS, `cpp-httplib 0.20.1` on Windows, and `GNU libmicrohttpd 1.0.11` on Linux) with purpose-built RFC 9112 HTTP/1.1 servers (`TailHTTP`, zero external HTTP dependencies) verified against black-box contract tests (Linux numbers measured on Arch; the same TailHTTP contract tests pass on Ubuntu 26.04 LTS, Rocky Linux 9/10 and RHEL 9/10 builds):

<div align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/bench-tailhttp-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/bench-tailhttp-light.svg" />
  <img src="docs/assets/bench-tailhttp-dark.svg" width="900" alt="TailHTTP 3-OS loopback benchmark: macOS vs FlyingFox 0.27.1 (1,901 MiB/s download, 4.25x faster chunked upload, -97% peak RAM), Windows vs cpp-httplib 0.20.1 (715 MiB/s download, 6.46x faster concurrent API, -89% peak RAM), and Linux vs GNU libmicrohttpd 1.0.11 (3,750 MiB/s download, 325.6k req/s 32-client keep-alive, -57% peak RAM, -90% binary size)" />
</picture>
</div>

<details>
<summary>View exact TailHTTP loopback benchmark numbers (macOS · Windows · Linux)</summary>

| Platform & Baseline | Metric | TailHTTP | Baseline | Delta |
| --- | --- | ---: | ---: | ---: |
| **macOS** (M3 Pro, vs. FlyingFox 0.27.1) | 256 MiB Download | **1,901 MiB/s** | 1,163 MiB/s | **1.63×** |
| **macOS** | 256 MiB Upload | **1,025 MiB/s** | 528 MiB/s | **1.94×** |
| **macOS** | 64 MiB Chunked Upload | **513 MiB/s** | 121 MiB/s | **4.25×** |
| **macOS** | 256 MiB Peak RAM | **8.3 MiB** | 267.8 MiB | **-97%** |
| **macOS** | Stripped Binary | **1.47 MiB** | 2.28 MiB | **-35%** |
| **Windows** (i9-14900K, vs. cpp-httplib 0.20.1) | 256 MiB Download | **715 MiB/s** | 388 MiB/s | **1.84×** |
| **Windows** | 256 MiB Upload | **697 MiB/s** | 568 MiB/s | **1.23×** |
| **Windows** | Concurrent API + 256 MiB | **10.2k req/s** | 1.57k req/s | **6.46×** |
| **Windows** | 256 MiB Peak RAM | **30.8 MiB** | 283.4 MiB | **-89%** |
| **Windows** | 32-Client Keep-Alive | **16.8k req/s** | 14.7k req/s | **+15%** |
| **Linux** (Ryzen 5 4600H, vs. libmicrohttpd 1.0.11) | 256 MiB Download | **3,750 MiB/s** | 3,281 MiB/s | **+14%** |
| **Linux** | 256 MiB Upload | **2,929 MiB/s** | 2,561 MiB/s | **+14%** |
| **Linux** | 64 MiB Chunked Upload | **2,189 MiB/s** | 1,791 MiB/s | **+22%** |
| **Linux** | Concurrent API + 256 MiB | **216.9k req/s** | 181.7k req/s | **+19%** |
| **Linux** | 32-Client Keep-Alive (p99 0.35 vs 0.43 ms) | **325.6k req/s** | 277.7k req/s | **+17%** |
| **Linux** | 256 MiB Peak RAM | **2.62 MiB** | 6.14 MiB | **-57%** |
| **Linux** | Stripped Binary | **26.4 KiB** | 260.2 KiB | **-90%** |

</details>

<br />

## CLI & AI Agents

macOS, Windows, and Linux (Omarchy, Ubuntu, Rocky Linux / RHEL) ship a clean `tailremote` CLI with plain-text output for humans and AI agents (see [SKILL.md](SKILL.md)):

```sh
tailremote start                                           # Start host silently & print URL (Linux: tailremote up)
tailremote status                                          # URL, displays, permissions, active sessions & peers
tailremote wake <peer|mac>                                 # Wake a sleeping peer over LAN or Tailnet relay (macOS / Windows)
tailremote display add --width 1920 --height 1080 --hidpi  # Create a 2x HiDPI virtual display (macOS)
tailremote stop                                            # Stop host (Linux: systemctl --user stop tailremote-host.service)
```

<details>
<summary><b>Build from source &amp; development</b></summary>

<br />

```sh
# macOS (Swift 5.10+ / Xcode Command Line Tools)
./macos/install.sh
open ~/Applications/TailRemote.app

# Windows (CMake 3.24+ / Visual Studio 2022 Build Tools)
.\windows\build.ps1 -Architecture x64

# Omarchy / Arch Linux (CMake + Ninja + Wayland + PipeWire)
./tailrtc/scripts/build_mbedtls_min.sh
cmake -S linux -B linux/build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build linux/build

# Ubuntu (.deb), Rocky Linux / RHEL (.rpm) - RHEL: subscribed, for CodeReady Builder
sudo ./linux/packaging/install-deps.sh --with-packaging
./linux/packaging/deb/build-deb.sh    # Ubuntu  -> dist/tailremote_<ver>-1_<arch>.deb
./linux/packaging/rpm/build-rpm.sh    # Rocky / RHEL -> dist/tailremote-<ver>-1.el<N>.<arch>.rpm

# Build, package and install-test every supported distro in Docker
./scripts/test-linux-distros.sh
```

See **[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md)** for Apple notarization (`macos/release.sh`), benchmark harness, and E2E test instructions.

</details>

<br />

## Philosophy

Ubuntu (`.deb`) and Rocky Linux / RHEL (`.rpm`) packages build from source (distro packaging contributed by [SheasTech](https://github.com/sheastech)). Broader desktop support (GNOME / KDE capture) beyond wlroots compositors is next.

TailRemote is an **opinionated, open-source** (not open-contribution) project maintained clean-room, so external pull requests and suggested code patches or implementations are not needed or accepted (PRs are closed automatically). What genuinely helps is opening an [Issue](https://github.com/learnlinuxforwork/tailremote/issues) with clear bug reports and reproduction steps, test cases, real-world diagnostics (including `tailremote status`), or feature and design directions.

> **This fork:** [learnlinuxforwork/tailremote](https://github.com/learnlinuxforwork/tailremote) welcomes Issues and pull requests, especially for the Linux packaging. The auto-close workflow above runs only on the upstream repository. Anyone can fork this repo and build, test, package and release it with no upstream secrets: `scripts/test-linux-distros.sh` runs locally, and `.github/workflows/release-linux.yml` publishes the `.deb` / `.rpm` to the fork's own releases.

<br />

## Star History

<div align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://tailremote.com/api/stars.svg?theme=dark" />
  <source media="(prefers-color-scheme: light)" srcset="https://tailremote.com/api/stars.svg?theme=light" />
  <img src="https://tailremote.com/api/stars.svg?theme=dark" width="900" alt="TailRemote GitHub Star History chart" />
</picture>
</div>

<br />

## Support

If TailRemote replaced a paid remote desktop subscription or saved you a headache, consider supporting ongoing development:

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-Support%20TailRemote-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=000000)](https://buymeacoffee.com/lewisorton)

---

<div align="center">

<sub>
Licensed under <a href="LICENSE">AGPL-3.0</a> · <a href="SECURITY.md">Security</a> · <a href="THIRD_PARTY_LICENSES.md">Third-Party Licenses</a><br />
Built by <a href="https://lewiso.com/about">Lewis Orton</a> · <a href="https://x.com/mumblinglewis">X (@mumblinglewis)</a> · <a href="https://buymeacoffee.com/lewisorton">Support</a>
</sub>

</div>
