---
title: Schema Mixin
tags:
  - Design
---

# Schema Mixin

实体模型通过组合小型 Mixin 复用通用字段，减少 DB Schema、后端实体与 API 契约之间的阻抗失配。

## TypeScript Resource Mixins

```ts
type Timestamp = Date | string;
type JsonObject = Record<string, any>;

/** 基础资源：标识 + 生命周期时间 */
interface Resource {
  id: string; // 主键，<type_tag>_<ULID|UUIDv7>
  uid: string; // UUID
  eid?: string; // 外部系统 ID（对接已有系统）
  createdAt: Timestamp;
  updatedAt: Timestamp;
  deletedAt?: Timestamp; // 软删除时间
}

/** 多租户与顺序号 */
interface TenantResource {
  tid: string; // 租户 ID（配合 RLS）
  sid?: number; // 租户 + 实体类型维度递增的对人友好顺序号
}

/** 操作审计 */
interface AuditableResource {
  createdById?: string;
  updatedById?: string;
  deletedById?: string;
}

/** 分级扩展字段（按可见性与读写边界明确拆分） */
interface ExtensibleResource {
  attributes?: JsonObject; // 客户端可读写
  properties?: JsonObject; // 服务端写，客户端只读
  extensions?: JsonObject; // 仅服务端内部或集成方可见，不对客户端暴露
}

/** 通用元数据（独立于 attributes / properties / extensions） */
interface MetadataResource {
  metadata?: JsonObject; // 非核心业务上下文或协议元数据，不存明文凭据
}

/** 外部原始数据快照 */
interface RawResource {
  raw?: JsonObject; // 外部同步或上游接口返回的原始载荷
}

/** 管理来源 */
interface ManagedResource {
  managedBy?: 'System' | 'User' | (string & {}); // 标识由系统托管还是用户维护
}

/** 主要业务实体基类（非中间表） */
interface PrimaryResource extends Resource, AuditableResource, ExtensibleResource {
  code?: string; // 业务编码，通常在 tid + code 唯一
  title?: string;
  description?: string;
  notes?: string; // 面向内部/业务员的后台备注
  remark?: string; // 面向前台用户的备注（少用）
}

/** 外部平台多渠道资源关联（cid + rid 联合唯一，例如接入多个飞书渠道时各自定位远端对象） */
interface VendorResource {
  cid?: string; // 渠道 / 连接实例 ID（Connection / Channel ID）
  rid?: string; // 远端平台对象 ID（Remote ID）
}

/** 外部导入 / 同步溯源（将源系统生命周期与本库 audit 时间线解耦） */
interface ImportedResource {
  sourceType?: string; // 异构来源类型（未用 eid / cid+rid 时）
  sourceId?: string; // 源系统对象 ID
  importBatchId?: string; // 导入批次 ID
  importedById?: string; // 导入操作人
  importedAt?: Timestamp; // 首次导入时间
  syncedAt?: Timestamp; // 最近一次同步确认时间
  sourceCreatedAt?: Timestamp; // 源系统创建时间
  sourceUpdatedAt?: Timestamp; // 源系统更新时间
  sourceDeletedAt?: Timestamp; // 源系统删除/离职时间（不等同于本库 deleted_at）
}

/** 用户私有资源（固定归属于单个用户，如 user_setting / user_access_token） */
interface UserResource {
  userId: string; // DB: user_id，通常外键关联 users(id)
}

type OwnerType = 'User' | 'Team' | 'ServiceAccount';

/** 可在多个主体间转移的资源 */
interface OwnableResource<T extends string = OwnerType> {
  ownerId?: string;
  ownerType?: T;
  // 可选：按 ownerType 展开的具体归属列，便于建外键与索引
  readonly ownerUserId?: string;
  readonly ownerTeamId?: string;
  readonly ownerServiceAccountId?: string;
}

/** 可见性控制（默认可见范围，细粒度共享另走 grant 表） */
interface VisibilityResource {
  visibility: 'Private' | 'Internal' | 'Public' | (string & {});
  visibilityChangedAt?: Timestamp;
  visibilityChangedById?: string;
  visibilityReason?: string;
}

/** 通用多态对象关联 */
interface EntityRefResource {
  entityId?: string;
  entityType?: string;
}

/** 状态与业务阶段 */
interface StatefulResource {
  state?: string; // 粗粒度系统状态（如 Active / Disabled / Archived）
  status?: string; // 细粒度业务阶段（可驱动看板 / 流程）
  statusReason?: string; // 状态变更原因
  statusChangedAt?: Timestamp; // 最近一次 status 变更时间
  statusChangedById?: string; // 最近一次 status 变更操作人
}

/** 树形层级 */
interface HierarchicalResource {
  parentId?: string;
}

/** 可排序资源（如部门/团队成员、合集条目、菜单、看板卡片） */
interface OrderableResource {
  displayOrder: number; // DB: display_order，可配 entity_display_order_seq 步长 100 分配并支持中间插值
}

/** 可置顶资源 */
interface PinnableResource {
  pinnedAt?: Timestamp; // 非空表示已置顶，同时可按置顶时间排序
}

/** 标记与版本控制 */
interface TaggableResource {
  tags?: string[]; // 用户自定义标记；系统预定义分类用独立 label 关联表
}

interface VersionedResource {
  revision: number; // 单调递增版本号，用于乐观锁 / CAS 与同步游标
}
```

