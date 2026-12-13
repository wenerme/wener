---
title: Agent Service
tags:
  - Design
  - Interface
---

# Agent Service

[`IAgentService`](./IAgentService.d.ts) 创建、查询和列出平台会话，并编排执行。切到单个会话时，用 `agent.session(sessionId)` 取得 [Agent Session Service](./agent-session.md)，将历史、Input 和 Schedule 的操作限定在该会话。绑定 ID 不读取或创建会话，也不授予权限。

## 运行、观察与取消

- Input 是已受理的工作，Run 是一次执行，Command 是向外部实例的派发。`sendMessage` 委托对应会话的 `createAgentInput` 并返回 `inputId`；Channel、Subscription 和 Scheduler 也使用同一受理逻辑，由服务记录可信来源。受理可以早于执行；Command `Delivered` 只确认运行端收到命令，不代表已消费 Input 或完成 Run。
- Input 持久归入实际 Run 后才算消费。只有接收回执时继续等消费确认；结果未知时核对原 Input、Command 和运行端状态，不另建派发。Run 后续失败也不重新消费原 Input。
- 会话是否开放、实例是否在线、Run 是否结束要分别观察。流式增量用于实时展示，未指向分段的文本增量对应消息的内联正文。续读位置不等于消息顺序；流不支持续读或游标已过期时，回读持久消息和 Run 状态，再继续观察。
- 取消等待只影响调用方。尚未交接的工作可以取消 Input；运行中的工作只能请求 Run 协作式停止，不回滚已发生的工具操作。外部运行端不支持取消时，明确告知调用方。
- 发起工作的用户和实际执行主体可能不同，两者都要记录。非人类执行主体使用 [Service Account](../schema/service-account/README.md)；执行前按实际主体校验 [Workspace](./workspace.md)、工具和 [Model Service](./model.md#model-service) 的权限。底层模型网关不需要认识 Agent Session 或 Run。
