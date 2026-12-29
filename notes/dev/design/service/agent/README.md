---
title: Agent Service
tags:
  - Design
  - Interface
---

# Agent Service

Agent 服务管理平台会话和执行。需要直接操作一个已在线的运行器时，使用在线控制接口，不经过平台的 Input 受理流程。

- [Agent Session Service](./session.md)：平台会话内的消息、Input 和 Schedule。
- [Agent Remote Control Service](./remote-control.md)：实时查询和向现有实例投递消息。

## 主要问题

- Agent Ownership
  - Bridge - 状态在本地, 桥接Agent 到系统里
  - Managed - 状态在服务端
  - Remote - 类似于 Bridge, 但是 Daemon 也是一体的

## 目标与操作

| subject      | ops                | for                |
| ------------ | ------------------ | ------------------ |
| AgentSession | list、get、create  | 平台会话           |
| Run          | get、watch、cancel | 一次执行           |
| Command      | get                | 外部实例的派发回执 |

用户提交新工作时选的是会话，受理后先得到 Input，不一定马上就有 Run。`cancel` 选的是已在执行生命周期内的 Run，不是关闭整个会话，也不会撤回已经发生的外部操作。

## 运行、观察与取消

- Input 记录受理，Run 记录执行，Command 记录向外部实例的派发。直接提交、Channel、Subscription 和 Scheduler 共用受理边界，由服务记录可信来源。工作可以先持久受理，再等待运行资源。
- 派发回执只记录已证实的进度，例如桥已确认或暂存；Input 归入持久的 Run 才算消费。派发结果不明时应核对原记录，避免重复投递。后续执行失败与原 Input 是否已消费分别处理。
- 会话是否开放、实例是否在线、Run 是否结束要分别观察。实时流服务于展示，持久消息和 Run 状态用于恢复观察，消息顺序独立于流的续读位置。
- 取消等待只影响调用方。尚未交接的工作可以取消 Input；运行中的工作只能请求 Run 协作式停止，不回滚已发生的工具操作。外部运行端不支持取消时，明确告知调用方。
- 发起工作的用户和实际执行主体可能不同，两者都要记录。非人类执行主体使用 [Service Account](../../schema/service-account/README.md)；执行前按实际主体校验 [Workspace](../workspace/README.md)、工具和 [Model Service](../model/README.md#model-service) 的权限。底层模型网关不需要认识 Agent Session 或 Run。
