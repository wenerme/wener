---
title: Matrix IM 设计
---

# Matrix IM 设计

## Room、同步与回执

- Room 在联邦层是跨 homeserver 同步的事件图。正文和编辑等以事件传播，客户端按 `event_id` 识别消息。房间名、成员、权限等当前状态按 `(type, state_key)` 定位，同键的新状态事件覆盖当前值；不能把整个房间只当一串文本消息。
- `/sync` 首次返回房间状态和近期时间线，之后用 `since` / `next_batch` 续读多个 Room。某个 Room 的 `timeline.limited` 表示可能缺一段；用 `prev_batch` 等位置向 `/rooms/{roomId}/messages` 回补该 Room。状态差量可以帮客户端还原权限等状态，不能代替中间没收到的消息。
- `m.read` 表示到某事件的读回执；`m.read.private` 不向其他用户公开，可用于本人的通知状态。设备 `/sync` 的位置与个人读回执各自推进，看到事件在同步响应里不表示用户已读。

## History Visibility

历史权限同时取决于成员状态和相关事件的 `m.room.history_visibility`。这四种值决定可见范围，不决定服务器必然保存多久。

| 值 | 对历史访问的含义 |
| --- | --- |
| `joined` | 只允许看到成员处于已加入期间的相关事件。 |
| `invited` | 新加入的成员可以回看从获邀起的相关事件，覆盖加入前的邀请期间。 |
| `shared` | 用户加入房间后，可回看适用该策略的历史，包括加入前的部分。 |
| `world_readable` | 不以已经加入房间为阅读历史的前提。 |

## 设备消息队列

`to-device` 针对具体设备投递，例如单独发给某设备的密钥消息，不进入 Room 时间线。规范建议：客户端携带此前收到的 `next_batch` 继续 `/sync`，服务端才可将相应的一批设备消息视为已交付并清掉待投副本。**同是 `/sync` 响应，设备队列的确认不等于 Room 历史被消费。**

## 消息留存

- 房间历史 GET 不消费 Room 事件。Redaction 会按房间版本的规则去掉非必要内容，保留处理该事件仍需要的部分；不能据此保证联邦节点或端侧既有副本被物理清除。
- Synapse 可配置留存策略：使过期的非状态事件先不出现在客户端查询里，再由任务清理该服务器的数据库。这个实现策略不等于 Matrix 有统一 TTL，也不保证其他 homeserver 同时清理。

**设计取舍**：将事件同步、历史分页、房间状态与读回执分开，代价是客户端要能处理 `limited` 和权限变化。保留明确的补拉入口一般比假定实时连接不会丢事件更可控。

## 参考

- [Matrix Specification：事件图与联邦模型](https://spec.matrix.org/latest/)
- [Matrix Client-Server API：Sync、History Visibility、Receipts、Send-to-device](https://spec.matrix.org/latest/client-server-api/)
- [Synapse：Message retention policies](https://element-hq.github.io/synapse/latest/message_retention_policies.html)
