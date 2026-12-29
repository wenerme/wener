---
tags:
  - IM
  - Interface
---

# Design Channel Service

- Channel 统一消息收发渠道

| subject      | ops                    | for                  |
| ------------ | ---------------------- | -------------------- |
| Channel      | list、get              | 消息接入实例         |
| Conversation | list、get、send、watch | 私聊、群组等收发范围 |
| Message      | list                   | 会话中的历史消息     |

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

如果只需按话题收发或筛选，把话题作为一个独立的寻址维度即可；需要列举、改名或关闭话题时，再考虑单独建模。上游不能表达所请求的投递位置或回复关系时应明确拒绝，不能默默改投主会话。

## 收发

```text
入站：Adapter → ChannelEvent → Worker → Conversation / Message
出站：发送请求 → ChannelCommand + Message → Adapter → 更新投递状态
```

先记录出站意图，再交给 Adapter。这样调用方不必等待上游，工作端宕机后也还能处理原来的发送任务。上游受理、收件人实际收到和已读是不同的事实，不能合成一个“发送成功”。

## ChannelService

统一层持有稳定的渠道、会话和消息引用，Adapter 管理平台标识的映射；凭据和接收器生命周期则留给接入管理端。业务不需要维护上游标识，也不应该在收发消息时操作接入配置。

`watch` 只跟随指定会话的消息，不订阅整个渠道。历史翻页向过去查找消息，实时续接则跟随新消息和对旧消息的更新。历史读取需要能与事件流衔接，避免在“读完历史、开始订阅”之间漏掉变化。

# 参考

- https://core.telegram.org/bots/api
- https://open.feishu.cn/document/server-docs/group/chat/intro
