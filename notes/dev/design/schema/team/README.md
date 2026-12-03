---
title: Team Schema
tags:
  - Design
---

# Team Schema

`team/` 承载组织内的**协作团队与成员归属**，作为资源归属主体（`owner_type = 'Team'`）与实例授权主体（`entity_access_control.subject_type = 'Team'`）的一等公民。

## 设计思路

- **与全局 `users` 解耦**：团队成员通过 `team_member` 关联全局 `users(id)`，成员角色（`Owner` / `Admin` / `Member`）仅表达团队内协作职责，不替代系统级 RBAC。
- **owner 权威源**：`team.owner_id` 标识团队主责人，`team_member` 保存完整成员列表、团队内展示名与排序（`display_order`）。
- **稳定键与软删除**：`team` 使用小写稳定 `key` 用于路由与引用，`state`（`Active` / `Disabled` / `Archived`）控制生命周期。

## 表清单

| 表 | 职责 |
| --- | --- |
| `team` | 团队主体（`key`、`title`、`owner_id`、`state`、`revision`、审计与三层 `meta`） |
| `team_member` | 团队与 `users(id)` 的多对多成员关系（`unique (team_id, user_id)`、`role`、`display_name`、`display_order`） |
