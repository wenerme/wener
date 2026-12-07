---
title: Workflow Schema
tags:
  - Design
---

# Workflow Schema

| subject                                           | for                                                        |
| ------------------------------------------------- | ---------------------------------------------------------- |
| [`workflow`](./workflow.pg.sql)                   | 工作流身份、归属和启停；owner 下用 `key` 定位              |
| [`workflow_revision`](./workflow_revision.pg.sql) | 一份冻结的源码、可执行产物、入口、运行时版本和能力授权上限 |
| [`workflow_run`](./workflow_run.pg.sql)           | 一次调用固定的版本、执行身份、输入输出、引擎句柄与状态     |
| [`workflow_effect`](./workflow_effect.pg.sql)     | 跨出工作流的能力调用意图、尝试与回执；重放时复用已记录结果 |

- 参考
  - @vercel/workflow
  - temporal
  - candence
