---
title: Telegram IM 设计
---

# Telegram IM 设计

## 消息标识与范围

| MTProto 场景 | 消息 ID 的范围 |
| --- | --- |
| 普通私聊和基本群 | 同一账号下使用一个公共消息 ID 序列；该账号的多个登录端一致，不同账号看到同一条消息的 ID 可以不同。 |
| 频道和超级群 | 每个频道或超级群有独立序列；不同账号看到这个频道的同一条消息时 ID 一致。 |
| Secret Chat | 解密后的消息用发送方生成的非递增 `random_id`，两端识别的是同一个 ID，不能用它排序。 |

归档时不能只拿 `message_id` 当全局键。普通消息的编辑不改变 ID；发送请求 `messages.sendMessage` 还另带客户端生成的 `random_id` 防重，这个请求键和最终消息 ID 不是一回事。

## 历史、已读与更新

- `messages.getHistory` 按 Peer 分页查消息。`messages.readHistory` 和 `channels.readHistory` 用 `max_id` 标记读到哪个消息 ID；拉历史不会代替已读操作。
- 账号里普通私聊、基本群使用公共 `pts`，频道和超级群各自有自己的 `pts`。`pts_count` 是一个更新中包含的事件数，例如批量删除也可能占多个位置。`pts` 是更新位置，不是阅读水位，也不是新消息的 `id`。
- 例如某频道本地 `pts=131`，收到 `pts=134, pts_count=1`，`131 + 1 < 134` 表明中间有缺口。用 `updates.getChannelDifference` 补这个频道；公共队列缺口才用 `updates.getDifference`。重连只查新消息会漏掉旧消息的编辑和删除。

## 消息留存

- **Cloud Chats**：服务端留存加密的消息和媒体，多设备可查云端历史；不是消费一次就删除的收件队列。
- **Secret Chats**：端到端加密，只在参与的设备上有可读历史，换机登录不能从云端恢复。服务器可以转送密文，附件密文也可能暂存；不等于提供 Secret Chat 云历史。设置了阅后销毁的消息从接收方显示时开始计时，不从发送时间算。
- **Bot API 更新**：待取更新最多保存 24 小时；`getUpdates` 传入高于某 `update_id` 的 `offset` 即确认该更新。这个 ACK 只作用于 Bot 的队列，不是用户读回执，也不会决定普通云聊天正文的 TTL。

**设计取舍**：多端同步需要知道游标属于哪个账号、频道或设备；送达队列、用户读水位和共享会话历史各自保留，不能共用同一序号或过期规则。

## 参考

- [Telegram API：Working with Updates、消息 ID 与缺口恢复](https://core.telegram.org/api/updates)
- [Telegram API：messages.sendMessage 的 random_id](https://core.telegram.org/method/messages.sendMessage)
- [Telegram：Privacy Policy §3.3，Cloud Chat 与 Secret Chat](https://telegram.org/privacy#3-3-your-messages)
- [Telegram FAQ：Secret Chat 销毁计时](https://telegram.org/faq#q-how-do-self-destructing-messages-work)
- [Telegram Bot API：Getting updates](https://core.telegram.org/bots/api#getting-updates)
