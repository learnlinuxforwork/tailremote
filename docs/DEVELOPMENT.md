# Development, Packaging & Testing

This document covers building TailRemote from source, signing/notarizing macOS releases, and running end-to-end tests.

---

## Build from Source

### macOS
Requires Xcode Command Line Tools (Swift 5.10+) on Apple Silicon (macOS 13.0+):

```sh
./macos/install.sh
open ~/Applications/TailRemote.app
```

This builds `TailRemote.app`, installs it to `~/Applications/TailRemote.app`, and symlinks the CLI to `/opt/homebrew/bin/tailremote`.

Settings are persisted in `~/Library/Application Support/TailRemote/settings.json`.

### Windows
Requires CMake 3.24+ and Visual Studio 2022 Build Tools. See [windows/README.md](../windows/README.md) for full Windows setup and build instructions:

```powershell
.\windows\build.ps1 -Architecture x64
```

### Omarchy / Arch Linux
Requires CMake, Ninja, GCC, `wayland`, `wayland-protocols`, `libpipewire`, `wl-clipboard`, and `curl`:

```sh
./tailrtc/scripts/build_mbedtls_min.sh
cmake -S linux -B linux/build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build linux/build
ctest --test-dir linux/build --output-on-failure
```

### Ubuntu (`.deb`), Rocky Linux / RHEL (`.rpm`)
`install-deps.sh` detects the `.deb` (Ubuntu / Debian family) or `.rpm` (Rocky Linux / RHEL family) toolchain from `/etc/os-release` (`ID` / `ID_LIKE`, not release numbers), checks CMake ≥ 3.20 and OpenSSL ≥ 3, enables CRB / CodeReady Builder on EL, and installs the build dependencies (RHEL must be subscribed). The packaging scripts build in Release, run `ctest`, and write the package to `dist/` (version from the newest `CHANGELOG.md` heading, or `TAILREMOTE_VERSION`):

```sh
sudo ./linux/packaging/install-deps.sh --with-packaging
./linux/packaging/deb/build-deb.sh    # Ubuntu   -> dist/tailremote_<ver>-1_<arch>.deb
./linux/packaging/rpm/build-rpm.sh    # Rocky / RHEL -> dist/tailremote-<ver>-1.el<N>.<arch>.rpm
```

To build, test, package and install-test all of them in Docker (Ubuntu 26.04, Rocky 9/10, RHEL UBI 9/10), with a pass/fail table and logs under `dist/distro-test/`:

```sh
./scripts/test-linux-distros.sh              # all targets
./scripts/test-linux-distros.sh rocky-10     # one target
PLATFORM=linux/amd64 ./scripts/test-linux-distros.sh   # force x86_64 (native x86_64 hosts; under Apple Silicon emulation tar / rpm2archive can fail with "Cannot stat: Function not implemented", so rely on CI for x86_64 there)
```

**Releasing and signing.** Run the *Release Linux packages (.deb / .rpm)* workflow (`gh workflow run release-linux.yml -f tag=v<version>-llfw.<n>`). If the repository has `SIGNING_KEY` (ASCII-armored GPG private key) and `SIGNING_PASSPHRASE` secrets, `linux/packaging/sign-packages.sh` signs the packages and `SHA256SUMS.txt`; a fork can use its own key, or no secrets to publish unsigned. To sign locally: `SIGNING_KEY="$(gpg --armor --export-secret-keys <FPR>)" SIGNING_PASSPHRASE=... linux/packaging/sign-packages.sh <dir>` (needs `gpg`, `rpmsign`, `debsigs`). Check downloads with `linux/packaging/verify-packages.sh <dir|files>`: it passes only for packages signed by the key pinned in `linux/packaging/SIGNING-KEY-FINGERPRINT`. A fork that signs with its own key gets its own `RPM-GPG-KEY-<fingerprint>` and release notes naming its signer.

### Slim WebRTC Source Build (macOS Benchmark / Receiver Harness Only)
Production macOS, Windows, and Linux builds use the in-tree C `tailrtc/` engine. If you want to run the macOS head-to-head `MediaTransport` benchmark against libwebrtc M158 as a reference receiver:

```sh
# macOS: build slim WebRTC.xcframework for the reference receiver / benchmark harness
./scripts/webrtc/build-macos.sh
TAILREMOTE_WEBRTC_LOCAL_PATH=/path/to/WebRTC.xcframework swift test --package-path macos
```

---

## Packaging & Notarization (macOS Release)

To build a signed `.dmg` and `.zip` for distribution (requires a `Developer ID Application` certificate):

```sh
# One-time setup for Apple notarization credentials
xcrun notarytool store-credentials tailremote \
  --apple-id <your-apple-id> \
  --team-id <YOUR_TEAM_ID> \
  --password <app-specific-password>

# Build, sign with hardened runtime, notarize, and staple
NOTARY_PROFILE=tailremote ./macos/release.sh
```

Output artifacts are written to `macos/dist/`.

---

## End-to-End Tests

With a virtual display active on macOS, run the visual input fixture on the host:

```sh
swift tests/e2e/input-fixture.swift
```

On the viewer machine (Chrome + Node.js 22+):

```sh
HEADED=1 node tests/e2e/viewer.mjs "$HOST_URL/display/virtual" --fixture
```
