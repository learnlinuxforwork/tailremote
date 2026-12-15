# TailRemote Linux host RPM for Rocky Linux 9/10+ and RHEL 9/10+.
# Built by linux/packaging/rpm/build-rpm.sh from the git checkout
# (pass --define "_tailremote_src /path/to/checkout").

%global debug_package %{nil}
%global _tailremote_src %{?_tailremote_src}%{!?_tailremote_src:%{_sourcedir}/tailremote}

Name:           tailremote
Version:        %{?tr_version}%{!?tr_version:0.0.0}
Release:        1%{?dist}
Summary:        Pure-C11 remote desktop host for Wayland over Tailscale and LAN
License:        AGPL-3.0-only
URL:            https://github.com/learnlinuxforwork/tailremote
Packager:       SheasTech <shea@sheastech.io>

BuildRequires:  gcc
BuildRequires:  cmake >= 3.20
BuildRequires:  pkgconfig(wayland-client)
BuildRequires:  pkgconfig(wayland-protocols)
BuildRequires:  wayland-devel
BuildRequires:  pkgconfig(libpipewire-0.3)
BuildRequires:  pkgconfig(openssl) >= 3.0
BuildRequires:  python3
BuildRequires:  systemd-rpm-macros

Recommends:     wl-clipboard
Recommends:     curl
Suggests:       tailscale
Suggests:       libnotify

%description
TailRemote streams a Hyprland or Sway Wayland desktop to any browser with
hardware HEVC/H.264 over peer-to-peer WebRTC, via Tailscale or LAN/VPN.

%build
gen=Ninja
command -v ninja >/dev/null 2>&1 || command -v ninja-build >/dev/null 2>&1 || gen="Unix Makefiles"
# Distro hardening flags (%%optflags: stack protector, _FORTIFY_SOURCE, ...);
# EL9 does not set them automatically.
%set_build_flags
export LDFLAGS="${LDFLAGS:-} -pie -Wl,-z,relro -Wl,-z,now"
cmake -S %{_tailremote_src}/linux -B build -G "$gen" \
    -DCMAKE_BUILD_TYPE=Release -DTAILREMOTE_VERSION=%{version} \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON
cmake --build build --parallel

%check
ctest --test-dir build --output-on-failure

%install
%{_tailremote_src}/linux/packaging/stage-install.sh build %{buildroot}

%post
echo "==> Enable the user service with: systemctl --user enable --now tailremote-host.service"

%files
%license %{_datadir}/licenses/%{name}/LICENSE
%{_bindir}/tailremote
%{_userunitdir}/tailremote-host.service
%{_datadir}/applications/tailremote.desktop
%{_datadir}/tailremote/
%{_datadir}/icons/hicolor/scalable/apps/tailremote.svg
%{_datadir}/icons/hicolor/180x180/apps/tailremote.png
%{_mandir}/man1/tailremote.1*

%changelog
* Mon Dec 14 2026 SheasTech <shea@sheastech.io> - %{version}-1
- RPM packaging for Rocky Linux and RHEL 9/10+
