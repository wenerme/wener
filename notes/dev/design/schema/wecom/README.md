---
title: WeCom Schema
tags:
  - Design
---

# WeCom Schema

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
