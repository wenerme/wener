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

| field                       | for                                                                                                       |
| --------------------------- | --------------------------------------------------------------------------------------------------------- |
| `id`                        | 内部主键 `<type_tag>_<UUIDv7\|ULID>`，统一用于系统内关联与 API 引用。                                     |
| `uid`                       | 全局唯一 UUID，默认 `gen_random_uuid()`，适合对外暴露或跨库去重。                                         |
| `tid` / `tenant_id`         | 租户隔离 ID。`tid` 配合 RLS 与 `current_tenant_id()`；显式外键风格可用 `tenant_id`。                      |
| `sid`                       | 按租户和实体类型递增的可读流水号，配合 `next_sid()`。                                                     |
| `eid`                       | 单一外部系统的唯一映射 ID，用于迁移或对账，不属于 `VendorResource`。                                      |
| `cid` + `rid`               | `cid` 标识接入实例（如飞书渠道），`rid` 标识远端对象，两列联合唯一。                                      |
| `user_id`                   | 固定归属单个用户（`UserResource`）；可转移的归属用 `owner_type` / `owner_id`。                            |
| `visibility`                | 默认可见范围，如 `Private`、`Internal`、`Public`，可扩展 `Team`、`Shared`。细粒度共享另走 grant 表。      |
| `state`                     | 系统生命周期，如 `Active`、`Disabled`、`Archived`，可配 `state_reason` / `state_changed_at`。             |
| `status`                    | 看板、工作流等业务阶段，可配 `status_reason` / `status_changed_at` / `status_changed_by_id`。             |
| `display_order`             | 独立于树形层级的用户排序，配合 `entity_display_order_seq` 稀疏分配，支持拖拽插值。                        |
| `pinned_at`                 | 非空即置顶，按 `pinned_at desc nulls last, display_order asc` 组合排序。                                  |
| `attributes`                | 客户端扩展，客户端与服务端均可读写。                                                                      |
| `properties`                | 服务端派生属性，服务端维护，客户端只读。                                                                  |
| `extensions`                | 服务端与集成层使用的扩展，不下发给前端。                                                                  |
| `metadata`                  | 独立于三层扩展字段，存非核心上下文或协议元数据，不存明文凭据。                                            |
| `raw`                       | 外部系统同步或上游接口的原始载荷，用于排错与重放投影。                                                    |
| `imported_at` / `synced_at` | 本系统首次导入或最近一次同步确认时间，区别于 `created_at` / `updated_at`。                                |
| `source_*_at`               | `source_created_at` / `source_updated_at` / `source_deleted_at`，保留源系统时间线，不与本库审计字段混用。 |
| `managed_by`                | 管理来源，区分系统托管（`System`）与用户创建（`User`），控制变更边界。                                    |

## SQL Region Mixin

