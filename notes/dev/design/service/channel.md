---
tags:
  - IM
  - Interface
---

# Design Channel Service

Channel Service 统一消息的收发和历史读取，让业务代码不必随上游协议变化。Webhook、轮询、长连接、平台鉴权和协议转换由 Adapter 负责；平台怎样组织会话、支持哪些投递目标，仍以平台能力为准。

## 术语 {#glossary}

| 英文         | 中文 |
| ------------ | ---- |
| Channel      | 渠道 |
| Conversation | 会话 |
| Chat         | 聊天 |
| Session      | 会话 |
| Thread       | 线程 |
| Topic        | 话题 |
| Message      | 消息 |

- Channel - 消息接入实例，例如绑定上游账号的渠道，也可以是内置渠道。
- Conversation / Chat - 收发和读取历史的会话范围，例如私聊或群组。
- Session - 通用的会话术语，视平台语境可与 Conversation 或 Chat 同义。
- Thread - 会话中的一串讨论，平台可用独立频道或根消息标识它。
- Topic - 可寻址的话题分区。部分平台也用 topic 指会话简介。

### Topic、Thread 与 Reply {#topic-thread-reply}

| 平台                  | 消息发到哪里                                                                                                                               | 回复如何表示                                                                                                                                                                                                                                                                |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Telegram 论坛群       | Bot API 用 `chat_id` 和 `message_thread_id` 选论坛话题。MTProto 中，非 General 话题的 ID 等于创建话题的服务消息 ID，General 的 ID 为 `1`。 | 在同一话题内，用 `reply_parameters.message_id` 指定要回复的消息。[Forum topics](https://core.telegram.org/api/forum) · [sendMessage](https://core.telegram.org/bots/api#sendmessage)                                                                                        |
| Telegram 频道私信     | 一个 monoforum 中，每位用户对应一个 topic。Bot API 用 `direct_messages_topic_id` 选这个收件位置。                                          | 同一 topic 内还支持消息线程，两种 ID 有独立含义。[Direct messages to channels](https://core.telegram.org/api/monoforum)                                                                                                                                                     |
| Discord Forum / Media | 每个帖子都是 thread channel。`parent_id` 指向论坛或媒体频道，后续消息发往帖子的 channel ID。                                               | 在帖子内回复某条消息时，`message_reference.message_id` 指向被回复消息。`applied_tags` 是帖子的分类标签。[Threads](https://docs.discord.com/developers/topics/threads) · [Message](https://docs.discord.com/developers/resources/message#message-reference-object)           |
| Slack                 | `channel` 选会话，`thread_ts` 选根消息。会话的 `topic` 是可编辑的说明文字。                                                                | 同一串回复使用根消息的 `ts`。即使回复的是讨论中某人的发言，单凭 `thread_ts` 也只能定位到根消息。[chat.postMessage](https://docs.slack.dev/reference/methods/chat.postMessage/) · [conversations.setTopic](https://docs.slack.dev/reference/methods/conversations.setTopic/) |

Topic 选会话内的投递分区，thread 选讨论串，reply 指向被回复的那条消息。上游可以复用同一个 ID 表示不同关系，统一层仍需保留各自语义。例如向 Telegram 论坛的「发布」话题发新通知，选中话题即可；回复昨天的公告时，投递位置不变，另带公告的消息 ID。

如果需要按话题收发和筛选，可另加可选的 `topicId`，不借用 `threadId` 或 `replyToMessageId`。只有要列举、改名或关闭话题时，才需要考虑独立的话题资源。指定的线程、回复目标必须属于目标会话；Adapter 不支持请求的语义时明确报错，不能改投主会话。

## 收发

```text
入站：Adapter → ChannelEvent → Worker → Conversation / Message
出站：sendMessage → ChannelCommand + Message → Adapter → 更新投递状态
```

发送受理只表示本地已记录消息，返回时可能仍是 `pending`。同一次发送用同一个 `idempotencyKey` 重试。`sent` 只确认上游已接受，不代表消息已送达或已读。

## ChannelService

调用方使用内部 `channelId`、`conversationId` 和 `messageId`。平台 ID 由 Adapter 映射，凭据和接收器生命周期由管理接口负责。

TypeScript 声明：[`IChannelService.d.ts`](./IChannelService.d.ts)。

历史分页和事件续接是两条不同的进度：`beforeCursor` 用于翻到更早的消息；`streamCursor` 传给 `subscribeMessage.after`，从列表读取的位置接上后续消息变化。事件流断线后用最后已处理的事件 `cursor` 续接，不用历史分页游标。

# 参考

- https://core.telegram.org/bots/api
- https://open.feishu.cn/document/server-docs/group/chat/intro
