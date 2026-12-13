---
title: Schema Pattern
tags:
  - Design
---

# Schema Pattern

## 专题

- [Resource](./resource.md) - 资源表、基础字段、来源字段与扩展字段。
- [State](./state.md) - `state` / `status` / `*_changed_at` / reason / 软删除。
- [Ownership](./ownership.md) - `created_by`、`owner_user_id`、`owner_type`、visibility、共享授权。
- [Auth](./auth.md) - AuthN、AuthZ、access token、permission grant、RBAC 边界。
- [Logging](./logging.md) - request log、audit log、append-only 分析日志、脱敏。
- [Idempotency Key](./idempotency.md) - HTTP 请求头、Command / Run 受理去重、重试与重放。
- [Schedule](./schedule.md) - 触发规则、时区、到期游标和业务投递。
- [Region Mixin](./region-mixin.md) - 在手写 SQL 中原位生成可复用的 DDL 片段。
- [Migration](./migration.md) - fact schema 与 migration schema。

## CQRS

- 以 **CQRS** 为骨架，叠加 **Outbox / Inbox**（可靠外发与入站幂等去重）与 **State / Snapshot（Shadow）**（减少实时 RPC）
- CP / DP 分离模式（类比 Kubernetes `spec`/`status`、AWS IoT Device Shadow + Jobs、Stripe Intent + Event）
- Command - 发送 / 修改 / 队列（控制面写意图）
- Outbox - 明确含义的发送队列（非指令式 Command）
- Event - 回传 / 不可变原始事实（数据面 Inbox）
- Message - 面向时间线与检索的信息提取投影
- State / Snapshot - 本地物化的当前态快照（系统 95% 的读面对的是本地 Snapshot 而非实时 RPC）

```text
Control Plane (写入意图 / 调度认领)
  API / Service ──▶ *_command / outbox (Pending → Processing → Sent / Failed / DeliveryUnknown)
                        │
                        │ worker take / lease claim → 调用外部 Adapter / 远端设备
                        ▼
Data Plane (不可变原始事实)
  Webhook / Polling / Device ──▶ *_event (append-only inbox, 去重 + raw)
                        │
                        │ projector / worker 异步投影
                        ├──────────────────────────────────────────┐
                        ▼                                          ▼
Read Model (信息提取大宽表)                                 State / Snapshot (当前态物化)
  *_message (免 join 快照 + 双序 + flags + 多格式正文)        channel.snapshot / device.snapshot / ai_agent_session.runtime
```

### 场景

- **Channel**：渠道抽象 Adapter、控制、发送、异步回调、内置 IM 消息建模
- **Device**：设备 Shadow（`config`/`reported`/`snapshot`）、事件流、远程控制命令队列
- **AiAgent**：Agent 指令、运行态、消息与会话状态
- **Task**：轻量异步任务认领与执行闭环

### 未发送消息与更新态是否进入 `message`？

本质是区分 **`message` 的定位是「纯事实归档」还是「应用读模型（Projection）」**：

| 维度 | 纯事实归档（`wechat_message`、`wecom_message`） | 应用读模型 / 乐观投影（`channel_message`、`telegram_message`） |
| --- | --- | --- |
| 未发送消息（`Sending`/`Failed`） | **不放**（未发出就不是事实，留在 `command`/`outbox`） | **可放（Optimistic Write-Ahead Projection）**：同事务写 `command` + `message (status='Sending', command_id=...)`，免去列表 `UNION ALL`；`external_message_id` / `channel_sequence` 留空待确认回填，纯事实消费方过滤 `status = 'Sent'` 或直读 `*_event` |
| 编辑 / 撤回（更新） | 不覆盖原文（撤回仅标 `is_recalled`/`recalled_at`，保留原文与 `raw`） | 主行原地更新为**当前最新快照**（`text`/`edited_at`/`deleted_at`），原始与历史版本由 append-only `*_event` / `*_message_revision` 兜底 |

## Task Claim / Lease 模式（Take 任务控制）