生成与手写 SQL 的边界见 [Schema Region Mixin](./pattern/region-mixin.md)。字段按用途分组，参数统一见[参数速查](#mixin-params)。

### 标识与租户 {#id}

| field | for |
| --- | --- |
| `id` | `gen_type_id()` 生成的主键。 |
| `uid` | 默认生成的全局唯一 UUID。 |
| `tid` | 可选的租户列。启用后默认必填，由 `current_tenant_id()` 提供默认值，引用 `tenant(id)` 并随租户删除。 |
| `sid` | 可选的流水号，由 `next_sid()` 分配。 |
| `eid` | 可选的外部系统 ID；未启用 `tid` 时添加单列 `UNIQUE`。 |
| `cid` / `rid` | 接入实例与远端对象的可选标识列，一起启用。 |

### 幂等键 {#idempotency}

| field | for |
| --- | --- |
| `idempotency_key` | 默认可空的 `text` 列，用于识别同一写入请求的重试。 |

按渠道、设备等范围去重时，在表上写组合唯一约束或部分唯一索引。

```sql
idempotency_key text not null,
unique (channel_id, idempotency_key)
```

去重作用域、重复请求的返回语义与 HTTP 映射见 [Idempotency Key](./pattern/idempotency.md)。

### 调度规则 {#schedule}

| field              | for                                                                                                                   |
| ------------------ | --------------------------------------------------------------------------------------------------------------------- |
| `kind`             | 规则类型：`Once`、`Interval`、`Cron`、`RRule`。                                                                       |
| `run_at`           | `Once` 的触发时点。                                                                                                   |
| `interval_seconds` | `Interval` 的固定间隔秒数，必须大于 `0`。                                                                             |
| `anchor_at`        | `Interval` 的起算时点，或 `RRule` 的 `DTSTART`。                                                                      |
| `cron`             | `Cron` 表达式，默认校验去掉首尾空格后非空。                                                                           |
| `rrule`            | RFC 5545 规则值，默认校验去掉首尾空格后非空。                                                                         |
| `timezone`         | 解释 `Cron` 和 `RRule` 的时区，默认 `UTC`，默认通过 `check_timezone()` 校验格式。 |
| `exdates`          | 可选的排除时点列（`timestamptz[]`），默认空数组。 |

默认按 `kind` 校验时点、间隔与表达式字段的必填和互斥。`next_run_at`、错过触发的处理策略、目标与执行权限留在业务表。见 [Schedule Pattern](./pattern/schedule.md)。

### 错误字段 {#error}

三列均为可空的 `text`。

| field           | for                                   |
| --------------- | ------------------------------------- |
| `error_code`    | 供程序判断的具体错误码                |
| `error_type`    | 归类错误，如 `RateLimit` 或 `Timeout` |
| `error_message` | 供排查的可读错误摘要                  |

### 正文 {#content}

| field | for |
| --- | --- |
| `format` | 标明信息最完整的源格式，默认 `PlainText`，也可用 `Markdown`、`Html`、`Json`、`ProseMirror`、`Lexical` 等。 |
| `text` | 纯文本正文或派生的检索文本。 |
| `markdown` | Markdown 正文或派生内容。 |
| `html` | HTML 正文或渲染结果。 |
| `content` | 结构化正文（`jsonb`）。 |

### 实体引用 {#entity}

两列默认可空。

| field         | for                                                    |
| ------------- | ------------------------------------------------------ |
| `entity_type` | 引用的实体类型。 |
| `entity_id`   | 被引用实体的 ID。                                      |

```sql
entity_type text not null check (entity_type in ('CrmAccount', 'CrmContact')),
entity_id   text not null,
```

### 资源归属 {#owner}

`owner_type` 和 `owner_id` 一起填写或留空。

| field                      | for                                                                        |
| -------------------------- | -------------------------------------------------------------------------- |
| `owner_type`               | 归属主体类型，默认允许 `User`、`Team`、`ServiceAccount`，由 `CHECK` 校验。 |
| `owner_id`                 | 归属主体 ID。                                                              |
| `owner_user_id`            | `User` 的生成列，引用 `users(id)`。                                        |
| `owner_team_id`            | `Team` 的生成列，引用 `team(id)`。                                         |
| `owner_service_account_id` | `ServiceAccount` 的生成列，引用 `service_account(id)`。                    |

```sql
owner_type    text check (owner_type in ('User', 'Team')),
owner_id      text,
owner_user_id text generated always as (case when owner_type = 'User' then owner_id end) stored references users (id),
owner_team_id text generated always as (case when owner_type = 'Team' then owner_id end) stored references team (id),
check ((owner_type is null) = (owner_id is null)),
```

### 敏感度 {#sensitivity}

| field | for |
| --- | --- |
| `sensitivity` | 敏感度：`Public`、`Internal`、`Confidential`、`Restricted`。审计表记录调用方给出的级别，资源表记录资源自身的级别。 |

### 参数速查 {#mixin-params}

| mixin | param | for |
| --- | --- | --- |
| [`id`](#id) | `prefix` | 主键类型前缀，默认 `ent`。 |
| | `!uid`、`uid=v7` | 分别用于省略 `uid` 列或改用 UUIDv7。 |
| | `tid` | 启用租户列。 |
| | `!tid_required` | 允许平台级记录，`tid` 可空且无默认值；写入方显式提供已知租户。 |
| | `!tid_fk` | 省略 `tid` 的外键。 |
| | `sid`、`seq` | 启用流水号；`seq` 指定分配序列，默认沿用 `prefix`。 |
| | `eid`、`vendor` | 分别启用 `eid` 和 `cid` / `rid`。 |
| [`idempotency`](#idempotency) | `required`、`unique` | 分别为 `idempotency_key` 添加 `NOT NULL`、单列 `UNIQUE`。 |
| [`schedule`](#schedule) | `timezone=Asia/Shanghai` | 覆盖默认时区。 |
| | `exdates` | 启用排除时点列。 |
| | `!strict` | 关闭规则字段的必填与互斥、表达式非空和时区格式校验，保留 `kind` 枚举和正间隔校验。 |
| [`error`](#error) | — | 无参数。 |
| [`content`](#content) | `values` | 限定 `format` 的允许值；默认不锁定枚举。 |
| | `!markdown`、`!html`、`!json` | 分别省略 `markdown`、`html`、`content` 列。 |
| | `required` | 至少一个保留的正文列不是 SQL `NULL`。 |
| [`entity`](#entity) | 位置参数或 `values` | 限定 `entity_type` 的允许值。 |
| | `required` | 类型和 ID 两列必填。 |
| [`owner`](#owner) | 位置参数或 `values` | 限定允许的归属类型，如 `User, Team` 或 `values="User\|Team"`，两种形式任选一种。 |
| | `required` | 类型和 ID 两列必填。 |
| | `generated` | 按允许的类型展开生成列。 |
| | `user`、`team`、`service_account` | 单独启用对应类型的生成列。 |
| [`fields`](#sensitivity) | `sensitivity` | 增加可空的敏感度列，供审计表使用。 |
| [`visibility`](#sensitivity) | `sensitivity` | 增加必填的敏感度列，默认 `Internal`。 |
