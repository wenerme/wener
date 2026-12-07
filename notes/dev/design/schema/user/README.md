---
title: User Schema
tags:
  - Design
---

# User Schema

## 表清单

| 表                  | 职责                                                                                               |
| ------------------- | -------------------------------------------------------------------------------------------------- |
| `users`             | 全局用户主表（`login`、`email`、`display_name`、`avatar_url`、`state`、`revision`、审计与 `meta`） |
| `user_setting`      | 用户个人偏好配置（`user_id` + `key` 唯一，支持 JSON `value`）                                      |
| `user_access_token` | 用户个人访问令牌（PAT），仅存哈希与前缀，支持 scope、过期与吊销                                    |
