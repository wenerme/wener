---
title: Idempotency Key
tags:
  - Design
---

# Idempotency Key

`idempotency_key` 标识一次写入意图。发送 Command、提交消息、启动 Task / Workflow 等操作，客户端可能在服务已受理、但响应尚未收到时重试。重试用原键；有意再做一次用新键，即使输入相同。

## 接口与存储

- HTTP 写接口使用 [`Idempotency-Key`](../../../../service/network/spec/http/http-headers.md#idempotency-key)，服务请求映射为 `idempotencyKey`，存储层使用 [`include(idempotency)`](../mixin.md#idempotency)。接口声明是否必填；可选而未传时，不承诺用键去重。`X-Idempotency-Key`、`PayPal-Request-Id` 等供应商用法由 Adapter 处理，不作为自有 API 的默认别名。
- 键放在**第一次持久化受理**的记录上，如 Command、Run 或请求回执；写入回执与本地入队放在同一事务，提交后再调外部服务。Agent 发消息若先落消息、稍后才生成 Run，就不能只在 Run 上去重。
- `request_id` 用于追踪请求，`idempotency_key` 用于识别重试。调度或事件投递可以从稳定的来源记录（如 `delivery.id`）派生键，不用每次投递的请求 ID。

## 去重范围与重放

- **范围由写入接口定义**：用租户、调用主体、操作或目标资源划分去重空间。用数据库唯一约束处理并发。例如 [`workflow_run`](../workflow/workflow_run.pg.sql) 按 `(tid, workflow_id, idempotency_key)` 去重；不同主体各自提供键时，写入层先为键加主体命名空间。单列 `unique` 只用于服务能控制的全表命名空间，如从全局投递 ID 派生的系统键。
- **同键、同输入**：重新鉴权后返回原受理回执或 Run ID，不再入队。异步接口可以返回同一个资源的当前状态，不必保存并重放整份 HTTP 响应。**同键、不同输入**：拒绝复用；用原业务输入快照或规范化指纹比较，不把跟踪 ID 等传输信息当业务输入。
- **重试窗口**：接口说明键保留多久；窗口内保留去重记录，不能因为任务结束或归档就立即清掉。入队去重只保证不重复受理；Worker 重试外部副作用时仍需稳定的下游键或回执。外部结果未知时先对账，不因为超时或键过期就重发。
