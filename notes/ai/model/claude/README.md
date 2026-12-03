---
title: Claude
tags:
  - Model
  - LLM
  - Claude
  - Anthropic
---

# Claude

| date | model | id | context | notes |
| --- | --- | --- | --- | --- |
| 2026-06～2026-11 | [Claude 5] | `claude-fable-5-2`、`claude-opus-5-5`、`claude-sonnet-5-5`、`claude-haiku-5-5` | 1M / 128K | 新增 `Fable` / `Mythos` 线、全系 1M、Adaptive Thinking、Fast Mode、缓存读降价（0.025x～0.05x） |
| 2025-05～2026-05 | [Claude 4] | `claude-opus-4-8`、`claude-opus-4-7`、`claude-opus-4-6`、`claude-sonnet-4-6`、`claude-haiku-4-5-20251001` | 200K → 1M / 32K → 128K | 4.6 起无日期固定快照 ID 与 1M 窗口，4.7 起新 Tokenizer |
| 2025-02 | [Claude 3.7] | `claude-3-7-sonnet-20250219` | 200K / 64K | 首个混合推理（Extended Thinking）模型，`budget_tokens` 控制思考深度 |
| 2024-06～2024-11 | [Claude 3.5] | `claude-3-5-sonnet-20241022`、`claude-3-5-sonnet-20240620`、`claude-3-5-haiku-20241022` | 200K / 8K | 3.5 Sonnet 奠定编码口碑，1022 版首次引入 Computer Use |
| 2024-03 | [Claude 3] | `claude-3-opus-20240229`、`claude-3-sonnet-20240229`、`claude-3-haiku-20240307` | 200K / 4K | 确立 Opus / Sonnet / Haiku 三档分级与多模态视觉输入 |
| 2023-07～2023-11 | [Claude 2] | `claude-2.1`、`claude-2.0` | 100K → 200K | 率先推进至 100K/200K 超长上下文，2.1 引入早期工具调用 |
| 2023-03～2023-08 | [Claude 1] | `claude-1.3`、`claude-instant-1.2` | 100K | 初代模型家族，确立 Constitutional AI 路线 |

- `context` 格式为「上下文窗口 / 最大同步输出」；`price` 格式为「输入 / 输出（USD per 1M tokens）」。

## 产品线（Model Lines）

Models API（`GET /v1/models`）通过 `line` 字段标识模型所属产品线：

| line | notes | models |
| --- | --- | --- |
| **Fable** | 超旗舰深度推理与超长程 Agent 任务 | `claude-fable-5-2`、`claude-fable-5-1`、`claude-fable-5` |
| **Mythos** | 与 Fable 同级能力，面向认证项目定向开放 | `claude-mythos-5-2`、`claude-mythos-5-1`、`claude-mythos-5` |
| **Opus** | 主力复杂 Agent 编码、深度推理与知识工作 | `claude-opus-5-5`、`claude-opus-5`、`claude-opus-4-8` |
| **Sonnet** | 速度与智能均衡，日常工程与主力生产工作负载 | `claude-sonnet-5-5`、`claude-sonnet-5`、`claude-sonnet-4-6` |
| **Haiku** | 高并发、低延迟、极致性价比（分类、抽取、路由） | `claude-haiku-5-5`、`claude-haiku-4-5-20251001` |

## Claude 5

