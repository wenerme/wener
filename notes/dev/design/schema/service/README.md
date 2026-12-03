---
title: Service Schema
tags:
  - Design
---

# Service Schema

`service/` 定义平台内**受管服务与上游外部连接实例**的统一注册表（如数据源、上游 API、内部微服务、工具端点）。

## 设计思路

- **目录信息与运行边界统一登记**：通过统一 `service` 表管理服务标识、类型、端点配置、健康/启停状态（`state`）以及可见性与数据敏感度分级（`visibility` + `sensitivity`）。
- **凭据最小暴露**：公开元数据与连接配置可放在 `service`，但敏感密钥应通过 Secret Broker / 引用句柄注入，避免把明文密钥直接暴露给客户端。
- **与访问控制协同**：作为标准资源实体，可直接接入 [`../rbac/`](../rbac/README.md) 的 `entity_access_control` / `access_request` 做细粒度 `read` / `use` / `manage` 授权。

## 表清单

| 表 | 职责 |
| --- | --- |
| `service` | 受管服务与连接实例定义（标识、类型、归属、可见性与敏感度、生命周期状态、配置与扩展元数据） |
