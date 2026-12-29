---
title: Channel Schema
tags:
  - Design
---

# Channel Schema

- 统一渠道消息适配层
- 参考
  - [vercel/chat](https://github.com/vercel/chat)

| subject         | for                                                               |
| --------------- | ----------------------------------------------------------------- |
| channel         | 渠道接入实例与配置、连接状态、接收器租约、游标及观测快照          |
| contact         | 渠道联系人快照                                                    |
| chat            | 会话容器（`Direct` / `Group` / `Channel`）及最新消息水位线        |
| chat_member     | 会话成员与角色                                                    |
| chat_user_state | 用户维度的已读水位线、未读计数与个人偏好（置顶 / 静音 / 归档）    |
| message         | 统一消息读模型大宽表（免 Join 快照 / 多格式正文 / `raw`）         |
| media           | 渠道媒体元信息与懒缓存索引（`IFileSystem` 抽象：本地 / S3）       |
| command         | 出站指令队列（`Send`/`Edit`/`Delete`/`Typing`/`React`）           |
| event           | 入站不可变事件收件箱（幂等去重 + `raw`）                          |
| message_seq     | 渠道入站序号计数器（触发器自动分配 `channel_sequence`）           |

| field                  | for                                                    |
| ---------------------- | ------------------------------------------------------ |
| `sequence`             | 写入方在消息进入时间线时分配的会话内单调序号，用于计算未读 |
| `channel_sequence`     | 渠道维度入站提交序号（订阅游标）                       |
| `thread_id`            | 会话内的讨论线程 ID                                    |
| `external_*`           | 外部平台映射 ID（会话 / 消息 / 线程 / 相册组 / 发送人） |
| `is_recalled` / `recalled_at` | 是否已确认撤回 / 来源撤回时间（可空），与本地软删除 `deleted_at` 独立 |
| `reaction`             | 聚合表态对象（`{count, counts, items?}`）              |
| `last_read_sequence`   | 用户已读水位线（`marked_unread_at` 支持手动标为未读）  |
| `title_override`       | `chat_user_state` 的个人备注名，`NULL` 时显示 `chat.title` |
| `external_media_id`    | 外部平台媒体标识（如飞书 `image_key`/`file_key`、Telegram `file_id`） |
| `cache_status` / `storage_key` | 懒缓存状态与 `IFileSystem` 逻辑路径（默认本地目录，后端可无缝切 S3） |

- `channel` - 独立接入实例，可以关联多个 chat。所有者用 `owner_type` / `owner_id` 表达，阅读进度和个人偏好按 `(chat_id, user_id)` 记录。
- `chat` - 原子通讯容器（与 `telegram_chat`、`wecom_chat` 对齐，短于 `conversation`，见 [FAQ](../schema-faq.md#conversation-vs-chat)）
- `thread` - 归到同一串讨论的消息。`reply_to_message_id` 单独记录回复的是哪条消息。
- `topic` - 可独立投递消息的话题分区。统一层可考虑增加 `topic_id`，目前只有平台层的 `telegram_topic`。[各平台的路由差异](../../service/channel/README.md#topic-thread-reply)
- 数据库触发器只分配 `channel_sequence`。写入方需要以 `sequence` 推进会话消息水位；尚未进入时间线的消息可以留空。
- 接收器只更新连接状态、租约、游标和快照，用 `runtime_revision` 做 CAS，不推进配置的 `revision`。两类更新仍共享同一行锁。

## 接收、去重与历史

- 直连时 `channel.cursor` 记录接收器进度。若从[平台原生数据](../pattern/data-mirror.md)投影，上游游标由采集器维护，Channel 在事件持久接收后推进自己的读取位置。投影失败重放已保存的事件，不回退上游游标。
- `channel_event.external_id` 保留上游原值。若 ID 仅在某条流内唯一，Adapter 用 `dedupe_key` 编码流和事件标识。两种键在接入和方向内分别去重，不互相比较；同一事件重试不能切换键类型。两者都没有仍可接收，但不能承诺去重，不用接收时间或正文猜测。
- `channel_message` 按接入、会话和稳定的 `external_message_id` 识别消息。来源 ID 作用域更小时先加命名空间；没有可靠标识时留空。编辑与撤回各自有事件键，但不新建第二条原消息。
- 发送确认先到时，在原出站消息上回填外部 ID，回声按该 ID 关联。回声先到时，能凭发送关联键识别原消息就锁定原行并绑定；不能确认的本端回声先留在事件收件箱，待确认后再关联，不抢建入站消息。确认与回声并发时在同一事务核对命令、会话和外部 ID，冲突则回读核对，不重发。保留原消息 ID、`command_id` 和时间线位置，不推进订阅水位。
- 历史可以由直连 Adapter 翻页返回，也可以从平台表读取。先记录实时续接位置，再读取历史并合并交界处的重复消息。不要把旧消息当成新 `Inbound` 插入，否则会分配 `channel_sequence` 并唤醒实时订阅。

### 关联与撤回

- 消息可不关联事件或命令。绑定的命令必须与消息同接入、同会话；事件可能尚未解析会话，外键只要求同接入。已知事件会话时写入端还应核对会话。每条事件或命令最多关联一条消息；物理删除仍被消息引用的事件或命令会被拒绝。删除没有命令或消息引用的会话时，事件只清空 `chat_id`。
- 认定撤回看 `is_recalled`。已确认但缺来源时间写 `(true, NULL)`，不拿本地接收时间补 `recalled_at`。迁移时先将已有 `recalled_at` 的行回填为已撤回，再启用约束。撤回先到时，后到的普通正文不能清标记、覆盖已知撤回时间或恢复可见内容。正文 upsert 的 `DO UPDATE` 可加 `WHERE NOT channel_message.is_recalled`；后续可信撤回事件可单独补齐时间。读取、搜索和通知都按标记过滤。

### 事件写入冲突目标

按入站事件的身份选择以下 `INSERT INTO channel_event ...` 尾句之一。部分唯一索引的谓词也要写入冲突目标。

```sql
-- Adapter 提供了流内稳定键
ON CONFLICT (channel_id, direction, dedupe_key)
  WHERE dedupe_key IS NOT NULL DO NOTHING;

-- 没有流内键，使用非空的原始事件 ID
ON CONFLICT (channel_id, direction, external_id)
  WHERE dedupe_key IS NULL AND external_id <> '' DO NOTHING;
```

两种键都没有时直接插入，不承诺去重。切换前核对历史记录和重试使用的键，按来源规则回填可确定的 `dedupe_key` 并处理冲突。停写或协调所有写入端，在恢复前建好两条部分索引、移除旧三列全局唯一约束、切换上述语句。旧约束会误拦不同流的同名事件，移除后旧的无谓词冲突目标也无法再推断索引。

## FAQ

### 个人接入和共享接入时，同一个群会存几份？

一个 `channel` 对应一份托管的外部平台接入，令牌续期沿用原 `channel`。`channel_chat` 的唯一键是 `(channel_id, external_chat_id)`。以飞书群搜索为例，用户凭据和应用凭据对应不同的调用身份和可见范围。[飞书开放平台 · 搜索可见的群](https://open.feishu.cn/document/server-docs/group/chat/search?lang=zh-CN)

- **个人接入**时，甲和乙分别授权自己的飞书账号，各有一个归属本人的 `channel`。系统托管凭据和续期，按各自的授权 scope 和上游权限同步与收发。两份接入都同步到同一个飞书群时，本地各有一条 `channel_chat`。代价是凭据、游标和数据分别维护，同一条上游消息可能重复存储并触发两份订阅。
- **共享接入**时，团队用同一个应用或 Bot 身份接入。获授权的用户共用一个 `channel` 和对应的 `channel_chat`，复用同一份同步结果。可同步的数据和发信身份取决于这个共享接入在上游的权限。

`channel_chat_user_state` 按 `(chat_id, user_id)` 保存本地已读水位和个人偏好。多人共用一个 chat 时，每个人各自记录阅读进度和备注名。

### 媒体元信息与懒缓存（`channel_media`）

`channel_media` 将「媒体元信息索引（DB）」与「二进制对象存储（`IFileSystem`）」解耦：

- **默认懒缓存（Lazy Fetch）**：消息入站同步阶段只保留上游资源引用（`external_message_id` + `external_media_id`）或写入 `cache_status = 'Pending'` 的元信息，不阻塞同步链路批量下载大文件。首次被 UI 预览、Agent 视觉读取或显式拉取时才按需下载。
- **统一存储抽象（`IFileSystem`）**：缓存层只依赖 `IFileSystem` 接口，使用内容寻址路径（如 `/blobs/<sha256[0..2]>/<sha256[2..4]>/<sha256>.<ext>`）。本地开发/单机默认使用本地目录（`host://`），生产环境可直接切换为 S3/MinIO（`s3://`）而无需改动业务表结构或服务接口。
- **并发合并与去重**：同一媒体在 `Fetching` 期间合并并发请求避免重复回源；下载后计算 `sha256` 既用于 HTTP `ETag` / `304`，也让跨消息重复转发的同一资源在对象存储中自动去重。
- **权限与生命周期**：访问媒体必须先校验所属 `channel_id` / `message_id` 归属与可见范围，禁止将 `external_media_id` 暴露为无鉴权代理；可按 `(cache_status, last_accessed_at)` 做 LRU 淘汰（状态置为 `Evicted`，下次访问仍可按需重拉）。
