---
title: Electron Awesome
tags:
  - Awesome
---

# Electron Awesome

- [sindresorhus/awesome-electron](https://github.com/sindresorhus/awesome-electron)

## starter

- 参考
  - [saltyshiomix/nextron](https://github.com/saltyshiomix/nextron)
    - MIT, TypeScript
    - 使用 Next.js 和 Electron 构建桌面应用；生产构建通过静态导出供 Electron 加载。
- [electron/fiddle](https://github.com/electron/fiddle)
  - MIT, TypeScript
  - 创建和运行小型 Electron 实验，可选择 Electron 版本。
- [electron-userland/electron-forge](https://github.com/electron-userland/electron-forge)
- [electron-react-boilerplate/electron-react-boilerplate](https://github.com/electron-react-boilerplate/electron-react-boilerplate)
  - 3.0 还没发布，建议使用 next 分支
  - eslint 继承 [electron-react-boilerplate/eslint-config-erb](https://github.com/electron-react-boilerplate/eslint-config-erb)
    - 默认配置限制很多
  - [配置 tailwindcss](https://github.com/electron-react-boilerplate/electron-react-boilerplate/issues/2915#issuecomment-872494555)
  - webpack 构建 **超级慢**
- [electron/electron-quick-start-typescript](https://github.com/electron/electron-quick-start-typescript)
- [electron/electron-quick-start](https://github.com/electron/electron-quick-start)
- [cawa-93/vite-electron-builder](https://github.com/cawa-93/vite-electron-builder)

## 学习参考

- [hokein/electron-sample-apps](https://github.com/hokein/electron-sample-apps)
- [hokein/electron-screen-recorder](https://github.com/hokein/electron-screen-recorder)
- Browser - 推荐使用 BrowserView 实现, 避免 webview
  - [wexond/browser-base](https://github.com/wexond/browser-base)
  - [beakerbrowser/beaker](https://github.com/beakerbrowser/beaker)
  - [Create a Browser with React.js and Electron](https://javascript.plainenglish.io/d75f30b6bcec)
  - [pfrazee/electron-browser](https://github.com/pfrazee/electron-browser)
  - [hulufei/electron-as-browser](https://github.com/hulufei/electron-as-browser)
  - [adamschwartz/chrome-tabs](https://github.com/adamschwartz/chrome-tabs)
    Chrome tab 样式

## UI

- [maxogden/menubar](https://github.com/maxogden/menubar)
  - 菜单栏应用
- [gabrielbull/react-desktop](https://github.com/gabrielbull/react-desktop)
  macOS + Windows 10 UI
- [kapetan/titlebar](https://github.com/kapetan/titlebar)
  macOS title bar
- [wexond/browser-base](https://github.com/wexond/browser-base)

## Library

- [sindresorhus/electron-store](https://github.com/sindresorhus/electron-store)
  - MIT, JavaScript
  - 将应用设置和状态持久化到 JSON 文件；推荐在主进程使用，通过 IPC 暴露给渲染进程。
- [cliqz-oss/adblocker](https://github.com/cliqz-oss/adblocker)
  embeddable adblocker
  - MPL-2.0
- [pubkey/rxdb](https://github.com/pubkey/rxdb)

## 精选应用

- [Beaker](https://github.com/beakerbrowser/beaker) - Browser with peer-to-peer web protocols.
- [Hyper](https://github.com/zeit/hyper) - Terminal.
- [WebTorrent](https://github.com/feross/webtorrent-app) - Streaming torrent client.
- [Kap](https://github.com/wulkano/kap) - Screen recorder with GIF support.
- 参考
  - [minbrowser/min](https://github.com/minbrowser/min)
    - Apache-2.0, JavaScript, Electron
    - 简洁的桌面浏览器，标签可按任务分组，并提供内置追踪器拦截与阅读模式。
- [SpaceRadar](https://github.com/zz85/space-radar) - Interactive disk space and memory visualization.
- [Atom](https://github.com/atom/atom) - Code editor.
- [Visual Studio Code](https://github.com/Microsoft/vscode) - Cross-platform IDE.
- [Wexond](https://github.com/sential/wexond) - Web browser with material UI and extensions API.
- [Foundry376/Mailspring](https://github.com/Foundry376/Mailspring)
  Mail client
  - GPL-3.0
- [agalwood/Motrix](https://github.com/agalwood/Motrix)
  Download manager
- [alibaba/lightproxy](https://github.com/alibaba/lightproxy)
  Web debugging proxy
- [geeeeeeeeek/electronic-wechat](https://github.com/geeeeeeeeek/electronic-wechat)
  macOS 微信 - 停止开发
  - MIT
- [Kong/insomnia](https://github.com/Kong/insomnia)
  API Client and Design Platform for GraphQL, REST and gRPC
  - MIT
- [hql287/Manta](https://github.com/hql287/Manta)
  invoicing - 停止开发
  - LGPL-3.0
- [madisvain/upcount](https://github.com/madisvain/upcount)
  Invoicing
  - GPL-3.0
- [marktext/marktext](https://github.com/marktext/marktext)
  Markdown editor
  - MIT, Vue

## Tools

- [electron-userland/electron-builder](https://github.com/electron-userland/electron-builder)
  - 打包代码为应用
- [electron/electron-rebuild](https://github.com/electron/electron-rebuild)
  rebuilds native Node.js modules against the Electron Node.js version

## Misc

- [nativefier/nativefier](https://github.com/nativefier/nativefier)
  - Web 转 Electron 应用
