---
title: Channel Schema
tags:
  - Design
---

# Channel Schema

- 统一渠道消息适配层
- 参考
  - [vercel/chat](https://github.com/vercel/chat)

| subject         | for                                                               |
| --------------- | ----------------------------------------------------------------- |
| channel         | 渠道接入实例与配置、连接状态、接收器租约、游标及观测快照          |
| contact         | 渠道联系人快照                                                    |
| chat            | 会话容器（`Direct` / `Group` / `Channel`）及最新消息水位线        |
| chat_member     | 会话成员与角色                                                    |
| chat_user_state | 用户维度的已读水位线、未读计数与个人偏好（置顶 / 静音 / 归档）    |
| message         | 统一消息读模型大宽表（免 Join 快照 / 多格式正文 / `raw`）         |
| command         | 出站指令队列（`Send`/`Edit`/`Delete`/`Typing`/`React`）           |
| event           | 入站不可变事件收件箱（幂等去重 + `raw`）                          |
| message_seq     | 渠道入站序号计数器（触发器自动分配 `channel_sequence`）           |

| field                  | for                                                    |
| ---------------------- | ------------------------------------------------------ |
| `sequence`             | 写入方在消息进入时间线时分配的会话内单调序号，用于计算未读 |
| `channel_sequence`     | 渠道维度入站提交序号（订阅游标）                       |
| `thread_id`            | 会话内的讨论线程 ID                                    |
| `external_*`           | 外部平台映射 ID（会话 / 消息 / 线程 / 相册组 / 发送人） |
| `recalled_at`          | 撤回时间（区别于软删除 `deleted_at`）                  |
| `reaction`             | 聚合表态对象（`{count, counts, items?}`）              |
| `last_read_sequence`   | 用户已读水位线（`marked_unread_at` 支持手动标为未读）  |
| `title_override`       | `chat_user_state` 的个人备注名，`NULL` 时显示 `chat.title` |

- `channel` - 独立接入实例，可以关联多个 chat。所有者用 `owner_type` / `owner_id` 表达，阅读进度和个人偏好按 `(chat_id, user_id)` 记录。
- `chat` - 原子通讯容器（与 `telegram_chat`、`wecom_chat` 对齐，短于 `conversation`，见 [FAQ](../schema-faq.md#conversation-vs-chat)）
- `thread` - 归到同一串讨论的消息。`reply_to_message_id` 单独记录回复的是哪条消息。
- `topic` - 可独立投递消息的话题分区。统一层可考虑增加 `topic_id`，目前只有平台层的 `telegram_topic`。[各平台的路由差异](../../service/channel.md#topic-thread-reply)
- 数据库触发器只分配 `channel_sequence`。写入方需要以 `sequence` 推进会话消息水位；尚未进入时间线的消息可以留空。
- 接收器只更新连接状态、租约、游标和快照，用 `runtime_revision` 做 CAS，不推进配置的 `revision`。两类更新仍共享同一行锁。

## FAQ

### 个人接入和共享接入时，同一个群会存几份？

一个 `channel` 对应一份托管的外部平台接入，令牌续期沿用原 `channel`。`channel_chat` 的唯一键是 `(channel_id, external_chat_id)`。以飞书群搜索为例，用户凭据和应用凭据对应不同的调用身份和可见范围。[飞书开放平台 · 搜索可见的群](https://open.feishu.cn/document/server-docs/group/chat/search?lang=zh-CN)

- **个人接入**时，甲和乙分别授权自己的飞书账号，各有一个归属本人的 `channel`。系统托管凭据和续期，按各自的授权 scope 和上游权限同步与收发。两份接入都同步到同一个飞书群时，本地各有一条 `channel_chat`。代价是凭据、游标和数据分别维护，同一条上游消息可能重复存储并触发两份订阅。
- **共享接入**时，团队用同一个应用或 Bot 身份接入。获授权的用户共用一个 `channel` 和对应的 `channel_chat`，复用同一份同步结果。可同步的数据和发信身份取决于这个共享接入在上游的权限。

`channel_chat_user_state` 按 `(chat_id, user_id)` 保存本地已读水位和个人偏好。多人共用一个 chat 时，每个人各自记录阅读进度和备注名。
