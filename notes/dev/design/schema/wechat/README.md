---
title: WeChat Archive Schema
tags:
  - Design
---

# WeChat Archive Schema

聚焦**微信全量消息、联系人、群关系与媒体文件的事实归档模型**。兼顾不可变事实表（[Immutable Fact / Record](../pattern/README.md#immutable-fact--record-模式不可变事实数据)）与免 Join 读模型大宽表（类似 [`../channel/channel_message.pg.sql`](../channel/channel_message.pg.sql)），并针对微信特有的协议与数据结构做了细化；微信 4.x 原生本地 SQLite 库表结构对照见 [WeChat Native SQLite Reference](../reference/wechat/README.md)。

## 与通用在线渠道（`channel/`）的分工

| 维度 | 微信归档模型（`wechat_*`） | 通用在线渠道（`../channel/`） |
| --- | --- | --- |
| 核心定位 | 离线备份 / 桌面端本地 DB / 多源导出的**全量事实归档** | 在线网关 / Bot / Webhook 的**实时收发与 Agent 协作** |
| 微信特有表达 | 保留 `wxid`、`chatroom_id`、`source_message_id`（`MsgSvrId`）、`local_id`、`wx_type` / `wx_sub_type`、`xml`（AppMsg / 引用 / 合并转发 / 撤回）、`remark_name`、`group_nickname` | 平台无关的统一抽象（`channel_conversation` / `channel_message` / `IChannelService`） |
| 数据生命周期 | `wechat_message` 偏向 append-only 保真事实留存（无 `updated_at`/`deleted_at`，不做脱敏/哈希替代，完整保留原文、`xml`、快照与 `raw`）；撤回通过 `is_recalled` / `recalled_at` 标记 | 有完整收发状态机（`channel_command` + `channel_event` + `channel_message`） |
| 采集与设备运行态 | 桌面端 profile、进程窗口监控、增量游标与 worker lease 属于采集器内部实现，不耦合进归档域表 | 由 Adapter / Receiver 负责连接生命周期 |

## 表清单

| 表 | 职责 |
| --- | --- |
| `wechat_account` | 归档归属微信号主体（`wxid` / `alias` / `display_name` / `phone`） |
| `wechat_contact` | 好友、群、公众号、企微联系人档案（含 `remark_name`、`alias`、`region`、`signature`） |
| `wechat_conversation` | 会话索引与统计汇总（`Direct` / `Group` / `Official` / `System`、`message_count`、`last_message_at`） |
| `wechat_group` | 群聊元数据（`chatroom_id`、`title`、`notice`、`owner_wxid`、`member_count`） |
| `wechat_group_member` | 群成员快照（`wxid`、`group_nickname`、`member_role`、`invited_by_wxid`、`joined_at`） |
| `wechat_message` | **核心归档大宽表**：双 ID（`MsgSvrId` + `local_id`）、发送人快照、`<refermsg>` 引用与转发来源、`wx_type`/`wx_sub_type`、`text`/`xml`/`content`、`is_me`/`mention_me`/`mention_all`/`is_recalled` 标志、`source`/`raw` |
| `wechat_asset` | 媒体与文件归档（`Image`/`Video`/`Voice`/`File`/`Sticker`/`Thumb`，含 `sha256`/`md5`、尺寸/时长、`storage_ref`、`source_path`） |
| `wechat_tag` / `wechat_contact_tag` | 微信通讯录标签与关联 |
