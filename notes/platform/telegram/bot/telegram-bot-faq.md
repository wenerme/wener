---
tags:
  - FAQ
  - Bot
---

# Telegram Bot FAQ

- parse mode 推荐 html
- MarkdownV2 和 html 都支持所有 entities, 但是 markdown v2 要处理更多的转义问题
  - html 只处理 `<>&`, 且好解析
  - MarkdownV2 需要处理标点之类的, 也更容易出现语法歧义

## 一条消息共有几类？顶层会不会同时出现多种媒体？

Bot API 的 `Message` 分为 **3 大类**（不只是文本和媒体）：

1. **纯文本消息**：携带 `text`（可选 `entities`、`link_preview_options`）。
2. **媒体 / 富内容消息**：携带单个主媒体字段（`photo`、`video`、`audio`、`document`、`poll`、`location` 等），可选 `caption`。
3. **系统服务消息（Service Message）**：会话事件通知，如 `new_chat_members`、`left_chat_member`、`pinned_message`、`forum_topic_created`、`video_chat_started`、`successful_payment` 等（MTProto 底层为独立 `messageService` 构造器）。

语义上单条消息**只包含 1 个主媒体**（多图/多视频通过多条消息共享 `media_group_id` 表达；仅 `paid_media` 内部数组可含多项媒体）。但 Bot API 为向后兼容旧客户端，会在 JSON 顶层同时返回 3 组冗余字段，解析器必须按「具体类型优先于兼容父类」单选分发：

| 真实类型     | 同时返回的兼容字段 | 解析顺序                          |
| ------------ | ------------------ | --------------------------------- |
| `animation`  | `document`         | 先判 `animation`，再判 `document` |
| `live_photo` | `photo`            | 先判 `live_photo`，再判 `photo`   |
| `venue`      | `location`         | 先判 `venue`，再判 `location`     |

## Bot 如何判断一组 Media Group（相册）消息收完成了？

**协议层无法确定性判断。** Telegram 不提供“本组共几条”或“最后一条”标记，服务端只是把 2～10 条共享 `media_group_id` 的普通 `Message` 逐条推送。

工程上以 `(chat.id, media_group_id)` 为键缓存消息（按 `message_id` 去重并升序排列），采用 **滑动防抖 + 提前结束条件**：

- **静默超时（核心）**：每收到一条同组消息重置定时器（常见 **500ms～1s**），超时无新成员到达即视为收完并 flush。
- **硬上限超时**：自首条到达起设总上限（如 **2s～3s**），避免网络抖动导致无限推迟。
- **满 10 条立刻结束**：协议上限为 10 项，收满 10 条可直接 flush，不必继续等待。
- **串行消费辅助**：`getUpdates` 串行拉取时同批次通常已包含整组；Webhook 并发推送可能乱序，不要仅凭收到下一条其他消息就提前截断。

实战注意点：

- **不要阻塞 Webhook**：收到单条消息立即写入缓冲并返回 `200 OK`，由异步任务触发 flush，避免占满 `max_connections` 或触发重试。
- **多实例共享状态**：Webhook 并发请求可能落在不同实例，不能只放进程内存。可用 Redis（存列表 + 刷新 `flush_at`，worker 扫描到期加锁消费）或先按普通消息落库，由后台 worker 聚合 `max(received_at) < now - 800ms` 的 pending 分组。
- **迟到兜底**：flush 后短期保留组记录，若极端情况下又收到迟到的同组消息，将其追加更新到已有聚合结果中。

## 客户端把文本、图片、视频整合在一个气泡里，是客户端自己聚合的吗？

**是的，主要是客户端按 `grouped_id`（Bot API 为 `media_group_id`）自行聚合渲染的行为。**

- **相册（Media Group）**：
  - 服务端只负责给同一批 `sendMediaGroup` / `messages.sendMultiMedia` 发出的 2～10 条消息打上相同的 `grouped_id`，它们在协议与存储上仍是完全独立的消息（拥有各自的 `message_id`）。
  - 客户端渲染时间线时，将相邻且 `grouped_id` 相同的图片/视频聚合成一个网格气泡；多文件/多音频则聚合在一个列表气泡中。
  - **Caption 显示规则**：只有组内**恰好 1 条**消息带非空文字时，客户端才会把该文字显示在整组相册气泡下方（若设置 `show_caption_above_media` / `invert_media` 则显示在上方）；若多条消息都带文字，气泡下方不汇总展示，只在点开单张图/视频预览时各自显示。
  - 正因为底层仍是独立消息，客户端允许对相册中的单张图片单独回复、转发或删除；删除一张后客户端会对其余同组消息重新排版。
- **图文链接预览（另一种常见视觉合体）**：纯文本消息带 URL 触发 `messageMediaWebPage` 预览时，客户端会把大图/视频预览与文本画在同一个气泡里，这本身是**单条消息**，与 Media Group 无关。

## `sender_chat` 和 `from` 同时存在时以哪个为准？

当消息代表某个群组或频道发出时（例如匿名群管理员发言，或关联频道帖子自动转发至讨论群），Bot API 会填充 `sender_chat`；在非频道会话中，出于向后兼容同时会在 `from` 中填入占位假用户。判断真实发件主体时应优先检查 `sender_chat`。

## 为什么 `reply_to_message` 拿不到更深层回复或跨群回复？

- `reply_to_message` 仅表示**同会话、同线程**内的直接被回复消息，且该对象内部不再嵌套其自身的 `reply_to_message`。
- 跨会话或跨话题回复时，来源信息放在 `external_reply` 而非 `reply_to_message`；若只是局部引用原文片段，则附带在 `quote` 中。

# 参考

- [Telegram Bot API Reference](./telegram-bot-reference.md)
- [Telegram FAQ](../telegram-faq.md)
- https://core.telegram.org/bots/api
- https://core.telegram.org/constructor/message
