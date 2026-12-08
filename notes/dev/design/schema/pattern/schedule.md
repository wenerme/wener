---
title: Schedule Pattern
tags:
  - Design
---

# Schedule Pattern

[`include(schedule)`](../mixin.md#schedule) 复用触发时间的定义。[Task Schedule](../task/task_schedule.pg.sql) 和 [Agent Schedule](../ai/agent/ai_agent_schedule.pg.sql) 各自保留目标、生命周期和投递记录。

| kind       | 时点                                                                                         |
| ---------- | -------------------------------------------------------------------------------------------- |
| `Once`     | `run_at`，只触发一次。                                                                       |
| `Interval` | 从 `anchor_at` 起按 `interval_seconds` 计算实际经过的秒数，不按本地墙上时间累加。            |
| `Cron`     | 按 `timezone` 解释 `cron`；调度库定义 Cron 方言与夏令时边界。                                |
| `RRule`    | 把 `anchor_at` 转成 `timezone` 下的本地 `DTSTART`，用 `rrule` 展开，再把结果转换为绝对时点。 |

- `rrule` 存规则值，如 `FREQ=WEEKLY;BYDAY=MO`；不在规则字符串里重复存 `DTSTART` 或 `TZID`。有 `exdates` 时按绝对时点排除对应 occurrence。RFC 5545 规定无效日期或因夏令时不存在的本地时刻不计入重复序列。[RFC 5545 §3.3.10](https://www.rfc-editor.org/rfc/rfc5545#section-3.3.10)
- Task 在 SQL 中严格校验各类触发字段的必填与互斥。Agent 为兼容已有记录，只要求对应类型的主触发字段，不能假定 `Interval` 或 `RRule` 一定有 `anchor_at`。应用层应先按本领域规则补齐或拒绝缺失参数，并校验 Cron / RRULE 和时区。
- `nextOccurrence(spec, after)` 返回严格晚于 `after` 的下一时点；无后续时点时返回空。计算只依赖输入，不读库、不触发业务动作。

## 到期与投递

- `next_run_at` 是持久化游标，`scheduled_for` 是本次选中的计划时点。到期处理可复用「认领、选时点、推进」流程；`RunOnce` 要明确选积压中哪一次，不用处理当下的 `now` 当计划时点。
- 业务 Adapter 决定授权、目标和如何受理：Task 按批准的任务版本及代执行身份创建 Run；Agent 按会话与投递方式受理 Prompt。各模块按 `(schedule_id, scheduled_for)` 等业务范围去重；入队和游标推进同事务，外部调用在提交后执行。
- 计划耗尽只表示不再触发，不表示已入队的 Run 完成。两个模块共用规则计算，不需要共用一张 Schedule 表或 Run 状态机。
