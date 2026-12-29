---
title: Agent Remote Control Service
tags:
  - Design
  - Interface
---

# Agent Remote Control Service

在线控制面向已经运行的 Agent 实例。Pi 是其中一种运行器；共用的是查状态和投递文本的契约，不是各运行器的插件 SDK。设计尚未接入实现。

```text
pictl / 服务端调用方
  → AgentRemoteControlService
  → NATS 客户端适配器
  → Pi 扩展 RPC 桥（校验、分发命令）
  → Pi ExtensionAPI / ExtensionContext
```

调用方依赖服务契约。客户端适配器负责发现、解析目标、请求和回执，不把 NATS subject、KV 或原始 RPC 命令暴露给调用方。Pi 扩展继续直接依赖 Pi SDK，复用现有 RPC 分发，不抽象宿主。首版以现有 NATS request/reply 为参考，不要求换协议或新增连接/接入句柄。

## 目标与权限

`instanceId` 标识一次运行实例，不是 [平台 Session](./session.md) 的 ID。实例重启或被替换必须换新 ID。名称、短 ID 或可复用的路由地址只用于发现，不能作为最终目标。即使新实例沿用原地址、调用方对它也有权限，旧请求仍不能投给它。

不带 `runtimeSessionId` 时，请求只绑定实例；需要对准某个会话时同时指定预期的 `runtimeSessionId`。发现目标不授予读写权限。读取时检查访问权限，核对响应实例和指定的会话。实际投递（含暂存后释放）前，运行端须核对自身实例、指定的会话，并按原调用方身份复检授权；不能只凭桥的服务身份放行。目标不符、权限已撤销或无法复检时，不投递、不改投。

已知旧 Pi 桥无法在投递时执行这些校验时，适配器不派发，返回 `NotSent`，不降级成无约束发送。现有 Pi 专用命令维持其原有行为。

## 查询与发送

- 首版只定义实时状态和普通文本续接。忙碌时不引导当前 Run；若运行器不能按这个意图投递，应拒绝而不是改投。现有 `pictl` 的 slash、steer、队列和压缩命令仍走 Pi 专用控制路径。
- 桥确认、临时暂存、远端明确拒绝和结果未知是不同的结果。收到 ACK 不代表输入已持久化、被消费或执行完成。超时或断线发生在派发之后且无可信回执时，保留未知，不自动重发。请求 ID 只作关联，不提供幂等。
- Session 历史留在运行端，不要求先上传。Pi 的上下文按需走现有 RPC；全量恢复导出是独立能力。实时 Run 流、重放和平台持久化都不是首版前提。

平台需要先持久受理、幂等或记录 Run 时，应走 [Agent Service](./README.md) 和 [Agent Session Service](./session.md)。平台可以在派发阶段调用在线控制，但不能把桥接回执直接当成平台 Input 已消费。
