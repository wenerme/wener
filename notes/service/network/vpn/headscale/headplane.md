---
title: Headplane
---

# Headplane

- [tale/headplane](https://github.com/tale/headplane)
  - MIT
  - [Headscale](./README.md) 的社区管理后台，可管理设备、路由、标签和访问策略；深度集成后也能修改 DNS 等服务配置。
- Headscale [不内置管理 UI](https://headscale.net/stable/ref/integration/web-ui/)。Headplane 调用 Headscale 的 REST API，不处理 Tailscale 客户端流量；关掉 Headplane 不影响组网。
- [官方文档](https://headplane.net/) · [安装](https://headplane.net/install/) · [配置示例](https://github.com/tale/headplane/blob/v0.8.3/config.example.yaml)

## 部署边界

- Headplane 单独部署，配置 `headscale.url` 连接 Headscale。可用 Headscale API key 登录 UI；[OIDC 登录](https://headplane.net/features/sso)启用后，仍需在服务端配置 `headscale.api_key` 来调用 Headscale。UI 的 OIDC 和设备加入 tailnet 时使用的 Headscale OIDC 是两套配置。
- [Limited Mode](https://headplane.net/install/limited-mode) 可先验证基础管理功能，不用挂载 Headscale 配置文件，也不需要 Docker Socket。上游将它定位为测试和开发模式；需要完整功能时按实际部署方式配置集成。
- 用 UI 写入 Headscale 的 DNS、网络设置等服务配置时，需要读写对应文件，并按集成方式应用变更。Docker 集成可调用 Docker API；直接挂载 `/var/run/docker.sock` 权限很大。如果配置由 Git 管理，不必为了日常节点管理把这些权限一起给 UI。
- 把 UI 和 API key 当成管理入口来保护，优先放在受限管理网络，通过 HTTPS 访问。固定 Headplane 和 Headscale 的版本；升级前检查 API 兼容性。

## 轻量替代

- [gurucomputing/headscale-ui](https://github.com/gurucomputing/headscale-ui)
  - BSD-3-Clause
  - 静态前端，浏览器直接持 API key 调 Headscale API。通常与 Headscale 同域反代到 `/web`，跨域部署还要配置 CORS。
- 生成 Headscale API key 用 `headscale apikeys create`，见 [Headscale API](https://headscale.net/stable/ref/api/)。历史讨论：[juanfont/headscale#234](https://github.com/juanfont/headscale/issues/234)。
