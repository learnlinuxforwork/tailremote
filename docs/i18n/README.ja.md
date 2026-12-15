<div align="center">

<br />

<img src="../assets/logo.png" width="88" height="88" alt="TailRemote" />

# TailRemote

**0.5 MB ネイティブリモートデスクトップ（macOS · Windows · Linux: Omarchy · Ubuntu · Rocky Linux / RHEL）、超低遅延・滑らか、Tailscale ベース。**

**[ウェブサイト](https://tailremote.com/ja)** &nbsp;·&nbsp; **[Ubuntu / Rocky Linux / RHEL ページ](https://rdp.learnlinuxforwork.com)** &nbsp;·&nbsp; **[ドキュメント](https://tailremote.com/ja/docs)** &nbsp;·&nbsp; **[SKILL.md](../../SKILL.md)** &nbsp;·&nbsp; **[サポート](https://buymeacoffee.com/lewisorton)**

<sub>
<a href="../../README.md">English</a> ·
<a href="README.zh-CN.md">简体中文</a> ·
<a href="README.zh-TW.md">繁體中文</a> ·
<b>日本語</b> ·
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
  <img src="../assets/hero-dark.svg" width="900" alt="TailRemote: 0.5 MB 未満の macOS・Windows・Omarchy (Arch Linux · Hyprland) ネイティブホストから最大 120fps ハードウェア HEVC を P2P WebRTC で任意のブラウザへ配信" />
</picture>

</div>

<br />

> 現代のブラウザはすでに WebRTC 上でハードウェア HEVC デコードに対応し、端末間には暗号化された WireGuard トンネルがあります。それでも従来のリモートデスクトップは、100 MB の Electron クライアントやクラウドアカウント、第三者リレーを要求します。
>
> **TailRemote は、そこに欠けていた 0.5 MB のネイティブホストです。** macOS、Windows、または Omarchy（Arch Linux · Hyprland）に導入し、PC・iPad・スマートフォンのブラウザでリンクを開くか QR コードを読み取るだけで、最大 120fps の P2P 接続が始まります。

<br />

## クイックスタート

## このフォークについて

これは **TailRemote** の [Learn Linux for Work](https://learnlinuxforwork.com) フォークです。TailRemote は **[Lewis Orton](https://lewiso.com/about)** が開発・保守しています（[LewisOrton/tailremote](https://github.com/LewisOrton/tailremote)、AGPL-3.0）。設計、ネイティブホスト、TailRTC、TailHTTP、Web ビューアはすべて Lewis Orton によるものです。このフォークは upstream に追従し、[SheasTech](https://github.com/sheastech) が提供した Linux ディストリビューション対応を追加しています：

- **Ubuntu 向け `.deb` と Rocky Linux / RHEL 向け `.rpm`**（Arch パッケージと同じファイル構成）。
- **依存関係インストーラー**（`linux/packaging/install-deps.sh`）：`.deb` / `.rpm` 系を検出し、CMake ≥ 3.20 と OpenSSL ≥ 3 を確認します。
- **パッケージ準拠**：`lintian`（`.deb`）と `rpmlint`（`.rpm`）。`tailremote(1)` マニュアル、Debian changelog、フル RELRO を含みます。
- **Docker テストマトリクス**（`scripts/test-linux-distros.sh`）と CI：Ubuntu、Rocky Linux、RHEL に加え Debian と Fedora で、ビルド・ユニットテスト・lint・インストール・削除を検証します。
- **ハードニングビルドの修正**：`_FORTIFY_SOURCE=3`（GCC 14 / EL10）でビルド可能に。動作の変更はありません。
- **ドキュメント**：全言語の README と公開ページ **[rdp.learnlinuxforwork.com](https://rdp.learnlinuxforwork.com)**。

それ以外はすべて upstream の TailRemote です。macOS と Windows のダウンロードは変わりません。詳細は [CHANGELOG.md](../../CHANGELOG.md) を参照してください。

Agent にインストールを任せる：

```text
https://tailremote.com/SKILL.md を読んで、このマシンに TailRemote をインストールしてください。
```

従来の手順で手動インストールする場合：

| プラットフォーム | 要件 | 直接ダウンロード |
| :--- | :--- | :--- |
| **macOS** | macOS 13.0+ (Apple Silicon) | [TailRemote-arm64.dmg](https://github.com/LewisOrton/tailremote/releases/latest/download/TailRemote-arm64.dmg) (0.52 MB) · [R2 ミラー](https://dl.tailremote.com/releases/latest/TailRemote-arm64.dmg) |
| **Windows** | Windows 10 / 11 (x64) | [TailRemote-windows-x64-setup.exe](https://github.com/LewisOrton/tailremote/releases/latest/download/TailRemote-windows-x64-setup.exe) (0.49 MB) · [ポータブル .zip](https://github.com/LewisOrton/tailremote/releases/latest/download/TailRemote-windows-x64.zip) · [R2 ミラー](https://dl.tailremote.com/releases/latest/TailRemote-windows-x64-setup.exe) |
| **Omarchy** | Arch Linux · Hyprland (x86_64) | [Arch `.pkg.tar.zst`](https://github.com/LewisOrton/tailremote/releases/latest) (~293 KB) · `pacman -U tailremote-*.pkg.tar.zst` |
| **Ubuntu** | `.deb` · x86_64 / arm64 · Hyprland / Sway | ソースから `.deb` をビルド · `sudo apt install ./tailremote_*.deb` · [releases](https://github.com/learnlinuxforwork/tailremote/releases/latest) |
| **Rocky Linux / RHEL** | `.rpm` · x86_64 / aarch64 · Hyprland / Sway | ソースから `.rpm` をビルド · `sudo dnf install ./tailremote-*.rpm` · [releases](https://github.com/learnlinuxforwork/tailremote/releases/latest) |

1. **ホストを導入** - macOS では **TailRemote.app** を `/Applications` にドラッグして**画面収録**と**アクセシビリティ**を許可します。Windows では単一ファイルインストーラを実行します（詳細は [windows/README.md](../../windows/README.md)）。Omarchy（Arch Linux · Hyprland）では `sudo pacman -U tailremote-*.pkg.tar.zst` で `.pkg.tar.zst` パッケージをインストールし、`systemctl --user enable --now tailremote-host.service` でユーザーサービスを有効化します。
2. **HTTPS Certificates を有効化** - [Tailscale 管理コンソール](https://login.tailscale.com/admin/dns) で HTTPS 証明書を有効にするか、TailRemote を **LAN / VPN** モードへ切り替えます（ローカル LAN、Headscale、NetBird、ZeroTier、カスタム WireGuard 対応）。
3. **接続** - 任意のブラウザで `https://<your-machine>.ts.net:7443` を開くか、TailRemote ウィンドウの QR コードを読み取ります。TailRemote ビューアアプリは不要です（Tailscale モードでは閲覧端末が tailnet に接続済みである必要があり、LAN / VPN モードではそのまま開けます）。

**対応・検証済みの Linux ディストリビューション：** Omarchy / Arch Linux、**Ubuntu** (`.deb`)、**Rocky Linux / RHEL** (`.rpm`)。各ディストリビューションは [`scripts/test-linux-distros.sh`](../../scripts/test-linux-distros.sh) により Docker 上でビルド、`ctest` によるテスト、`.deb` / `.rpm` へのパッケージ化、新しいコンテナへのインストールまで検証しています。画面キャプチャと入力には wlroots 系コンポジター（Hyprland、Sway）が必要です。GNOME と KDE は未対応です。詳細は [README.md](../../README.md#supported--tested-linux-distributions) を参照してください。パッケージは `lintian` / `rpmlint` でも検証し、Debian と Fedora でもテストしています。

> **厳格な Tailscale ACL / ファイアウォール環境:** Web UI は `tcp:7443` を、WebRTC メディアは動的な P2P UDP（`udp:*`）を使用します。ICE が `checking` で止まらないよう、ビューアからホストへの両方の通信を許可してください。

<br />

## 比較

| | **TailRemote** | TeamViewer / AnyDesk | RustDesk | Parsec | Moonlight + Sunshine |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **ブラウザ操作（クライアント不要）** | **対応（任意ブラウザ）** | Web（アカウント / クラウド必須） | Web（Pro / プレビュー） | 非対応 | 非対応 |
| **ホスト容量** | **0.52 MB** macOS / **0.49 MB** Win / **~293 KB** Omarchy / **~280 KB** Ubuntu `.deb` / **~285-305 KB** Rocky · RHEL `.rpm` | ~100-200 MB+ | ~20-40 MB | ~25-70 MB | ~40-100+ MB |
| **ベンダー中継・課金壁なし** | **対応**（AGPL-3.0 / Tailscale・LAN） | 非対応（商用制限・有料） | 自前構築または中継 | アカウント / Warp 有料 | **対応**（LAN / VPN） |
| **最大 120fps ハードウェア HEVC** | **対応** | 非対応（オフィス向け） | 一部対応 | **対応** | **対応** |
| **仮想ディスプレイ + 解像度一致** | **対応**（ネイティブ / 1クリック VDD） | 制限あり / 有料 | 手動設定 | 有料（Warp） | 手動設定 |
| **ロック画面 / UAC リモート解除** | **対応**（ネイティブサービス） | **対応** | **対応** | 制限あり | **対応** |
| **Agent 対応 CLI + `SKILL.md`** | **対応** | 非対応 | 非対応 | 非対応 | 非対応 |
| **非技術者向けアドホック支援** | 非対応（Tailscale または LAN/VPN 必須） | **対応** | **対応** | アカウント必須 | 非対応（LAN / VPN） |
| **Linux ホスト** | **対応**（Omarchy / Arch · Ubuntu (.deb) · Rocky Linux / RHEL (.rpm)） | **対応** | **対応** | クライアントのみ | **対応** |
| **HDR / 4:4:4 / ゲームパッド** | 非対応（4:2:0 SDR デスクトップ向け） | 非対応 | 非対応 | **対応**（4:4:4 有料） | **対応** |

<br />

## 技術アーキテクチャ

<div align="center">
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/arch-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="../assets/arch-light.svg" />
  <img src="../assets/arch-dark.svg" width="900" alt="TailRemote ゼロリレー P2P アーキテクチャ：任意のブラウザから Tailscale WireGuard または LAN 経由で macOS・Windows・Omarchy ホストへ WebRTC DTLS/SRTP で直接接続" />
</picture>
<br /><br />
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/stack-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="../assets/stack-light.svg" />
  <img src="../assets/stack-dark.svg" width="900" alt="TailRemote ゼロフレームワーク・ネイティブ構成：ScreenCaptureKit・DXGI・Hyprland キャプチャ、VideoToolbox・NVENC/AMF/QSV・VA-API ハードウェア HEVC、独自 TailRTC を採用（Electron / Qt 不使用）" />
</picture>
</div>

<br />

- **独自の純 C WebRTC エンジン（`TailRTC`）** - 巨大な Google `libwebrtc` を小型の C11 スタック（[`tailrtc/`](../../tailrtc/README.md)）で置き換え、ハードウェア HEVC/H.264（`VideoToolbox`、NVENC、AMF、QuickSync、VA-API）、Opus 音声（macOS は Apple `AudioToolbox`、Windows・Linux は内蔵 `TailOpus`）、輻輳制御、データチャネルをサポート。署名済み macOS `.dmg` を **`0.52 MB`** に抑えます。
- **フレームワーク非依存のネイティブホスト** - OS API に直接記述：macOS は純 AppKit + `Network.framework`、Windows は純 Win32/Direct2D + Winsock2（`0.49 MB` インストーラ）、Omarchy（`Arch Linux · Hyprland`、`~293 KB` `.pkg.tar.zst` パッケージ）は純 C11 ネイティブ Wayland Hub UI、PipeWire 音声、Wayland 入力・クリップボード、自動ディスプレイ復帰＆スリープ抑止、Wake-on-LAN を実装。WebView・FFmpeg・外部 DLL は一切不要です。
- **デスクトップとタッチの両方に最適化** - macOS・Windows ではフレームレスな独立アプリウィンドウ、Omarchy ではネイティブ Wayland Hub UI で動作。スマートフォン・タブレットでは滑らかなローカルカーソル、片手でホールド＆スライドドラッグできるフローティングタッチ操作、OS 連動修飾キー（`⌘ ⌃ ⌥ ⇧` / `Ctrl Win Alt`）、**`Maxxing`** / **`Data Saver`** ストリームモード、3 ゾーンのドラッグ＆ドロップ転送（**ダウンロード**、**デスクトップ**、**クリップボード**）を提供します。
- **仮想ディスプレイとリモートロック解除** - ヘッドレス Mac でネイティブ HiDPI Retina 仮想ディスプレイを生成し、Windows では SHA-256 検証付きでオープンソース VDD を 1 クリック導入、Omarchy では Hyprland ヘッドレス仮想ディスプレイ（`--headless`）に対応。ロック画面・UAC 入力はローカル専用の極小 `SMAppService` LaunchDaemon / Windows サービスで安全に処理します。

<br />

## CLI と AI Agent 自動化

macOS・Windows・Omarchy のすべてで、人間にも AI エージェントにも読みやすいプレーンテキスト出力の `tailremote` CLI を同梱しています（詳細は [SKILL.md](../../SKILL.md)）：

```sh
tailremote start                                           # ホストをサイレント起動して URL を表示 (Omarchy: tailremote up)
tailremote status                                          # URL・ディスプレイ・権限・セッション・ピア一覧を表示
tailremote wake <peer|mac>                                 # LAN または Tailnet リレー経由でスリープ中のピアを起動 (macOS / Windows)
tailremote display add --width 1920 --height 1080 --hidpi  # 2x HiDPI 仮想ディスプレイを作成 (macOS)
tailremote stop                                            # ホストを停止 (Omarchy: systemctl --user stop tailremote-host.service)
```

<details>
<summary><b>ソースからのビルドと開発</b></summary>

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

Apple 公証（`macos/release.sh`）、ベンチマーク、E2E テスト手順は **[docs/DEVELOPMENT.md](../DEVELOPMENT.md)** を参照してください。

</details>

<br />

## 設計思想とロードマップ

次は Omarchy / Hyprland 以外のより幅広い Linux デスクトップ環境への対応を予定しています。

TailRemote はクリーンルーム方式で開発している **opinionated なオープンソース（オープンコントリビューションではない）プロジェクト**のため、外部からの Pull Request やコードパッチ・実装案は不要かつ受け付けていません（外部 PR は自動でクローズされます）。再現手順付きの明確なバグ報告、テストケース、`tailremote status` を含む実環境での診断情報、機能や設計の方向性に関する提案を [Issue](https://github.com/learnlinuxforwork/tailremote/issues) でお寄せいただけると大きな助けになります。

> **このフォーク：** [learnlinuxforwork/tailremote](https://github.com/learnlinuxforwork/tailremote) では Issue とプルリクエストを歓迎します。PR の自動クローズは upstream リポジトリでのみ動作します。

> **サイバーセキュリティ：** Learn Linux for Work は 2026-12-15 にこのフォークをレビュー・スキャンしました。バックドアは見つかりませんでした。他のローカルユーザーによる乗っ取り（Linux、Tailscale モード）、コンパイラ強化の不足、CI の軽微な問題 3 件を修正しました。詳細：[Cybersecurity](https://github.com/learnlinuxforwork/tailremote#cybersecurity)

<br />

## サポート

TailRemote が有料リモートデスクトップの代わりになったり日々の作業に役立ったら、今後の開発を応援していただけると嬉しいです：

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-Support%20TailRemote-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=000000)](https://buymeacoffee.com/lewisorton)

---

<div align="center">

<sub>
<a href="../../LICENSE">AGPL-3.0</a> ライセンス · <a href="../../SECURITY.md">セキュリティ</a> · <a href="../../THIRD_PARTY_LICENSES.md">サードパーティライセンス</a><br />
Built by <a href="https://lewiso.com/about">Lewis Orton</a> · <a href="https://buymeacoffee.com/lewisorton">サポート</a>
</sub>

</div>
