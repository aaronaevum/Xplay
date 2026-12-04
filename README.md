# Xplay

An independent, unofficial iOS companion app for [OpenXPlay](https://github.com/OpenXPlay/OpenXPlay) — the project that brings CarPlay to Android head units that can't install apps, by showing CarPlay through software the head unit already has.

**This app does not play or receive CarPlay itself.** OpenXPlay's relay (an Android app, or a small Linux device such as a UFI003) serves a web admin page on port **6975** for Wi-Fi setup, iPhone pairing, output selection and Carlink pairing. This companion simply helps you reach that page from your iPhone: enter the relay's address, check it is reachable on your LAN, and open the admin page in-app. A built-in offline guide summarises the routes, relay platforms and output options.

Quick start upstream: <https://openxplay.org/quick-start>

## Features

- **Home screen (v0.2.0)** — a 1:1 replica of the official OpenXPlay iPhone app's main interface: session id, AI答疑 / 反馈问题 / settings shortcuts, Wi-Fi status pill, FAQ ticker, the CarLife scheme card with 无线（旧版）/ 无线（新版）/ 有线 mode switch, connection status, the iPhone Bluetooth-audio tip card, and the bottom 停止 button.
- **返回所有方案** — switch the scheme between CarLife, 浏览器 (Web) and Carlink.
- **AI答疑** — offline guide: two routes (iPhone direct, beta / Relay), relay platforms (Android app / Linux devices), outputs (Web browser / Carlink, experimental / Cast, planned), and the 4 setup steps, with links to the quick start and every upstream repo.
- **Relay admin** — the relay's 6975 web admin page in an in-app `WKWebView`, with back / forward / reload / open-in-Safari (relay address entry and reachability check are kept in the Connect screen).
- **Connection log sharing (v0.3.0)** — the app keeps a local log of launches, scheme/mode switches and start/stop events. If a CarLife connection misbehaves, 反馈问题 → “把连接日志发到仓库（AI 修复）” opens a prefilled issue in this repo carrying the log, for AI-assisted diagnosis and repair. The log never leaves the phone unless the user taps that button.

## What it is NOT

- Not a CarPlay receiver — it does not receive or decode a CarPlay stream.
- No MFi / CarPlay entitlement, and none is needed.
- It does not modify, flash or install anything on your head unit.

## Build locally

Requires Xcode 15+ on macOS.

```sh
open OpenXPlayCompanion.xcodeproj
# or, from the command line:
xcodebuild -project OpenXPlayCompanion.xcodeproj -scheme OpenXPlayCompanion \
  -destination 'generic/platform=iOS' build
```

- iOS 16 deployment target, native SwiftUI, bundle id `cc.aaronlx.openxplaycompanion` (a placeholder — change it to your own before signing).
- Verify the project file references before building: `python3 scripts/check-xcode-project.py`
- Regenerate the app icon: `python3 scripts/generate-icon.py` (needs Pillow).

## Get the unsigned IPA from GitHub Actions

Push to `main` (or run the workflow manually) and the **Build unsigned IPA** workflow on `macos-latest` builds with code signing disabled and uploads an artifact named `openxplay-companion-unsigned-ipa` containing `OpenXPlayCompanion-unsigned.ipa`.

## Signing note

The IPA from CI is **unsigned**. To install it you must sign it yourself — for example with your own Apple ID / development team in Xcode, or with AltStore / SideStore. Free (personal team) signing **expires after 7 days**, after which the app must be re-signed / refreshed.

## Upstream credits

Based on the documented architecture of the OpenXPlay project:

- [OpenXPlay/OpenXPlay](https://github.com/OpenXPlay/OpenXPlay) — overview
- [OpenXPlay/OpenXPlay-Relay](https://github.com/OpenXPlay/OpenXPlay-Relay) — Android app & Linux relay
- [OpenXPlay/OpenXPlay-Stream](https://github.com/OpenXPlay/OpenXPlay-Stream) — Web / Carlink / Cast outputs
- [OpenXPlay/OpenXPlay-Hardware](https://github.com/OpenXPlay/OpenXPlay-Hardware) — device support files
- [OpenXPlay/OpenXPlay-Flasher](https://github.com/OpenXPlay/OpenXPlay-Flasher) — flasher tool
- [OpenXPlay/OpenXPlay-Web-Plugins](https://github.com/OpenXPlay/OpenXPlay-Web-Plugins) — web receiver plugins
- [OpenXPlay/OpenXPlay-DiPlay](https://github.com/OpenXPlay/OpenXPlay-DiPlay) — DiPlay

## Licence

MIT — see [LICENSE](LICENSE). Copyright (c) Xplay contributors.

CarPlay is a trademark of Apple Inc. This independent project is not affiliated with, endorsed or certified by Apple Inc. or by the OpenXPlay project.

---

# Xplay（简体中文）

一个独立的、非官方的 iOS 辅助 App，配合 [OpenXPlay](https://github.com/OpenXPlay/OpenXPlay) 使用——OpenXPlay 让无法安装应用的安卓车机通过车机自带的软件用上 CarPlay。

**本 App 本身不接收、不播放 CarPlay。** OpenXPlay 中继（一台运行 Android 应用的设备，或 UFI003 这类 Linux 小设备）会在 **6975 端口**提供一个网页管理页，用于 Wi-Fi 设置、iPhone 配对、输出选择和 Carlink 配对。本 App 帮你从 iPhone 找到并打开这个管理页：填中继地址、检查局域网连通性、在 App 内打开管理页；指南内容离线内置。

上游快速开始：<https://openxplay.org/quick-start>

## 功能

- **主界面（v0.2.0）**：一比一复刻官方 OpenXPlay iPhone App 的主界面：左上角会话 ID、AI答疑 / 反馈问题 / 设置入口、Wi-Fi 状态胶囊、常见问题条、CarLife 方案大卡片（无线（旧版）/ 无线（新版）/ 有线切换）、连接状态、iPhone 蓝牙音源提示卡，以及底部「停止」按钮。
- **返回所有方案**：在 CarLife、浏览器（Web）、Carlink 之间切换方案。
- **AI答疑**：离线说明两条路线（iPhone 直连 Beta / 中继）、中继平台（Android 应用 / Linux 小设备）、输出方式（Web 浏览器 / Carlink 实验中 / 投屏规划中）和 4 步设置流程，并附快速开始与各上游仓库链接。
- **中继管理**：在 App 内用 WKWebView 打开中继 6975 管理页，带后退 / 前进 / 刷新 / 用 Safari 打开。

## 它不是什么

- 不是 CarPlay 接收端：不接收、不解码 CarPlay 画面。
- 没有 MFi / CarPlay 授权或 entitlement，也不需要。
- 不修改车机：不刷机、不往车机上装任何东西。

## 本地构建

需要 macOS + Xcode 15 以上。打开 `OpenXPlayCompanion.xcodeproj` 即可构建；iOS 16 起，纯 SwiftUI。Bundle ID `cc.aaronlx.openxplaycompanion` 是占位符，签名安装前请改成你自己的。

构建前可自检工程引用：`python3 scripts/check-xcode-project.py`；重新生成图标：`python3 scripts/generate-icon.py`（需要 Pillow）。

## 从 GitHub Actions 拿未签名 IPA

推送到 `main`（或手动运行）后，**Build unsigned IPA** 工作流会在 macos-latest 上以关闭签名的方式构建，并上传名为 `openxplay-companion-unsigned-ipa` 的 artifact，里面是 `OpenXPlayCompanion-unsigned.ipa`。

## 签名说明

CI 产出的 IPA 是**未签名**的，安装前必须自己签名：用你自己的 Apple ID / 开发团队在 Xcode 里签，或用 AltStore / SideStore 签。免费个人团队签名 **7 天过期**，过期后需要重新签名 / 刷新。

## 许可与商标

MIT 许可证，见 [LICENSE](LICENSE)，版权归 Xplay contributors 所有。

CarPlay 是 Apple Inc. 的商标。本项目是独立项目，与 Apple 及 OpenXPlay 项目均无隶属、背书或认证关系。
