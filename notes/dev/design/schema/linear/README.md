---
title: Linear Schema
tags:
  - Design
---

# Linear Schema

[Linear Schema](./main.sql) 独立建模 Linear 原生对象的当前状态及原生 Issue 历史。[Data Mirror](../pattern/data-mirror.md) 是设计参考，不是 Schema 依赖。Linear Project 和 Issue 不自动创建内部 Project 和 Case。

| 表 | 来源与覆盖 |
| --- | --- |
| [`linear_workspace`](./linear_workspace.pg.sql) | 远端 `Organization.id` 与本地稳定授权视角；同组织可有多个视角 |
| [`linear_user`](./linear_user.pg.sql) | `User`：名称、显示名称、活跃状态；用于解析负责人、创建人、评论人和历史操作者 |
| [`linear_team`](./linear_team.pg.sql) | `Team`：key、名称、可见性、父 Team |
| [`linear_project`](./linear_project.pg.sql) | `Project`：名称、描述、`status.id`；`Project.teams` 是集合，不投影成单个 Team，也不建关联表 |
| [`linear_workflow_state`](./linear_workflow_state.pg.sql) | `WorkflowState`：Team、名称、类型及排序；不是 Project status |
| [`linear_issue`](./linear_issue.pg.sql) | `Issue`：当前 Team、Project、状态、父 Issue、创建人及负责人；`identifier` 仅供展示和查找 |
| [`linear_comment`](./linear_comment.pg.sql) | `Comment`：Issue 或 Project 上的评论、父评论、用户、正文及编辑时间 |
| [`linear_issue_history`](./linear_issue_history.pg.sql) | `Issue.history` 返回的 `IssueHistory` 节点：Issue、操作者、状态 / Team / Project / 负责人前后值，其他字段留在 `raw` |

## 标识与观测

- `linear_workspace` 以 `(tid, organization_rid, view_key)` 区分授权视角。`view_key` 是本地稳定标识，不是 token、token 指纹或采集任务 ID。等权轮换凭据不换行；授权主体变化或权限收窄时隔离旧视角，以新视角重新确认可见内容。
- 权限扩大后可补录新看到的数据，但不能据此推断此前的覆盖范围。读取方须按当前授权决定是否展示，无法确认时不展示。Schema 不执行读取授权。
- 对象表通过 `(tid, linear_workspace_id)` 引用同租户 workspace，以 `(tid, linear_workspace_id, rid)` 唯一标识远端对象；`rid` 保存 Linear 节点的 `id`，不使用 Issue `identifier`、Team `key` 或 webhook 投递 ID。对象间引用用同租户、同 workspace 的 `*_rid` 解析，不建对象间外键。例如先收到 Issue、尚未读到负责人或 WorkflowState 时，保留 `assignee_rid` 和 `state_rid`，用 `LEFT JOIN` 查询，不丢 Issue、不造占位对象，也不跨视角补齐。
- 离线导入只需先建立与输入对应的 workspace，再写入对象和已有的原生历史。无需配置凭据、启动采集器或补建公共观测日志；来源视角不明的数据不并入已有视角。
- `raw` 保留 GraphQL 节点或 webhook `data` 的原始 JSON 值，JSONB 不保留字节级表示。`observed_at` 是本地观测时间；`source_created_at`、`source_updated_at` 和评论的 `source_edited_at` 来自节点自身。缺字段与显式 `null` 不等价，合并后的投影不一定能从单次 `raw` 观测重建。
- 明确确认删除时置 `source_deleted = true`，来源未给出删除时间时 `source_deleted_at` 留空。归档（`source_archived_at`）、移入回收站（`trashed`）、权限收窄、分页未见及 GraphQL 部分失败均不等于删除；保留墓碑行和远端 ID，不级联抹除历史。

## 变更追溯

- 原生 Issue 历史按 `IssueHistory.id` 单独镜像。用 `issue_rid` 和节点 `createdAt` 查看记录；同一时间用 `rid` 稳定排序，不推断远端因果顺序。状态变更使用 `fromStateId` / `toStateId`，即使状态节点不可见也保留 ID；状态当前名称不代表变更发生时的名称。历史列为空不能单独证明发生了清空，须结合 `raw` 中实际返回的字段判断。
- Webhook `data` 可作为对象观测输入，但不伪造 `IssueHistory` 节点。本 Schema 不保存完整投递 envelope，不做原生历史与 webhook 的事件配对，也不另建 Comment 修订表；仅凭当前 `raw` 不能追溯已被覆盖的评论旧值。

## 官方参考与覆盖限制

- [GraphQL API](https://linear.app/developers/graphql) · [Pagination](https://linear.app/developers/pagination) · [官方 SDK GraphQL schema](https://github.com/linear/linear/blob/master/packages/sdk/src/schema.graphql)
  - GraphQL 只返回选取的字段；列表及 `Issue.history` 按各自连接分页。归档资源默认从分页结果隐藏，需要时请求支持的 `includeArchived: true`。请求可在 HTTP 200 时带 `errors` 并只返回部分数据。历史覆盖限于凭据可见且实际成功读到的节点。
- [Webhooks](https://linear.app/developers/webhooks)
  - 官方数据变更资源列表包含 Issue、Comment、Project，未列 Team、WorkflowState 或 IssueHistory；不依赖 webhook 补齐后三者。订阅可覆盖组织内所有公开 Team 或指定单个 Team，不等于覆盖所有私有 Team。失败重试有限，推送不是完整的可重放历史。
- 不单独建模 ProjectStatus、Project-Team 关联、Cycle、Label、Attachment 等对象；如 API 响应包含相关字段，在 `raw` 中保留。本版不保证重建任意时点的完整状态，也不规定采集调度或乱序冲突处理的实现。
