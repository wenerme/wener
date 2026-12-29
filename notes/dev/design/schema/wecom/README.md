---
title: WeCom Schema
tags:
  - Design
---

# WeCom Schema

## 会话存档与其他来源

- [消息](./wecom_message.pg.sql) 在企业内按 `source + source_scope + message_id` 定位。`Corp` 只留给 `MsgAudit`，存档写入可省略 `source_scope`。其他来源必须显式指定稳定的账号或应用范围，漏传、留空或填 `Corp` 都会被拒绝。
- 写入去重使用 `ON CONFLICT (tid, corp_id, source, source_scope, message_id)`，不能沿用旧的 `(tid, corp_id, message_id)`。例如两个 `Kf` 客服账号各有一条 ID 为 `42` 的消息，分别用 `Kf:A` 和 `Kf:B` 作为范围。重放 A 的消息只命中 A，不能覆盖 B。
- 只有 `MsgAudit` 填写企业存档 `sequence`。[媒体](./wecom_media.pg.sql) 用企业、存档序号及消息 ID 共同定位存档原文。客服和 Webhook 不伪造存档序号；无法定位消息的回调保留在 [事件表](./wecom_event.pg.sql)。
- 只收到回调，不能证明已覆盖全部会话存档。存档范围、缺页和媒体下载结果分别判断，见 [Data Mirror](../pattern/data-mirror.md)。

## 表清单

| subject              | for                    |
| -------------------- | ---------------------- |
| **组织结构**         |                        |
| corp                 | 一个组织               |
| member / corp member | 组织内成员             |
| department           | 部门                   |
| department_member    | 成员与部门关系         |
| **通讯录**           |                        |
| contact              | 外部联系人             |
| **聊天**             |                        |
| message              | 企微消息（如会话存档） |
| chat                 | 外部客户群             |
| **系统**             |                        |
| event                | webhook / 回调事件     |
| tag                  | 企业标签               |
| client               | 企微应用 / 接入凭证    |
| media meta           | 媒体文件               |

| field    | for                    |
| -------- | ---------------------- |
| corp id  | 组织 ID                |
| open id  | 单应用/企业内用户标识  |
| union id | 跨微信生态全局用户标识 |

| rel | for         |
| --- | ----------- |
| cid | corp id     |
| rid | resource id |