## 常用标识与扩展列边界

| 列（DB / TS）       | 定位               | 约束与边界                                                                                                    |
| ------------------- | ------------------ | ------------------------------------------------------------------------------------------------------------- |
| `id`                | 内部主键           | `<type_tag>_<UUIDv7\|ULID>`，全系统关联与 API 引用统一使用                                                    |
| `uid`               | 全局 UUID          | `gen_random_uuid()`，唯一键，适合对外暴露或跨库去重                                                           |
| `tid` / `tenant_id` | 租户隔离 ID        | 多租户架构提升为系统级隔离原语（`tid` 配合 RLS 与 `current_tenant_id()`；显式外键风可用 `tenant_id`）         |
| `sid`               | 顺序号             | 租户 + 实体类型维度递增的对人友好可读流水号（配合 `next_sid()`）                                              |
| `eid`               | 单一外部/旧系统 ID | 新旧系统迁移或单一外部系统对账时的唯一映射 ID，不属于 `VendorResource`                                        |
| `cid` + `rid`       | 多渠道平台资源定位 | `cid` 标识接入实例（如多个飞书渠道），`rid` 标识远端对象 ID，两者联合唯一                                     |
| `user_id`           | 用户私有归属       | 固定归属单个用户（`UserResource`），区别于多主体可转移的 `owner_id`/`owner_type`                              |
| `visibility`        | 默认可见范围       | 如 `Private` / `Internal` / `Public`（可扩展 `Team` / `Shared`），复杂共享另走 grant 表                       |
| `state`             | 系统状态           | 粗粒度生命周期与系统语义（如 `Active` / `Disabled` / `Archived`），可配 `state_reason` / `state_changed_at`   |
| `status`            | 业务阶段           | 细粒度业务流程阶段（可驱动看板与工作流），可配 `status_reason` / `status_changed_at` / `status_changed_by_id` |
| `display_order`     | 用户自定义排序     | 独立于树形层级，配合 `entity_display_order_seq` 稀疏分配，支持拖拽插值排序                                    |
| `pinned_at`         | 置顶时间           | 非空即置顶，查询时按 `pinned_at desc nulls last, display_order asc` 组合排序                                  |
| `attributes`        | 客户端扩展         | 客户端与服务端均可读写                                                                                        |
| `properties`        | 服务端派生属性     | 服务端维护，客户端只读                                                                                        |
| `extensions`        | 服务端内部扩展     | 仅服务端与集成层使用，禁止下发给前端                                                                          |
| `metadata`          | 通用元数据         | 独立于三层扩展字段，存非核心上下文/协议元数据，不存明文凭据                                                   |
| `raw`               | 外部原始快照       | 保存外部系统同步或上游接口原始载荷，便于排错与重放投影                                                        |
| `imported_at` / `synced_at` | 导入 / 同步时间 | 本系统首次导入或最近一次同步确认时间，区别于本库 `created_at` / `updated_at`                                  |
| `source_*_at`       | 源系统生命周期时间 | `source_created_at` / `source_updated_at` / `source_deleted_at`，保留外部资源原始时间线，不与本库 `audit` 混用 |
| `managed_by`        | 管理来源           | 区分系统托管（`System`）与用户创建（`User`），控制变更边界                                                    |

