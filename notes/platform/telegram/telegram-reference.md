---
tags:
  - Reference
redirects:
  - /notes/service/im/telegram/telegram-reference
---

# Telegram Reference

- [Bot API Reference](./bot/telegram-bot-reference.md) - HTTP JSON、Entity、Media、`media_group_id`、Bot 限制
- [MTProto Reference](./mtproto/telegram-mtproto-reference.md) - `Peer`/`InputPeer`、`message`、`MessageMedia`/`DocumentAttribute`、`grouped_id`
- [Telegram FAQ](./telegram-faq.md) - Bot API vs MTProto 对比、相册多事件聚合、UTF-16 偏移、Privacy Mode

## 接入方式

| 接入方式    | 消息格式                        | 适用场景                          |
| ----------- | ------------------------------- | --------------------------------- |
| Bot API     | JSON                            | Bot、Webhook、频道消息接收        |
| MTProto API | TL 二进制协议，SDK 转换成对象   | 用户账号、频道/群组采集、历史消息 |
| TDLib       | 基于 MTProto 的结构化 JSON 接口 | 完整 Telegram Client 开发         |

## Chat / 会话类型

| 类型     | chat.type    | 主要用途                 | 特点                                   |
| -------- | ------------ | ------------------------ | -------------------------------------- |
| 私聊     | `private`    | 用户与用户、用户与 Bot   | 一对一交流                             |
| 普通群组 | `group`      | 小型多人聊天             | 最多 200 人                            |
| 超级群组 | `supergroup` | 大型社区、讨论群         | 最多 20 万人，可开启话题               |
| 频道     | `channel`    | 新闻发布、公告、资讯订阅 | 主要由管理员发布，订阅人数不设固定上限 |

- Bot API：`chat.type` 区分 `private`、`group`、`supergroup`、`channel`，单次消息体直接提供编码后的 `chat.id`
- MTProto：通过 `Peer`（`peerUser`、`peerChat`、`peerChannel`）定位目标，结合 `Channel` flags（`broadcast`、`megagroup`、`gigagroup`、`forum`、`monoforum`）区分频道、超级群、话题群与频道私信

| 特殊形式                   | 底层归属                    | 说明                               |
| -------------------------- | --------------------------- | ---------------------------------- |
| Forum Topics（话题）       | Supergroup                  | 群组内部按照 Topic 分讨论          |
| Discussion Group（讨论群） | Supergroup                  | 与频道关联，频道帖子可以有评论区   |
| Gigagroup（广播式超级群）  | Channel 构造器              | 超大规模，只有管理员能发布         |
| Secret Chat（秘密聊天）    | 独立加密会话                | 一对一端到端加密，不是普通云端私聊 |
| Saved Messages（收藏）     | 自己的私聊空间              | 给自己发送消息                     |
| Bot Chat                   | Private                     | 与 Bot 一对一对话                  |
| Channel Direct Messages    | 特殊 Supergroup / Monoforum | 频道接收私信，可按独立话题组织     |

## 核心模型对照

| 概念               | Bot API                                                          | MTProto                                                        |
| ------------------ | ---------------------------------------------------------------- | -------------------------------------------------------------- |
| 会话标识           | 有符号 64-bit `chat.id`                                          | `Peer`（bare ID）+ `InputPeer.access_hash`                     |
| 富文本实体         | `entities` / `caption_entities`（`MessageEntity.type`）          | `message.entities`（`messageEntity*` Constructor）             |
| 媒体附件           | `Message` 顶层平铺字段（`photo`、`video`、`document` 等）        | `message.media: MessageMedia` + `DocumentAttribute`            |
| 相册 / Media Group | `Message.media_group_id`（`String`），发送 `sendMediaGroup`      | `message.grouped_id`（`long`），发送 `messages.sendMultiMedia` |
| 话题 / 线程        | `message_thread_id`、`is_topic_message`、`direct_messages_topic` | `reply_to: MessageReplyHeader`、`saved_peer_id`                |

详细字段与类型对照见 [Bot API Reference](./bot/telegram-bot-reference.md) 与 [MTProto Reference](./mtproto/telegram-mtproto-reference.md)。

## Chat ID {#chat-id}

Bot API 与 TDLib 使用统一编码的有符号 64-bit **dialog ID**（有效位不超过 52 bit，范围 `-4000000000000` ～ `1099511627775`，可安全存入 JS `number`）；MTProto 内部按 Peer 类型分别维护独立自增 ID，数值会重叠。

| 形式（Bot API / TDLib）              | 对应类型                       | MTProto Peer                            | MTProto 原始范围                        | 换算公式（MTProto → Bot API）     |
| ------------------------------------ | ------------------------------ | --------------------------------------- | --------------------------------------- | --------------------------------- |
| 正数，如 `123456789`                 | 用户、私聊                     | `peerUser.user_id`                      | `1` ～ `1099511627775` (`0xffffffffff`) | `user_id`                         |
| 负数，如 `-123456789`                | 普通群组                       | `peerChat.chat_id`                      | `1` ～ `999999999999`                   | `-chat_id`                        |
| `-100` 开头，如 `-1001234567890`     | 频道、超级群                   | `peerChannel.channel_id`                | `1` ～ `997852516352`                   | `-(1000000000000 + channel_id)`   |
| `-2002147483649` ～ `-4000000000000` | Monoforum（频道私信）          | `peerChannel.channel_id`（`monoforum`） | `1002147483649` ～ `3000000000000`      | `-(1000000000000 + monoforum_id)` |
| `-2002147483648` ～ `-1997852516353` | 秘密聊天（仅 TDLib / MTProto） | `secretChat.id`（signed int32）         | `-2147483648` ～ `2147483647`           | `secret_chat_id - 2000000000000`  |

# 参考

- https://core.telegram.org/bots/api
- https://core.telegram.org/api/bots/ids
- https://core.telegram.org/constructor/message
