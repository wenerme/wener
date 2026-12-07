---
title: Task Schema
tags:
  - Design
---

# Task Schema

| subject                                   | for                                                            |
| ----------------------------------------- | -------------------------------------------------------------- |
| [`task`](./task.pg.sql)                   | 稳定任务名、归属、handler、输入输出 schema、默认参数和尝试上限 |
| [`task_schedule`](./task_schedule.pg.sql) | 一次、固定间隔、Cron 或 RRULE 触发，保存下次触发时间和代执行服务账号 |
| [`task_run`](./task_run.pg.sql)           | 一次逻辑执行：快照、实际输入输出、认领租约、重试与结果         |

## 入队与调度

- 入队时用调用输入或计划输入覆盖 `default_input` 中同名的顶层字段，校验并冻结 `input`、`handler`、`task_revision` 和 `max_attempts`。`task_snapshot` 保存这次所用的定义配置，包括输入输出 schema；不靠当前定义解释旧记录，也不把密钥存入快照。
- `scheduled_for` 是计划时刻，`available_at` 是最早可被 worker 认领的时间。调度器在同一事务锁定计划、按 `(tid, schedule_id, scheduled_for)` 去重入队、推进 `next_run_at`。处理完最后一个时点（如一次性计划或有限 RRULE）后，清空 `next_run_at` 并将计划设为 `Completed`，不表示 run 已完成。
- `Once` 用 `run_at`，`Interval` 从 `anchor_at` 起算，`Cron` 按 `timezone` 解释。`RRule` 用 RFC 5545 规则值（如 `FREQ=WEEKLY;BYDAY=MO`），以 `anchor_at` 为 `DTSTART`，按 `timezone` 展开。表达式校验和夏令时行为由调度器处理。
- 超出 `misfire_grace_seconds` 的错过时点按 `Skip` 跳过，或用 `RunOnce` 只补最近一次错过的时点。
- 创建或修改计划时，校验操作者有权在当前 `tid` 委托该 `ServiceAccount` 使用指定任务和输入，并登记批准的 `task_revision`。修改定义时同事务推进 `task.revision`。入队事务锁定并检查对应定义；版本不符则暂停计划，须重新授权后恢复，不自动采用新的 handler 或默认输入。
- 手动或事件入队可用 `idempotency_key` 去重。写入方应给外部键加调用主体命名空间，重复请求先检查授权和输入是否一致，再返回原 run。计划暂停或归档不再产生新 run，已入队的 run 不被静默删除。

## 执行

- 入队及开跑前校验执行身份仍有效，且有当前租户内使用任务及访问实际目标的权限。计划的代执行身份随 run 冻结，不从后来编辑的计划读取；手动触发的执行身份从可信上下文取得。Worker 只认领自己注册的 handler，不因持有租约获得业务权限。
- Worker 原子认领到期任务、增加 `attempt_count` 并签发新 `lease_token`。续租和完成都校验当前 token 与有效期。失败按退避更新 `available_at`；用尽预算、取消或不适合重试时结束 run。[Task Claim / Lease](../pattern/README.md#task-claim--lease-模式take-任务控制)
- 回收器按 `Running`、原 `lease_token` 仍匹配且租约已过期原子收尾，清空租约，不增加尝试次数。确认可重试且有预算时退回 `Queued`；否则写终态和 `completed_at`。外部效果无法确认时记 `Failed` / `ExecutionUnknown`，不自动重跑；只有确认取消才记 `Cancelled`。
- 自动重试沿用 run ID；手动重跑创建新 run。租约只能拦旧 worker 写回，不能撤销已经发生的外部副作用。结果未知时先确认；可重试的 handler 应用 run ID 或下游幂等键去重，不承诺 exactly-once。
- 首版只保存 run 的当前状态和最后结果，不单独建 attempt 或 workflow step。取消请求需要执行器配合；租约过期不等于外部操作已经停止。
