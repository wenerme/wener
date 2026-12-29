---
tags:
  - FAQ
---

# 事件驱动 FAQ

- [事件驱动](./README.md)

## 事件应该是 Fat Event 还是 Thin Event？

看消费者需求：

- 消费者多、对延迟敏感、源服务不适合频繁回查：偏 Fat Event。
- 数据敏感、契约要稳定、源数据一致性重要：偏 Thin Event。
- 常见折中：事件包含 ID、关键展示字段、版本号和必要上下文，敏感/大字段回查。

## EDA 是否等于 Event Sourcing？

不是。

- EDA 是架构风格，强调组件通过事件异步协作。
- Event Sourcing 是状态持久化模式，强调事件是事实源，当前状态由事件回放得到。
- 可以使用 EDA 而不做 Event Sourcing；也可以在局部领域使用 Event Sourcing。

## 事件是否必须可靠投递？

取决于业务：

- 订单、支付、账务、库存事件通常必须可靠。
- 埋点、在线状态、typing、非关键通知可以允许丢失或采样。
- 可靠投递通常意味着持久化、ACK、重试、DLQ、幂等和补偿。

## 如何选择 topic？

常见维度：

- 按领域：`order-events`、`payment-events`。
- 按事件类型：`order-created`、`order-cancelled`。
- 按用途：`integration-events`、`audit-events`。
- 按租户/地域分片：高隔离或合规场景。

避免 topic 过细导致治理困难，也避免所有事件都塞进一个 topic 导致权限、保留、消费策略无法区分。
