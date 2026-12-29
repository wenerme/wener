---
tags:
  - Agent
---

# Design Agent

|                  | Bridged Agent | Managed Agent | Remote Execution |
| ---------------- | ------------- | ------------- | ---------------- |
| Agent 在哪里运行 | 本地          | 托管 Worker   | Agent Server     |
| 谁拥有会话       | 本地 Runtime  | 托管 Runtime  | Agent Server     |
| 平台断开后       | 本地仍可运行  | 取决于部署    | 取决于部署       |
| 原生 Terminal    | 保留          | 可另行提供    | 取决于实现       |
| 平台主动启动     | 需要节点服务  | 原生支持      | 远程调用执行环境 |

- 核心领域
  - e.g. pi, codex, opencode
  - System Prompt
  - Prompt Template
  - Tools
  - Skills
  - [Context](./context/README.md)
    - [Role Modeling](./context/role-modeling.md)
    - [Workflow Modeling](./context/workflow-modeling.md)
    - [Meta Agent](./context/meta-agent.md)
    - [Work Tracking](./context/work-tracking.md)
  - Compact
- 其他领域
  - e.g. hermes, picoclaw
  - Loop
  - Bridge
  - Gateway
  - Memory
