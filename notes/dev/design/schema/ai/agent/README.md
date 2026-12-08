---
title: AI Agent Schema
tags:
  - Design
---

# AI Agent Schema

- Template 复用配置，Session 保存持续的会话和运行状态，Run 记录该会话中的一次执行。

| subject                                                                                                       | for                                    |
| ------------------------------------------------------------------------------------------------------------- | -------------------------------------- |
| [`ai_agent_template`](./ai_agent_template.pg.sql)                                                             | Agent 配置模板                         |
| [`ai_agent_session`](./ai_agent_session.pg.sql)                                                               | 会话、运行状态与可选的来源模板         |
| [`ai_agent_run`](./ai_agent_run.pg.sql)                                                                       | 一次执行、触发来源、重试关系和用量汇总 |
| [`ai_agent_message`](./ai_agent_message.pg.sql) / [`ai_agent_message_part`](./ai_agent_message_part.pg.sql)   | 会话消息与分段                         |
| [`ai_agent_command`](./ai_agent_command.pg.sql)                                                               | 发送给运行中 Agent 实例的命令队列      |
| [`ai_agent_schedule`](./ai_agent_schedule.pg.sql) / [`ai_agent_schedule_run`](./ai_agent_schedule_run.pg.sql) | 会话的调度配置与每次调度记录           |

`ai_agent_run.usage` 与 token 计数按执行汇总。逐次模型请求的用量由 [Model 网关](../model/README.md) 记录，Agent 需要追踪时在调用侧关联，不让网关依赖 Run 或 Session。

## Agent Session

`ai_agent_session.id` 是 [Agent Service](../../../service/agent.md) 的会话 ID。一个 Session 可以跨多次 Run、进程重启和 Sandbox 重建；服务通过 Adapter 接入各运行器。

| `runtime_mode` | 执行与控制                                                                                                 |
| -------------- | ---------------------------------------------------------------------------------------------------------- |
| `Native`       | 平台负责启动和推进，通过 Adapter 调用本地循环、Workflow 或 Sandbox。                                       |
| `External`     | 独立运行器持有执行权；经已授权的 Adapter 汇报状态，可通过 `ai_agent_command` 接收支持的操作。              |
| `StoreOnly`    | Agent 自己运行，平台提供持久化和查询。授权客户端或应用后端可推送消息、上报 Run；服务不发命令、不启动 Run。 |

- `agent_type` 是 Adapter 注册名，不限定 SDK 或运行位置。`runtime_scope` 是服务认可的稳定绑定命名空间，如某个 Pi 安装或应用连接；`runtime_session_id` 是其中的会话 ID，可在运行端创建后再绑定。按用户、Adapter 和命名空间定位，不拿外部 ID 当全局 `id`，也不复用 `eid`。进程或 Sandbox 实例 ID 只属于 `runtime` 快照。
- `history_source` 只表示消息历史的权威来源。`Platform` 以 `ai_agent_message` 为准，客户端可按 Session 回读后继续；`Runtime` 由运行端保存原始历史，本地可不保存或只保存同步得到的副本，例如 Pi 的分支历史。`Runtime` 不意味着 Agent 一定部署在平台外。
- `checkpoint` 可保存 Adapter 的可恢复状态或持久引用，例如游标、摘要边界或 Workflow 恢复句柄。它和 `runtime` 心跳快照分开；会话 `state`、实例 `presence`、Run `status` 各自更新。Workflow 的步骤日志留在持久引擎。模板、Channel thread 和工作区继续用 `template_id`、`channel_chat_id` / `channel_thread_id` 和 `workspace_url` 关联。
- `capabilities` 记录 Adapter 声明或运行端上报的能力，例如 `Send`、`Steer`、`Abort`、`WatchRun`，不授予权限。Agent Service 用同一套会话接口；缺少能力时返回不支持。外部命令派发时再核对绑定、实例状态和目标 Run；`Delivered` 只表示运行端接收了命令。
- 客户端推送是写入历史，不是 `sendMessage`。服务从授权主体取得 `ingest_actor_id`，将来源消息 ID 或显式幂等键保存为 `idempotency_key`，按 `(session_id, ingest_actor_id, idempotency_key)` 去重。重传返回原消息及其 `sequence`。默认不允许把任意客户端提供的 `system` 或 `developer` 消息提升为可信指令。

| 场景                                                                                                                                     | 配置与持久化                                                                                                                                                    |
| ---------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Pi](../../../agent/pi.md)、Codex、Claude Code 等 BYOA                                                                                   | `External` + `Runtime`。插件绑定原会话、上报心跳和能力，按需同步消息并接收 Command；平台不接管运行器自己的会话树。                                              |
| [WorkflowAgent](https://useworkflow.dev/docs/ai/chat-session-modeling)                                                                   | `Native`。每轮启动新 Workflow Run 时，可用 `Platform` 保存历史；多轮留在同一 durable run 时，也可由引擎持有历史，Session 记录恢复引用。                         |
| 浏览器里的 Agent                                                                                                                         | `StoreOnly` + `Platform`。浏览器运行 Agent，授权写入端保存完整消息，重新打开页面后仍用同一 Session 读取。                                                       |
| 应用服务端的 [ToolLoopAgent](https://ai-sdk.dev/docs/agents/loop-control)                                                                | 应用自己驱动时用 `StoreOnly` + `Platform`；改由 Agent Service 发起时用 `Native`。`ToolLoopAgent` 的单次循环不负责跨请求保存会话。                               |
| [HarnessAgent](https://vercel.com/kb/guide/sandboxed-coding-agent-with-harnessagent) + [Vercel Sandbox](https://vercel.com/docs/sandbox) | 平台启动时用 `Native`，独立 Harness 接入插件时用 `External`。Sandbox 管执行和文件，Harness Session 与 Sandbox Session 分别映射，不拿 Sandbox ID 当平台会话 ID。 |

先保留在 `ai/agent/`。这些场景复用的是 Agent 的会话、授权、历史和运行边界；出现需要独立使用这些契约的非 Agent 会话，再考虑抽 `ai_session`。

## Agent Message

- `role` 用协议小写值：`system`、`developer`、`user`、`assistant`、`tool`。`developer` 与 `system` 分开保存，见 [OpenAI ChatCompletionDeveloperMessageParam](https://github.com/openai/openai-node/blob/master/src/resources/chat/completions/completions.ts)。不支持该角色的协议由 Adapter 显式处理，不在存储时改写。
- 只需按消息读写时，直接保存 `ai_agent_message.content`，例如 JSON 字符串、数组或对象，不建 Part 行。需要逐段更新、查询工具调用或记录分段状态时，正文用 `ai_agent_message_part`，`content` 留 SQL `NULL`。写入端在两种正文表示中选一种；尚无正文时可都不写。
