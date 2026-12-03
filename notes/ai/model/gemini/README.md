---
title: Gemini
tags:
  - Model
  - LLM
  - Gemini
  - Google
---

# Gemini

Google DeepMind 原生多模态大模型家族版本演进与模型目录速查。

| date | model | id | context | notes |
| --- | --- | --- | --- | --- |
| 2026-10～2026-11 | [Gemini 4] | `gemini-4-carbon`、`gemini-4-neon`、`gemini-4-hydrogen`、`gemini-4-argon` | 1M / 64K（Long Decode 1M） | 化学元素分级命名、1M 统一窗口与 Long Decode、`xhigh` 思考档位、仅隐式缓存 |
| 2025-11～2026-09 | [Gemini 3] | `gemini-3.8-flash`、`gemini-3.6-flash`、`gemini-3.5-flash-lite`、`gemini-3.1-pro-preview`、`gemini-3.8-live`、`gemini-3.8-flash-tts` | 1M / 64K | `thinking_level` 取代 `thinking_budget`、`thought_signature`、全模态专用家族（Nano Banana 2.1 / Omni Flash / Genie 4 / Embedding 2 / Decision 1） |
| 2025-03～2025-12 | [Gemini 2.5] | `gemini-2.5-pro`、`gemini-2.5-flash`、`gemini-2.5-flash-lite`、`gemini-2.5-flash-image` | 1M / 64K | 默认 Thinking 模型体系、原生图像生成（Nano Banana）、原生音频 Live 与 TTS |
| 2024-12～2025-02 | [Gemini 2.0] | `gemini-2.0-flash`、`gemini-2.0-flash-lite` | 1M / 8K | 原生工具调用、Multimodal Live API、低延迟 Flash-Lite 档位 |
| 2024-02～2024-09 | [Gemini 1.5] | `gemini-1.5-pro`、`gemini-1.5-flash`、`gemini-1.5-flash-8b` | 1M～2M / 8K | MoE 架构、百万级原生多模态长上下文（音频/视频/PDF）与 Context Caching |
| 2023-12 | [Gemini 1.0] | `gemini-1.0-ultra`、`gemini-1.0-pro`、`gemini-1.0-nano` | 32K | 初代原生多模态架构，划分云端 Ultra/Pro 与端侧 Nano |

- `context` 格式为「上下文窗口 / 最大同步输出」；`price` 格式为「输入 / 输出（USD per 1M tokens）」。

## Gemini 4

2026 年 10～11 月发布，改用化学元素命名区分推理深度、速度与成本档位。全系支持 **Text / Image / Video / Audio / PDF** 多模态输入（及 Office / OpenDocument 文档直接解析与切片），不支持直接生成图像或音频，面向复杂编码、长程 Agent、科学推理与知识工作。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2026-11-18 | `gemini-4-neon` | 1M / 64K（LD 1M） | `$3.00 / $15.00` | Gemini 4 Neon，前沿智能与端到端完成速度平衡档 |
| 2026-11-12 | `gemini-4-hydrogen` | 1M / 64K（LD 1M） | `$1.50 / $7.50` | Gemini 4 Hydrogen，普惠高性价比，日常编码与 Agent（Antigravity 默认） |
| 2026-11-10 | `gemini-4-carbon` | 1M / 64K（LD 1M） | `$4.00 / $20.00` | Gemini 4 Carbon，最强旗舰推理，长程 Agent 编码、科研与安全防御 |
| 2026-10-13 | `gemini-4-argon` | 1M / 64K（LD 1M） | `$4.00 / $20.00` | Gemini 4 Argon，高效前沿推理，单轮响应更快、token 消耗低于 Carbon |

- **统一上下文与 Long Decode**：输入与输出共享 **1,048,576 tokens** 统一窗口；默认同步最大输出 65,536 tokens，开启 Long Decode（LD）后输出最高可达 1M tokens。
- **思考与工具能力**：支持四档 `thinking_level`（`low`、`medium`、默认 `high`、`xhigh`）；支持 Code Execution、Computer Use、Tool Retrieval（按需延迟加载大工具库与远程 MCP schema）、Agentic Video Understanding。
- **缓存变更**：仅支持隐式 Context Caching，**不再支持显式缓存（Explicit Caching）**；所有 thinking tokens 均计入输出计费。

