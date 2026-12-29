---
tags:
  - Awesome
---

# Browser Awesome

- https://inappbrowser.com/
  - 检测应用内 webview 注入的 内容
  - [iOS Privacy: Announcing InAppBrowser.com - see what JavaScript commands get injected through an in-app browser](https://krausefx.com/blog/announcing-inappbrowsercom-see-what-javascript-commands-get-executed-in-an-in-app-browser)
- [fipso/ccurl.sh](https://github.com/fipso/ccurl.sh)
  - curl 使用 Chrome 的 cookie
- [browserless](https://github.com/browserless/browserless)
  - SSPLv1, TS
  - Browswe as a Service
- [BrowserBox/BrowserBox](https://github.com/BrowserBox/BrowserBox)
  - AGPLv3, JS
  - 在服务端运行 浏览器，嵌入 iframe
  - RBI - remote browser isolation
- 参考
  - [fathyb/carbonyl](https://github.com/fathyb/carbonyl)
    - BSD-3-Clause, Rust, Chromium
    - 在终端渲染 Chromium 页面，而非只显示网页文本；上游最近一次推送在 2024 年。
- [gotenberg/gotenberg](https://github.com/gotenberg/gotenberg)
  - Web -> PDF
  - MIT
- Extensions
  - https://extension.js.org/

## Browser Automation

- [puppeteer/puppeteer](https://github.com/puppeteer/puppeteer)
- [Microsoft/playwright](https://github.com/Microsoft/playwright)
  - 统一 API 支持 Chromium, Firefox, WebKit
- [Kaliiiiiiiiii-Vinyzu/patchright](https://github.com/Kaliiiiiiiiii-Vinyzu/patchright)
  - 基于 playwright
  - 增加补丁避免被检测
- [vercel-labs/agent-browser](https://github.com/vercel-labs/agent-browser)
  - Apache-2.0, TS, Rust
  - Browser automation CLI for AI agents
- [matthewmueller/x-ray](https://github.com/matthewmueller/x-ray)
  - web scraper
- [segmentio/nightmare](https://github.com/segmentio/nightmare)
  - 基于 Electron
- [AutomaApp/automa](https://github.com/AutomaApp/automa)
  - AGPL, Automa Commercial License, Vue+JS
  - browser extension for automating your browser by connecting blocks
- CDP -> WebDriver BiDi
  - https://developer.chrome.com/blog/webdriver-bidi
  - bi-directional communication
- [w3c/webdriver-bidi](https://github.com/w3c/webdriver-bidi)
- WebDriver Classic vs BiDi
- https://www.w3.org/groups/wg/browser-tools-testing/
- https://bit.ly/wbidi-wpt

## puppeteer awesome

- [berstend/puppeteer-extra](https://github.com/berstend/puppeteer-extra)
- [prasanaworld/puppeteer-screen-recorder](https://github.com/prasanaworld/puppeteer-screen-recorder)
  - CDP 录制视频

## extensions

- https://developer.mozilla.org/en-US/docs/Mozilla/Add-ons/WebExtensions
- userscript
  - [violentmonkey/violentmonkey](https://github.com/violentmonkey/violentmonkey)
  - https://greasyfork.org/
    - 豆瓣资源下载大师
      - https://greasyfork.org/zh-CN/scripts/329484
    - 万能验证码自动输入
      - https://greasyfork.org/zh-CN/scripts/418942
  - Greasemonkey
    - [Greasemonkey Manual:API](https://wiki.greasespot.net/Greasemonkey_Manual:API)

## playwright

https://playwright.dev/docs/codegen

- 参考
  - [Playwright v1.27.0](https://github.com/microsoft/playwright/releases/tag/v1.27.0)：新增 `getByRole`、`getByLabel` 等 locator API，也可用于 Locator、FrameLocator 和 Frame。

# FAQ

## playwright vs puppeteer
