---
tags:
  - Reference
---

# Telegram Bot API Reference

面向 Telegram Bot API（HTTP JSON）的字段、实体、媒体与收发约束速查。Bot 常见解析坑与相册聚合见 [Bot FAQ](./telegram-bot-faq.md)，底层协议见 [MTProto Reference](../mtproto/telegram-mtproto-reference.md)，跨协议对比见 [Telegram FAQ](../telegram-faq.md)。

## 接入与限制

- **接收方式**（二选一互斥）：
  - `getUpdates`（Long Polling）：适合开发与内网环境；开启 Webhook 后不可用。
  - `setWebhook`：HTTPS 推送 `Update` JSON，校验 `X-Telegram-Bot-Api-Secret-Token`。
- **文件大小限制**：
  - 官方 Bot API Server：`getFile` 下载最大 **20 MB**；`multipart/form-data` 上传照片最大 **10 MB**、其他文件最大 **50 MB**；通过 URL 发送照片最大 **5 MB**、其他文件最大 **20 MB**。
  - 自建 Local Bot API Server：下载不限大小，上传最大 **2000 MB**，支持本地路径与 `file://` URI。
- **隐私模式（Privacy Mode）**：Bot 在群组默认只接收命令、回复 Bot 或提及消息；需通过 `@BotFather` / `setMySettings` 关闭（`can_read_all_group_messages`）或设为管理员才可接收全部普通消息。

## Chat 与 ID

| `chat.type`  | 说明                     | `chat.id` 形式                   |
| ------------ | ------------------------ | -------------------------------- |
| `private`    | 用户与 Bot 私聊          | 正整数，如 `123456789`           |
| `group`      | 普通群组（最多 200 人）  | 负整数，如 `-123456789`          |
| `supergroup` | 超级群组、话题群、讨论群 | `-100` 开头，如 `-1001234567890` |
| `channel`    | 广播频道                 | `-100` 开头，如 `-1001234567890` |

