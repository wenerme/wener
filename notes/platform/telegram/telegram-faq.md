---
tags:
  - FAQ
---

# Telegram FAQ

## Bot API vs MTProto

| 维度               | Bot API                                                                             | MTProto（Telegram API）                                                              |
| ------------------ | ----------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| 协议与传输         | HTTP JSON（Webhook / `getUpdates`）                                                 | TL 二进制 RPC + 持久连接 Updates                                                     |
| 支持账号           | 仅 Bot 账号                                                                         | User 账号（Userbot / Client）与 Bot 账号                                             |
| 历史消息与列表     | 无法拉取任意历史或对话列表，只能处理实时 Updates                                    | 可拉取对话列表、历史消息、成员与频道帖子                                             |
| 会话标识           | 统一有符号 `chat.id`（无需 `access_hash`）                                          | `Peer`（bare ID 跨类型重叠）+ `InputPeer.access_hash`                                |
| 文本与说明         | 拆分为 `text`/`entities` 与 `caption`/`caption_entities`                            | 统一为 `message.message` + `message.entities`                                        |
| 媒体结构           | 平铺为 `Message` 上的多个字段（`photo`、`video`、`document` 等）                    | 统一放在 `message.media: MessageMedia`，文件类靠 `DocumentAttribute` 细分            |
| 相册 / Media Group | `Message.media_group_id`（`String`），发送用 `sendMediaGroup`                       | `message.grouped_id`（`long`），发送用 `messages.sendMultiMedia`                     |
| 话题 / 线程        | `message_thread_id`、`is_topic_message`、`direct_messages_topic`                    | `reply_to: MessageReplyHeader`（`reply_to_top_id`、`forum_topic`）与 `saved_peer_id` |
| 文件大小限制       | 官方服务端下载 20 MB、上传 50 MB；自建 Local Bot API Server 上传 2000 MB / 下载不限 | 原生支持大文件分片传输（常规 2 GB，Premium 4 GB）                                    |
| 群消息可见性       | 受 Privacy Mode 限制，默认仅收命令/提及/回复（需关闭或设为管理员）                  | 具备账号可见范围的全部消息                                                           |
| 典型场景           | 通知机器人、交互式 Bot、Webhook 集成、业务客服                                      | 完整客户端（含 TDLib）、历史采集、多群监听、账号自动化                               |

- **选型建议**：
  - 只需被动响应命令、推送通知、表单按钮、频道管理等，优先 **Bot API**，接入成本和风控最低。
  - 需要读取历史消息、遍历已加入频道/群组、或以真实用户视角采集时，使用 **MTProto**（或基于 MTProto 的 **TDLib**）。
  - Bot 账号也可以直接通过 MTProto 登录（绕过官方 Bot API Server 的 20/50 MB 文件限制），但 Bot 权限边界（如不能主动给陌生用户发私信、不能遍历所有历史）由服务端决定，不会因换 MTProto 而突破。

## 为什么收到多图相册时会触发多次消息事件？

Telegram 协议层没有“相册容器消息”。一个相册（Album / Media Group）本质上是 **2～10 条独立消息**，共享同一个组标识：

- Bot API：`Message.media_group_id`（`String`，在当前 chat 内唯一）
- MTProto：`message.grouped_id`（`long`）

服务端按单条消息逐一推送，且不提供“组内共 N 条 / 已到最后一条”的字段。需要按一条相册处理时，通常以 `(chat_id, media_group_id)` 或 `(peer_id, grouped_id)` 做短时间窗口防抖（如 300ms～1s），窗口结束后按 `message_id` 排序合并附件与 `caption`。

## 为什么 Telegram 里很多偏移和长度是 UTF-16？

Telegram 在协议传输层（Bot API JSON、MTProto TL `string`）统一使用 **UTF-8**，但文本内的**偏移量（offset / position）与长度（length）**统一按 **UTF-16 code units** 计量。这源自早期客户端原生字符串模型（Android Java、iOS `NSString`、Qt `QString`、JavaScript）均基于 UTF-16。

### 涉及 UTF-16 的常见字段

- **富文本实体**：`MessageEntity.offset` 与 `MessageEntity.length`（覆盖 Bot API 的 `entities`、`caption_entities`、`quote_entities`、`explanation_entities` 及 MTProto 的 `message.entities`、`messageEntityDiff*`）。
- **引用回复定位**：Bot API 的 `TextQuote.position`、`ReplyParameters.quote_position`（以及 MTProto 对应的 `quote_offset`）。

### 为什么含 Emoji 时容易切错？

| 字符范围                          | 示例           | UTF-8 字节 | Unicode Code Points | UTF-16 Code Units       |
| --------------------------------- | -------------- | ---------- | ------------------- | ----------------------- |
| ASCII（`U+0000`～`U+007F`）       | `a`            | 1          | 1                   | 1                       |
| BMP 字符（`U+0080`～`U+FFFF`）    | `中`、`✓`      | 2～3       | 1                   | 1                       |
| 辅助平面（`U+10000`～`U+10FFFF`） | `😀`、生僻汉字 | 4          | 1                   | **2**（Surrogate Pair） |
| 复合 Emoji（ZWJ / 变体选择符）    | `👨‍👩‍👧‍👦`           | 25         | 7                   | **11**（逐码位累加）    |

### 各语言处理要点

- **JS / TS、Java、C#**：字符串索引本身是 UTF-16 code units，可直接对应 `offset` / `length`，但注意不要从代理对中间截断产生孤立 surrogate。
- **Python 3**：`len(s)` 按 Unicode code points 计数，遇到 Emoji 会少算。切分前可先编码为 `utf-16-le`（每 2 字节为 1 单元）：

