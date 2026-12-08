---
tags:
  - Version
---

# Nginx Version

- 主线分支 (Mainline Branch)
  - 奇数
  - 当前 1.31，2026-05-13 起
- 稳定分支 (Stable Branch)
  - 偶数
  - 通常每年一个版本
  - 当前 1.30，2026-04-14 起。1.28 已归入 Legacy versions。
- ngx_http_v3_module v1.25+
  - https://nginx.org/en/docs/quic.html
- 参考
  - [官方分支和下载](https://nginx.org/en/download.html)
  - [Mainline changelog](https://nginx.org/en/CHANGES)
  - [Stable changelog](https://nginx.org/en/CHANGES-1.30)
  - https://endoflife.date/nginx

:::tip

- Nginx 1.27.3 开源 Nginx Plus 的动态 DNS 解析
  - `resolver 10.0.0.1 valid=300s;`
- Nginx 1.30 包含 1.29 周期加入的 `max_headers` 和 OpenSSL 4.0 兼容支持。升级时检查依赖大批请求头的流量及自编译包的 TLS 库版本。
- Nginx 1.25 HTTP/3

:::

| version     | AlpineLinux      |
| ----------- | ---------------- |
| Nginx v1.26 | AlpineLinux 3.20 |
| Nginx v1.24 | AlpineLinux 3.18 |
| Nginx v1.22 | AlpineLinux 3.16 |