2026 年 6 月起步、9～11 月完成全线 5.5 / 5.2 迭代。全系原生支持 **1M 上下文**、**128K 同步输出**（Message Batches API 配合 `output-300k-2026-03-24` 支持 300K 输出）与 **Adaptive Thinking**（通过 `effort` 调控思考深度，不再接受手动 `budget_tokens`）。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2026-11-09 | `claude-fable-5-2` | 1M / 128K | `$8 / $40` | Cache hit `0.025x`；Adaptive Thinking 始终开启（默认 `high`）；支持 Fast Mode（`$16 / $80`）；强制前缀校验 |
| 2026-11-09 | `claude-mythos-5-2` | 1M / 128K | `$8 / $40` | 定向认证组织开放，能力与定价同 Fable 5.2 |
| 2026-10-07 | `claude-haiku-5-5` | 1M / 128K | `$0.10 / $0.50`（>100K: `$0.50 / $2.50`） | Cache hit `0.1x`；默认 `medium`；支持 Adaptive Thinking；100K 以上阶梯计价 |
| 2026-09-28 | `claude-sonnet-5-5` | 1M / 128K | `$2 / $10` | Cache hit `0.05x`；默认 `high`；用 `between_tools` 关闭前置思考 |
| 2026-09-22 | `claude-opus-5-5` | 1M / 128K | `$4 / $20` | Cache hit `0.05x`；Adaptive Thinking 始终开启（默认 `medium`）；支持 Fast Mode；不支持 `tool_choice: any/tool` |
| 2026-09-01 | `claude-fable-5-1` | 1M / 128K | `$10 / $50` | Fable 5 迭代版，Cache hit 首次降至 `0.025x` |
| 2026-09-01 | `claude-mythos-5-1` | 1M / 128K | `$10 / $50` | 定向认证组织开放，能力与定价同 Fable 5.1 |
| 2026-07-24 | `claude-opus-5` | 1M / 128K | `$5 / $25` | 5 代初代 Opus，Cache hit `0.1x` |
| 2026-06-30 | `claude-sonnet-5` | 1M / 128K | `$2 / $10` | 5 代初代 Sonnet，正式下调定价至 `$2 / $10` |
| 2026-06-09 | `claude-fable-5` | 1M / 128K | `$10 / $50` | 首发 Fable 超旗舰线 |
| 2026-06-09 | `claude-mythos-5` | 1M / 128K | `$10 / $50` | 首发 Mythos 认证组织定向线 |

- **API 行为变化（相比 4.5 及更早版本）**：
  - **Thinking 控制**：移除手动 `thinking: {type: "enabled", budget_tokens}`；Fable 5.2 / Opus 5.5 不允许关闭思考，Sonnet 5.5 用 `between_tools` 替代 `disabled`。
  - **前缀与账号绑定**：5.2 / 5.5 的 thinking blocks 与账号及会话前缀绑定；若改写历史消息、`system` 或 `tools` 后回传 thinking block 会触发 `400`。
  - **参数收紧**：采样参数（`temperature` / `top_p` / `top_k`）、assistant message prefill 与旧版 `computer_20251124` 工具在多款 5.x 模型上受限或弃用，Computer Use 迁至 `computer_toolset_20260801`。
  - **Prompt Caching 写倍率**：5 分钟缓存写 `1.25x`、1 小时缓存写 `2x`；Batch API 统一 50% 折扣；US-only `inference_geo: "us"` 乘 `1.1x`。

## Claude 4

2025 年 5 月发布 4.0，经 4.1 → 4.5 → 4.6 → 4.7 → 4.8 持续演进，完成了从 200K 上下文、手动 Extended Thinking 到 1M 上下文、Adaptive Thinking 与新 Tokenizer 的过渡。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2026-05-28 | `claude-opus-4-8` | 1M / 128K | `$5 / $25` | 4 代收官 Opus，默认 1M 上下文 |
| 2026-04-16 | `claude-opus-4-7` | 1M / 128K | `$5 / $25` | 引入新版 Tokenizer（同文本约多 30% token，1M 约合 555K 词 / 2.5M Unicode 字符） |
| 2026-02-17 | `claude-sonnet-4-6` | 1M / 128K | `$3 / $15` | 1M 上下文与无日期快照 ID，沿用旧版 Tokenizer |
| 2026-02-05 | `claude-opus-4-6` | 1M / 128K | `$5 / $25` | 首次采用无日期固定快照 ID、1M 上下文与 Adaptive Thinking |
| 2025-11-24 | `claude-opus-4-5-20251101` | 200K / 64K | `$5 / $25` | Opus 定价从 `$15 / $75` 降至 `$5 / $25` |
| 2025-10-15 | `claude-haiku-4-5-20251001` | 200K / 64K | `$1 / $5` | 4 代高速轻量档 |
| 2025-09-29 | `claude-sonnet-4-5-20250929` | 200K / 64K | `$3 / $15` | Agent 与编码能力大幅跃升 |
| 2025-08-05 | `claude-opus-4-1-20250805` | 200K / 32K | `$15 / $75` | Opus 4 增量升级版 |
| 2025-05-22 | `claude-opus-4-20250514` | 200K / 32K | `$15 / $75` | 4 代首发旗舰，支持混合 Extended Thinking 与工具交替思考 |
| 2025-05-22 | `claude-sonnet-4-20250514` | 200K / 64K | `$3 / $15` | 4 代首发均衡档 |

