---
title: Telegram Schema
tags:
  - Design
---

# Telegram Schema

| 表                 | 职责                                                                                                                                                     |
| ------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `telegram_account` | 接入账号 / Bot / 导出源身份（`BotApi` / `Mtproto` / `Tdlib` / `Export`）                                                                                 |
| `telegram_contact` | 账号视角观测到的用户与 Bot 档案（含 MTProto `access_hash`）                                                                                              |
| `telegram_chat`    | 私聊、群、超级群、频道主表（含 `is_forum`、`access_state`、`folder_id`、频道 `pts`）                                                                     |
| `telegram_topic`   | Forum 超级群内的话题索引（`topic_id`、`is_general`、`is_closed`）                                                                                        |
| `telegram_message` | **核心保真大宽表**：双定位（`chat_peer_id`/`source_message_id`/`thread_id`/`media_group_id`）、发送人快照、回复/转发、`text`/`entities`/`reaction`/`raw` |
| `telegram_media`   | 媒体元数据与归档引用（`file_unique_id` + `file_id` + `sha256` + `storage_ref`）                                                                          |
