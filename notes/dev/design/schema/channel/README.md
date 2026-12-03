---
title: Channel Schema
tags:
  - Design
---

# Channel Schema

- 统一渠道消息适配层（`Agent <-> Channel` / 内置 IM），对应 [Design Channel Service](../../service/channel.md) 与 [CQRS](../pattern/README.md#cqrs)
- 与外部平台深度建模分工见 [FAQ](../schema-faq.md#channel-vs-telegram--wechat--wecom)
- 参考
  - [vercel/chat](https://github.com/vercel/chat)

| subject                    | for                                                        |
| -------------------------- | ---------------------------------------------------------- |
| channel                    | 渠道配置与接入实例（账号 / Bot / 内置 IM）                 |
| channel_state              | 1:1 运行态与观测快照（连接态 / 租约 / 游标 / `snapshot`）  |
| contact                    | 渠道联系人快照                                             |
| conversation / chat        | 会话容器（`Direct` / `Group` / `Channel`）                 |
| conversation / chat member | 会话成员与角色                                             |
| message                    | 统一消息读模型大宽表（免 Join 快照 / 多格式正文 / `raw`）  |
| command                    | 出站指令队列（`Send`/`Edit`/`Delete`/`Typing`/`React`）    |
| event                      | 入站不可变事件收件箱（幂等去重 + `raw`）                   |
| message_seq                | 渠道入站序号计数器（触发器自动分配 `channel_sequence`）    |

| field              | for                                                    |
| ------------------ | ------------------------------------------------------ |
| `sequence`         | 会话内单调时间线序号                                   |
| `channel_sequence` | 渠道维度入站提交序号（订阅游标）                       |
| `thread_id`        | 内部逻辑线程 / 话题分组 ID                             |
| `external_*`       | 外部平台映射 ID（会话 / 消息 / 线程 / 相册组 / 发送人） |
| `recalled_at`      | 撤回时间（区别于软删除 `deleted_at`）                  |
| `reaction`         | 聚合表态对象（`{count, counts, items?}`）              |

- `chat` / `conversation` - 原子通讯容器（Schema 统一用 `conversation`，见 [FAQ](../schema-faq.md#conversation-vs-chat)）
- `thread` - `message` 内部逻辑聚合 ID（`thread_id`）
- `topic` - 论坛式话题分区，统一层归入 `thread_id`
