---
title: AI Model Schema
tags:
  - Design
---

# AI Model Schema

- 类似 OpenRouter / LiteLLM 的模型网关：登记 Provider、模型和价格，适配客户端与上游协议，并记录模型请求的用量与成本。[Model Service](../../../service/model/README.md#model-service)
- 用量记录区分客户端与上游的协议、请求/响应模型及计费上下文。原始上游用量和归一化 token 计数分别保留。

| subject | for |
| --- | --- |
| [`ai_model_provider`](./ai_model_provider.pg.sql) | 上游 Provider 配置、端点和凭据；凭据不随目录下发 |
| [`ai_model`](./ai_model.pg.sql) | 模型目录、上游模型映射、协议、能力、输入输出与限制 |
| [`ai_model_price`](./ai_model_price.pg.sql) | 模型单价、生效时间与价格版本 |
| [`ai_model_task`](./ai_model_task.pg.sql) | 异步请求、上游任务句柄、执行状态与可重复读取的响应 |
| [`ai_model_usage`](./ai_model_usage.pg.sql) | 网关调用的双侧上下文、用量、耗时、结果与成本 |

`user_id` 是有效用户，`actor_type` / `actor_id` 标识实际调用方，`actor_session_id` / `actor_session_source` 是可选的调用方会话上下文。用量表不依赖 Agent；Run 或 Session 的业务用量由调用方汇总，必要时在调用方记录网关 `request_id` 以便对账。

- 对外解释以实际返回的 `usage` / `usage_details` 为准，未返回则留空。供应商侧计价使用 `upstream_usage` / `upstream_usage_details`，记录命中的 `upstream_price_id` 与 `upstream_cost_amount` / `upstream_cost_currency`，不把供应商成本当作客户应付金额。
- `finish_reason`、`completion_status`、`completion_details` 记录客户端侧的结束信息，上游用对应的 `upstream_*` 字段。客户端断开后上游仍可能正常完成；未对客户端返回结果的内部任务，客户端结束字段可以留空。
- 同一外部请求共享 `request_id`；有追踪上下文时，用 `trace_id` 关联跨服务链路。`task_id` 由写入方在执行前生成，标识模型调用、服务端工具调用或 fallback 等执行任务。`parent_task_id` 指直接触发它的任务，`origin_task_id` 指整条链的根任务；根任务自身可留空。这些引用不要求对应任务一定产生用量行。

## 模型能力与路由

- `capabilities` 保存工具调用、结构化输出、后台运行、支持的请求参数等能力，路由先据此筛选候选。未声明表示未知，不应当作支持。不同 API 的能力可能不同，按实际协议判断。输入输出模态、协议和 token 上限仍使用已有列。[LiteLLM 参数支持](https://docs.litellm.ai/docs/completion/input)
- 同一模型有多个部署时，在满足请求能力的候选中再做负载均衡。`rpm` / `tpm`、权重属于部署配置；当前并发和延迟属于运行数据，不写入 `capabilities`。[LiteLLM Load Balancing](https://docs.litellm.ai/docs/proxy/load_balancing)

## 异步任务

- 例如 [OpenAI Responses Background mode](https://platform.openai.com/docs/guides/background)：网关保存请求体与可查询的本地任务 `id`。上游接受请求后，记下 `upstream_provider_id` / `upstream_task_id`；轮询或 webhook 回填时仍使用受理请求的上游账户。
- `response` 保存最新的客户端响应，完成时写入结果并停止轮询。客户端重复查询同一任务时读取已保存的响应，不再次提交生成。轮询与 webhook 并发写回时用 `revision` 防止旧快照覆盖终态。
- 服务按 `tid`（如有）与 owner 校验查询权限，按存储策略写入 `expires_at`，到期停止提供并清理请求与响应；不存认证头或上游密钥。
- 记录该任务的用量时，由写入方将任务 `id` 写入 `ai_model_usage.task_id`。同步调用或内部子任务不一定有 `ai_model_task` 行，因此用量表不加外键，清理缓存也不删除计量记录。
