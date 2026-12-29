---
title: Schema Rule
tags:
  - Design
---

# Schema Rule

整理数据库与领域 Schema 设计的通用规则与硬约束，具体取舍背景见 [Schema FAQ](./schema-faq.md)，可复用列组合见 [Schema Mixin](./mixin.md)。

## 命名规则

- **表名用单数**（Singularity），如 `account`、`channel_message`、`tenant_member`；仅对 SQL 保留词或强惯例词例外（如 `users`、`cases`、`orders`）。
- **表前缀优于 PostgreSQL Schema**（`table prefix over schema`）：用 `ai_model`、`auth_role`、`channel_message`、`crm_account`、`hub_item`、`wechat_message` 组织模块，不写死 `public.`，把数据库 `schema` 保留给业务/租户部署隔离，降低跨 schema 查询和迁移复杂度。
  - **模块基础对象加前缀**：容易在多模块单库中撞名的域对象必须带模块前缀（如 CRM 的 `crm_account`、`crm_contact`、`crm_lead`、`crm_opportunity`、`crm_order`、`crm_price`，顺手让 `orders` 回归单数 `crm_order`）。
  - **跨模块通用对象 / 独立通信域不强行套壳**：如 `note`、`activity`（通用协作/活动对象）、`phone_call_record` / `phone_number_info`（本身已有独立领域前缀 `phone_`），保留原名以避免过度绑定单一模块。
- **字段尽量不缩写**（`created_at` 优于 `ctime`），除全库提升为系统原语的固定短名：`id`、`uid`、`tid`、`sid`、`eid`、`cid`、`rid`。
- **避免裸用 `name` 作为展示名**：
  - `name` 保留给作用域内唯一、稳定、人类可读的标识（类似 [Google AIP-122](https://google.aip.dev/122) 资源名或 `key`）。
  - 面向界面展示的名称明确使用 `title`、`display_name`、`full_name`、`login_name` 或带主语的宽表列（如 `sender_name`、`chat_name`）。
- **枚举值统一 `PascalCase`**：内部领域枚举（`state`、`status`、`visibility`、`direction`、`role`、`*_type`）统一使用 `PascalCase`（如 `Active`、`DeliveryUnknown`、`Direct`、`Inbound`），保持 DB 值与代码 Enum/类型定义 1:1 对齐；仅 `key`/`slug`/`scope` 与外部协议标准值（ISO 4217、BCP 47、MIME、HTTP method）保持其原生格式。

## 主键与标识边界

- **所有业务表统一带标准主键 `id`**：使用有序带前缀随机 ID `<type_tag>_<UUIDv7|ULID>`（如 `usr_...`、`chmsg_...`、`dev_...`），下划线连接方便双击选中；不用自增 ID 作为主外键。严格 1:1 的伴生表也保留标准 `id` 主键，通过 `unique (<parent>_id)` 表达关系（仅极少数底层多对多关联表或序列表例外，如 `auth_role_permission`、`channel_message_seq`）。
- **租户隔离列**：全库多租户 + RLS 架构统一用 `tid`（放在 `id` region 内，配合 `default current_tenant_id()`）；同库不混用 `tid` 与 `tenant_id`。跨租户动作列保留完整名（如 `source_tenant_id`、`target_tenant_id`）。
- **外部映射边界**：
  - `eid`：单一旧系统/外部系统迁移对账 ID，独立于多渠道关联。
  - `cid` + `rid`：多渠道/多连接实例下的远端对象定位（联合唯一）。
  - `raw`：凡涉及外部平台同步、回调或协议投影的表，均保留 `raw jsonb` 保存原始载荷，便于排错与重放。

## PostgreSQL 类型与约束

- **类型选择**：优先 `text`、`bigint`、`boolean`、`timestamptz`、`jsonb`、`text[]`；避免 `varchar(n)`，长度与格式校验交由业务层或显式 `CHECK` 函数（如 `check_key`、`check_slug`、`check_email`、`check_url`、`check_json_object`）。
- **时间统一用 `timestamptz`**：避免无时区 `timestamp` 导致的时区漂移；业务语义为日期的列通过列名表达（如 `start_date`）。
- **充分利用原生能力**：稳定闭集枚举加 `CHECK (... in (...))`；表级唯一键、外键、`generated always as (...) stored`（多态外键与派生归属列如 `owner_user_id` / `owner_team_id`）及条件索引优先落在 DB 层。
- **归属与多态关联**：
  - 固定归属单个用户用 `user_id`。可转移归属用 `owner_type` + `owner_id`，按表校验允许的类型，两列一起填写或留空。需要派生 ID 时用 `include(owner, generated)`。[Schema Mixin](./mixin.md#owner)
  - 通用跨实体挂载用 `entity_type` + `entity_id`（如 `entity_link`、`entity_label`、`entity_comment`、`entity_attribute`；可独立存在的通用对象如 `note` 保留可空关联）。
  - 内部 ID 带类型前缀且全局唯一。按对象查找时索引用 `owner_id`、`entity_id` 等，不为配对而添加 `*_type`。有租户过滤时保留 `tid`；按类型查列表、ID 仅在类型内唯一或约束需要类型时，再将类型纳入对应索引或约束。
- **状态与版本独立**：`state`（系统生命周期）、`status`（业务阶段）与 `revision`（乐观锁/同步版本号）正交拆分，不相互绑死。
- **事实数据表（Immutable Fact / Record）**：`phone_call_record`、`sms_record`、`http_request_log`、`audit_log`、`ai_model_usage`、`channel_event` 等按 append-only 原则保留发生时的关键快照。外部归档可保留 `raw`，审计日志保存脱敏摘要。后续补挂的业务外键（如 `contact_id`、`lead_id`）使用可空 `on delete set null`。[Schema Pattern](./pattern/README.md#immutable-fact--record-模式不可变事实数据)

## 服务分层与文件组织

- **分层映射**：
  - `Resource`（REST / GraphQL 对外契约） ≈ `Entity`（进程内领域对象）
  - `EntityService`（RPC / 网络边界）
  - `DB`（PostgreSQL 持久化，一般每表一个 `.pg.sql`、每函数一个 `.func.pg.sql`）
- **大宽表分组**：字段较多的读模型或业务主表（如 `channel_message`、`wechat_message`、`crm_lead`、`crm_order`）用普通 `--region <group>` / `--endregion <group>` 按语义分段，提升阅读与折叠体验。

## i18n 建模模式

1. **多列展开**（语言数固定且很少）：

```sql
create table article
(
  title    text,
  title_en text
);
```

2. **独立词条行/列**（集中字典管理）：

```sql
create table message
(
  id    text,
  text  text,
  en    text,
  en_US text,
  cn    text,
  zh_CN text
);
```

3. **JSONB 伴生列**（主列保留默认语言，多语言放 `*_i18n`，最适合业务实体）：

```sql
create table message
(
  id         text,
  title      text,
  title_i18n jsonb
);
```