## Gemini 3

2025 年 11 月起步、贯穿 2026 年全面扩展的代际，覆盖通用文本/多模态推理（3.0 → 3.1 → 3.5 → 3.6 → 3.7 → 3.8）以及完整的专用多模态模型矩阵。

### 通用与语音核心模型

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2026-09-22 | `gemini-3.8-flash-tts` | - | - | 旗舰创意 TTS，130 语种、Voice Design / Replication / Remixing |
| 2026-09-22 | `gemini-3.8-flash-lite-tts` | - | - | 高吞吐低成本 TTS，101 语种、实时语音 Agent 级联 |
| 2026-09-15 | `gemini-3.8-live` | - | - | Live API 默认实时双向语音/视频模型 |
| 2026-09-15 | `gemini-3.8-live-extended-thinking` | - | - | Live API 后台深度思考与异步工具调用 |
| 2026-09-02 | `gemini-3.8-flash` | 1M / 64K | `$1.50 / $7.50` | 主力 Flash（`thinking_level` 不支持 `minimal`），面向编码、自主 Agent 与企业工作流 |
| 2026-08 | `gemini-3.5-transcribe` | - | - | 低延迟语音转写（说话人分离、词级时间戳、语音编辑） |
| 2026-08 | `gemini-3.5-transcribe-live` | - | - | 实时流式语音转写 |
| 2026-07-21 | `gemini-3.6-flash` | 1M / 64K | - | 均衡速度与通用多模态能力 |
| 2026-07-21 | `gemini-3.5-flash-lite` | 1M / 64K | - | 高吞吐、低成本极速执行 |
| 2026-06 | `gemini-3.5-live-translate-preview` | - | - | 70+ 语种低延迟实时语音同传 |
| 2026-05-07 | `gemini-3.1-flash-lite` | 1M / 64K | - | 早期 3.x 轻量高速档 |
| 2026-02-19 | `gemini-3.1-pro-preview` | 1M / 64K | - | 3.x Pro 深度推理档 |
| 2025-12-17 | `gemini-3-flash-preview` | 1M / 64K | - | 3.0 世代首发 Flash |

### 同期多模态与专用任务模型

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2026-11-19 | `genie-4` | - | `$1.50 / $9.00 text・$17.50 video` | Genie 4，实时 24 fps 16:9 交互世界 + 48 kHz 立体声（WebRTC / WebSockets） |
| 2026-11-11 | `gemini-decision-1` | - | - | Gemini Decision 1，Decisions API 零输出 token 校准二元/多选/评分决策 |
| 2026-11-05 | `gemini-omni-1.2-flash` | - | `$12.00 / 1M video out` | Gemini Omni Flash，原生带音频生成与对话式编辑最长 15s（多轮扩展 30s） |
| 2026-10-06 | `gemini-nano-banana-2.1` | - | - | Nano Banana 2.1，原生图像生成与多轮编辑，1K/2K/4K 与宽幅比例 |
| 2026-09-17 | `antigravity-preview-09-2026` | - | - | Antigravity Agent，隔离 Linux 沙箱通用托管 Agent |
| 2026-09-03 | `lyria-3.5` | - | - | Lyria 3.5，完整歌曲 44.1 kHz 立体声生成 |
| 2026-07-30 | `gemini-robotics-er-2-preview` | - | - | Gemini Robotics ER 2，物理空间理解、多步工具编排与多机器人协作 |
| 2026-06-30 | `gemini-3.1-flash-lite-image` | - | - | Nano Banana 2 Lite，极低延迟高并发图像生成 |
| 2026-05-28 | `gemini-3.1-flash-image` | - | - | Nano Banana 2，高速生产级图像生成与编辑 |
| 2026-05-28 | `gemini-3-pro-image` | - | - | Nano Banana Pro，4K 专业设计与复杂排版文字渲染 |
| 2026-04-22 | `gemini-embedding-2` | - | - | 首个统一多模态 Embedding（文本/图像/视频/音频/PDF 同空间） |
| 2026-04-21 | `deep-research-preview-04-2026` | - | - | Deep Research 托管多步深度研究 Agent |
| 2026-04-21 | `deep-research-max-preview-04-2026` | - | - | Deep Research Max，大规模跨源综合深度研究 |
| 2026-03-25 | `lyria-3-clip-preview` | - | - | 30s 音乐片段与循环生成 |
| 2025-05-20 | `lyria-realtime-exp` | - | - | 实时流式音乐创作 |

