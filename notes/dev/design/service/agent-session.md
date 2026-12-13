---
title: Agent Session Service
tags:
  - Design
  - Interface
---

# Agent Session Service

[`IAgentSessionService`](./IAgentSessionService.d.ts) 是单个已绑定平台会话的操作入口，管理该会话的历史、Input 和 Schedule。创建、查找和列出会话走 [Agent Service](./agent.md)。操作不重复传 `sessionId`，服务仍需检查该会话和目标资源的归属与权限。

## 会话与消息

- 平台 Session 是稳定的寻址边界，不随运行器的实例 ID 变化。Pi 等外部运行器保留自己的会话，由 Adapter 绑定到平台 `sessionId`，不能混用两个 ID。Template 只提供创建时的初始配置，修改模板不改动既有会话。
- 谁驱动执行与谁保存权威历史是两个选择。`Native` 由平台驱动；`External` 只转发 Adapter 支持的操作；`StoreOnly` 不接受入队执行的 Input 或 Schedule。历史由运行端持有时，平台读到的副本可能不完整，能否回读取决于 Adapter。历史推送只记录已经发生的消息，不触发执行。见 [Agent Session](../schema/ai/agent/README.md#agent-session)。
- 历史消息是可引用的记录；正文只用内联内容或独立分段表达，尚无正文时可以都不返回。

## Input

[Input](../schema/ai/agent/README.md#agent-input) 是已持久受理的执行意图，不是已经发生的对话。它可以先于 Run 和外部派发存在；尚未消费时不出现在历史中。会话内的列表只返回回执，可按状态筛选；详情返回有权查看的正文和后续关联。提交正文无需按存储分段，状态、可信来源和后续归属由服务确定。

- **等待下一轮或注入当前轮**：`FollowUp` 默认等会话空闲。`Steer` 绑定一个支持转向且仍在运行的目标 Run；认领时再校验，失效不转给下一轮。目标 Run 和最终消费记录分别表达意图与结果。
- **创建重试**：同一主体在同一会话重试同键同请求，仍得到原 Input ID，不覆盖编辑后的正文，也不恢复已取消的输入。用首次受理的请求做比较，同键不同请求返回冲突。
- **更新**：只有原提交者可以编辑手动提交、仍为 `Queued` 且未过期的输入。`updateAgentInput` 按正文版本做条件更新，保留 `inputId`、排队顺位、投递方式和目标。调度或订阅产生的输入不走手动编辑。
- **删除**：`deleteAgentInput` 只把尚未被认领的 `Queued` 置为 `Cancelled`，保留回执和幂等键；重复删除返回取消回执。认领时冻结实际投递的正文，之后不能修改或撤回；删除 Input 不等于取消 Run。

## Schedule

Schedule 保存什么时候向一个会话提交输入，不直接代表一次执行。计划的归属和代执行用户分别核对；触发时以获授权的执行身份受理输入。`FollowUp` 默认排队；`Prompt` 只在 Native 会话空闲时触发，忙则跳过。`Steer` 需要一个当下可验证的 Run，只兼容读回旧计划，不新建这类计划。

- [Schedule Pattern](../schema/pattern/schedule.md) 定义触发时间。新建或更换 `Interval` / `RRule` 规则时需要起算点，旧记录允许缺省。
- 编辑或删除须匹配当前版本，规则改变或重新启用时重算下次触发。到期受理与计划修改之间必须有明确先后：失效版本不能再触发；已受理的 Input 不随计划删改而撤回，触发记录和 Run 也保持可追溯。删除的计划从常规查询中隐藏。