- `chat.id` 是单序列有符号 64-bit dialog ID（有效位不超过 52 bit，可直接存入 JS `number`）；与 MTProto Peer ID 换算见 [Telegram Reference](../telegram-reference.md#chat-id)。
- `sender`、`chat` 等不需要维护 `access_hash`。

## Update 常见事件字段

每个 `Update` 携带单调递增的 `update_id` 和**至多一个**具体事件字段：

| 字段                                                   | 类型                                                     | 说明                                                                 |
| ------------------------------------------------------ | -------------------------------------------------------- | -------------------------------------------------------------------- |
| `update_id`                                            | `Integer`                                                | 更新序号，长轮询用 `offset = last_update_id + 1` 确认消费            |
| `message` / `edited_message`                           | `Message`                                                | 私聊、群组新消息与编辑消息                                           |
| `channel_post` / `edited_channel_post`                 | `Message`                                                | 频道新帖与编辑帖                                                     |
| `business_message` / `edited_business_message`         | `Message`                                                | 关联的 Telegram Business 账号消息                                    |
| `callback_query`                                       | `CallbackQuery`                                          | 点击 Inline Keyboard 按钮回调                                        |
| `inline_query` / `chosen_inline_result`                | `InlineQuery` / `ChosenInlineResult`                     | `@bot` 内联查询与选择结果                                            |
| `message_reaction` / `message_reaction_count`          | `MessageReactionUpdated` / `MessageReactionCountUpdated` | 消息表情回应变更（需 Bot 为管理员且在 `allowed_updates` 中显式订阅） |
| `my_chat_member` / `chat_member` / `chat_join_request` | `ChatMemberUpdated` / `ChatJoinRequest`                  | Bot 自身或群成员状态变更、入群申请                                   |

## Message 基础字段

| 字段                       | 类型                   | 必填 | 说明                                                                |
| -------------------------- | ---------------------- | ---- | ------------------------------------------------------------------- |
| `message_id`               | `Integer`              | 是   | 当前 `chat` 内唯一消息 ID（临时消息为 `0`）                         |
| `chat`                     | `Chat`                 | 是   | 消息所属会话（`id`、`type`、`title`、`username` 等）                |
| `date`                     | `Integer`              | 是   | 发送时间，Unix 时间戳（秒）                                         |
| `edit_date`                | `Integer`              | 否   | 最后编辑时间，Unix 时间戳（秒）                                     |
| `from`                     | `User`                 | 否   | 发送者用户对象；频道帖中通常为空                                    |
| `sender_chat`              | `Chat`                 | 否   | 以群组/频道身份发送时的来源会话（匿名管理员、频道帖、关联频道转发） |
| `author_signature`         | `String`               | 否   | 频道帖子作者署名或匿名管理员头衔                                    |
| `text`                     | `String`               | 否   | 纯文本消息正文（UTF-8）                                             |
| `entities`                 | `MessageEntity[]`      | 否   | `text` 中的富文本实体（偏移与长度按 UTF-16 code units）             |
| `caption`                  | `String`               | 否   | 媒体附件的文字说明                                                  |
| `caption_entities`         | `MessageEntity[]`      | 否   | `caption` 中的富文本实体                                            |
| `media_group_id`           | `String`               | 否   | 相册 / Media Group 标识（当前 `chat` 内唯一）                       |
| `message_thread_id`        | `Integer`              | 否   | Forum Supergroup 或 Bot 私聊话题的线程 ID                           |
| `is_topic_message`         | `True`                 | 否   | 是否发往特定话题                                                    |
| `direct_messages_topic`    | `DirectMessagesTopic`  | 否   | 频道私信（Monoforum）内的话题信息                                   |
| `forward_origin`           | `MessageOrigin`        | 否   | 转发来源（取代早期 `forward_from` 等分散字段）                      |
| `is_automatic_forward`     | `True`                 | 否   | 是否由关联频道自动转发至讨论群的帖子                                |
| `reply_to_message`         | `Message`              | 否   | 同会话/同线程的被回复消息（不继续嵌套其自身的 `reply_to_message`）  |
| `external_reply`           | `ExternalReplyInfo`    | 否   | 跨会话或跨话题回复时的来源信息                                      |
| `quote`                    | `TextQuote`            | 否   | 引用回复截取的片段（`position` 按 UTF-16 code units）               |
| `via_bot`                  | `User`                 | 否   | 通过哪个 Inline Bot 发出                                            |
| `business_connection_id`   | `String`               | 否   | 所属 Telegram Business 连接标识                                     |
| `has_protected_content`    | `True`                 | 否   | 禁止转发与保存内容                                                  |
| `has_media_spoiler`        | `True`                 | 否   | 媒体带防剧透遮罩                                                    |
| `show_caption_above_media` | `True`                 | 否   | `caption` 显示在媒体上方                                            |
| `reply_markup`             | `InlineKeyboardMarkup` | 否   | 附带的内联按钮键盘                                                  |

- 同一条消息不会同时拥有 `text` 和 `caption`：纯文本读 `text`/`entities`，带媒体附件读 `caption`/`caption_entities`。
- 话题、线程字段在发送接口中对应参数为 `message_thread_id`、`direct_messages_topic_id` 与 `reply_parameters`。

## MessageEntity

Bot API 将纯文本与媒体说明的富文本实体分别放在 `Message.entities`（对应 `text`）和 `Message.caption_entities`（对应 `caption`）。`offset` 与 `length` 均按 **UTF-16 code units** 计量。格式化发送语法见 [MarkdownV2](./telegram-markdownv2.md) 与 [HTML](./telegram-html.md)。

| `type`                  | 附加字段                        | 说明                                  |
| ----------------------- | ------------------------------- | ------------------------------------- |
| `mention`               | -                               | `@username` 提及                      |
| `hashtag`               | -                               | `#hashtag` 或 `#hashtag@chatusername` |
| `cashtag`               | -                               | `$USD` 或 `$USD@chatusername`         |
| `bot_command`           | -                               | `/start`、`/cmd@bot`                  |
| `url`                   | -                               | 明文链接                              |
| `email`                 | -                               | 邮箱地址                              |
| `phone_number`          | -                               | 电话号码                              |
| `bank_card_number`      | -                               | 银行卡号                              |
| `ton_address`           | -                               | TON 区块链地址                        |
| `bold`                  | -                               | 粗体                                  |
| `italic`                | -                               | 斜体                                  |
| `underline`             | -                               | 下划线                                |
| `strikethrough`         | -                               | 删除线                                |
| `spoiler`               | -                               | 防剧透遮罩                            |
| `blockquote`            | -                               | 普通引用块                            |
| `expandable_blockquote` | -                               | 默认折叠的引用块                      |
| `code`                  | -                               | 行内等宽代码                          |
| `pre`                   | `language`                      | 代码块                                |
| `text_link`             | `url`                           | 文本超链接                            |
| `text_mention`          | `user`                          | 无 username 的用户提及                |
| `custom_emoji`          | `custom_emoji_id`               | 自定义表情贴纸                        |
| `date_time`             | `unix_time`、`date_time_format` | 格式化日期时间                        |

## Media 字段

Bot API 没有统一的 `media` 容器，而是将各类媒体平铺在 `Message` 顶层字段中：

| `Message` 字段                  | 类型                           | 说明                                            |
| ------------------------------- | ------------------------------ | ----------------------------------------------- |
| `photo`                         | `PhotoSize[]`                  | 图片多尺寸列表                                  |
| `live_photo`                    | `LivePhoto`                    | 实况图（兼容字段可能同时存在）                  |
| `video`                         | `Video`                        | 普通视频                                        |
| `video_note`                    | `VideoNote`                    | 圆形短视频消息                                  |
| `animation`                     | `Animation`                    | GIF / 无声动图（为向后兼容同时会带 `document`） |
| `audio`                         | `Audio`                        | 音频 / 音乐文件                                 |
| `voice`                         | `Voice`                        | 语音消息                                        |
| `document`                      | `Document`                     | 通用文件                                        |
| `sticker`                       | `Sticker`                      | 静态 / 动态 / 视频贴纸                          |
| `location`                      | `Location`                     | 静态位置或实时共享位置（含 `live_period`）      |
| `venue`                         | `Venue`                        | 地点卡片（为向后兼容同时会带 `location`）       |
| `contact`                       | `Contact`                      | 联系人名片                                      |
| `poll`                          | `Poll`                         | 原生投票                                        |
| `dice`                          | `Dice`                         | 随机表情（骰子、飞镖等）                        |
| `game`                          | `Game`                         | Telegram 游戏                                   |
| `invoice`                       | `Invoice`                      | 支付账单                                        |
| `story`                         | `Story`                        | 转发的 Story                                    |
| `paid_media`                    | `PaidMediaInfo`                | Telegram Stars 付费媒体                         |
| `checklist`                     | `Checklist`                    | 待办清单                                        |
| `giveaway` / `giveaway_winners` | `Giveaway` / `GiveawayWinners` | 抽奖与中奖公示                                  |
| `link_preview_options`          | `LinkPreviewOptions`           | 文本消息的链接预览选项                          |

- `file_id` 仅在当前 Bot 内有效且可能随时间变化，可用于重发同类型文件（不可跨类型复用，如将 `video` 当 `photo` 发）；`file_unique_id` 跨 Bot 和时间稳定，适合去重但不可用于下载或重发。

## Media Group（相册）

Telegram Bot API 中一个相册由 **2～10 条独立 `Message`** 组成，共享同一个 `Message.media_group_id`（`String`，在所属 chat 内唯一）：

- **发送**：调用 `sendMediaGroup`，传入 2～10 个 `InputMediaPhoto` / `InputMediaLivePhoto` / `InputMediaVideo` / `InputMediaDocument` / `InputMediaAudio`，返回 `Message[]`。
- **混排限制**：`photo`、`live_photo` 与 `video` 可以混排；`document`、`audio` 只能各自与同类型成组。
- **Caption**：一般只放在组内其中一条（常为第一条），客户端显示为整组说明；若多条均有 `caption`，仅在单图预览时各自展示。
- **接收**：Webhook 和 `getUpdates` 逐条推送，没有“相册结束”或总数标记；防抖聚合与客户端渲染机制见 [Bot FAQ](./telegram-bot-faq.md)。

# 参考

- [Telegram Bot FAQ](./telegram-bot-faq.md)
- https://core.telegram.org/bots/api
- https://core.telegram.org/bots/api#using-a-local-bot-api-server
- https://core.telegram.org/api/bots/ids
