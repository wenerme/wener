---
title: Service Account Schema
tags:
  - Design
---

# Service Account Schema

- 非人类一等身份主体（NHI / Non-Human Identity），与 [`user/`](../user/README.md)、[`team/`](../team/README.md) 并列。
- AI Agent、自动化 Worker、Bot、CI/CD 与外部集成服务统一以 `service_account` 作为权限、归属与审计主体，避免为 Agent 另起一套平行鉴权体系。

## 设计思路

- **主体与资源分离**：`service_account` 表达**谁在调用或拥有资源**（Principal / Subject）；受管上游服务与外部端点连接注册在 [`../service/`](../service/README.md)，两者不在同一层。
- **Agent 身份归口**：给 Agent 绑定 `kind = 'Agent'` 的 `service_account` 后，即可直接复用 `auth/access_token`（签发受限凭证）、`rbac/auth_subject_role`、`rbac/entity_access_control` / `access_request`（角色与实体授权）、`include(owner, generated)`（资源归属外键）与 `system/audit_log`（以 `actor_type = 'ServiceAccount'` 区分实际执行者与被代理用户 `user_id`）。
- **责任归属**：`service_account` 可通过 `include(owner, generated, User, Team)` 关联负责的用户或团队，也允许不指定 owner；`scopes` 可作为签发凭证时的权限上限。

## 表清单

| 表 | 职责 |
| --- | --- |
| `service_account` | 非人类一等身份主体（`name`、`display_name`、`kind`、`owner`、`scopes`、`state`、`revision`、审计与 `meta`） |
