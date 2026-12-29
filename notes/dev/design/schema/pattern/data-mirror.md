---
title: Data Mirror
tags:
  - Design
---

# Data Mirror

「群里昨天没有消息」和「昨天只能收到提及机器人的消息」不是同一个结论。镜像要能回答：哪个账号看到的、覆盖哪些对象和字段、截至何时、还有哪些缺口。无法证明覆盖时，空结果只表示本地未收录。

**Data Mirror 是按来源保真建模的模式，不是共享的业务实体。** 一次性导入备份、周期拉取 API、持续接收事件，都能写入同一套平台原生表。建表不要求先注册同步任务、启动 Worker 或接入渠道。

## 按平台确定身份

| 平台 | 本地归属 | 容易混淆的标识 |
| --- | --- | --- |
| [Linear](../linear/README.md) | 工作区及授权视角 | Issue 节点 ID 和可读编号 |
| [GitLab](../gitlab/README.md) | 部署实例及授权视角 | 实例内 ID 和项目内 `iid` |
| [飞书](../feishu/README.md) | 应用安装及授权视角 | 应用内 `open_id` 和租户内 `user_id` |
| [Telegram](../telegram/README.md) | 接入账号和会话 | 更新 ID、会话内消息 ID 和修订 |
| [微信](../wechat/README.md) | 账号和本地库 | 服务端消息 ID 和本地行号 |
| [企微](../wecom/README.md) | 企业及来源范围 | 存档序号、消息 ID 和回调身份 |

- `tid` 隔离本地租户，不代表远端组织。平台表以同租户外键约束本地归属。远端对象标识只在对应范围内解释。无权读取父对象或到达次序颠倒时，先保留可确认的远端引用，不造占位对象；关联查询不能因父对象缺失而丢掉已知事实。
- 不同授权主体看到的字段可能不同。仅凭对象 ID 合并两份观测会泄露受限字段。凭据等权轮换不改变身份；权限收窄时先阻止旧视角读写，再按新范围确认对象及字段。不能把旧正文带入低权限视角。原文、历史、附件、搜索和统计都受此约束。

## `cid` 和 `rid`

- `cid` 确定在哪个接入范围内解释 ID，`rid` 是该范围里的远端对象 ID。通用映射表按 `(tid, cid, rid)` 定位同类对象；一张表混存多类对象且 ID 空间不共享时，唯一键还要包含对象类型。
- 平台原生表用明确的外键承担 `cid` 的职责，不再存一份 `cid`。例如 `linear_issue` 用 `(tid, linear_workspace_id, rid)`，`gitlab_issue` 用 `(tid, gitlab_instance_id, rid)`，`feishu_message` 用 `(tid, feishu_installation_id, rid)`。`view_key` 区分授权视角，不代替对象的 `rid`。
- 来源 ID 只在更小范围内唯一时，保留完整作用域。例如 GitLab 的 `iid` 需要项目才能定位，不能直接当作实例级 `rid`。详见 [Resource](./resource.md) 和 [Schema Mixin](../mixin.md)。

## 来源时间与本地时间

用 `source_*_at` 表示来源时间，和 `include(import)` 的命名一致。来源可以是离线备份，不一定是远端服务。平台特有动作也遵循这一约定，如 `source_archived_at`、`source_edited_at`、`source_merged_at`。

| 字段 | 回答的问题 |
| --- | --- |
| `source_created_at` / `source_updated_at` | 来源对象何时创建、修改？ |
| `source_deleted` | 是否已确认来源删除？`false` 表示未确认，不保证仍可见。 |
| `source_deleted_at` | 来源明确给出的删除时间是什么？未知时留空。 |
| `observed_at` | 本地何时看到这份数据或删除证据？ |
| `created_at` / `updated_at` / `deleted_at` | 本地记录何时写入、更新、软删除？ |

例如今天导入上月的备份，不能把今天当作来源修改时间。Linear、GitLab、飞书的对象表用 `source_deleted = true` 标记已确认删除，只有来源提供删除时间才填 `source_deleted_at`。筛选删除记录看标记，不能仅检查时间是否非空。`observed_at` 不代填来源时间。

## 当前值、观测与历史

- **当前值**：平台原生列方便查询。`raw` 保存实际收到且允许保留的载荷，不用列反推原文。局部更新时，没请求的字段、读取失败的字段和明确返回的空值要分开处理。合并后的当前行不一定能从最后一份 `raw` 还原。
- **观测**：`observed_at` 表示何时看到，不是远端修改时间。需要重放时保存来源原报文、投递标识和采集条件，例如 [Telegram Update](../telegram/telegram_raw_update.pg.sql)。同一投递重试去重，同一对象的不同编辑不能按对象 ID 去重。迟到事件没有可比版本时保留证据并回查，不按到达顺序覆盖。
- **历史**：优先保留来源提供的记录，例如 [Linear Issue History](../linear/linear_issue_history.pg.sql)。两次轮询都看到 `Open`，期间可能发生过 `Closed → Open`。没有历史证据就不能把重开次数统计为零，也不能用本地差异伪造远端历史。
- **删除**：权限变化、单次未命中、未出现在列表都不足以确认删除。明确的删除或撤回证据可以先于对象详情到达，保留标识，避免旧快照使其复活。归档、关闭和删除按平台语义区分。

## 如何判断完整性

例如枚举 GitLab 项目 `42` 的未关闭 Issue，第三页超时。已取得的两页仍有价值，但不能据此删除未出现的 Issue，或宣称该项目只有两页。

- 需要证明覆盖时，在导入清单或采集记录中保存授权视角、集合、筛选、字段、请求时间窗、实际完成时间和失败范围。没有记录表示未知。读到末页也只证明遍历了指定范围，不保证上游提供一致性快照。
- 父集合和子集合分别核对。查完 Issue 列表不等于读完每条评论和历史；保存资源 Key 不等于成功下载文件。最近一次失败不能刷新上次成功时间。
- 运行中的同步服务负责调度、租约、重试和恢复。只有事实已持久保存，或已有可靠重放输入，才推进采集游标。协议本身有独特状态时可由平台单独建模，例如 [Telegram Sync State](../telegram/telegram_sync_state.pg.sql)。

## 与 Channel、业务对象的关系

- [Channel](../channel/README.md) 提供统一收发与投递。读备份可以没有 Channel，直连收发可以没有本地镜像。同一飞书消息既能保留原生内容和资源 Key，也能按需投影成渠道消息。重建历史不应再次触发实时订阅。
- 一个外部 Issue 可以只是本地查询结果，也可以与多个外部对象一起成为一个 [Case](../case/README.md) 的证据。外部 Project 不自动创建内部 [Project](../project/README.md)。原生对象、业务决定和通知回执分别维护。
