---
title: Subscription Schema
tags:
  - Design
---

# Subscription Schema

- 事件驱动的订阅路由：`source ──filter / decision──▶ target`
- `source` 是可被 subscribe 的对象，`target` 是可被 publish 的对象；`subscription` 负责持久化关系、筛选判定与投递状态，具体事件的产生与目标投递由各支持模块各自实现（支持 `Channel → Channel`、`Channel → AgentSession`、`Entity → Webhook`、`Entity → Notification` 等任意组合）
- 对应 NATS Subject 约定：

```text
Source 模块发布                       Subscription Router 匹配 / 判定                      Target 模块消费与投递
event-subscription.source            event_subscription                                   event-subscription.target
  .<source_type>.<source_id>.<event> ──▶ + event_subscription_delivery (decision/retry) ──▶   .<target_type>.<target_id>.<event>
```

| subject                       | for                                                                   |
| ----------------------------- | --------------------------------------------------------------------- |
| `event_subscription`          | 订阅关系：`source`、事件类型、静态 `filter`、可选 `decision`、`target` |
| `event_subscription_delivery` | 单次事件投递记录：冻结路由与事件、决策结果 `decision_*`、状态机、租约与重试 |

归档订阅时保留投递记录。单独物理删除订阅前，应按留存策略先清理引用它的投递记录。

| field                         | for                                                                    |
| ----------------------------- | ---------------------------------------------------------------------- |
| `source_type` / `source_id`   | 可订阅对象定位（由各模块定义，如 `Channel`、`Entity`、`AgentSession`） |
| `target_type` / `target_id`   | 可发布对象定位（由各模块定义，如 `Channel`、`AgentSession`、`Webhook`） |
| `target_options`              | 传给目标模块的投递选项（如目标会话、格式、签名配置引用）               |
| `filter`                      | 结构化文档查询断言（类 MongoDB query，如 `$in`/`$ne`/`$gt`，`{}` 匹配全部） |
| `decision`                    | 可选自然语言过滤条件（`text`），交由决策模型判定是否命中                  |
| `decision_status` / `_result` | 决策状态（`Pending`/`Matched`/`Suppressed`/`Error`）与结构化结果摘要 |
| `result` / `error_*`          | 投递返回摘要（如目标 `commandId` 或 Webhook 状态码/片段）、耗时与错误  |

## 典型路由示例

| `source` | `event_type` | `filter` | `decision` | `target` |
| --- | --- | --- | --- | --- |
| `Channel` / `chn_1` | `channel.message.created.v1` | `{"data.chatId":"chchat_1","data.direction":"Inbound"}` | `是否在报告尚未恢复的线上故障？` | `AgentSession` / `aias_1` |
| `Channel` / `chn_1` | `channel.message.created.v1` | `{"data.chatId":"chchat_1","data.direction":"Inbound"}` | 留空 | `Channel` / `chn_2`（跨渠道转发/桥接） |
| `Service` / `tickets` | `entity.status.changed.v1` | `{"data.entityType":"Ticket","data.before.status":{"$in":["Open","Pending"]},"data.after.status":"Blocked"}` | 留空 | `Webhook` / `whk_1` |

## 投递 Payload

模块间通过统一的 CloudEvents 1.0 结构化 JSON 传递事件（`source` + `id` 唯一标识一次发生，`type` 标识事件类型与版本，业务负载放在 `data`），对应 [CloudEvents JSON](https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/formats/json-format.md)：

