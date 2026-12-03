---
title: OAuth Provider Schema
tags:
  - Design
---

# OAuth Provider Schema

独立模块，用于**本系统作为 OAuth 2.0 / OIDC Authorization Server（Provider）**向第三方应用、CLI、MCP Client 或生态插件提供标准授权接入；区别于本系统作为客户端接入上游登录的 [`../auth/`](../auth/README.md)。

## 表清单

| 表 | 职责 |
| --- | --- |
| `oauth_client` | 第三方客户端注册（`Public` / `Confidential`、`Web` / `Native`、回调 URI、允许的 `grant_type` 与 `scope`、`client_secret_hash`） |
| `oauth_grant` | 用户对指定客户端的授权同意记录（绑定 `user_id` + `oauth_client_id`、授予的 `scopes`、吊销时间与原因） |
| `oauth_token` | 签发的凭证记录（仅存 SHA-256 `token_hash`），涵盖 `access_token`、`refresh_token`、`authorization_code`、`device_code`；其中 `client_credentials` 签发的 `access_token` 允许无自然人 `user_id` / `grant_id` |
