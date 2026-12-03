---
title: Telegram Schema
tags:
  - Design
---

# Telegram Schema

参考 `aichat-console`（`tgi`）的 Telegram 采集与归档实践并做结构化完善，同时兼顾 **Bot API**、**MTProto / Userbot**、**TDLib** 与 **离线导出** 四种来源的保真归档与增量同步。协议细节见 [Telegram Reference](../../../../platform/telegram/telegram-reference.md)。

## 相比 `aichat-console` 原型的关键优化

1. **同步位点类型化**：新增 `telegram_sync_state`，将 Bot API `update_offset` 与 MTProto 全局 `pts`/`qts`/`seq`/`state_date` 明确拆列，同时在 `telegram_chat.pts` 保留频道/超级群独立 `pts` 游标（并保留 `cursor jsonb` 兜底扩展）。
2. **补齐 Telegram 一等原语**：
   - 新增 `telegram_topic` 显式建模 Forum 超级群话题（`topic_id` = `message_thread_id` / `top_msg_id`）；
   - `telegram_message` 显式提列 `media_group_id`（相册聚合）、`entities`（UTF-16 偏移富文本实体）、`reaction`、`reply_markup`、`forwarded_from`、`post_author`、`views`/`forwards`、`edited_at`/`deleted_at`。
3. **修订历史与附件强绑定**：`telegram_media` 使用复合外键 `(tid, telegram_message_id, telegram_revision_id) references telegram_message_revision (tid, telegram_message_id, id)` 防止跨消息错绑修订版，同时并存跨 Bot 稳定的 `file_unique_id` 与账号作用域的 `file_id`。
4. **保真与派生解耦**：业务侧 AI 分类、清洗、抽取结果留在分析域，不污染基础归档表；所有原始上游信封统一经 append-only `telegram_raw_update` 留痕并支持重放。

## 表清单

| 表 | 职责 |
| --- | --- |
| `telegram_account` | 接入账号 / Bot / 导出源身份（`BotApi` / `Mtproto` / `Tdlib` / `Export`） |
| `telegram_contact` | 账号视角观测到的用户与 Bot 档案（含 MTProto `access_hash`） |
| `telegram_chat` | 私聊、群、超级群、频道主表（含 `is_forum`、`access_state`、`folder_id`、频道 `pts`） |
| `telegram_topic` | Forum 超级群内的话题索引（`topic_id`、`is_general`、`is_closed`） |
| `telegram_sync_state` | 账号级同步游标（`update_offset` + `pts`/`qts`/`seq`/`state_date`） |
| `telegram_raw_update` | append-only 原始更新收件箱（幂等 `dedupe_key` + 完整 `raw`） |
| `telegram_message` | **核心保真大宽表**：双定位（`chat_peer_id`/`source_message_id`/`thread_id`/`media_group_id`）、发送人快照、回复/转发、`text`/`entities`/`reaction`/`raw` |
| `telegram_message_revision` | append-only 编辑历史快照（保留编辑前原文、`entities` 与 `raw`） |
| `telegram_media` | 媒体元数据与归档引用（`file_unique_id` + `file_id` + `sha256` + `storage_ref`） |
