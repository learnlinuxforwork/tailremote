# Changelog

All notable changes to TailRemote are documented in this file.
Each release section is the single source of truth for GitHub Release notes (extracted via `python3 scripts/extract-changelog.py <version>`).

## Unreleased

### Highlights
- **Ubuntu (`.deb`) and Rocky Linux / RHEL (`.rpm`) support** (contributed by [SheasTech](https://github.com/sheastech)): The Linux host now builds, tests and packages as a `.deb` for Ubuntu and an `.rpm` for Rocky Linux / RHEL, alongside Arch / Omarchy. Support follows the package format, not specific releases. Adds `linux/packaging/install-deps.sh` (detects the `.deb` / `.rpm` family from `ID` / `ID_LIKE`, checks CMake ≥ 3.20 and OpenSSL ≥ 3), `linux/packaging/deb/build-deb.sh`, `linux/packaging/rpm/tailremote.spec` + `build-rpm.sh`, a Docker build-and-install matrix (`scripts/test-linux-distros.sh`) and a matching CI job. Screen capture and input still require a wlroots compositor (Hyprland, Sway).
- **Tested distro matrix**: Ubuntu (`.deb`) and Rocky Linux / RHEL (`.rpm`) - tested on Ubuntu 26.04, Rocky Linux 9 and 10, RHEL UBI 9 and 10, plus Debian 13 and Fedora as extra `.deb` / `.rpm` checks - each pass build, the full `ctest` suite, packaging, lint, a clean install, `tailremote --version`, file and shared-library checks, and package removal. Package sizes: `.deb` ~280 KB, `.rpm` ~285-305 KB.
- **Public page**: [rdp.learnlinuxforwork.com](https://rdp.learnlinuxforwork.com) (GitHub Pages from `site/`, deployed by `.github/workflows/pages.yml`) covers install, supported and tested distros, and build steps for Ubuntu (`.deb`) and Rocky Linux / RHEL (`.rpm`).
- **Package compliance**: `.deb` packages pass `lintian` with no errors or warnings (Debian changelog, `tailremote(1)` man page, relative icon symlinks, full RELRO); `.rpm` packages pass `rpmlint` with no errors.
- **Signed Linux releases**: `.github/workflows/release-linux.yml` builds, lints and install-tests the `.deb` / `.rpm` for x86_64 and arm64 and publishes them to this repository's releases. With the `SIGNING_KEY` / `SIGNING_PASSPHRASE` secrets set `linux/packaging/sign-packages.sh` signs the `.rpm` (embedded GPG signature), the `.deb` (debsigs origin signature) and `SHA256SUMS.txt` with the Learn Linux for Work key (fingerprint `9A12 5A76 883E 5BD8 21EF  E88C E986 2746 AD86 F3A7`, public key at `linux/packaging/RPM-GPG-KEY-learnlinuxforwork`). The key's fingerprint is pinned in `linux/packaging/SIGNING-KEY-FINGERPRINT`, and `linux/packaging/verify-packages.sh` accepts a package only if it verifies against that exact key: anything modified after signing fails, and anything re-signed is reported as signed by someone else. Forks can sign with their own key (labelled as theirs, never as Learn Linux for Work) or publish unsigned; the official repository refuses to publish unless the pinned key signed. Signed macOS, Windows and Arch builds still come from the upstream release. The packages are provided as-is, without warranty or support ([Terms & Conditions](https://www.learnlinuxforwork.com/terms)).
- **Self-contained fork**: Issues, security advisories, Linux download links, the systemd unit's `Documentation=`, and the PKGBUILD `url` now point at this repository. The auto-close-PR workflow runs only on the upstream repository.
- **Documentation**: README (all Linux sections, install table, new *Supported & tested Linux distributions* section), all eight translated READMEs, `SKILL.md`, `docs/DEVELOPMENT.md`, `SECURITY.md` and the TailRTC README now cover Ubuntu, Rocky Linux and RHEL. The `tailremote --help` banner lists the supported distros.

### Security
- **Cybersecurity review** ([README](README.md#cybersecurity)): Learn Linux for Work reviewed and scanned the fork. No backdoors were found.
- **Local-user desktop takeover fixed (High, Linux, Tailscale mode)**: TailHTTP now accepts a loopback connection only if its exact `ESTABLISHED` 4-tuple in `/proc/net/tcp` is owned by root (`tailscaled`) or by the user running TailRemote. Before this, any local account could forge `X-Forwarded-For` / `Host` and control the logged-in user's desktop, clipboard and files.
- **Compiler hardening on every package**: the Debian-built `.deb` and the EL9 `.rpm` were missing a stack canary and `_FORTIFY_SOURCE`. `build-deb.sh` now uses `dpkg-buildflags` and the spec uses `%set_build_flags`, and checksec confirms full RELRO, canary, NX, PIE and FORTIFY on all packages.
- **CI hardening**: release-workflow inputs move to `env:` with validation (template injection), every action is pinned to a commit SHA, and `persist-credentials: false` is set on every checkout.
- **Tooling**: `scripts/security-scan.sh` (gitleaks, semgrep, cppcheck, `-fanalyzer`, shellcheck, actionlint, zizmor, checksec, ASan/UBSan, libFuzzer), fuzz harnesses in `tests/fuzz/`, and `.gitleaksignore` for test fixtures.

### Fixes
- **Linux build with `_FORTIFY_SOURCE=3` (GCC 14 / EL10)**: Made the `/dev/urandom` read bound explicit in `tr_host_generate_random_hex` so hardened distro builds no longer fail on a false-positive `-Werror=stringop-overflow` (no behaviour change).

## v2.1.0 (2026-12-15)

### Highlights
- **Faster trans-Pacific WAN and Wi-Fi frame pacing**: Aligned Windows and macOS capture cadence with RTT-adaptive playout delay, PeakConstrainedVBR, and congestion pacing for smoother 60 fps browser streaming with zero freezes.
- **Windows Ctrl+Alt+Del (SAS) support**: Added a Ctrl+Alt+Del button in the viewer toolbar backed by the Windows Remote Unlock service (#24, #51).
- **Native file drag-and-drop and Linux Direct Network persistence**: Improved macOS/Windows drop-target handling and native drag injection, plus Linux Direct Network persistence, Wake-on-LAN relay, and XDG Omarchy theme support.
- **Linux system OpenSSL 3 and leaner binaries**: Switched Linux `tailrtc` builds to system OpenSSL 3 with leaner macOS, Windows, and Arch Linux packages.
- **Signed installer sizes**: macOS `.dmg` `540 KB` (`522 KB` `.tar.xz` OTA), Windows `setup.exe` `512 KB`, Arch Linux `.pkg.tar.zst` `258 KB`.

### Fixes
- **macOS self-updater bundle validation**: Resolve symlinks via `realpath` and verify bundle ID and app structure before replacing the installed app (#27), and fix menu bar update click handling (#19).
- **Linux Xwayland startup crash**: Added XKB lock indicator definitions to the Linux virtual keyboard keymap so `fcitx5` and Xwayland no longer crash on host startup (#30).
- **Windows lock screen and display switching**: Respawn the Windows capture thread on secure desktop switches (#33), preserve virtual display refresh rate across mode changes, and keep WebRTC sessions connected during display mode switches (#42).
- **Direct Network adapter ranking**: Prioritize physical LAN interfaces over virtual/host-only adapters on Windows and exclude `198.18.0.0/15` on macOS (#38).
- **Notch-aware Match Screen and display mode sync**: Use usable fullscreen viewport dimensions on notched MacBooks (#40) and prevent stale status refreshes from overwriting applied display modes.
- **Input and wake reliability**: Forward mouse Back/Forward side buttons instead of triggering browser navigation (#25), preserve physical key forwarding with active CJK IMEs (#26), and recover macOS capture cleanly after sleep/wake.
- **Release pipeline hardening**: Pin build tool and action versions and restrict release asset overwrites to drafts (#56).

## v2.0.0 (2026-12-12)

### Highlights
- **Native Linux / Omarchy (Arch Linux & Hyprland) host**: Pure-C11 host packaged as a `~293 KB` Arch `.pkg.tar.zst` with a native Wayland control panel, hardware VA-API (AMD & Intel) and NVENC H.264/HEVC encoding, PipeWire Opus stereo audio, virtual displays, Wayland drag-and-drop and clipboard sync, automatic DPMS display wake and sleep inhibit, Wake-on-LAN (`/api/wake`), and automatic `ufw` `tailscale0` rule setup on package install.
- **Cross-platform file drag-and-drop & clipboard polish**: Seamless file drag-and-drop, file-manager drop targeting, and clipboard sync across macOS, Windows, and Linux.
- **Streaming, TailHTTP & visual polish**: Streaming and latency improvements, TailHTTP static file and bundled web asset optimizations, automatic system and browser language detection across all 9 locales, updated 3D app icons, and mobile touch viewer refinements (one-handed mouse dock hold-and-slide drag, responsive dock scaling, grouped arrow keys, **Maxxing** and **Data Saver** stream modes, and compact WebRTC stats in **Copy for AI** diagnostics).
- **Reliability & updates**: Windows GPU-less VM software capture and H.264 fallback, more reliable automatic Windows Firewall setup across all network profiles, independent per-platform update version tracking, and improved Hub window stability across platforms.

## v1.2.2 (2026-12-10)

### Fixes
- **macOS launch crash fix**: Fixed an Objective-C runtime crash (`SIGABRT`) that could occur when opening or resizing the TailRemote Hub window in `v1.2.1`. Windows binaries are unchanged from the signed `v1.2.1` release.

## v1.2.1 (2026-12-10)

### Highlights
- **Both installers back under 500 KB**: Trimmed binary and packaging overhead across both platforms and added a strict `< 500 KB` CI size gate on every release.
- **Windows hardware encoder sharpness & bitrate control**: Improved NVIDIA NVENC, Intel Quick Sync, and AMD AMF rate control and post-scroll text refinement across 1080p, 1440p, and 4K.
- **High-RTT weak-network recovery**: Improved TailRTC congestion recovery, NACK/RTX pacing, and static-frame refinement on 150-240 ms links.

### Fixes
- **macOS Spaces & Mission Control shortcuts (#14)**: Preserved native CoreGraphics arrow and function key classification flags so `Ctrl+Arrow` switches Spaces and triggers Mission Control reliably from remote browsers.
- **Windows hybrid-GPU Remote Unlock Lock Screen (#16)**: Hardened secure desktop capture with cross-adapter DXGI output fallback and a safe secure-desktop fallback path on hybrid-GPU laptops running in SYSTEM service mode.

## v1.2.0 (2026-12-10)

### Highlights
- **Razor-sharp 1440p60 / 4K60 text clarity & weak-network recovery**: Overhauled TailRTC pacing, congestion recovery, and post-scroll refinement across macOS and Windows. Cuts 1440p60 HEVC full p99 latency by 85% (17.2 ms vs. 113.0 ms), cuts 4K60 HEVC CPU usage by 50%, snaps dense text sharp within half a second of stopping, and keeps high-RTT / lossy links crisp and responsive.
- **Wake-on-LAN & Tailnet relay wake**: Wake sleeping machines on your LAN directly from the macOS/Windows panel, browser viewer, or `tailremote wake` CLI, automatically relaying magic packets through any online peer on the same network.
- **Self-contained Windows `TailOpus` (128 kbps) & `MiniQr`**: Replaced third-party `libopus` and `qrcodegen` with zero-dependency in-tree encoders for cleaner 128 kbps stereo audio and a leaner Windows host.
- **Folder drag-and-drop & instant clipboard transfer**: Drop full folders recursively with independent transfer jobs, live progress queue, and immediate remote clipboard upload.
- **Windows HDR-to-SDR tone-mapping**: Automatically captures Windows HDR desktops in FP16 and tone-maps to BT.709 SDR so colors stay accurate instead of washed out.
- **Chrome-first frameless Connect**: Clicking Connect on macOS or Windows now prioritizes Chrome (`--app` frameless window) for the best WebRTC hardware HEVC experience, falling back cleanly to Edge, Brave, or the system browser.

### Fixes
- **Non-US keyboards & dead keys**: Inject Windows Set-1 hardware scan codes and forward dead keys accurately across international layouts.
- **Windows reliability**: Skip background Tailscale peer discovery in LAN-only mode (#8), fix WGC `FrameArrivedHandler` COM marshaling (#10), accept Tailscale `/subproc` in non-elevated Serve checks (#11), and fix Win10 WGC stalls and cross-GPU readback.
- **Web & mobile viewer**: Click-to-expand top bar, 120s auto-reconnect across host reboots, iPad Safari pinch-zoom and Magic Keyboard cursor fixes, Android Chrome tab-switcher zoom preservation, English-only diagnostic telemetry, and hardened viewer state transitions.
- **macOS virtual displays & viewport scaling**: Retry virtual display activation cleanly and cap ScreenCaptureKit capture size to the viewer's physical display resolution.
- **Release integrity**: Added SLSA build-provenance attestations and pinned all release workflow actions to immutable commit SHAs.

## v1.1.0 (2026-12-08)

### Highlights
- **Both installers under 500 KB**: Offloaded DTLS/SRTP crypto to native OS libraries (`CommonCrypto`/`Security.framework` on macOS, Windows CNG on Windows), trimmed DTLS client code and unused dependencies, bringing both signed installers below 500 KB (macOS notarized `.dmg` 474 KB, Windows EV-signed `setup.exe` 484 KB, `TailRemote.exe` under 1 MB).
- **10-byte binary input protocol**: Replaced JSON on the high-frequency mouse, wheel, and keyboard DataChannel hot path with fixed-size binary frames (-92% payload size).
- **Streamlined zero-JSON CLI**: Removed `--json`, `devices`, and `open` (run `tailremote` with no arguments to open the window). `tailremote status` now expands version, displays, active sessions, and Tailnet peers in one plain-text view, and `tailremote update` upgrades in place.

### Fixes
- **Android Chrome + Retina macOS**: Probe and upgrade HEVC `level-id` so Android Chrome no longer clamps Retina Mac capture down to 922x598.
- **Windows audio**: Auto-reopen WASAPI loopback on `AUDCLNT_E_DEVICE_INVALIDATED` (display wake / resolution switch) and keep web Sound button state in sync.
- **macOS**: Fixed background Tailscale peer refresh flicker in LAN-only Direct Network mode (#8).
- **Windows**: Fixed physical display adapter resolution via CCD on hybrid-GPU laptops (#7).
- **Windows**: Direct-launch the user's default browser via `AssocQueryStringW(ASSOCF_IS_PROTOCOL)` to avoid the Windows 11 "Select an app to open this 'https' link" prompt with Firefox and other non-Chromium browsers.
- **macOS & Windows**: Added a brief grace window on wake / network switch so transient Tailscale blips do not flash disconnect errors.
- **Web**: Stripped dangling `<link rel="modulepreload">` tags from release bundles (eliminating console 404s on load).

## v1.0.2 (2026-12-07)

### Highlights
- **Instant sharp Frame 0 & overhauled congestion control**: 12 Mbps LAN startup with crisp idle keyframes on macOS, 72% lower P95 queue delay, and eliminated 4K semi-idle bitrate starvation.
- **Native image & rich HTML clipboard**: Preserved images and rich HTML across macOS, Windows, and web viewer paste without breaking remote clipboard ownership.
- **One-click "Copy for AI" troubleshooting**: Concise plain-language error cards across macOS, Windows, and web with a sanitized diagnostic bundle referencing `SKILL.md`.

### Fixes
- **macOS & Web**: Fixed >4K Retina codec negotiation so high-DPI displays no longer fall back to 720p.
- **Windows**: Fixed Tailscale Serve 403 errors for non-admin users via Win32 SCM status checks and `net.selfIps`.
- **Windows**: Restored the fullscreen button in Chromium `--app=` standalone windows and replaced raster badges with crisp Direct2D vectors.
- **macOS**: Handled stale `/usr/local/bin/tailscale` wrapper scripts cleanly.

## v1.0.1 (2026-12-07)

### Highlights
- **Lower end-to-end latency**: Decoupled A/V sync, 1 ms Windows capture/pacing, and split hover mouse movement onto an unreliable unordered DataChannel (`PR-SCTP`) to eliminate head-of-line blocking on lossy Wi-Fi.
- **Smarter large-file transfer pacing**: Dynamically throttles HTTP file uploads (`HTTPTransferPacer`) when TailRTC GCC detects congestion during an active desktop session, restoring full speed once clear.
- **Native image & file paste**: Browser `paste` event now handles images (including TIFF) and Finder/Explorer file paste cleanly.

### Fixes
- **Web**: Instant sharp recovery when returning to a backgrounded browser tab or macOS fullscreen Space.
- **macOS**: Fixed bottom-bar updater layout bounce and refreshed `latest.json` before retrying failed updates.

## v1.0.0 (2026-12-06)

### Highlights
- **Custom pure-C WebRTC engine (`TailRTC`)**: Hardware-accelerated HEVC/H.264 video (`VideoToolbox`, NVENC, AMF, QuickSync), Opus audio, congestion control, and data channels with zero `libwebrtc` dependency.
- **Zero-framework native hosts**: Pure AppKit + `Network.framework` (`TailHTTP`) on macOS (signed & notarized `.dmg`), and pure Win32/Direct2D + Winsock2 (`TailHTTP`) on Windows (GlobalSign EV-signed installer).
- **In-session hot display switching & virtual displays**: Native HiDPI virtual displays on headless Macs, 1-click signed virtual display driver on Windows, and seamless display switching without reconnecting.
- **Desktop & touch viewer**: Frameless desktop app window, GPU local cursor and touch dock on phones/tablets, 3-zone drag-and-drop file transfer, and optional Lock Screen / UAC unlock helper.
- **CLI & AI agent ready**: `tailremote` CLI and `SKILL.md`.
