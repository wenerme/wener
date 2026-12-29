---
title: Telegram Schema
tags:
  - Design
---

# Telegram Schema

## 镜像与更新

- [Telegram 镜像](../pattern/data-mirror.md) 以接入账号为观测边界。[原始更新](./telegram_raw_update.pg.sql) 在账号内按来源流和事件去重；同一上游消息的创建与编辑是不同事件。消息按会话与来源消息 ID 定位，话题必须属于该会话。
- [同步状态](./telegram_sync_state.pg.sql) 只表示采集进度。原始更新可靠保存后才能推进相应游标；导出文件不证明实时更新流连续。原始更新、[消息修订](./telegram_message_revision.pg.sql)和当前消息分别回答收到什么、保留过哪些版本、现在已知什么。
- 在线投影到 [Channel](../channel/README.md) 时单独去重，不把渠道订阅序号写回协议游标。不同账号看到同一群也不共用观测历史。

## 原始更新去重

`telegram_raw_update` 的 `dedupe_key` 在账号内包含来源流和事件身份。账号间可以同键；这里是普通唯一约束，无部分索引谓词。写入尾句：

```sql
ON CONFLICT (tid, telegram_account_id, dedupe_key) DO NOTHING;
```

从 `(tid, dedupe_key)` 切换时，先核对历史账号归属、空键及重试编码，建立新的三列唯一约束。协调停写，移除旧约束并切换所有写入端再恢复；旧约束仍在时会拦截其他账号的同名更新，移除后旧冲突目标失效。已因旧键碰撞丢失的更新需要按账号回源核对，改约束不会自动补回。

## 表清单

| 表                 | 职责                                                                                                                                                     |
| ------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `telegram_account` | 接入账号 / Bot / 导出源身份（`BotApi` / `Mtproto` / `Tdlib` / `Export`）                                                                                 |
| `telegram_contact` | 账号视角观测到的用户与 Bot 档案（含 MTProto `access_hash`）                                                                                              |
| `telegram_chat`    | 私聊、群、超级群、频道主表（含 `is_forum`、`access_state`、`folder_id`、频道 `pts`）                                                                     |
| `telegram_topic`   | Forum 超级群内的话题索引（`topic_id`、`is_general`、`is_closed`）                                                                                        |
| `telegram_message` | **核心保真大宽表**：双定位（`chat_peer_id`/`source_message_id`/`thread_id`/`media_group_id`）、发送人快照、回复/转发、`text`/`entities`/`reaction`/`raw` |
| `telegram_media`   | 媒体元数据与归档引用（`file_unique_id` + `file_id` + `sha256` + `storage_ref`）                                                                          |
