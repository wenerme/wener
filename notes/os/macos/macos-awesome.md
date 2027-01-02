---
title: macOS Awesome
tags:
  - Awesome
---

# macOS Awesome

- Package Manager
  - [brew](./brew.md)
  - [spack](https://github.com/spack/spack)
    - MIT, Apache-2.0, Python
  - macports
- macOS Download
  - macOS High Sierra 10.13.6
    - 2021-09-10 00:56:45
    - 安装需要修改日期 例如 2018
    - https://archive.org/download/macOS.High.Sierra.10.13.6
  - [ninxsoft/Mist](https://github.com/ninxsoft/Mist)
    - MIT, Swift
    - Mac utility that automatically downloads macOS Firmwares / Installers.
  - https://mrmacintosh.com/
    - [How to Download macOS](https://mrmacintosh.com/how-to-download-macos-catalina-mojave-or-high-sierra-full-installers/)
- Remote Login
  - RustDesk
  - [FineDot](https://finedot.app/zh/)
    - 原生 Apple Silicon Mac-to-Mac 远程桌面（macOS 15+），支持 4:2:2 10-bit 清晰文字、最高 120 Hz 滚屏、本地/远端原生输入法与局域网/Tailscale 端到端加密直连（无云中继）。
- Alfred
- 版本
  - Chrome macOS 12+
  - orbstack macOS 13+

```bash
# 获取系统版本
sw_vers
```

---

- https://github.com/jaywcjlove/awesome-mac
- https://www.torrentmac.net/
- Notification / Automation
  - [vjeantet/alerter](https://github.com/vjeantet/alerter)
    - macOS 命令行通知工具，支持发送用户提醒通知。
  - [openclaw/Peekaboo](https://github.com/openclaw/Peekaboo)
    - macOS 截图 CLI 与可选 MCP server，供 AI Agent 捕获屏幕和应用。

## System

- [Hammerspoon/hammerspoon](https://github.com/Hammerspoon/hammerspoon)
  - MIT, ObjC,Lua
  - Lua 自动化框架
- [sindresorhus/quick-look-plugins](https://github.com/sindresorhus/quick-look-plugins)
- [dreampiggy/AVIFQuickLook](https://github.com/dreampiggy/AVIFQuickLook)
- [remko/qlmka](https://github.com/remko/qlmka)
  - Quick Look plugin for Matroska `.mka`
- [openairplay/airplay2-receiver](https://github.com/openairplay/airplay2-receiver)
  - AirPlay 2 Receiver
- [sparkle-project/Sparkle](https://github.com/sparkle-project/Sparkle)
  - 应用自动升级框架
- 输入法
  - 参考
    - [qingjian-team/qingjian](https://github.com/qingjian-team/qingjian)
      - GPL-3.0, Rust
      - 青简输入法，支持双拼、五笔和端侧整句；macOS 版目前是测试版，其他平台能力见[平台差异](https://qingjian.app/docs/platforms/differences)。
    - [cjpais/Handy](https://github.com/cjpais/Handy)
      - MIT, Rust
      - 本地语音输入，按快捷键录音、离线转写，再把文本粘贴到当前输入框。

## Apps

- 参考
  - [divamgupta/diffusionbee-stable-diffusion-ui](https://github.com/divamgupta/diffusionbee-stable-diffusion-ui)
    - AGPL-3.0, JavaScript
    - 在 Mac 本地运行 Stable Diffusion 的图形界面。
- [peetzweg/opendisplay](https://github.com/peetzweg/opendisplay)
  - 将 iPhone、iPad 或另一台 Mac 用作 Mac 的扩展显示器，免费开源。
- [Tencent/lemon-cleaner](https://github.com/Tencent/lemon-cleaner)
- [Kevin-De-Koninck/Clean-Me](https://github.com/Kevin-De-Koninck/Clean-Me)
- https://shottr.cc/
  - 多功能截屏软件
  - OCR, 长截图, 画笔, 标注, 标尺, 颜色拾取器
- [ospfranco/sol](https://github.com/ospfranco/sol)
  - MacOS launcher & command palette
- [mas-cli/mas](https://github.com/mas-cli/mas)
  - 命令行安装 App Store 应用
  - `brew install mas`
- 破解

## Command Line

- [moretension/duti](https://github.com/moretension/duti)
  - 命令行工具，配置扩展关联应用

## Misc

- [Inspecting Web Views in macOS](https://blog.jim-nielsen.com/2022/inspecting-web-views-in-macos/)
  - [HN](https://news.ycombinator.com/item?id=30648424)

```bash
defaults write NSGlobalDomain WebKitDeveloperExtras -bool true
defaults write -g WebKitDeveloperExtras -bool YES
```

## Notification

```bash
# Apple 自带
osascript -e 'display notification "通知内容" with title "标题" subtitle "副标题" sound name "Crystal"'

# 如果安装了快捷指令 app -> 快捷指令名
shortcuts run "Notify" <<< "这是通知内容"

# brew install terminal-notifier
terminal-notifier -title "标题" -message "内容" -open "http://google.com" -bundleID "com.apple.Terminal"

alerter -title "标题" -message "内容" -actions "接受","拒绝"

notificator --title "标题" --text "内容"
```

- https://github.com/saihgupr/NotifiCLI