在 PostgreSQL 上直接承接轻量控制面任务（如 `device_command`、`ai_agent_command`、`channel_command`）时，用**租约（Lease）列**避免双执行和僵尸锁：

| 列                                      | 作用                                                                             |
| --------------------------------------- | -------------------------------------------------------------------------------- |
| `state` / `status`                      | `Pending` → `Running` / `Processing` → `Succeeded` / `Failed` / `Cancelled`      |
| `lease_owner` / `claim_owner`           | 当前认领该任务的 Worker 实例标识                                                 |
| `claim_token`                           | （可选）本次认领生成的唯一令牌，写回结果/续租时做 CAS 校验，防止过期 Worker 误写 |
| `lease_expires_at` / `claim_expires_at` | 租约过期时间，超过后可被其他 Worker 重新 take                                    |
| `attempt_count` / `available_at`        | 重试次数与下一次可认领时间（退避调度）                                           |
| `retry_of_run_id`                       | 显式保留重试链（不覆盖失败历史，便于排障）                                       |

数据库层可用 `CHECK` 强制租约一致性：只有处于 `Running` / `Claimed` 状态时才允许且必须同时存在租约列。

## Immutable Fact / Record 模式（不可变事实数据）

典型代表：`phone_call_record`、`sms_record`、`http_request_log`、`audit_log`、`ai_model_usage`、`ai_mcp_usage`、`channel_event`、`device_event`、`device_telemetry_sample`。

- **核心语义**：追踪「在某个时间点已经发生的客观事实」，写入后原则上**只追加、不覆盖**（append-only）。
- **快照优于纯外键**：事实表必须保留发生时刻的关键快照字段（例如通话时的号码、归属地、计费单价、调用的模型名与 token 计数、完整 `raw` 回调载荷），不能因为后续联系人改名、价格调整或记录删除而篡改历史事实。
- **事实与派生归属分离**：后续人工或规则补挂的业务关联（如 `phone_call_record.contact_id`、`lead_id`）用 `on delete set null` 的可空外键表示，不影响原始事实行的完整性。
- **命名约定**：业务通信/交互事实常用 `*_record`（`phone_call_record`、`sms_record`），计量事实用 `*_usage`，系统/协议留痕用 `*_log` / `*_event`。

## Offline Archive vs Online Channel 双轨模式

以 [WeChat Archive Schema](../wechat/README.md)（`wechat_*`）、[Telegram Schema](../telegram/README.md)（`telegram_*`）、[WeCom Schema](../wecom/README.md)（`wecom_*`）与 [`channel/`](../channel/README.md) 为例，区分**统一交互适配层**与**外部平台保真建模层**：

- **外部系统保真轨道**：忠实保留平台一等原语与原始报文（微信 `wxid`/`MsgSvrId`/`wx_type`/`xml`、Telegram `peer_id`/`topic`/`pts`/`entities`、企微 `corp_id`/`MsgAudit sequence`/`sdk_file_id`），服务于全量归档、合规留痕与深度同步。
- **统一渠道轨道（`channel_*`）**：为上层（`Agent <-> Channel`、内置 IM）提供单一、一致的收发与订阅契约，屏蔽平台差异；详见 [FAQ](../schema-faq.md#channel-vs-telegram--wechat--wecom)。

## 通用跨实体挂载模式（`entity_*`）

跨业务域复用的辅助能力统一收口在 [`entity/`](../entity/README.md)（`entity_link`、`entity_label`、`entity_comment`、`entity_attribute`、`entity_revision`、`note`）与 [`rbac/`](../rbac/README.md)（`entity_access_control`）：

- 通过 `(entity_type, entity_id)` 多态定位目标实体（`entity_type` 采用 `PascalCase`，如 `CrmAccount`、`CrmLead`、`ChannelConversation`）。
- 对需要数据库级强参照完整性的热点目标类型，利用 PostgreSQL `generated always as (case when entity_type = '...' then entity_id end) stored references ...` 补充条件外键，兼顾扩展性与约束力。
