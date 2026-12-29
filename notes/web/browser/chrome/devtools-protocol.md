---
title: DevTool Protocol
---

# DevTool Protocol

- https://chromedevtools.github.io/devtools-protocol/
- `--remote-debugging-port=9222`
- 参考
  - [cyrus-and/chrome-remote-interface](https://github.com/cyrus-and/chrome-remote-interface)
    - MIT, JavaScript, Node.js
    - CDP 客户端；支持多种协议实现，但目标支持的协议方法因实现而异。
  - [wendigo/chrome-protocol-proxy](https://github.com/wendigo/chrome-protocol-proxy)
    - MIT, Go
    - 在 CDP 客户端与 Chrome 之间转发调试连接，用于观察协议通信。

```bash
chrome --headless --remote-debugging-port=9222 --disable-infobars --disable-dev-shm-usage --no-sandbox --user-data-dir=$PWD/chrome --profile-directory=Default --remote-allow-origins='*'

curl http://localhost:9222/json
curl http://localhost:9222/session
```

```json
[
  {
    "description": "",
    "devtoolsFrontendUrl": "/devtools/inspector.html?ws=127.0.0.1:53430/devtools/page/<ID>",
    "id": "<ID>",
    "title": "New Tab",
    "type": "page",
    "url": "chrome://newtab/",
    "webSocketDebuggerUrl": "ws://127.0.0.1:53430/devtools/page/<ID>"
  }
]
```