```python
raw = text.encode("utf-16-le")
part = raw[offset * 2 : (offset + length) * 2].decode("utf-16-le")
```

- **Go / Rust**：`len(s)` 是 UTF-8 字节数。如果只计算长度/映射偏移，无需完整转码 UTF-16，遍历 UTF-8 字节即可（官方算法）：

```go
func utf16Len(s string) int {
    n := 0
    for i := 0; i < len(s); i++ {
        b := s[i]
        if (b & 0xc0) != 0x80 { // 非 UTF-8 continuation byte（每个码位首字节）
            if b >= 0xf0 {      // 4 字节 UTF-8 => 非 BMP => 2 个 UTF-16 code units
                n += 2
            } else {
                n += 1
            }
        }
    }
    return n
}
```

- **发送约束**：官方要求 entity 的 `length` 不应包含末尾空白或换行（需对 entity 内容做右裁剪），但紧随其后的下一个 entity 的 `offset` 仍需计入这些空白；边界错误时 MTProto 会返回 `ENTITY_BOUNDS_INVALID`。

## MTProto 中为什么不能仅凭数字 ID 直接发消息？

MTProto 中 `peerUser`、`peerChat`、`peerChannel` 的裸 ID 空间相互重叠，且访问用户与频道/超级群必须同时携带服务端签发的 `access_hash`（组成 `inputPeerUser` / `inputPeerChannel`）。客户端必须先通过对话列表、更新事件或用户名解析拿到实体并缓存 `access_hash`。Bot API 服务端代为维护了映射，因此直接传编码后的 `chat.id` 即可。

## Bot 在群组里为什么收不到普通成员的发言？

Bot 默认开启 **Privacy Mode**，群组中只能收到 `/` 命令、回复 Bot 的消息、服务消息或 `@bot` 提及。需要接收全部群消息时，需在 `@BotFather`（或 `setMySettings`）中关闭 Privacy Mode（变更后需重新将 Bot 加入群组生效），或直接将 Bot 设为群管理员。

## Limits

### 消息、容量与文件限制

| 类别     | 项目                   | 限制                                 | 说明                                            |
| -------- | ---------------------- | ------------------------------------ | ----------------------------------------------- |
| 消息文本 | `text` 长度            | 1～4096 字符                         | 解析实体后计数                                  |
| 媒体说明 | `caption` 长度         | 0～1024 字符                         | 普通账号；Premium 客户端放宽至 2048 字符        |
| 相册     | Media Group 数量       | 2～10 项                             | `document` / `audio` 仅能与同类型成组           |
| 交互组件 | `callback_data`        | 1～64 bytes                          | 仅适合放短 ID 或状态键，不要塞完整业务 payload  |
| Bot 命令 | `setMyCommands`        | 最多 100 条                          | 单条命令名 1～32 字符（小写字母、数字、下划线） |
| 文件大小 | 用户 / MTProto         | 2 GB（Premium 4 GB）                 | 云端不限文件总个数                              |
| 文件大小 | 官方 Bot API Server    | 下载 20 MB；上传 50 MB（照片 10 MB） | URL 方式发送：照片 5 MB，其他 20 MB             |
| 文件大小 | Local Bot API Server   | 下载不限；上传 2000 MB               | 支持本地路径与 `file://` URI                    |
| 会话容量 | 普通群 / 超级群 / 频道 | 200 人 / 200,000 人 / 订阅不限       | 超级群可开启 Forum Topics                       |

### Bot 发送速率与 Webhook 限制

| 场景                        | 限制                                 | 说明                                                                                                                        |
| --------------------------- | ------------------------------------ | --------------------------------------------------------------------------------------------------------------------------- |
| 单个私聊                    | 约 **1 msg/s**                       | 允许极短突发，持续超限会触发 `429`                                                                                          |
| 单个群组 / 超级群           | **20 msg/min**                       | 同一群内所有发送共享该窗口                                                                                                  |
| 全局群发广播                | 约 **30 msg/s**                      | 向不同用户批量推送的免费上限                                                                                                |
| 付费广播（Paid Broadcasts） | 最高 **1000 msg/s**                  | 需在 `@BotFather` 开启（要求余额 ≥ 100,000 Stars 且 MAU ≥ 100,000），超出免费 30 msg/s 的成功消息按 **0.1 Stars / 条** 扣费 |
| Webhook 端口（官方）        | `443`、`80`、`88`、`8443`            | 自建 Local Bot API Server 可用任意端口与内网 IP                                                                             |
| Webhook 并发连接            | `max_connections`：1～100（默认 40） | Local Bot API Server 支持更高并发                                                                                           |

- **限流处理**：
  - Bot API 触发限流返回 HTTP `429 Too Many Requests`，并在 `parameters.retry_after` 中给出等待秒数；MTProto 对应 `FLOOD_WAIT_X` 错误。
  - 发送队列应按 **单会话桶（chat bucket）+ 全局桶（global bucket）** 双层限速，遇到 `retry_after` 严格退避后再重试，避免反复顶撞导致更长封禁窗口。

## entities

# 参考

- [Telegram Reference](./telegram-reference.md)
- [Telegram Bot API Reference](./bot/telegram-bot-reference.md)
- [Telegram MTProto Reference](./mtproto/telegram-mtproto-reference.md)
- https://core.telegram.org/bots/api
- https://core.telegram.org/bots/faq
- https://core.telegram.org/api/bots/ids
- https://core.telegram.org/api/entities
- https://telegram.org/faq