```ts
/** CloudEvents 1.0 结构化事件信封 */
export interface SubscriptionEvent<T extends Record<string, unknown> = Record<string, unknown>> {
  specversion: '1.0';
  id: string;
  source: string; // e.g. urn:channel:chn_1 / urn:service:tickets
  type: string;   // e.g. channel.message.created.v1 / entity.status.changed.v1
  time: string;   // RFC 3339 timestamp
  subject?: string;
  dataschema?: string;
  datacontenttype?: 'application/json';
  data: T;
}

/** 渠道消息创建事件（type = 'channel.message.created.v1'） */
export interface ChannelMessageCreatedData {
  channelId: string;
  chatId: string;
  messageId: string;
  threadId?: string;
  topicId?: string;
  direction: 'Inbound' | 'Outbound' | 'System';
  senderId?: string;
  text?: string;
}

/** 实体状态变更事件（type = 'entity.status.changed.v1'） */
export interface EntityStatusChangedData {
  entityType: string;
  entityId: string;
  revision: number;
  before: { status: string | null };
  after: { status: string | null };
}

/** 传给 Target 模块的投递载荷（NATS target subject 消息体） */
export interface SubscriptionDeliveryPayload<T extends Record<string, unknown> = Record<string, unknown>> {
  deliveryId: string;
  subscriptionId: string;
  subscriptionRevision: number;
  targetType: string;
  targetId: string;
  targetOptions: Record<string, unknown>;
  event: SubscriptionEvent<T>;
}
```

## 状态机与重试

不单独拆 `evaluation` 表，由 `event_subscription_delivery` 通过 `--region decision` 与 `--region delivery` 两阶段覆盖「决策」与「投递」，共用同一套租约列（`lease_token` / `lease_expires_at` / `available_at`）：

```text
有 decision: Pending ⇄ Deciding ──(Suppressed)──▶ Suppressed
                           │
                       (Matched)
                           ▼
无 decision: ──────────▶ Ready ⇄ Delivering ──▶ Delivered
                                       │
                                (永久错误/耗尽)
                                       ▼
                                     Failed
```

1. **去重与冻结**：入口校验事件契约并按 `(tid, source_type, source_id, event_type)` 匹配活跃订阅，使用 `filter`（MongoDB 风格文档查询断言）筛选命中后插入 `event_subscription_delivery`，冻结 `owner`、`target_*`、`decision` 与原 `event`。唯一约束 `(tid, subscription_id, event_source, event_id)` 保证每条订阅对同一事件只生成一行。纯静态订阅（`decision is null`）直接落 `Ready`（`decision_status is null`），需自然语言决策的落 `Pending`（`decision_status = 'Pending'`）。
2. **自然语言决策（`Pending ⇄ Deciding`）**：决策 worker 原子认领到期的 `Pending`（或租约过期的 `Deciding`），签发新 `lease_token` 并递增 `decision_attempt_count`，将冻结的 `decision` 文本与事件交给决策模型求值。完成后校验 token 写回 `decision_status`、`decision_result` 与 `decided_at` 并释放租约：`Matched` 转 `Ready`；`Suppressed` 转终态 `Suppressed`；临时失败记 `decision_status = 'Error'` 退回 `Pending` 并推迟 `available_at`（耗尽预算记 `Failed`）。[Model Service](../../service/model.md)
3. **模块投递（`Ready ⇄ Delivering`）**：进入 `Ready` 后通知对应 `target_type` 模块（通过 NATS `event-subscription.target.<target_type>.<target_id>.<event>` 唤醒或由模块按 `target_type` 补偿拉取）。模块原子认领行、签发 `lease_token`、递增 `attempt_count`，完成后校验 token 写 `Delivered` / `Failed`（连同 `duration_ms`、`result` 或 `error_*`）或退回 `Ready` 重试。因 `decision_status` 已固化为 `Matched`，投递重试不会重复调用决策模型。
4. **模块消费边界与安全**：
   - 创建订阅时校验 `(tid, owner)` 对 `source` 的读权限与对 `target` 的写权限；实际投递前按冻结的 `(tid, owner, target_type, target_id)` 再次鉴权，权限撤销即记 `Failed`。
   - 各模块使用 `delivery.id` 作下游幂等键：`AgentSession` 写入 `ai_agent_command.idempotency_key`（入队即 `Delivered`）；`Channel` 写入 `channel_command.idempotency_key`（同时由模块检查回环/自发消息防止 `Channel ↔ Channel` 死循环）；`Webhook` 校验登记端点与出站地址策略，POST `application/cloudevents+json` 并携带 `Idempotency-Key: <delivery.id>` 与签名。
