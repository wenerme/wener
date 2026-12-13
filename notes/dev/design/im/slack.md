---
title: Slack IM 设计
---

# Slack IM 设计

## 共享频道与在线广播

Slack 的 2019 年共享频道设计用 **一份逻辑频道数据 + 两侧工作区的关联记录**。发起工作区的分片持有 `channels` 主记录和内容，读写路由到该分片。两个工作区各自有 `shared_channels` 桥接记录，用同一个频道 ID，但可以分别决定频道在自己工作区是公开还是私有。在线变更通过 WebSocket 分发。

这是公开文章记录的一次跨工作区选型，说明「消息归哪个分片」和「每个组织的成员能否访问」可以分开；不代表当前 Slack 所有会话的存储拓扑或物理副本数量。

## 会话、线程与应用事件

| 标识 | 所在范围 | 用途 |
| --- | --- | --- |
| `channel` + `ts` | 一条会话中的消息 | `ts` 在会话内唯一；使用原始字符串，不把不同频道里相同的 `ts` 当成同一消息。 |
| `thread_ts` | 同一会话内 | 回复引用根消息的 `ts`。其自身的 `ts` 仍标识这条回复。 |
| `event_id` | Events API 事件 | 用来去重回调，不用作消息 ID、线程根或已读位置。 |

- `conversations.history` 查询会话历史；`conversations.replies` 按频道和消息 `ts` 取线程并分页。引用尚无回复的普通消息时，可只返回这条消息。应用能否查询取决于令牌、对应 history scope 和会话访问权限。
- `conversations.mark` 推进令牌所属主体在该会话的读水位，要求是会话成员。Events API 收到 HTTP 2xx 只确认应用端点收到了事件；事件可能延迟、重复，不能拿回调到达顺序或 `event_id` 替代个人已读，也不能把应用回调当成 Slack 客户端的断线重放流。

## 消息留存

- 客户端收到、用户标已读、应用确认事件，都不删除共享历史。可查询多久受工作区权限和留存规则约束。
- 免费方案的公开帮助是两条不同的规则：历史仅可见最近 90 天，而数据可设置为保留 90 天或一年。一条较早的消息可能已经超出可见窗口，但尚未达到自动删除日期。

**设计取舍**：一份会话数据可以应对多工作区身份与不同可见性；不要为适配多端读标记、应用投递或每组织检索限制就复制正文。

## 参考

- [Slack Engineering：How Slack Built Shared Channels](https://slack.engineering/how-slack-built-shared-channels/)
- [Slack Conversations API：线程查询与消息标识](https://docs.slack.dev/reference/methods/conversations.replies/)
- [Slack Events API：回调、重试与事件标识](https://docs.slack.dev/apis/events-api/)
- [Slack：数据留存设置](https://slack.com/help/articles/203457187-Customize-data-retention-in-Slack)
- [Slack：免费方案的历史可见限制](https://slack.com/help/articles/27204752526611-Feature-limitations-on-the-free-version-of-Slack)