- **API 迁移变化（2.5 → 3.x）**：`thinking_level` 取代 `thinking_budget`；函数调用引入严格的 `thought_signature` 校验；移除部分旧采样参数与预填模型轮次（prefilled model turns）。

## Gemini 2.5

2025 年主力代际，将原生推理（Thinking）下沉为全系标准能力，并首次引入原生图像编辑模型（Nano Banana）、原生音频 Live 与可控 TTS。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2025-12-12 | `gemini-2.5-flash-native-audio-preview-12-2025` | - | - | Gemini 2.5 Flash Live，亚秒级原生音频流式对话 |
| 2025-10-07 | `gemini-2.5-computer-use-preview-10-2025` | - | - | 屏幕视觉理解与浏览器 UI 操作专用模型 |
| 2025-10-02 | `gemini-2.5-flash-image` | - | - | Nano Banana，初代原生图像生成与编辑 |
| 2025-07-22 | `gemini-2.5-flash-lite` | 1M / 64K | `$0.10 / $0.40` | 2.5 系列最快、成本最低的多模态档 |
| 2025-06-17 | `gemini-2.5-pro` | 1M / 64K | `$1.25 / $10.00` | 2.5 旗舰深度推理与编程模型 |
| 2025-06-17 | `gemini-2.5-flash` | 1M / 64K | `$0.30 / $2.50` | 性价比推理与低延迟高并发任务 |
| 2025-05-20 | `gemini-2.5-flash-preview-tts` | - | - | 低延迟高性价比语音合成 |
| 2025-05-20 | `gemini-2.5-pro-preview-tts` | - | - | 高保真可控语音合成（播客、有声书） |

## Gemini 2.0

2024 年 12 月～2025 年 2 月发布，定位为「Agent 时代」模型，主打低延迟、原生工具调用（Search Grounding / Code Execution）与 **Multimodal Live API**（双向实时音视频流），并首次引入更轻量的 `Flash-Lite` 档位。

| date | id | context | price | notes |
| --- | --- | --- | --- | --- |
| 2025-04-09 | `gemini-2.0-flash-live-001` | 1M / 8K | - | Multimodal Live API 实时双向音视频流 |
| 2025-02-25 | `gemini-2.0-flash-lite` | 1M / 8K | - | 首次引入轻量低成本 Flash-Lite 档 |
| 2025-02-05 | `gemini-2.0-flash` | 1M / 8K | - | 2.0 主力多模态与原生工具调用 |

## Gemini 1.5

2024 年 2 月发布，转向 **Mixture-of-Experts（MoE）** 架构，率先将工业界可用的原生多模态上下文窗口推进到 **1M～2M tokens**，可直接输入整段小时级视频、长音频、整本 PDF 与大型代码仓库，并引入 Context Caching 降低重复长上下文成本。

- 代表模型：`gemini-1.5-pro`（最高 2M 上下文）、`gemini-1.5-flash`（高性价比 1M 蒸馏版本）、`gemini-1.5-flash-8b`（超轻量高并发版本）。

## Gemini 1.0

2023 年 12 月发布，Google 首个从底层按原生多模态预训练的模型家族，正式取代 PaLM 2。

- 分级：旗舰 **Ultra**、通用 **Pro**（32K 上下文，含 `gemini-1.0-pro-vision`）、端侧 **Nano**（面向 Pixel / Android AICore 与 Chrome 内置 AI）。

# 参考

- [Gemini API Models](https://ai.google.dev/gemini-api/docs/models)
- [Gemini API Release Notes](https://ai.google.dev/gemini-api/docs/changelog)
