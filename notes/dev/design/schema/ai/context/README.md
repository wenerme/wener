---
title: AI Context Schema
tags:
  - Design
---

# AI Context Schema

- 面向个人数字孪生、团队值班或项目协同的独立 **AI Context** 领域模块
- 自身只负责 **上下文定义、来源绑定、主题与事项分拣、人类决策、预期/执行动作（含 Dry-Run 与 Agent 派发回传）与记忆沉淀**；消息采集、事件订阅过滤、模型网关与 Agent 运行时直接复用已有模块，不重复建表。

| subject                                               | for                                                                                                                          |
| ----------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| [`ai_context`](./ai_context.pg.sql)                   | 上下文根实体：归属、运行模式（`Observe`/`DryRun`/`Assist`/`Autonomous`）、[`ModelFunctionConf`](../../../service/model/README.md#modelfunction) 函数配置与策略 |
| [`ai_context_source`](./ai_context_source.pg.sql)     | 上下文与上游来源（`Channel`/`AgentSession`/`Workspace`/`Entity`）的绑定、外发策略、过滤规则、游标及关联 `event_subscription` |
| [`ai_context_topic`](./ai_context_topic.pg.sql)       | 跨会话/跨渠道主题聚合                                                                                                        |
| [`ai_context_item`](./ai_context_item.pg.sql)         | 单线程/单对象维度的分拣事项、工作流状态及 AI/手工双轨草稿                                                                    |
| [`ai_context_decision`](./ai_context_decision.pg.sql) | 不可变追加的人类/策略决策日志，作为后续分拣、起草与 Dry-Run 的权威依据                                                       |
| [`ai_context_action`](./ai_context_action.pg.sql)     | 统一的预期动作（Dry-Run 提案）、人工评审、下游执行关联（`channel_command`/`ai_agent_command`）与 Agent 回传报告              |
| [`ai_context_memory`](./ai_context_memory.pg.sql)     | 从已发回复、人工改写与决策中提炼的风格、事实、规则与经验记忆                                                                 |

## 与现有模块的复用边界

```text
channel / channel_chat / channel_message (事实层)
        │  CloudEvents: channel.message.created.v1
        ▼
event_subscription + event_subscription_delivery (静态 filter + 轻量自然语言 decision 门控 + 幂等投递)
        │  target_type = 'AiContext', target_id = ai_context.id
        ▼
ai_context_source ──▶ ai_context_item ──▶ ai_context_topic / ai_context_decision / ai_context_memory
                             │
                             ▼
                     ai_context_action (DryRun 提案 → 人工评审 → 执行与回传)
                      ├── ReplyChannel  ──▶ channel_command
                      └── DispatchAgent ──▶ ai_agent_command ──▶ ai_agent_session
```

| 能力                              | 复用模块                                                                                      | 说明                                                                                                                                                                                                                                                                                                                                  |
| --------------------------------- | --------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 渠道接入、消息时间线、外发队列    | [`channel`](../../channel/README.md)                                                          | 事实层与发送回执留在 `channel_message` / `channel_command`；多个 `ai_context` 可共享同一 `channel` 而无需重复同步消息                                                                                                                                                                                                                 |
| 事件订阅、初筛分类、重试退避      | [`subscription`](../../subscription/README.md)                                                | `ai_context_source.subscription_id` 关联 `event_subscription`；`event_subscription_delivery` 原生承担幂等去重、轻量自然语言判定（`Pending ⇄ Deciding ──▶ Suppressed \| Ready`）与可靠投递，取代独立的分类/重试窗口表                                                                                                                 |
| 模型调用、Provider 路由与函数配置 | [`ai/model`](../model/README.md) · [`IModelService`](../../../service/model/README.md#model-service) | 业务步骤统一面向 `IModelService`（`decide` 做初筛/订阅门控，`generateMessage` 做分拣/起草/归类/规划/记忆，`embed`/`rerank` 做召回）；`ai_context.functions` 按功能名（`classify`/`triage`/`draft`/`topic`/`plan`/`memory`）保存 `ModelFunctionConf`，由 `IModelProviderRegistry` 解析 `ai_model_provider` 与 `ai_model`，不内置凭据表 |
| 在线 Agent Fleet 与指令派发       | [`ai/agent`](../agent/README.md)                                                              | 复用 `ai_agent_session`（含 `presence` / `runtime` 心跳快照）与 `ai_agent_command`（含 `FollowUp` / `Steer` 与 `idempotency_key`），`ai_context_action` 只保存上下文侧的评审与 `report` 回调                                                                                                                                          |
| 通用标签、关联、备注              | [`entity`](../../entity/README.md)                                                            | 通过 `entity_type = 'AiContextItem'` 等挂载 `entity_label` / `entity_link` / `note`                                                                                                                                                                                                                                                   |

`ModelFunctionConf.systemPromptTemplate` 存的是可渲染的模板正文，不是 `ai_prompt_template` 的引用。Context worker 用当次 Context、Item 等运行时数据渲染 System Prompt，再把结果传给 `IModelService`。

## 典型接入模式

### 1. Channel + Subscription 驱动入站分拣

1. 为目标渠道创建 `event_subscription`：
   - `source_type = 'Channel'`、`source_id = <channel.id>`、`event_type = 'channel.message.created.v1'`
   - `filter` 做低成本静态过滤（如 `{"data.direction":"Inbound"}`）
   - `decision` 可选填写轻量自然语言判定（例如过滤纯机器人通知或与本 Context 无关的群消息）
   - `target_type = 'AiContext'`、`target_id = <ai_context.id>`
2. 在 `ai_context_source` 登记该 `Channel` 与 `subscription_id`，并配置 `ingest_mode`、`outbound_policy`、`filter_policy`（如 Linear 归属范围）与历史回填 `cursor`。
3. 订阅投递进入 `Ready` 后，Context worker 按 `(tid, context_id, source_type, source_ref_id, thread_key)` 幂等推进 `ai_context_item`（`through_sequence` 单调推进），再按 `ai_context.mode` 生成 `ai_context_action`。

### 2. Dry-Run 提案与外发/派发执行统一

- 在 `mode = 'DryRun'` 下，系统仅创建 `ai_context_action(execution_mode='DryRun', status='Proposed', review_status='Pending')`，不触发任何真实外发或 Agent 派发。
- 人类评审通过（`Approved` / `Edited`）或策略放行后，同一条 `ai_context_action` 流转到 `Executing`：
  - `ReplyChannel` 写入 `channel_command`（`idempotency_key = ai_context_action.id`）并回填 `channel_command_id`。
  - `DispatchAgent` 写入 `ai_agent_command`（`idempotency_key = ai_context_action.id`）并回填 `agent_session_id` / `agent_command_id`。
- Agent 完成后通过回调写入 `report` / `reported_at` 并更新 `status`（`Completed` / `Blocked` / `Failed`）；如带回 `suggestedDraft`，仅在未覆盖冻结手工草稿的前提下写入 `ai_context_item.ai_draft`。

### 3. 双轨草稿保护

- `ai_context_item` 将 `ai_draft` 与 `manual_draft` 分列保存并各自记录 `*_through_sequence`。
- 线程来新消息推进 `through_sequence` 或 Agent 回传建议草稿时，只更新 `ai_draft`，绝不静默覆盖用户已编辑保存的 `manual_draft`。
