---
title: Zulip IM 设计
---

# Zulip IM 设计

## 消息与个人状态

- 频道内用 `topic` 组织消息。Topic 是消息的分类，不用一条根消息来标识讨论。私信用 `to` 的收件人集合定位；`topic` 对私信没有意义，普通私信无需把发送者再列进 `to`。
- Zulip 11.0 中，`Message` 保存正文和接收范围，`UserMessage` 按用户与消息保存 `read`、提及等 flag。同一条消息的正文不复制，但若给 N 位用户写个人 flag，仍有 N 条个人记录。逐条增删 `read` 可以表达不连续的未读，不能只靠一个频道 `last_read` 实现同样的语义。
- 发送时批量创建符合条件的 `UserMessage`，消息事件在事务提交后发出。Soft deactivation 允许跳过长期不活跃用户的部分频道消息：有个人 flag 或需要相关推送、邮件时仍按条件保存。用户回来时补写，不是丢弃共享历史。

## 事件队列与断线恢复

`POST /register` 返回 `queue_id` 和初始 `last_event_id`；客户端通过 `GET /events` 长轮询，用已处理的最大事件 ID 续读。事件 ID 递增但不保证连续，不能只凭跳号判断漏了事件。Zulip 11.0 的队列按客户端传回的位置清理旧事件。`last_event_id` 确认的是**这条事件队列**，不是全局消息 ID，也不会设置 `UserMessage.read`。

例如一条频道消息已随事件到达桌面端：下一次轮询可以确认上一批事件，服务端就可以抛掉该队列里的通知；手机之后仍可查到 `Message`，而是否未读仍由该用户的 flag 决定。队列无效或游标落后于已清理水位时，应重新注册并重建客户端状态，不能指望旧通知无限重放。

## 消息留存

- `GET /messages` 按锚点查已授权的历史；`POST /messages/flags` 才改变个人标记。读取历史、标已读、确认实时事件各自修改不同状态。
- 组织留存策略涵盖私信及没有单独设置的频道，频道可以覆盖策略。到期由后台任务处理，与读标记无关；普通历史不可查，不代表内部归档副本已经清空。

**设计取舍**：把个人状态物化到消息级，可以支持逐条未读和提及，但也要承担发送事务写放大、缺行补写和留存清理。如果需求只有连续已读水位和少数提及，按频道存个人基线即可起步。

## 参考

- [Zulip 11.0：Sending messages 与 soft deactivation](https://zulip.readthedocs.io/en/11.0/subsystems/sending-messages.html)
- [Zulip 11.0：Message 与 UserMessage](https://github.com/zulip/zulip/blob/11.0/zerver/models/messages.py)
- [Zulip API：事件队列与 last_event_id](https://zulip.com/api/get-events)
- [Zulip：消息留存策略](https://zulip.com/help/message-retention-policy)
