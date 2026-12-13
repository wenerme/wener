---
title: IM
---

# IM

> IM - Instant Messaging - 即时通讯

- 目标：低延迟消息投递、可靠同步、多端一致、可追溯、可治理。
- 核心难点：在线状态、离线消息、多端同步、消息顺序、已读未读、推送、撤回/编辑、群扩散、风控与合规。
- [消息留存](#消息留存) / [实现对照](#实现对照)
- [IM Glossary](./im-glossary.md) / [IM FAQ](./im-faq.md)
- 参考
  - [Channel Schema](../schema/channel/README.md) / [Channel Service](../service/channel.md)
  - [Event driven](../design-event-driven.md)
  - [Webhook](../design-webhook.md)

## 概念模型

```mermaid
flowchart TD
  User[User] --> Account[Account]
  Account --> Device[Device]
  User --> Member[Member]
  Member --> Conversation[Conversation]
  Conversation --> Message[Message]
  Message --> Attachment[Attachment]
  Message --> Reaction[Reaction]
  Conversation --> Receipt[Receipt]
  Conversation --> ParticipantState[Participant State]
```

## 核心对象

### Conversation

Conversation 是 IM 里最稳定的抽象，常见类型：

| type      | 说明     | 例子                    |
| --------- | -------- | ----------------------- |
| `direct`  | 单聊     | A 与 B 私聊             |
| `group`   | 群聊     | 项目群、兴趣群          |
| `room`    | 房间     | 直播间、活动聊天室      |
| `channel` | 频道     | 公告、广播、订阅频道    |
| `thread`  | 线程     | 围绕某条消息展开讨论    |
| `bot`     | Bot 对话 | 用户与机器人/Agent 对话 |

这些是产品形态，不必都写进 `type`。Builtin 复用 `Direct` / `Group` / `Channel`；Bot 是参与者，Thread 默认是同一会话下的子讨论。需要独立收发、权限或留存时，再考虑独立容器。

常见字段：

| 字段              | 说明                               |
| ----------------- | ---------------------------------- |
| `id`              | 会话 ID                            |
| `type`            | 会话类型                           |
| `title`           | 展示名称，可为空或动态生成         |
| `owner_id`        | 创建者 / 所有者                    |
| `created_at`      | 创建时间                           |
| `last_message_id` | 最后一条消息，用于会话列表排序     |
| `last_seq`        | 会话内递增序号                     |
| `metadata`        | 扩展字段，例如头像、公告、业务关联 |

### Message

消息通常需要同时满足展示、同步、审计和搜索需求。

| 字段              | 说明                                           |
| ----------------- | ---------------------------------------------- |
| `id`              | 全局消息 ID，通常雪花/ULID/UUIDv7              |
| `conversation_id` | 所属会话                                       |
| `seq`             | 会话内单调递增序号，用于排序和补拉新增消息     |
| `sender_id`       | 发送者                                         |
| `client_msg_id`   | 客户端生成 ID，用于幂等去重                    |
| `type`            | `text`、`image`、`file`、`system`、`custom` 等 |
| `body`            | 消息内容，建议结构化 JSON                      |
| `status`          | 本地发送或上游受理状态，不表示接收方已读       |
| `created_at`      | 服务端接收/落库时间                            |
| `edited_at`       | 编辑时间                                       |
| `recalled_at`     | 撤回时间                                       |
| `deleted_at`      | 删除时间，通常为软删除                         |

:::tip

消息排序应优先依赖服务端生成的 `seq`，不要只依赖客户端时间。客户端时间适合展示“发送时刻”，不适合作为最终顺序依据。

:::

### Reaction

Reaction 是对某条消息的轻量回应，例如 👍、😂、❤️。

- 常见于 Slack、Discord、Telegram、飞书、企业微信等现代 IM / 协作产品。
- 通常不建模为普通消息，而是 `MessageReactionAdded` / `MessageReactionRemoved` 事件。
- 展示层一般聚合为：某个 emoji 有多少人点过、前几个用户是谁、当前用户是否点过。
- 适合低打扰反馈，减少“收到”“赞同”“+1”这类噪声消息。

常见字段：

| 字段              | 说明                            |
| ----------------- | ------------------------------- |
| `message_id`      | 被回应的消息                    |
| `conversation_id` | 冗余会话 ID，便于分片和权限判断 |
| `user_id`         | 做出 reaction 的用户            |
| `emoji`           | 标准 emoji 或自定义表情 ID      |
| `created_at`      | 创建时间                        |

设计注意：

- 幂等键通常是 `message_id + user_id + emoji`，同一用户对同一消息同一 emoji 只能点一次。
- 删除 reaction 不应删除消息，只是移除用户的互动状态。
- reaction 变更需要同步给在线成员，但一般不计入未读数。
- 大群里 reaction 聚合要避免每次全量广播用户列表，可只广播计数变化和当前用户状态。
- 自定义 emoji / sticker 需要额外的资源表和权限控制。

### Participant State

成员关系决定能读写什么；个人状态记录读到哪里和怎样显示。两者可以在一个接口返回，存储和授权语义应分开。

| 字段                 | 说明                                             |
| -------------------- | ------------------------------------------------ |
| `joined_at`          | 加入时间                                         |
| `left_at`            | 离开时间                                         |
| `role`               | owner / admin / member / guest                   |
| `mute`               | 是否免打扰                                       |
| `pinned`             | 是否置顶                                         |
| `last_read_seq`      | 已读到的会话序号                                 |
| `last_delivered_seq` | 可选投递水位，需明确是哪个设备、任一端还是所有端 |
| `visible_from_seq`   | 可见起点，用于入群前历史是否可见                 |

## 消息生命周期

```mermaid
sequenceDiagram
  participant C as Client
  participant G as Gateway
  participant M as Message Service
  participant S as Store
  participant R as Outbox Relay
  participant F as Fanout
  participant P as Push

  C->>G: send message(client_msg_id)
  G->>M: auth + normalize
  M->>S: commit message, chat head and outbox
  S-->>M: message_id, seq
  M-->>C: ack(message_id, seq)
  R->>S: read committed outbox
  R->>F: publish MessageCreated
  F->>G: notify authorized connections
  F->>P: push when eligible
```

常见阶段与回执，不放进同一个全局 `message.status`：

| 状态        | 说明                                                             |
| ----------- | ---------------------------------------------------------------- |
| `pending`   | 客户端本地发送中                                                 |
| `sent`      | Builtin 已持久化；外部 Adapter 则按上游受理语义解释              |
| `delivered` | 指定设备或接收端已确认；写入 socket 或推送服务受理不等于设备确认 |
| `read`      | 接收方明确已读                                                   |
| `failed`    | 发送失败，可重试                                                 |
| `recalled`  | 已撤回                                                           |
| `deleted`   | 对某个用户不可见或全局删除                                       |

## 投递语义

| 语义          | 说明               | IM 中的做法                                                   |
| ------------- | ------------------ | ------------------------------------------------------------- |
| at-most-once  | 最多一次，可能丢   | 用于 typing 等临时事件，或丢了能从时间线补回的更新提示        |
| at-least-once | 至少一次，可能重复 | Outbox 或目标重试可能重发；消费方用稳定事件 ID 或投递 ID 去重 |
| exactly-once  | 精确一次           | 不承诺端到端，发送受理和下游副作用分别做幂等                  |

关键设计：

- 发送幂等：按租户、会话和发送主体约束 `client_msg_id`（或 API 的 `idempotencyKey`）；同键同输入返回原消息，同键不同输入拒绝。[Idempotency Key](../schema/pattern/idempotency.md)
- 新消息按 `message_id` 合并；编辑、撤回和 Reaction 仍引用同一消息，按事件 ID 去重、按版本应用，不能因为见过这个 `message_id` 就跳过。
- 持久化成功才给发送 ACK；[Transactional Outbox](../design-event-driven.md#transactional-outbox) 在同一事务留下待发布事件，提交后才通知。目标入队、设备送达和人已读分别确认。

## 架构组件

| 组件                 | 说明                                                         |
| -------------------- | ------------------------------------------------------------ |
| Gateway              | 长连接接入，WebSocket / TCP / QUIC，负责鉴权、心跳、连接管理 |
| Session Service      | 维护 user-device-connection 映射和在线状态                   |
| Message Service      | 消息校验、落库、分配序号、状态变更                           |
| Conversation Service | 会话、成员、权限、未读数、置顶免打扰                         |
| Fanout Service       | 在线投递、群消息扩散、事件广播                               |
| Push Service         | 离线推送，APNs / FCM / 厂商推送                              |
| Media Service        | 图片、文件、语音、视频上传和转码                             |
| Search / Index       | 消息搜索，异步索引                                           |
| Moderation / Risk    | 内容审核、反垃圾、频控、封禁                                 |

## 群消息扩散

Fan-out 先说明扩散的是什么。正文、个人记录、在线通知可以用不同策略。

`channel_event` 是接收外部事件和去重用的技术 Inbox，不是成员的收件箱。

| 层           | 做法                                                 | 成本与用途                                                                 |
| ------------ | ---------------------------------------------------- | -------------------------------------------------------------------------- |
| 共享时间线   | 每条消息写一次，按会话分页读取                       | 正文写入不随成员数放大；读取时判断成员权限和历史可见范围                   |
| 读时 Inbox   | 服务端把一个主体可见的多个会话汇成一页               | 对读者是 fan-in，不要求客户端逐个轮询 Chat；会话多时要优化排序和未读查询   |
| 写时 Inbox   | 为目标持久化 `message_id` 引用、个人 flag 或处理状态 | 读与重试简单；为全员写时，写入和留存成本随成员数增长。正文仍可只存一份     |
| 实时 fan-out | 向有权限的在线连接发事件或更新提示                   | 按活跃订阅者扩散，不要求为离线成员逐条写收件记录；断线从历史或事件游标补齐 |

一个千人群里 `@` 两个人，可以只存一条群消息、两条「提及我」引用。其余有权限的成员仍可在会话里读到消息。要是每发一条都同步更新全员 `unread_count`，依然是写扩散。

## 未读数

常见口径：

| 口径            | 说明                                       |
| --------------- | ------------------------------------------ |
| 会话未读        | 已读水位之后，可见且计入未读的消息数       |
| 用户总未读      | 聚合计入角标的会话；静音是否计入由产品定义 |
| at mention 未读 | 单独记录提及用户的消息序号                 |
| 系统通知未读    | 通常独立于聊天未读                         |

注意：

- 只有序号无缺口、区间内每条都对该用户可见且计入未读时，才可直接用 `last_seq - last_read_seq`。自己发送的消息、系统消息、撤回和历史限制都可能破坏这个条件。
- `last_read_seq` 是个人状态；计数可以按需查或异步投影。手动「标为未读」可用独立标记，不必倒退已读水位。
- 多端已读需要同步到所有设备。
- 大群未读数可只显示“99+”或只统计 at mention，避免高成本精确计算。

## 多端同步

| 位置                      | 表示什么                                                                    |
| ------------------------- | --------------------------------------------------------------------------- |
| 会话 `sequence`           | 正文在会话内的位置，用于历史分页、补拉新消息。旧消息编辑不分配新消息位次    |
| 用户 `last_read_sequence` | 读到哪个消息位置；同一用户的设备共享，不代表设备已同步到这里                |
| 客户端 `streamCursor`     | 已应用到哪个事件位置，涵盖旧消息编辑、撤回、Reaction 等变更；按流的范围续读 |

- 历史列表与用于接上订阅的游标要来自同一读取水位。客户端从最后已应用的事件位置重连；超出留存窗口或返回缺口时，重新拉快照再接流。只拉 `sequence > last_seq` 会漏掉旧消息的变更。
- 发布 post-commit 通知与可重放同步是两件事。若 Outbox 发布后立即清理，它不能单独承担离线续读；要么留存可查询的变更流，要么在断线后重新拉快照。
- 同一用户从另一端推进已读，通知其余设备更新个人视图，不向全群公开。公开读回执另受产品和隐私策略约束。
- [`channel_sequence`](../schema/channel/channel_message_seq.pg.sql) 是外部入站范围的序号，不覆盖所有变更事件。现有触发器按 Channel 更新一个计数行；如果把同一个 Builtin Channel 下的各个 Chat 都标成 `Inbound`，不同 Chat 也会抢这行。不要用它承担 Builtin 会话顺序或统一的同步游标。

## 消息留存

**Builtin Channel 保留服务端会话历史。** 客户端拉取 Inbox 或消息历史时只是读，不弹出队列、不确认送达、不标已读。A 设备读过后，B 设备仍能在权限和留存期内重读正文；同步过去的是个人已读水位，不是删除指令。

| 保存对象 | 什么时候可以清理 |
| --- | --- |
| 会话消息和附件 | 按历史留存、撤回或删除策略处理，不等全员已读，也不因任一设备拉取而删。 |
| 个人 Inbox 条目 | 读时会话列表无需逐条存；有独立待办状态的条目可完成或归档，原消息不受影响。 |
| 代投队列和重试回执 | 按该消费者的明确 ACK、过期或终态清理；去重凭据保留到重试窗口结束。发出 HTTP 响应不等于客户端已保存。 |
| 变更流 | 可比会话历史短；游标失效时返回需重新同步，从授权快照接上新游标。 |

- **服务端只做转送**也是一种设计：可暂存待送达载荷，在约定的设备或用户确认后回收。要明确是一端收到就够，还是各目标设备分别确认；没有历史服务时，换机或重装要靠旧设备迁移或备份，不能承诺从 Inbox 重建全部历史。
- **留存和加密是两个决定。** 服务端可以保存密文历史；能否解密和换机恢复还取决于密钥与备份。阅后即焚是显式策略，需定义哪个主体的什么动作开始计时，不是 `GET Inbox` 的副作用。
- 清理正文时也要覆盖含正文的事件快照、搜索和缓存；附件按仍有效的引用清理。撤回或到期可在同步窗口内保留不含正文的删除标记，避免旧端重连时复活消息。备份和审计留存单独定范围与期限。

## Presence

Presence 表示在线、离线、忙碌、正在输入等临时状态。

| 状态            | 特点                                 |
| --------------- | ------------------------------------ |
| online/offline  | 可由连接和心跳推导，但多端场景要聚合 |
| typing          | 短 TTL 临时事件，不应持久化为消息    |
| last_seen       | 隐私敏感，可能需要用户开关           |
| device presence | 用于选择投递连接，不一定对外展示     |

Presence 通常用内存 KV / Redis / pub-sub 维护，不作为强一致核心数据。

## 实现对照

各页只讨论 IM 设计。服务端源码可以查实际写入路径；托管产品的协议和帮助只能说明公开承诺的行为，不能反推库表或物理删除时机。

| 实现 | 设计侧重点 | 历史从哪里读 |
| --- | --- | --- |
| [Zulip](./zulip.md) | 共享正文，个人已读和提及按消息保存 | 服务端，可配置组织和频道留存 |
| [Mattermost](./mattermost.md) | 频道总计数与成员基线，提及独立更新 | 服务端，历史读取和清理任务分开 |
| [Matrix](./matrix.md) | Room 事件、同步缺口与私有读回执 | Homeserver；可见性由协议规定，留存由实现决定 |
| [Slack](./slack.md) | 共享频道历史、在线广播和个人读水位 | 服务端，受权限和工作区留存限制 |
| [Telegram](./telegram.md) | 云聊天、Secret Chat、Bot 投递三条不同路径 | 云聊天读服务端，Secret Chat 读参与设备 |
| [QQ](./qq.md) | 消息漫游、多端近期同步和本地备份 | 符合漫游条件的历史可从云端回看 |
| [微信](./wechat.md) | 设备历史、近期同步和迁移/备份 | 设备为主，服务端送达暂存不是完整历史 |

## 设计建议

### Builtin Channel

1. **Chat 是共享时间线。** `channel` 表示接入实例，`channel_chat` 表示对话。`channel_message` 一条正文只落一次，保留 typed content 和附件引用。序号分配与提交在同一会话内串行，事务同时更新会话末尾和 Outbox，避免读者看见新序号后跳过迟提交的旧序号。
2. **先做个人会话列表。** `channel_chat_member` 负责成员关系；`channel_chat_user_state` 按 `(chat_id, user_id)` 保存已读、置顶、静音和归档。本地 User / Service Account 到 `channel_contact` 的映射要明确，不能用个人状态行代替授权。会话预览、历史、搜索和附件应用同一套历史可见范围，不能把共享 `last_message_id` 的正文直接返回给每个成员。
3. **存需要单独处理的收件记录。** 「提及我」或审批待办有独立状态时，再写引用源对象的个人条目。Agent 被动查阅用授权和消费游标；自动触发走 [Event Subscription](../schema/subscription/README.md)，每条匹配订阅独立记 Delivery，`Delivered` 只表示目标受理。普通成员身份不会隐式给 Agent 启动 Run。
4. **按读写压力补投影。** 首版不做全员逐消息收件记录。会话列表的聚合、排序成为瓶颈时，先物化 `(subject, chat)` 摘要；逐条个人 flag 或独立回执成为真实需求时，再加逐消息投影。

先验证三个场景：同键重试只产生一条消息；设备重连后能看到断线前消息的编辑或撤回；千人群发普通消息时，同步写入不因成员数增加而更新全员状态。

## 常见坑

- 用客户端时间排序，导致多端和弱网下乱序。
- 未区分发送成功、投递成功、已读成功。
- 群消息一开始只按小群写扩散设计，后续大群成本爆炸。
- 未设计 `client_msg_id`，重试后产生重复消息。
- 删除、撤回、编辑直接改消息体，缺少审计和同步事件。
- Presence 强一致化，导致在线状态链路复杂且收益有限。
- 未读数和消息列表耦合过深，导致修复和多端同步困难。
