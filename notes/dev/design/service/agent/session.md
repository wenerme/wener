---
title: Agent Session Service
tags:
  - Design
  - Interface
---

# Agent Session Service

平台会话管理持久消息、待执行输入与计划。它可以关联远端运行器，但调用 [在线控制](./remote-control.md) 直接发一条消息不会自动创建平台 Input。

| subject  | ops                               | for                     |
| -------- | --------------------------------- | ----------------------- |
| Message  | list、get                         | 会话中的历史消息        |
| Input    | list、get、submit、edit、withdraw | 已受理的执行意图        |
| Schedule | list、get、create、update、remove | 向会话提交 Input 的计划 |

这三个目标都在选定会话内。提交输入不是写消息历史；撤回未认领的 Input 不等于取消 Run；移除计划只停止后续触发，不影响已经受理的 Input。

## 会话与消息

- 平台 Session 的身份独立于运行器实例。Pi 等外部运行器保有自己的会话身份，由 Adapter 维护映射。模板提供创建时的初始配置，让既有会话与后续模板变更解耦。
- 谁驱动执行与谁保存权威历史是两个选择。平台可以驱动执行、交由 Adapter 驱动，或只存历史。历史由运行端持有时，平台副本可能不完整，能否回读取决于 Adapter。历史推送用于记录已发生的消息，执行另走受理流程。见 [Agent Session](../../schema/ai/agent/README.md#agent-session)。

## Input

[Input](../../schema/ai/agent/README.md#agent-input) 记录已持久受理的执行意图，可以先于 Run 和外部派发存在。消息历史只记录已经发生的对话。

- 续接下一轮和引导当前轮表达不同的执行意图。引导依赖一个仍可接收指令的目标 Run，目标失效后应保留原意图供追溯，避免误投下一轮。
- 把首次受理和后续修改分开，避免网络重试覆盖人工修订或复活已撤回的工作。
- 认领是编辑和投递的分界。投递正文从此冻结，才能追溯运行端实际收到的内容；撤回待投递工作也与停止已开始的 Run 分开。

## Schedule

Schedule 描述何时向会话提交输入。计划归属和代执行身份分别授权，确保触发时的输入归于获授权的执行主体。定时提交可以等待空闲，也可以只在当时可启动时生效。引导当前轮需要当下可验证的 Run，因此不作为新的预设计划。

- 周期计划需要明确的时间基准，才能在恢复时重算触发时刻。见 [Schedule Pattern](../../schema/pattern/schedule.md)。
- 到期受理与计划修改之间须有确定的先后。修改只影响后续触发，已受理的 Input、触发记录和 Run 独立保留，以便追溯。
