---
tags:
  - IM
  - Interface
---

# Design Channel Service

Channel Service 统一管理渠道接入、会话和消息。业务调用方读写统一模型；Webhook、轮询、长连接、平台鉴权和协议转换由 Adapter 负责。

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

- Channel - 接入实例，一个账号
- Conversation / Chat - 一个聊天 - direct, group
- Session - 一个会话,可能和 chat, conversation 是一样的
- Thread - 会话中的一串讨论，平台可用独立频道或根消息标识它。
- Topic - 可寻址的话题分区。部分平台也用 topic 指会话简介。

### Topic、Thread 与 Reply {#topic-thread-reply}

| 平台                  | 消息发到哪里                                                                                                                               | 回复如何表示                                                                                                                                                                                                                                                                |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Telegram 论坛群       | Bot API 用 `chat_id` 和 `message_thread_id` 选论坛话题。MTProto 中，非 General 话题的 ID 等于创建话题的服务消息 ID，General 的 ID 为 `1`。 | 在同一话题内，用 `reply_parameters.message_id` 指定要回复的消息。[Forum topics](https://core.telegram.org/api/forum) · [sendMessage](https://core.telegram.org/bots/api#sendmessage)                                                                                        |
| Telegram 频道私信     | 一个 monoforum 中，每位用户对应一个 topic。Bot API 用 `direct_messages_topic_id` 选这个收件位置。                                          | 同一 topic 内还支持消息线程，两种 ID 有独立含义。[Direct messages to channels](https://core.telegram.org/api/monoforum)                                                                                                                                                     |
| Discord Forum / Media | 每个帖子都是 thread channel。`parent_id` 指向论坛或媒体频道，后续消息发往帖子的 channel ID。                                               | 在帖子内回复某条消息时，`message_reference.message_id` 指向被回复消息。`applied_tags` 是帖子的分类标签。[Threads](https://docs.discord.com/developers/topics/threads) · [Message](https://docs.discord.com/developers/resources/message#message-reference-object)           |
| Slack                 | `channel` 选会话，`thread_ts` 选根消息。会话的 `topic` 是可编辑的说明文字。                                                                | 同一串回复使用根消息的 `ts`。即使回复的是讨论中某人的发言，单凭 `thread_ts` 也只能定位到根消息。[chat.postMessage](https://docs.slack.dev/reference/methods/chat.postMessage/) · [conversations.setTopic](https://docs.slack.dev/reference/methods/conversations.setTopic/) |

例如向 Telegram 论坛的「发布」话题发一条新通知，只需选中该话题。回复同话题里昨天的公告，投递位置相同，另带公告的消息 ID。统一层需要支持按话题收发和筛选时，可在 `Message`、`SendMessageRequest`、`ListMessageRequest` 增加可选的 `topicId`，由 Adapter 映射上游 ID。`threadId` 和 `replyToMessageId` 各自保留。只有需要列举、改名或关闭话题时，再考虑独立的话题资源。

## 收发

```text
入站：Adapter → ChannelEvent → Worker → Conversation / Message
出站：sendMessage → ChannelCommand + Message → Adapter → 更新投递状态
```

## ChannelService

调用方使用内部 `channelId`、`conversationId` 和 `messageId`。平台 ID 由 Adapter 映射，凭据和接收器生命周期由管理接口负责。

```ts
type ChannelRequestOptions = Readonly<{ signal?: AbortSignal }>;
type PageRequest = { limit?: number; before?: string };
type Page<T> = { items: readonly T[]; beforeCursor?: string };

type Channel = { id: string; platform: string; name?: string };
type Conversation = { id: string; channelId: string; title?: string };

type MessagePart = { type: 'text'; text: string } | { type: 'image'; attachmentId: string };

type Message = {
  id: string;
  conversationId: string;
  senderId?: string;
  threadId?: string;
  replyToMessageId?: string;
  content: readonly MessagePart[];
  createdAt: string;
} & ({ direction: 'inbound' } | { direction: 'outbound'; deliveryStatus: 'pending' | 'sent' | 'failed' });

type GetChannelRequest = { channelId: string };
type ListConversationRequest = PageRequest & { channelId?: string };
type GetConversationRequest = { conversationId: string };
type ListMessageRequest = PageRequest & { conversationId: string; threadId?: string };
type ListMessageResult = Page<Message> & { streamCursor: string };

type SendMessageRequest = {
  conversationId: string;
  threadId?: string;
  replyToMessageId?: string;
  content: readonly MessagePart[];
  idempotencyKey: string;
};

type SubscribeMessageRequest = { conversationId: string; after?: string };
type MessageEvent = { type: 'message.created' | 'message.updated'; cursor: string; message: Message };

interface IChannelService {
  listChannel(options?: ChannelRequestOptions): Promise<readonly Channel[]>;
  getChannel(input: GetChannelRequest, options?: ChannelRequestOptions): Promise<Channel | undefined>;
  listConversation(input?: ListConversationRequest, options?: ChannelRequestOptions): Promise<Page<Conversation>>;
  getConversation(input: GetConversationRequest, options?: ChannelRequestOptions): Promise<Conversation | undefined>;
  listMessage(input: ListMessageRequest, options?: ChannelRequestOptions): Promise<ListMessageResult>;
  sendMessage(input: SendMessageRequest, options?: ChannelRequestOptions): Promise<Message>;
  subscribeMessage(input: SubscribeMessageRequest, options?: ChannelRequestOptions): AsyncIterable<MessageEvent>;
}
```

- `beforeCursor` 用于向前翻历史；`streamCursor` 传给 `subscribeMessage.after`，用于接上列表读取后的消息变化。断线后，从最后处理的事件 `cursor` 继续。
- `sendMessage` 返回已记录的消息，可能仍是 `pending`。用同一 `idempotencyKey` 重试同一次发送；`sent` 只表示上游已接受，不表示送达或已读。
- 指定的线程、回复目标必须属于目标会话。Adapter 不支持相应能力时明确报错，不降级为向主会话发送。

# 参考

- https://core.telegram.org/bots/api
- https://open.feishu.cn/document/server-docs/group/chat/intro
