---
title: Cloudflare Workers
---

# Worker

- [cloudflare/workerd](https://github.com/cloudflare/workerd)
  - Apache-2.0, C++
  - JavaScript/Wasm runtime that powers Cloudflare Workers
  - V8+Patches
  - 开源运行时
- [cloudflare/wrangler](https://github.com/cloudflare/wrangler)
  - 本地开发环境
- [cloudflare/miniflare](https://github.com/cloudflare/miniflare)
  - Fully-local simulator
- [skymethod/denoflare](https://github.com/skymethod/denoflare)
  [HN](https://news.ycombinator.com/item?id=29142772)
- [losfair/blueboat](https://github.com/losfair/blueboat)
  - open-source alternative to Cloudflare Workers
- [cloudflare/production-saas](https://github.com/cloudflare/production-saas)
- [flareact/flareact](https://github.com/flareact/flareact)
  - Edge-rendered React framework built for Cloudflare Workers
- [lukeed/worktop](https://github.com/lukeed/worktop)

:::note

- 会移除 `.html` 后缀
- Cloudflare Workers [serverless-next.js#111](https://github.com/serverless-nextjs/serverless-next.js/issues/111)
- worker 没有本地临时 存储
  - 使用 KV 或 R2
- 免费版 3MB 大小限制
- 付费版 10MB 大小限制

:::

- https://workers.cloudflare.com/

## Agents

- 参考
  - [hono-agents](https://github.com/cloudflare/agents/tree/main/packages/hono-agents)
    - 将 Cloudflare Agents 接入 Hono 路由；身份验证要考虑普通 HTTP 请求和 WebSocket 握手两条路径。

# FAQ

## OpenAI API Country, region, or territory not supported

- Cloudflare 会使用请求的 IP 来发出请求
- 因此从国内发出的请求还是会被拦截

## You have not installed wrangler

```bash
node $(dirname $(realpath $(which wrangler)))/install-wrangler.js
```

## Cannot perform I/O on behalf of a different request.

- Hyperdriver 这种需要每个请求都初始化
- 全局只能缓存类似 dbUrl 这种


```
Cannot perform I/O on behalf of a different request. I/O objects (such as streams, request/response bodies, and others) created in the context of one request handler cannot be accessed from a different request's handler. This is a limitation of Cloudflare Workers which allows us to improve overall performance. (I/O type: Writable)
```
