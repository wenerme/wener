---
title: WeChat Native SQLite Schema Reference
tags:
  - Reference
  - WeChat
---

# WeChat Native SQLite Schema Reference

整理微信 4.x（NT / WCDB + SQLCipher 4 加密 SQLite）桌面端 `db_storage/` 的原生本地库结构参考，供设计归档模型（[`../../wechat/`](../../wechat/README.md)）对照。详细目录布局、加密与文件系统分析见 [WeChat Inside](../../../../../platform/wechat/wechat-inside.md)。

> 原生 WCDB/SQLite 声明类型较宽松（例如部分 `blob`/`text` 列实际承载 zstd 压缩字节、XML 或无 `.proto` 的 protobuf 载荷），表名与列集合也会随微信客户端小版本演进，下列 DDL 仅作结构参考。

## 文件清单

| 参考文件 | 对应原生 DB | 核心表 |
| --- | --- | --- |
| `./message.sqlite.sql` | `message/message_<N>.db`、`biz_message_<N>.db` | `Name2Id`、`Msg_<md5(username)>`（含 `sort_seq`、`real_sender_id`、`WCDB_CT_*` 压缩标记） |
| `./contact.sqlite.sql` | `contact/contact.db` | `contact`、`stranger`、`chat_room`、`chatroom_member`、`chat_room_info_detail`、`contact_label`、`biz_info`、`ticket_info` |
| `./session.sqlite.sql` | `session/session.db` | `SessionTable`（含原生拼写 `last_msg_locald_id`）、`SessionUnreadListTable_1`、`SessionUnreadStatTable_1`、`SessionDraft` |
| `./resource.sqlite.sql` | `message_resource.db`、`media_<N>.db`、`hardlink.db`、`head_image.db` | `MessageResourceInfo`、`MessageResourceDetail`、`VoiceInfo`、`*_hardlink_info_v4`、`head_image` |
| `./feature.sqlite.sql` | `general.db`、`sns.db`、`favorite.db`、`emoticon.db` | `FMessageTable`、`redEnvelopeTable`、`transferTable`、`revokemessage`、`SnsTimeLine`、`fav_db_item`、`kNonStoreEmoticonTable`、`kStoreEmoticonPackageTable` |

## 归档建模对照要点

- **会话分表 vs 统一宽表**：原生把每个会话拆成 `Msg_<md5(username)>` 并按 `message_0..N.db` 分片，通过 `Name2Id.rowid` 间接映射 `real_sender_id`；归档模型（`wechat_message`）合并为按 `(tid, wechat_account_id, source_message_id)` 去重的统一保真大宽表。
- **附件解析链路**：原生消息表不直接存本地路径，需经 `Msg_*` → `MessageResourceInfo` → `hardlink.db`（`*_hardlink_info_v4`）或 `VoiceInfo`（SILK 字节）反查；归档模型统一收口到 `wechat_asset`。
- **压缩与私有缓冲**：`message_content` / `source` 的 zstd 压缩由 `WCDB_CT_*` 标记，联系人/群扩展位于 `extra_buffer` / `ext_buffer` protobuf；归档时解出原文存 `text`/`xml`，同时在 `raw` 保留原始行上下文。
