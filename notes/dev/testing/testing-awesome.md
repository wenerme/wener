---
tags:
  - Topic
---

# Testing

- MicroBenchmark
- Benchmark/压力测试
- 功能测试
- E2E
  - [tester-army/e2e](https://github.com/tester-army/e2e)
    - Web 和移动应用的端到端测试框架
    - 将自然语言操作与定位器、断言结合，支持动作记录与重放
    - Web 基于 Playwright，移动端覆盖 iOS / Android
    - 提供 CLI、测试运行器和 MCP 接口
- 拨测
- Service
  - https://httpbin.org/
  - https://webhook.site/
  - 参考
    - [Netflix/pollyjs](https://github.com/Netflix/pollyjs)
      - Apache-2.0, JavaScript
      - 在浏览器或 Node.js 的测试中录制、回放或替换 HTTP 响应，以减少对真实后端的依赖；保存录制件前应去掉凭据和敏感数据。
- [locustio/locust](https://github.com/locustio/locust)
  - MIT, Python
  - WebUI
- [mcollina/autocannon](https://github.com/mcollina/autocannon)
  - MIT, Node.js
  - HTTP/1.1
- [wg/wrk](https://github.com/wg/wrk)
  - Apache-2.0, C, LuaJIT
- [giltene/wrk2](https://github.com/giltene/wrk2)
  - Apache-2.0, C
- [artilleryio/artillery](https://github.com/artilleryio/artillery)
  - MPLv2, Node.js
- Reports
  - CTRF - Common Test Report Format
    - Unified JSON Test Report With Seamless Developer Tool Integration
    - https://ctrf.io/
- [mobile-dev-inc/Maestro](https://github.com/mobile-dev-inc/Maestro)
  - Apache-2.0, Kotlin
  - Painless E2E Automation for Mobile and Web
- https://github.com/Geisterhand-io
  - macOS, Windows, Linux, MCP
  - LLM-powered desktop automation
  - System.Windows.Automation
- Examples
  - [fastify/benchmarks](https://github.com/fastify/benchmarks)
- 参考
  - [apiaryio/dredd](https://github.com/apiaryio/dredd)
    - MIT, JavaScript
    - 根据 API 描述验证后端响应；支持 API Blueprint 和 OpenAPI 2，OpenAPI 3 支持为实验性。
  - [mapbox/pixelmatch](https://github.com/mapbox/pixelmatch)
    - ISC, JavaScript
    - 对原始像素数组做感知颜色差异比较，可生成 diff 图，默认忽略检测到的抗锯齿像素；支持 Node.js 和浏览器。
    - `threshold` 是单像素颜色差异阈值，不是整图允许差异比例。
  - [rsmbl/Resemble.js](https://github.com/rsmbl/Resemble.js)
    - MIT, JavaScript
    - 比较图像差异，支持忽略抗锯齿和指定比较区域。
  - [gemini-testing/looks-same](https://github.com/gemini-testing/looks-same)
    - MIT, JavaScript, Node.js
    - 考虑人眼颜色感知的 PNG 图像对比，适合视觉回归测试

## Android

- [selendroid/selendroid](https://github.com/selendroid/selendroid)

## iOS

- [google/EarlGrey](https://github.com/google/EarlGrey)
  - iOS UI Automation Test Framework

## Windows

- System.Windows.Automation
- https://github.com/FlaUI/FlaUI

## macOS

- Apple Accessibility API
