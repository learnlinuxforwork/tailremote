<div align="center">

<br />

<img src="../assets/logo.png" width="88" height="88" alt="TailRemote" />

# TailRemote

**0.5 MB 原生远程桌面（macOS · Windows · Linux: Omarchy · Ubuntu · Rocky Linux / RHEL），超低延迟、丝滑流畅，基于 Tailscale 构建。**

**[官方网站](https://tailremote.com/zh)** &nbsp;·&nbsp; **[Ubuntu / Rocky Linux / RHEL 页面](https://rdp.learnlinuxforwork.com)** &nbsp;·&nbsp; **[文档](https://tailremote.com/zh/docs)** &nbsp;·&nbsp; **[SKILL.md](../../SKILL.md)** &nbsp;·&nbsp; **[赞助支持](https://buymeacoffee.com/lewisorton)**

<sub>
<a href="../../README.md">English</a> ·
<b>简体中文</b> ·
<a href="README.zh-TW.md">繁體中文</a> ·
<a href="README.ja.md">日本語</a> ·
<a href="README.ko.md">한국어</a> ·
<a href="README.de.md">Deutsch</a> ·
<a href="README.fr.md">Français</a> ·
<a href="README.es.md">Español</a> ·
<a href="README.pt.md">Português</a>
</sub>

<br /><br />

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/hero-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="../assets/hero-light.svg" />
  <img src="../assets/hero-dark.svg" width="900" alt="TailRemote: 小于 0.5 MB 的 macOS、Windows 与 Omarchy (Arch Linux · Hyprland) 原生宿主端，通过 P2P WebRTC 向任意浏览器串流 120fps 硬件 HEVC" />
</picture>

</div>

<br />

> 现代浏览器早已原生支持 WebRTC 硬件 HEVC 解码，你的设备之间也早已有了加密的 WireGuard 隧道。但远程桌面软件依然要求你安装上百 MB 的 Electron 客户端、注册云端账号、经过第三方中转服务器。
>
> **TailRemote 就是那块缺失的 0.5 MB 原生宿主端。** 在 macOS、Windows 或 Omarchy（Arch Linux · Hyprland）上安装后，用任意电脑、iPad 或手机浏览器打开链接或扫码即可直连 - 最高 120fps，端到端 P2P。

<br />

## 快速开始

## 关于此 Fork

这是 **TailRemote** 的 [Learn Linux for Work](https://learnlinuxforwork.com) Fork。TailRemote 由 **[Lewis Orton](https://lewiso.com/about)** 创建并维护（[LewisOrton/tailremote](https://github.com/LewisOrton/tailremote)，AGPL-3.0）。其设计、原生宿主端、TailRTC、TailHTTP 和 Web 查看器均为 Lewis Orton 的作品。此 Fork 跟随上游，并加入由 [SheasTech](https://github.com/sheastech) 贡献的 Linux 发行版支持：

- **面向 Ubuntu 的 `.deb` 和面向 Rocky Linux / RHEL 的 `.rpm`**，文件布局与 Arch 包相同。
- **依赖安装脚本**（`linux/packaging/install-deps.sh`）：识别 `.deb` / `.rpm` 系列，并检查 CMake ≥ 3.20 与 OpenSSL ≥ 3。
- **软件包合规**：`lintian`（`.deb`）与 `rpmlint`（`.rpm`），包含 `tailremote(1)` 手册页、Debian changelog 和完整 RELRO。
- **Docker 测试矩阵**（`scripts/test-linux-distros.sh`）与 CI：在 Ubuntu、Rocky Linux、RHEL 以及 Debian、Fedora 上验证构建、单元测试、lint、安装与卸载。
- **加固构建修复**：支持 `_FORTIFY_SOURCE=3`（GCC 14 / EL10）构建，行为不变。
- **文档**：所有语言的 README 以及公开页面 **[rdp.learnlinuxforwork.com](https://rdp.learnlinuxforwork.com)**。

其余部分均为上游 TailRemote；macOS 和 Windows 下载保持不变。详见 [CHANGELOG.md](../../CHANGELOG.md)。

让你的 Agent 自动安装：

```text
请阅读 https://tailremote.com/SKILL.zh.md 并在这台电脑上安装 TailRemote。
```

或者，如果你更习惯传统方式：

| 平台 | 系统要求 | 直接下载 |
| :--- | :--- | :--- |
| **macOS** | macOS 13.0+ (Apple Silicon) | [TailRemote-arm64.dmg](https://github.com/LewisOrton/tailremote/releases/latest/download/TailRemote-arm64.dmg) (0.52 MB) · [R2 镜像](https://dl.tailremote.com/releases/latest/TailRemote-arm64.dmg) |
| **Windows** | Windows 10 / 11 (x64) | [TailRemote-windows-x64-setup.exe](https://github.com/LewisOrton/tailremote/releases/latest/download/TailRemote-windows-x64-setup.exe) (0.49 MB) · [便携版 .zip](https://github.com/LewisOrton/tailremote/releases/latest/download/TailRemote-windows-x64.zip) · [R2 镜像](https://dl.tailremote.com/releases/latest/TailRemote-windows-x64-setup.exe) |
| **Omarchy** | Arch Linux · Hyprland (x86_64) | [Arch `.pkg.tar.zst`](https://github.com/LewisOrton/tailremote/releases/latest) (~293 KB) · `pacman -U tailremote-*.pkg.tar.zst` |
| **Ubuntu** | `.deb` · x86_64 / arm64 · Hyprland / Sway | 从源码构建 `.deb` · `sudo apt install ./tailremote_*.deb` · [releases](https://github.com/learnlinuxforwork/tailremote/releases/latest) |
| **Rocky Linux / RHEL** | `.rpm` · x86_64 / aarch64 · Hyprland / Sway | 从源码构建 `.rpm` · `sudo dnf install ./tailremote-*.rpm` · [releases](https://github.com/learnlinuxforwork/tailremote/releases/latest) |

1. **安装宿主端** - macOS 将 **TailRemote.app** 拖入 `/Applications` 并授予**屏幕录制**与**辅助功能**权限；Windows 运行单文件安装程序（详见 [windows/README.md](../../windows/README.md)）；Omarchy（Arch Linux · Hyprland）使用 `sudo pacman -U tailremote-*.pkg.tar.zst` 安装 `.pkg.tar.zst` 包，并运行 `systemctl --user enable --now tailremote-host.service` 启用用户服务。
2. **开启 HTTPS Certificates** - 在 [Tailscale 控制台](https://login.tailscale.com/admin/dns) 开启 HTTPS 证书；或切换为**局域网 / VPN** 模式，兼容本地局域网、Headscale、NetBird、ZeroTier 或自建 WireGuard。
3. **打开即连** - 在任意浏览器访问 `https://<你的主机名>.ts.net:7443`，或直接扫描 TailRemote 窗口中的二维码；无需安装 TailRemote 观看端（Tailscale 模式需观看设备已接入 tailnet，局域网 / VPN 模式直接打开）。

**支持并经过测试的 Linux 发行版：** Omarchy / Arch Linux、**Ubuntu** (`.deb`)、**Rocky Linux / RHEL** (`.rpm`)。每个发行版都通过 [`scripts/test-linux-distros.sh`](../../scripts/test-linux-distros.sh) 在 Docker 中完成构建、`ctest` 测试、`.deb` / `.rpm` 打包，并安装到全新容器中验证。屏幕捕获和输入需要 wlroots 合成器（Hyprland、Sway）；暂不支持 GNOME 和 KDE。详见 [README.md](../../README.md#supported--tested-linux-distributions)。软件包还会通过 `lintian` / `rpmlint` 检查，并在 Debian 和 Fedora 上测试。

> **严格的 Tailscale 权限 / 防火墙：** Web 界面使用 `tcp:7443`，WebRTC 媒体使用临时点对点 UDP（`udp:*`）。请同时放行观看端到宿主端的这两个通道，避免 ICE 卡在 `checking`。

<br />

## 对比

| | **TailRemote** | TeamViewer / AnyDesk | RustDesk | Parsec | Moonlight + Sunshine |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **免装观看端（浏览器远控）** | **支持（任意浏览器）** | 网页端（需账号 / 云端） | 网页端（Pro / 预览） | 不支持 | 不支持 |
| **宿主端安装包体积** | **0.52 MB** macOS / **0.49 MB** Win / **~293 KB** Omarchy / **~280 KB** Ubuntu `.deb` / **~285-305 KB** Rocky · RHEL `.rpm` | ~100-200 MB+ | ~20-40 MB | ~25-70 MB | ~40-100+ MB |
| **无厂商中转、无付费墙** | **支持**（AGPL-3.0，Tailscale / 局域网） | 不支持（弹窗 / 付费） | 自建或公共中转 | 需账号 / Warp 付费 | **支持**（局域网 / VPN） |
| **最高 120fps 硬件 HEVC** | **支持** | 不支持（偏办公帧率） | 部分支持 | **支持** | **支持** |
| **虚拟显示器 + 匹配分辨率** | **支持**（原生 / 一键 VDD） | 受限 / 付费 | 需手动配置 | 付费（Warp） | 需手动配置 |
| **远程解锁（锁屏 / UAC）** | **支持**（原生守护服务） | **支持** | **支持** | 受限 | **支持** |
| **Agent 友好 CLI + `SKILL.md`** | **支持** | 不支持 | 不支持 | 不支持 | 不支持 |
| **零门槛协助非技术用户** | 不支持（需 Tailscale 或局域网/VPN） | **支持** | **支持** | 需账号 | 不支持（局域网 / VPN） |
| **Linux 宿主端** | **支持**（Omarchy / Arch · Ubuntu (.deb) · Rocky Linux / RHEL (.rpm)） | **支持** | **支持** | 仅客户端 | **支持** |
| **HDR / 4:4:4 / 手柄串流** | 不支持（专注 4:2:0 SDR 桌面） | 不支持 | 不支持 | **支持**（4:4:4 付费） | **支持** |

<br />

## 技术架构

<div align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/arch-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="../assets/arch-light.svg" />
  <img src="../assets/arch-dark.svg" width="900" alt="TailRemote 零中转 P2P 架构：任意浏览器通过 Tailscale WireGuard 或局域网以 WebRTC DTLS/SRTP 直连 macOS、Windows 或 Omarchy 宿主端，无需云端中转服务器" />
</picture>
<br /><br />
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/stack-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="../assets/stack-light.svg" />
  <img src="../assets/stack-dark.svg" width="900" alt="TailRemote 无框架原生软件架构：采用 ScreenCaptureKit、DXGI 与 Hyprland 抓屏，VideoToolbox、NVENC/AMF/QSV 与 VA-API 硬件 HEVC 编码及自研 TailRTC，不依赖 Electron 或 Qt" />
</picture>
</div>

<br />

- **自研纯 C WebRTC 引擎（`TailRTC`）** - 以精巧的 C11 协议栈（[`tailrtc/`](../../tailrtc/README.md)）替代庞大的 Google `libwebrtc`，支持硬件 HEVC/H.264 视频（`VideoToolbox`、NVENC、AMF、QuickSync、VA-API）、Opus 音频（macOS 使用 Apple `AudioToolbox`，Windows 与 Linux 使用内置 `TailOpus`）、拥塞控制与数据通道，将签名后的 macOS `.dmg` 压到 **`0.52 MB`**。
- **零框架原生宿主端** - 直接基于操作系统原生 API 编写：macOS 为纯 AppKit + `Network.framework`，Windows 为纯 Win32/Direct2D + Winsock2（`0.49 MB` 安装器），Omarchy（`Arch Linux · Hyprland`，`~293 KB` `.pkg.tar.zst` 包）内置纯 C11 原生 Wayland Hub 界面、PipeWire 音频、Wayland 输入与剪贴板、自动亮屏与防休眠以及网络唤醒（Wake-on-LAN）。无 WebView、无 FFmpeg、无第三方运行时 DLL。
- **为桌面与触控而生** - macOS 与 Windows 自动以无边框独立应用窗口打开，Omarchy 提供原生 Wayland Hub 界面；手机与平板端提供流畅本地光标、支持单手按住滑动拖拽的悬浮触控栏、随系统自适应的修饰键（`⌘ ⌃ ⌥ ⇧` / `Ctrl Win Alt`）、**`Maxxing`** / **`Data Saver`** 串流模式以及三区拖拽文件传输（**下载**、**桌面**、**剪贴板**）。
- **虚拟显示器与远程解锁** - 无头 Mac 原生创建 HiDPI Retina 虚拟屏，Windows 一键安装开源虚拟显示器驱动（带 SHA-256 校验），Omarchy 支持 Hyprland 无头虚拟显示器（`--headless`），并通过极简仅本地监听的 `SMAppService` LaunchDaemon / Windows Service 支持锁屏与 UAC 远程输入。

<br />

## CLI 与 AI Agent 自动化

macOS、Windows 和 Omarchy 均内置纯文本输出的 `tailremote` CLI，方便人与 AI Agent 直接读取（完整 Agent 指引见 [SKILL.md](../../SKILL.md)）：

```sh
tailremote start                                           # 静默启动宿主端并输出访问链接 (Omarchy: tailremote up)
tailremote status                                          # 查询链接、显示器、权限、会话与在线节点
tailremote wake <peer|mac>                                 # 通过局域网或 Tailnet 中继唤醒休眠节点 (macOS / Windows)
tailremote display add --width 1920 --height 1080 --hidpi  # 创建 2x HiDPI 虚拟显示器 (macOS)
tailremote stop                                            # 停止宿主端 (Omarchy: systemctl --user stop tailremote-host.service)
```

<details>
<summary><b>从源码构建与开发</b></summary>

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
# Ubuntu (`.deb`), Rocky Linux / RHEL (`.rpm`)
sudo ./linux/packaging/install-deps.sh --with-packaging
./linux/packaging/deb/build-deb.sh    # Ubuntu       -> dist/*.deb
./linux/packaging/rpm/build-rpm.sh    # Rocky / RHEL -> dist/*.rpm
./scripts/test-linux-distros.sh       # Docker: build, test, package, install
```

Apple 公证（`macos/release.sh`）、基准测试与端到端测试指南见 **[docs/DEVELOPMENT.md](../DEVELOPMENT.md)**。

</details>

<br />

## 理念与路线

下一步将在 Omarchy / Hyprland 之外扩展对更多 Linux 桌面环境的支持。

TailRemote 是一个**有主见的开源（非开放贡献）项目**，代码库采用洁净室方式维护，因此不需要也不接受外部 Pull Request 以及代码补丁或实现建议（外部 PR 会自动关闭）。真正有帮助的参与方式是提交 [Issue](https://github.com/learnlinuxforwork/tailremote/issues)，提供清晰的 Bug 报告与复现步骤、测试用例、真实环境诊断信息（如 `tailremote status`）或功能与设计方向建议。

> **此 Fork：** [learnlinuxforwork/tailremote](https://github.com/learnlinuxforwork/tailremote) 欢迎 Issue 和 Pull Request；自动关闭 PR 的流程只在上游仓库运行。

> **网络安全：** Learn Linux for Work 于 2026-12-15 审查并扫描了此 Fork。未发现后门；已修复一个其他本地用户可接管桌面的问题（Linux，Tailscale 模式）、编译器加固缺失以及三个较小的 CI 问题。详情：[Cybersecurity](https://github.com/learnlinuxforwork/tailremote#cybersecurity)

<br />

## 赞助支持

如果 TailRemote 帮你省下了远控会员费或解决了痛点，欢迎请作者喝杯咖啡，支持后续开发：

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-Support%20TailRemote-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=000000)](https://buymeacoffee.com/lewisorton)

---

<div align="center">

<sub>
基于 <a href="../../LICENSE">AGPL-3.0</a> 协议开源 · <a href="../../SECURITY.md">安全策略</a> · <a href="../../THIRD_PARTY_LICENSES.md">第三方许可</a><br />
由 <a href="https://lewiso.com/about">Lewis Orton</a> 构建 · <a href="https://buymeacoffee.com/lewisorton">赞助支持</a>
</sub>

</div>
