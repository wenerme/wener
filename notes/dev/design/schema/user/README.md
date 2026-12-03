---
title: User Schema
tags:
  - Design
---

# User Schema

`user/` 定义系统的**全局用户身份、个人偏好配置与个人访问令牌（PAT）**，不耦合具体登录方式或单租户归属。

## 设计思路

- **全局身份与认证方式解耦**：`users` 不存密码哈希、不绑定特定 OAuth Provider，也不直接挂死在单个租户下；登录凭据与外部账号映射交由 [`../auth/`](../auth/README.md) 的 `auth_account` / `auth_session` 负责，租户归属交由 [`../tenant/`](../tenant/README.md) 的 `tenant_member` 负责。
- **标识与展示名分离**：`login` / `email` / `phone` 负责唯一身份定位，`display_name` 负责界面展示。
- **个人 PAT 与通用 Token 边界**：`user_access_token` 专用于用户主动签发的个人访问令牌（只存 `token_hash` + 可展示的 `token_prefix`，带 `scopes`、`expires_at`、`revoked_at`），区别于多态服务/客户端凭证 `auth/access_token`。

## 表清单

| 表 | 职责 |
| --- | --- |
| `users` | 全局用户主表（`login`、`email`、`display_name`、`avatar_url`、`state`、`revision`、审计与 `meta`） |
| `user_setting` | 用户个人偏好配置（`user_id` + `key` 唯一，支持 JSON `value`） |
| `user_access_token` | 用户个人访问令牌（PAT），仅存哈希与前缀，支持 scope、过期与吊销 |
