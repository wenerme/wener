---
title: Service Catalog
tags:
  - Design
  - Interface
---

# Service Catalog

- 让用户、应用和 Agent 发现已登记的服务，例如数据源、内部 RPC、外部 API 和 MCP 端点。[Service Schema](../schema/service/README.md)
- `id` 标识服务实例；`key` 是可选的稳定短名，供配置或 CLI 引用。`title` / `summary` 用于展示，`type` 用于分类。

| 边界 | for |
| --- | --- |
| Catalog | 查找调用方能发现的服务，返回目录元数据 |
| Registry / Admin | 登记和维护归属、端点、连接配置与凭据引用 |
| Adapter / Proxy | 校验实际操作权限、注入凭据、调用上游并记录审计 |

## 接口

`IServiceCatalog` 是只读接口。`getService` 按 `id` 或 `key` 查找；`listService` 按类型过滤，也可用 `query` 搜索短名、标题和摘要。

```ts
type CatalogRequestOptions = { signal?: AbortSignal };

type ServiceInfo = {
  id: string;
  key?: string;
  type: string;
  title?: string;
  summary?: string;
  description?: string;
  readonly: boolean;
};

type GetServiceRequest = { id: string } | { key: string };
type ListServiceRequest = { type?: string; query?: string; cursor?: string; limit?: number };
type ListServiceResult = { items: readonly ServiceInfo[]; nextCursor?: string };

interface IServiceCatalog {
  /** 返回调用方可发现的服务；不可见的服务按未找到处理。 */
  getService(input: GetServiceRequest, options?: CatalogRequestOptions): Promise<ServiceInfo | undefined>;

  /** 按调用方可见范围查询目录，分页游标由服务端生成。 */
  listService(input?: ListServiceRequest, options?: CatalogRequestOptions): Promise<ListServiceResult>;
}
```

## 发现与调用

- 能发现服务不等于有 `use` 或 `manage` 权限。目录按当前调用主体和可见性返回数据；读取更多信息、调用或管理时再检查对应授权。[RBAC & Access Control](../schema/rbac/README.md)
- `readonly` 描述服务允许的操作模式，不是调用方权限。目录不返回 `secrets`、原始连接配置或认证头，也不承担实时健康检查与路由。[Service as Secret Broker](./design-service-faq.md#service-as-secret-broker)
- 例如，先用 `listService({ type: 'DataSource', query: 'metrics' })` 查到服务，再拿 `id` 向对应的数据源 Service 发起查询。目标 Adapter 用服务端配置连接上游，调用方不需要拿到连接凭据。