## SQL Region Mixin

- 方便快速批量修改
- 方便形成一定的 pattern 和规范
- 有点类似代码层面的 mixin 或者 extends

```sql
--region include(<mixin>, ...)
-- 生成内容,方便重复修改和设计定义
--endregion
```

### 标识与租户 {#id}

`include(id, tid)` 默认生成必填的 `tid`，由 `current_tenant_id()` 提供默认值。允许平台级记录的表用 `include(id, tid, !tid_required)`，使 `tid` 可空且不设默认值，写入方显式提供已知租户。非空 `tid` 仍引用 `tenant(id)`，随租户删除；需要省略外键时用 `!tid_fk`。

### 幂等键 {#idempotency}

`include(idempotency)` 生成可空的 `idempotency_key text`。`required` 添加 `NOT NULL`，`unique` 添加单列 `UNIQUE`。按渠道、设备等范围去重时，在表上写组合唯一约束或部分唯一索引。

```sql
--region include(idempotency, required)
idempotency_key text not null,
--endregion

unique (channel_id, idempotency_key)
```

去重作用域、重复请求的返回语义与 HTTP 映射见 [Idempotency Key](./pattern/idempotency.md)。

### 错误字段 {#error}

`include(error)` 生成三个可空的 `text` 列。

| field | for |
| --- | --- |
| `error_code` | 供程序判断的具体错误码 |
| `error_type` | 归类错误，如 `RateLimit` 或 `Timeout` |
| `error_message` | 供排查的可读错误摘要 |

两列错误摘要及 `delivery_error_*` 等专用错误字段在各表中直接声明。

### 正文 {#content}

`include(content)` 生成 `format`、`text`、`markdown`、`html`、`content`（`jsonb`）。`format` 标明哪一种表达是信息最完整的源格式（默认 `PlainText`，常见如 `Markdown`、`Html`、`Json`，也支持 `ProseMirror`、`Lexical` 等自定义结构化格式，默认不锁死闭集枚举；需要限制时通过 `values` 指定 `CHECK`）。其他列可按需保存派生的纯文本检索兜底或渲染结果。可用 `!markdown`、`!html`、`!json` 省略不需要的列，`required` 要求至少一列正文非空。

### 实体引用 {#entity}

`include(entity)` 生成可空的 `entity_type` 和 `entity_id`。`required` 使两列必填。需要限制类型时，用位置参数或 `values` 指定允许的值。

```sql
--region include(entity, required, CrmAccount, CrmContact)
entity_type text not null check (entity_type in ('CrmAccount', 'CrmContact')),
entity_id   text not null,
--endregion
```

### 资源归属 {#owner}

`include(owner)` 生成 `owner_type` 和 `owner_id`。默认类型为 `User`、`Team`、`ServiceAccount`，由 `CHECK` 校验。两列一起填写或留空，`required` 使两列必填。指定允许类型时，任选一种写法 `include(owner, User, Team)` 或 `include(owner, values="User|Team")`。

`generated` 按允许的类型展开生成列。也可用 `user`、`team`、`service_account` 单独启用对应列。

| 类型 | 生成列 | 引用 |
| --- | --- | --- |
| `User` | `owner_user_id` | `users(id)` |
| `Team` | `owner_team_id` | `team(id)` |
| `ServiceAccount` | `owner_service_account_id` | `service_account(id)` |

```sql
--region include(owner, generated, User, Team)
owner_type    text check (owner_type in ('User', 'Team')),
owner_id      text,
owner_user_id text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
owner_team_id text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
check ((owner_type is null) = (owner_id is null)),
--endregion
```

### 敏感度 {#sensitivity}

`include(fields, sensitivity)` 生成可空的 `sensitivity`，允许 `Public`、`Internal`、`Confidential`、`Restricted`。审计表用它保存调用方提供的级别。资源表的 `include(visibility, sensitivity)` 使用同一组值，默认 `Internal`。
