---
title: Tenant Schema
tags:
  - Design
---

# Tenant Schema

## 设计思路

- **租户隔离原语 `tid`**：多租户架构中将租户提升为系统级列 `tid`（放在 `id` region 内，配合 `default current_tenant_id()` 与 RLS），`tenant` 本身作为 `tid references tenant (id)` 的根表
- **全局用户 + 租户成员分离**：`users` 保持为全局用户身份表，用户与租户的隶属关系及租户内角色统一落在 `tenant_member`（`unique (tid, user_id)`），天然支持单账号跨多租户切换。
- **分层配置覆盖**：`tenant_setting` 通过 `unique nulls not distinct (tid, subject_type, subject_id, key)` 同时承接租户默认配置与租户内特定主体的配置覆盖。

## 表清单

| 表               | 职责                                                                                           |
| ---------------- | ---------------------------------------------------------------------------------------------- |
| `tenant`         | 租户主体（`slug`、`display_name`、`state`、审计与 `meta`）                                     |
| `tenant_member`  | 全局 `users(id)` 加入租户的成员关系（`tid`、`user_id`、`role`、`title`、`joined_at`、`state`） |
| `tenant_setting` | 租户级 / 主体覆盖级 JSON 配置（`key`、`value`、`schema`）                                      |
