---
title: System Schema
tags:
  - Design
---

# System Schema

`system/` 提供平台级基础设施表：**序列号分配、全局配置与 KV、通用对象元数据、不可变审计事件与 HTTP 请求留痕**。

## 设计思路

- **系统级配置与运行时状态分层**：
  - `system_setting` 面向有语义、可审计的系统配置项；
  - `key_value` 面向轻量通用状态/缓存/游标（支持 `expires_at`）；
  - `object_meta` 为无独立表的外部或轻量对象挂载通用元数据。
- **租户内可读序列**：`system_sequence` 配合 `../base/next_sid.func.pg.sql` 生成按 `(tid, name)` 单调递增的人类友好编号 `sid`。
- **热审计与请求留痕**：`audit_log` 与 `http_request_log` 在业务库承担热查询与运营留痕（审计表以文本保存当时的租户、用户和资源标识，便于资源删除后追溯）。数据库表保持统一 CRUD 形态，读写删边界交由服务层控制；强不可变合规底账应同步落到外部冷存/日志归档系统。[Schema Logging](../pattern/logging.md)

## 表清单

| 表 | 职责 |
| --- | --- |
| `system_sequence` | 按 `(tid, name)` 维护单调递增 `seq`，支撑业务可读流水号 `sid` |
| `system_setting` | 系统级 JSON 配置（按 `key` 唯一） |
| `key_value` | 通用键值存储（支持命名空间、JSON `value` 与过期时间） |
| `object_meta` | 面向外部/轻量对象的通用元数据挂载表 |
| `audit_log` | 安全事件与业务操作审计，见 [Audit Log](#audit-log) |
| `http_request_log` | 出站/入站 HTTP 请求与响应留痕（方法、URL、耗时、状态码、载荷与脱敏头） |

## Audit Log

一行记录一次操作的结果，权限拒绝、执行失败和成功都可以留痕。一次 RPC 执行多条查询时，可为每条查询分别写入审计记录，共用 `request_id`。[表定义](./audit_log.pg.sql)

| region | for |
| --- | --- |
| `identity` | `id`、`uid` 与租户 `tid`。平台级操作或尚未确定租户的登录事件可省略 `tid`。 |
| `operation` | `occurred_at`、`category`、`action`、`service`、`method`、`operation` 统一描述调用与操作；`title` / `summary` 可在写入时或事后补充面向人的可读标题与摘要；`result` 归一化结果，`status` / `code` 保存原始协议或业务状态码，`error_*` 记录错误摘要。 |
| `principal` | `user_id` 记录有效用户，`actor_type` / `actor_id` 记录实际执行的用户、服务账号或 Agent。凭据只保存引用与 scope。 |
| `target` | `entity_type` / `entity_id` 记录主操作对象（含数据源/服务），`targets` 列出访问或影响的对象名（如表、视图、topic、资源键），`sensitivity` 记录敏感度。 |
| `request` | `request_id` / `trace_id`、`client_ip` / `user_agent`、`query`（脱敏查询语句或检索式）、脱敏的 `request_summary` / `response_summary` 以及通用的 `result_count` / `result_bytes`。 |
| `change` | `before` / `after` 分别保存变更前后的选定字段值，两侧均在写入前脱敏。创建时可只填 `after`，删除时可只填 `before`。 |
| `audit` | 标准生命周期时间戳（`created_at`、`updated_at`、`deleted_at`）；补充打标与 AI 分类结果可写回 `tags` / `metadata`（或挂载 `entity_attribute`），CRUD 权限由系统层控制。 |

管理员以甲的身份修改工单时，`user_id` 记录甲，`actor_id` 记录管理员，`impersonated` 为 `true`，`entity_id` 记录工单。个人审计按授权租户和 `user_id` 查询，`tid IS NULL` 的记录由平台级权限管理。

不同协议/场景统一复用同一组核心字段，后端特有的扩展统计（如扫描行数、HTTP 路由细节）放入 `metadata` 或 `response_summary`：

| 场景 | `service` | `method` | `operation` | `status` / `code` | `entity_*` / `targets` / `query` |
| --- | --- | --- | --- | --- | --- |
| HTTP | 应用服务名 | `GET` / `POST` | 路由模板（`/api/v1/users/:id`） | `'403'` / `'40301'` | 主实体；`query` 可存脱敏查询串 |
| RPC | RPC 服务名 | RPC 方法名 | 完整方法或语义操作 | `'PERMISSION_DENIED'` / `'7'` | 主实体；传输层状态放 `metadata` |
| SQL / 日志查询 | `postgresql` / `cls` | `SELECT` / `Search` | 查询语义名 | `'OK'` / SQLSTATE | `entity_*` 指数据源；`targets` 列举表或 topic；`query` 存脱敏语句 |
| 业务 / 工具调用 | 模块或 MCP 名 | 工具或方法名 | 业务操作名 | 业务状态 / 业务码 | 主实体与影响对象列表 |

`result_count` / `result_bytes` 未采集填 `NULL`，测得为零填 `0`。
