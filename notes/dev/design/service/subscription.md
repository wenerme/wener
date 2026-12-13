---
title: Subscription Service
tags:
  - Design
  - Interface
---

# Subscription Service

生产方只发布本模块的事件，不必知道有哪些消费者或它们会如何处理。订阅保存单个来源到单个目标的路线，筛选事件并记录投递；目标模块负责鉴权和实际操作。

[Subscription Schema](../schema/subscription/README.md) · [`ISubscriptionService.d.ts`](./ISubscriptionService.d.ts)

```text
Source ──▶ publishEvent ──▶ filter ──▶ Delivery ──▶ decision? ──▶ Target
```

## 订阅管理

租户和操作主体取自可信调用上下文。创建或改路线时检查 owner 能否读取来源、写入目标。更新使用 `revision`；暂停或归档只停止匹配新事件，已生成的投递仍以原快照为准。

创建时省略 `filter` 或传 `{}` 表示不过滤。更新补丁只修改传入的字段，清除自然语言条件需显式传 `decision: null`。

## 发布与接收

事件信封和投递载荷与 Schema 共用声明。入口应校验已授权的来源引用与 CloudEvents 信封中的 `source` URI 一致，不能从事件 `data` 推断租户或权限。发布确认表示匹配完成、应投递的记录已持久化，不等待目标处理。

- 静态 `filter` 先筛选，只支持约定的操作符，不承诺完整 MongoDB 查询语义。需要自然语言判定时，交给 [Model Service](./model.md#model-service) 的 `decide`。两者只决定是否投递，命中不授予目标权限，也不执行目标操作。
- 同一订阅按 `event.source` + `event.id` 去重。投递记录冻结订阅版本、目标和事件；通知只是唤醒，恢复和重试以持久投递及已保存的决策为准，不随订阅改动而改投。AgentSession 和 Channel 用同一投递 ID 做受理去重；Webhook 只能随请求传幂等键，接收端不去重时，响应丢失后的重投仍可能重复执行。
- 路线冻结不冻结授权，实际投递前仍需复检权限。目标模块按自身约束执行：渠道转发需保留来源或回环标记，避免消息回流后再次触发同一订阅；Webhook 只走已授权端点并遵守出站策略。
- `Delivered` 是交接回执：Channel 命令入队、Agent Input 入队或 Webhook 返回成功，都不等于下游业务已经完成。AgentSession 返回的 `referenceId` 是 `inputId`，可用于 [查询输入](./agent-session.md#input)；此时可能还没有 Run 或外部 Command。
