---
title: WeChat Schema
tags:
  - Design
---

# WeChat Schema

| 维度             | 微信原生模型（`wechat_*`）                                                                                                                                                        | channel                                                                      |
| ---------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| 核心定位         | 按微信原生语义保存账号、会话和消息；支持归档导入及在线收发后的记录                                                                                                                 | 统一收发接口、命令投递与 Agent 协作                                           |
| 微信特有表达     | 保留 `wxid`、`chatroom_id`、`source_message_id`（`MsgSvrId`）、`local_id`、`wx_type` / `wx_sub_type`、`xml`（AppMsg / 引用 / 合并转发 / 撤回）、`remark_name`、`group_nickname`   | 平台无关的统一抽象（`channel_chat` / `channel_message` / `IChannelService`） |
| 数据生命周期     | `wechat_message` 偏向 append-only 保真事实留存（无 `updated_at`/`deleted_at`，不做脱敏/哈希替代，完整保留原文、`xml`、快照与 `raw`）；撤回通过 `is_recalled` / `recalled_at` 标记 | 有完整收发状态机（`channel_command` + `channel_event` + `channel_message`）  |
| 采集与设备运行态 | 桌面端 profile、进程窗口监控、增量游标与 worker lease 属于采集器内部实现，不耦合进归档域表                                                                                        | 由 Adapter / Receiver 负责连接生命周期                                       |

- 当前只接入备份或本地数据库导入时，连接按 `readonly` 处理：可以查询和同步已有消息，不提供发送能力。导入可以写入 `wechat_*`，也可以包含历史出站消息。
- 接入支持发送的微信 Adapter 后，发送请求和重试由 `channel_command` 管理。确认发出后，微信原生记录以 `direction = 'Outbound'` 写入 `wechat_message`；待投递命令不当作已发送消息。

## 表清单

| 表                                  | 职责                                                                                                                                                                                                                  |
| ----------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `wechat_account`                    | 归档归属微信号主体（`wxid` / `alias` / `display_name` / `phone`）                                                                                                                                                     |
| `wechat_contact`                    | 好友、群、公众号、企微联系人档案（含 `remark_name`、`alias`、`region`、`signature`）                                                                                                                                  |
| `wechat_conversation`               | 会话索引与统计汇总（`Direct` / `Group` / `Official` / `System`、`message_count`、`last_message_at`）                                                                                                                  |
| `wechat_group`                      | 群聊元数据（`chatroom_id`、`title`、`notice`、`owner_wxid`、`member_count`）                                                                                                                                          |
| `wechat_group_member`               | 群成员快照（`wxid`、`group_nickname`、`member_role`、`invited_by_wxid`、`joined_at`）                                                                                                                                 |
| `wechat_message`                    | **核心归档大宽表**：双 ID（`MsgSvrId` + `local_id`）、发送人快照、`<refermsg>` 引用与转发来源、`wx_type`/`wx_sub_type`、`text`/`xml`/`content`、`is_me`/`mention_me`/`mention_all`/`is_recalled` 标志、`source`/`raw` |
| `wechat_asset`                      | 媒体与文件归档（`Image`/`Video`/`Voice`/`File`/`Sticker`/`Thumb`，含 `sha256`/`md5`、尺寸/时长、`storage_ref`、`source_path`）                                                                                        |
| `wechat_tag` / `wechat_contact_tag` | 微信通讯录标签与关联                                                                                                                                                                                                  |
