---
title: Service Catalog
tags:
  - Design
  - Interface
---

# Service Catalog

Service Catalog 让用户、应用和 Agent 按用途找到已登记的服务，例如数据源、内部 RPC、外部 API 和 MCP 端点。调用方从目录取得服务引用，不必知道它接在哪里或怎样认证。[Service Schema](../schema/service/README.md)

| 边界 | for |
| --- | --- |
| Catalog | 查找调用方能发现的服务，返回目录元数据 |
| Registry / Admin | 登记和维护归属、端点、连接配置与凭据引用 |
| Adapter / Proxy | 校验实际操作权限、注入凭据、调用上游并记录审计 |

## 接口

`IServiceCatalog` 只读。`id` 标识服务实例；可选的稳定短名 `key` 便于配置和 CLI 引用。类型和展示信息帮助筛选候选服务，不用于调用鉴权。

TypeScript 声明：[`IServiceCatalog.d.ts`](./IServiceCatalog.d.ts)。

## 发现与调用

- 发现按当前主体的可见范围返回候选项。目录项不是授权凭证：能发现服务不等于拥有 `use` 或 `manage`，`readonly` 描述服务的操作模式，也不授予当前主体读权限。读取更多信息、调用和管理分别检查对应权限。[RBAC & Access Control](../schema/rbac/README.md)
- 调用交给对应的服务及其 Adapter / Proxy；目录不做实时健康检查或调用路由，也不返回 `secrets`、原始连接配置或认证头。[Service as Secret Broker](./design-service-faq.md#service-as-secret-broker)
- 例如，先用 `listService({ type: 'DataSource', query: 'metrics' })` 找到服务，再拿 `id` 向对应的数据源 Service 发起查询。经授权后，目标 Adapter 用服务端配置连接上游，调用方无需拿到连接凭据。
