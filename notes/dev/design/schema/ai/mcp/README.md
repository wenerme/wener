---
title: AI MCP Schema
tags:
  - Design
---

# AI MCP Schema

- 模板保存接入默认值与声明的能力。实例保存实际连接配置，独立记录启停状态、探测结果和发现的工具。

| subject | for |
| --- | --- |
| [`ai_mcp_template`](./ai_mcp_template.pg.sql) | 可复用的 MCP 服务定义、连接默认值、声明的工具与 schema |
| [`ai_mcp`](./ai_mcp.pg.sql) | 已配置的 MCP 实例；可选关联模板，保存实际配置与运行状态 |
| [`ai_mcp_usage`](./ai_mcp_usage.pg.sql) | 工具调用的执行、审批、用量与计费记录 |
