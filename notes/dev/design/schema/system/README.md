---
title: System Schema
tags:
  - Design
---

# System Schema

`system/` 提供平台级基础设施表：**序列号分配、全局配置与 KV、通用对象元数据、不可变审计事件与 HTTP 请求留痕**。

## 设计思路

- **系统级配置与运行时状态分层**：
  - `system_setting` 面向有语义、可审计的系统配置项；
  - `key_value` 面向轻量通用状态/缓存/游标（支持 `expires_at`）；
  - `object_meta` 为无独立表的外部或轻量对象挂载通用元数据。
- **租户内可读序列**：`system_sequence` 配合 `../base/next_sid.func.pg.sql` 生成按 `(tid, name)` 单调递增的人类友好编号 `sid`。
- **不可变事实留痕**：`audit_event` 与 `http_request_log` 遵循 [Immutable Fact / Record](../pattern/README.md#immutable-fact--record-模式不可变事实数据) 原则（append-only，刻意不建指向 `users` 的强外键以防删用户破坏审计历史；请求/审计日志禁止落盘明文凭据，见 [Schema Logging](../pattern/logging.md)）。

## 表清单

| 表 | 职责 |
| --- | --- |
| `system_sequence` | 按 `(tid, name)` 维护单调递增 `seq`，支撑业务可读流水号 `sid` |
| `system_setting` | 系统级 JSON 配置（按 `key` 唯一） |
| `key_value` | 通用键值存储（支持命名空间、JSON `value` 与过期时间） |
| `object_meta` | 面向外部/轻量对象的通用元数据挂载表 |
| `audit_event` | 不可变安全与操作审计事件（`category`/`action`/`result`/`severity`、主体/冒充上下文、实体敏感度） |
| `http_request_log` | 出站/入站 HTTP 请求与响应留痕（方法、URL、耗时、状态码、载荷与脱敏头） |
