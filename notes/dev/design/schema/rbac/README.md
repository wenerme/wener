---
title: RBAC & Access Control Schema
tags:
  - Design
---

# RBAC & Access Control Schema

参考 MSS 与 WNS 的授权模型，提供**角色权限（RBAC）**、**实体级资源授权（Entity Grant）**与**权限申请审批流（Access Request）**，与认证模块 [`../auth/`](../auth/README.md) 解耦。设计原则见 [Schema Auth](../pattern/auth.md)。

## 表清单

| 分层 | 表 | 定位与职责 |
| --- | --- | --- |
| **RBAC** | `auth_role` | 角色定义，带稳定小写 `key`、`system_managed` 与 `scopes text[]` |
| | `auth_permission` | 权限定义，带稳定 `key` 与结构化策略 `rule jsonb` |
| | `auth_subject_role` | 多态主体（`User` / `Team` / `ServiceAccount` / `Token`）绑定角色，撤销即物理删除 |
| | `auth_role_permission` | 角色与权限关联，撤销即物理删除 |
| **实体级授权 & 审批** | `entity_access_control` | 实体级 allow grant：`(entity_type, entity_id)` × `(User\|Team\|ServiceAccount)` × `action`（`read` / `use` / `manage`），通过生成列加 `users` / `team` / `service_account` 外键 |
| | `entity_access_control_policy` | 实体默认策略：发现 / 读取 / 使用 / 申请的默认可见范围与最大授权时长 |
| | `access_request` | 权限申请审批流：`Pending → Approved / Rejected / Cancelled / Expired`，审批通过后绑定生成的 `grant_id` |

## 与 `tenant/`、`team/` 的边界

- **`tenant/` / `team/`**：`tenant_member.role` 与 `team_member.role` 表达组织成员关系，不替代系统级 RBAC 或实体级 Grant。
- **表前缀统一用 `auth_`**（`auth_role`、`auth_permission`、`auth_subject_role`、`auth_role_permission`），不使用 `app_*` 前缀。