## Claude 3.7

2025 年 2 月发布，Anthropic 首个混合推理模型，支持按 `budget_tokens` 开启分步 Extended Thinking（beta 支持 128K 输出）。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2025-02-24 | `claude-3-7-sonnet-20250219` | 200K / 64K | `$3 / $15` | 首个混合推理（Extended Thinking）模型 |

## Claude 3.5

2024 年 6～11 月发布，确立了 Claude 在软件工程与 Agent 工具使用上的核心优势。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2024-11-04 | `claude-3-5-haiku-20241022` | 200K / 8K | `$0.80 / $4` | 3.5 轻量高速模型（纯文本） |
| 2024-10-22 | `claude-3-5-sonnet-20241022` | 200K / 8K | `$3 / $15` | 编码能力大幅提升，首次引入 Computer Use |
| 2024-06-20 | `claude-3-5-sonnet-20240620` | 200K / 8K | `$3 / $15` | 3.5 代首发，以 Sonnet 成本全面超越 Claude 3 Opus |

## Claude 3

2024 年 3 月发布，首次形成 **Opus / Sonnet / Haiku** 三档命名体系，全系支持图像视觉输入与 200K 上下文。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2024-03-04 | `claude-3-opus-20240229` | 200K / 4K | `$15 / $75` | 3 代旗舰 |
| 2024-03-04 | `claude-3-sonnet-20240229` | 200K / 4K | `$3 / $15` | 3 代均衡档 |
| 2024-03-07 | `claude-3-haiku-20240307` | 200K / 4K | `$0.25 / $1.25` | 3 代高速轻量档 |

## Claude 2

2023 年 7～11 月发布，主打 100K～200K 超长上下文与更低幻觉率。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2023-11-21 | `claude-2.1` | 200K / 4K | `$8 / $24` | 上下文扩展至 200K，引入早期工具调用 |
| 2023-07-11 | `claude-2.0` | 100K / 4K | `$8 / $24` | 2 代首发 |

## Claude 1

2023 年 3～8 月发布的初代纯文本模型家族，确立 Constitutional AI 对齐路线。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2023-08 | `claude-instant-1.2` | 100K / 4K | - | 初代低延迟轻量档（承接 `1.0` / `1.1`） |
| 2023-03 | `claude-1.3` | 100K / 4K | - | 初代旗舰（承接 `1.0` / `1.1` / `1.2`） |

## 跨云平台与 ID 约定

- **固定快照 ID**：4.6 起（如 `claude-opus-4-6`、`claude-opus-5-5`、`claude-fable-5-2`）无日期后缀的 ID 本身即为固定快照，不会静默漂移；4.5 及更早版本通过 `claude-*-YYYYMMDD` 固定快照，无日期形式为别名。
- **多云 ID 对照**（以 Claude 5.x 为例）：
  - Claude API / Claude Platform on AWS / Microsoft Foundry / Google Cloud：直接使用 `claude-fable-5-2`、`claude-opus-5-5`、`claude-sonnet-5-5`、`claude-haiku-5-5`。
  - Amazon Bedrock：`global.anthropic.claude-fable-5-2`、`anthropic.claude-opus-5-5`、`anthropic.claude-sonnet-5-5`、`anthropic.claude-haiku-5-5`。

# 参考

- [Claude Models Overview](https://platform.claude.com/docs/en/about-claude/models/overview)
- [Claude Pricing](https://platform.claude.com/docs/en/about-claude/pricing)
- [Claude Release Notes](https://platform.claude.com/docs/en/release-notes/overview)
