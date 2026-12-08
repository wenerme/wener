---
title: Agent Context Design
tags:
  - Design
  - Agent
  - Context
---

# Agent Context

**Agent Context** 定义一个长期运行的主体或角色所**知**（知识与事实）、所**理**（理解、判断与决策）、所**能**（工具、渠道与动作边界）构成的持久上下文个体。

它与单次模型调用里的 **Runtime / Prompt Context**（如 [Pi](../pi.md) 中一次请求可见的 `systemPrompt + messages + tools`）处在不同的抽象层：

| 维度     | Runtime / Prompt Context              | Domain / Agent Context（本文）                                  |
| -------- | ------------------------------------- | --------------------------------------------------------------- |
| 生命周期 | 单次模型请求或单段会话（分钟～小时）  | 长期持续运行（周～年），跨会话、跨渠道                          |
| 承载内容 | 当前窗口内的提示词、消息、工具定义    | 角色边界、订阅来源、事项/主题、决策记录、动作策略与经验沉淀     |
| 存在形态 | 内存结构 / Session 转录               | 文件系统工作区（FS）+ 旁路索引与运行面（DB / Service）          |
| 关注问题 | 如何在上下文窗口内高质量完成当前 turn | 如何让 Agent 像一个持续在岗的角色一样感知、分拣、行动并持续积累 |

## 设计前提

1. **角色先于 Prompt**：一个持续运营的自媒体身份、一份岗位职能、一个跨渠道信息助理、一个市场反馈与交易体，本质上都是在明确边界内长期运转的上下文，不能靠一句静态 System Prompt 解决，需要显式建模它的输入来源、关注点、行动权限与沉淀回路。
2. **FS 优先，系统可渐进叠加**：一个基于目录和半结构化 Markdown 的工作区，在没有任何后端服务时就已经可以让 Agent 跑起来。数据库、事件总线与 Web 控制台建立在工作区之上，承担跨端索引、事实流采集、权限护栏与多 Agent 协调，而不是取代工作区。
3. **过程留本地，沉淀进索引**：Agent 工作时会产出大量中间状态（会话记录、排查日志、临时脚本、草稿），它们属于工作区过程层，不进入系统数据库；只有经筛选沉淀下来的结构化对象才需要同步为系统索引。
4. **自治渐进，事实不可篡改**：外部事实流只追加不回写，人类决策高于模型推测，人工编辑与 AI 草稿严格分轨，高风险动作默认先经 `DryRun` 提案与人工评审。

## 核心概念

| 概念                 | 职责                                                                                                                 | 形态特征                                 |
| -------------------- | -------------------------------------------------------------------------------------------------------------------- | ---------------------------------------- |
| **Context**          | 上下文根实体：归属主体、角色定义、自治模式（`Observe` / `DryRun` / `Assist` / `Autonomous`）、模型函数配置与安全策略 | 长期稳定，一个主体可拥有多个独立 Context |
| **Source**           | 上游输入来源绑定（`Channel` / `Event` / `Feed` / `Issue` / `AgentSession` / `Workspace`）与订阅过滤、外发策略、游标  | 声明“看什么”与“能往哪发”                 |
| **Item / Case**      | 单线程、单事件或时间有界的具体跟踪事项，记录当前状态、优先级、等待对象及 AI / 人工双轨草稿                           | 有明确起点与收敛终点                     |
| **Topic**            | 跨会话、跨渠道、长周期的水平主题聚合，串联相关 `Case`、`Decision` 与资料                                             | 持续演进，无固定结束时间                 |
| **Decision**         | 人类或明确策略作出的拍板记录（不可变追加），作为后续分拣、起草与规划的权威依据                                       | Append-only，优先级高于模型推断          |
| **Action**           | 统一的预期动作与执行记录：涵盖 `DryRun` 提案、人工评审、外发/派发执行及结果回传                                      | 副作用的唯一审计出口                     |
| **Pattern / Memory** | 从历史决策、已发回复、人工改写与复盘中提炼的风格、规则、事实与可复用经验                                             | 高信噪比，反哺下一轮门控与起草           |

## 核心运行回路

一个 Context 对外部世界的响应构成闭环，每一步对应清晰的能力边界：

```text
原始信号（Channel / 事件 / 告警 / 工单 / Feed）
        │
        ▼
[1. 感知与门控 Gate]     静态规则过滤 + 轻量决策模型筛选（从海量噪声中挑出关注项）
        │
        ▼
[2. 分拣与路由 Triage]   归并到 Case / Topic，判定是否需 HitL 或路由给专项子 Agent
        │
        ▼
[3. 规划与提案 Plan]     结合 Decision 与 Pattern 产出建议草稿或 DryRun Action
        │
        ▼
[4. 评审与执行 Act]      按自治级别经人工审批或策略放行，执行外发 / 派发并记录回传
        │
        ▼
[5. 复盘与沉淀 Distill]  将过程日志与人工改写压缩为 Case 结论、Topic 演进与 Pattern
        │
        └────────────────── 反哺 Gate / Triage / Plan ──────────────────┘
```

- **Gate（门控）**：避免把全部原始消息直接塞进大模型推理。先用低成本静态 filter，再用轻量决策模型（`decide`）对照 Context 的关注点做二元或标签判断。
- **Triage & Route（分拣与路由）**：围绕线程或事件聚合成可处理的 `Item/Case`，并判断当前卡在谁（等我 / 等对方 / 无需跟进），必要时转交长期跟踪该 `Topic/Case` 的子 Agent。
- **Plan & Act（规划与执行）**：把“想做什么”和“实际做了什么”收敛到同一个 `Action` 生命周期，评审记录、幂等键、下游执行回执与子 Agent 报告全部挂在一起。
- **Distill（沉淀）**：只有形成回流，Context 才会随运行时间越来越贴合主体风格与判断标准，而不是每天从零开始。

## 知识分层与沉淀漏斗

真实运行中，约 99% 的数据是高频、一次性的过程产物，只有极少部分会逐层沉淀为高价值长期上下文：

```text
Signals / Logs (99% 过程态：消息流、工具输出、Agent 执行日志)
       │  聚类 / 立项
       ▼
  Case / Item  (事件与时间有界：问题排查、审批线程、具体任务)
       │  跨时间 / 跨渠道抽象
       ▼
     Topic     (长周期议题：产品方向、客户关系、基础设施演进)
       │  复盘 / 提炼
       ▼
Decision & Pattern (权威裁决、沟通风格、操作规范、可复用模式)
```

- **Logs**：每次判断、检索、工具调用、动作执行都可以落日志，便于回溯与排障，但默认不直接进入上层检索。
- **Case / Item**：承载推进过程与最终结论；完结后保留摘要与关键决策，过程细节自然冷存。
- **Topic**：连接多个横跨不同时间与渠道的 `Case`，保持长期记忆不断裂。
- **Decision / Pattern**：密度最高的一层，直接参与后续的门控、分拣、起草与 `DryRun` 校验。

## FS 工作区与 DB 索引的分层架构

为避免“文件系统一套状态、数据库一套状态”带来的双主同步复杂度，系统按**数据职责**而不是按**镜像副本**划分三层平面：

| 平面                      | 事实归属                | 包含内容                                                                                  | 同步方式                                                     |
| ------------------------- | ----------------------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------------ |
| **1. 工作区过程层**       | **仅 FS**（永不入 DB）  | `.agents/sessions/`、`.agents/logs/`、临时脚本、调研草稿、检索中间结果                    | 不同步（类似 `.gitignore`）                                  |
| **2. 沉淀产物 ↔ 索引层** | **FS 产出 ↔ DB Index** | 白名单内的结构化文档：`context`、`case/`、`topic/`、`decision/`、`pattern/`               | 显式 `pull \| push \| diff`（叠加定时或 `connect` 事件触发） |
| **3. 运行面事实流**       | **仅 DB**（按需读取）   | `channel_message`、`event_subscription_delivery`、`ai_agent_session`、`ai_context_action` | CLI 按需查询，或 `pull` 物化关联摘要片段                     |

### 工作区目录约定

```text
<workspace>/
  .agents/                  # 纯本地过程层，不进入 DB 索引
    adr/
    sessions/
    logs/YYYY-MM-DD/
    context/                # 本地配置与 sync-state.json
  docs/
  topic/<KEY>/
    .agents/
    README.md
  case/YYYY-MM-DD-<KEY>/
    .agents/
    README.md
  decision/<KEY>/
  pattern/<KEY>/
```

### 半结构化 Markdown 契约与 `pull | push | diff`

受管文档以半结构化 Markdown 表达，兼顾人类阅读、Agent 读写与机器索引：

```md
---
id: aicxi_...
type: case
key: vendor-routing-policy
status: open
revision: 12
start_time: 2026-12-06T09:00:00Z
meta: {}
---

# TITLE

正文描述、分析与结论（人与 Agent 自由编辑区）

## Activities

<!-- region system:activities -->

由 CLI pull 生成的系统动态摘要、关联线程状态与远端链接

<!-- endregion system:activities -->

## Comments

<!-- region Comment/cmt_1234 -->

远端同步下来的批注或评审意见

<!-- endregion Comment/cmt_1234 -->
```

让同步保持简单可靠的三条约束：

1. **白名单 + Frontmatter 锚点**：只同步约定目录中具备 `id`/`key`/`type` 锚点的受管文件；本地在 `.agents/context/sync-state.json` 记录上次同步的 `baseHash` 与 `remoteRevision`，支持明确的 3-way `diff` 与冲突提示。
2. **Region 边界隔离**：`<!-- region system:* -->` / `<!-- region Comment/* -->` 内由系统 `pull` 覆写，region 外归人与 Agent 自由维护，从源头减少并发编辑冲突。
3. **同一套原语，三种触发节奏**：
   - **手动 CLI**：`pull` / `push` / `diff`，适合调研收尾、交接与人工核对。
   - **周期同步**：定时把工作区白名单变更增量 `push` 到 DB，保证 Web 看板与跨端检索新鲜度。
   - **事件驱动（`connect`）**：连接事件总线后，远端出现人工审批或新命中事件时增量 `pull`，本地白名单文件修改防抖后增量 `push`。

## 渐进自治与安全边界

### 四级自治模式

| 模式         | 感知与分拣 | 产出                               | 外部副作用（外发 / 变更）           | 适用阶段                     |
| ------------ | ---------- | ---------------------------------- | ----------------------------------- | ---------------------------- |
| `Observe`    | 开启       | 仅事项摘要、归类与状态跟踪         | 禁止                                | 新接入渠道观察信噪比         |
| `DryRun`     | 开启       | 生成拟回复草稿与预期 `Action` 提案 | 禁止，全部待人工评审                | 校准判断标准与人设风格       |
| `Assist`     | 开启       | 草稿、提案与低风险内部准备动作     | 低风险按策略放行，外发/高风险需审批 | 日常人机协同主力模式         |
| `Autonomous` | 开启       | 全链路自主处理并写入完整审计       | 在明确策略与配额边界内自动执行      | 高置信度、规则清晰的专项场景 |

### 三条核心护栏

- **Dry-Run 先行**：在系统证明能稳定做出与主体一致的判断之前，用预期动作提案跑通闭环；人的批准、驳回与改写本身就是高质量纠偏信号。
- **双轨草稿保护**：`ai_draft` 与 `manual_draft` 严格分离并各自记录所基于的事实序列号（`through_sequence`）。新消息到来或子 Agent 回传建议时只更新 `ai_draft`，绝不静默覆盖人的手工草稿。
- **决策权威不可变**：人工确认的 `Decision` 以追加方式保存；只要存在有效裁决，后续分拣、起草与规划必须服从，避免模型在多轮交互中反复摇摆。

## 多 Context 树与组织协同（CEO → Leader → Team）

单个 Context 不必承载所有职责。以虚构的工程团队为例，可以用多个平行或分层的 Context 分别跟踪产品、稳定性与交付，再通过目录协同：

```text
Principal Context（`portfolio`：跨领域决策与对外协调）
├── Domain Leader Context（`product-planning`：产品规划与议题跟踪）
├── Domain Leader Context（`reliability`：告警、事件与复盘）
│   ├── Role Session（`alert-triage`：告警分拣）
│   └── Role Session（`incident-review`：根因分析）
└── Domain Leader Context（`delivery-planning`：分配任务与跟进交付）
```

### 1. Context 互相发现（Context Directory）

- 每个 Context 在统一目录中暴露自身的身份与边界：`key`、`parent`、层级（`principal` / `leader` / `team`）、职责描述、关注范围、工作区路径、主会话及可用能力。
- 任意 Context 或 Agent 都可以查询目录、按主题定位对口 Context，并发起结构化的 **委派（Dispatch）**、**升级（Escalation，向父级请求拍板）** 或 **平级交接（Handoff，如 `reliability` 将修复任务交给 `delivery-planning`）**。

### 2. 单 Context 多 Session、主会话与角色语义

一个 Context 不是“一个人”或“单个会话”，而是一个比个人略大的协作单元——内部会同时存在多个围绕不同议题或职能运转的 Session：

- **主会话（Primary / Steward Session）**：每个 Context 可指定一个主协调会话负责全局态势维护与对外接收派发（未显式指定时按 `role` 与活跃度兜底解析），避免外部调用方硬编码易变的运行时 `instanceId`。
- **Session 角色与摘要（`role` & `summary`）**：落库持久化的 Agent Session 除在线状态与心跳遥测外，还维护语义层信息：
  - `context_id`：归属的 Context（按 `cwd` 最长前缀自动关联，支持人工改绑）。
  - `role`：在 Context 内的分工角色（如 `primary` / `steward` / `ops` / `cron` / `chore` / `reviewer` / `worker`）。
  - `summary`：1～2 句当前职责与进展摘要（支持人工维护、会话自报或轻量模型增量提炼），让人类和 Meta-Agent 在面对数十个在线会话时能快速准确选型。
- **对外口径收敛**：子 Session 可深度读写代码、查日志、调工具，但对外沟通默认收敛到主 Context 的 `Action` 审核通道，避免多个 Agent 各自对外发声导致口径分裂。
- **可视化平台与代码直连控制**：Web 平台作为全局拓扑、工作区、事件流与多会话的可视化控制面，与在线 Agent 的交互（状态投影、上下文读取、`FollowUp` / `Steer` 下发）全部通过代码直连服务（`IAgentFleetService` / NATS）完成，不依赖子进程调用 CLI。

## 与底座服务和 Schema 的映射

Context 层保持轻量，不重复建设底层基础设施，直接复用平台已有契约与数据模型：

| 领域能力           | 复用设计                                                                                     | 映射说明                                                                                                                                                                     |
| ------------------ | -------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 模型调用与函数路由 | [Model Service](../../service/model.md)                                                      | 业务步骤面向 `IModelService`：`decide` 做门控、`generateMessage` 做分拣/起草/规划、`embed`/`rerank` 做记忆召回；按功能名配置 `ModelFunctionConf` 与可渲染 System Prompt 模板 |
| Agent 运行时与会话 | [Agent Service](../../service/agent.md) · [AI Agent Schema](../../schema/ai/agent/README.md) | 本地/远程运行的 Agent 映射为 `AgentSession`（`Native`/`External`/`StoreOnly`），派发复用 `FollowUp`/`Steer` 与幂等命令                                                       |
| 渠道事实与外发队列 | [Channel Schema](../../schema/channel/README.md)                                             | 消息时间线留在 `channel_message`，外发走 `channel_command`，多 Context 可共享同一渠道而不重复采集                                                                            |
| 事件订阅与门控投递 | [Subscription Schema](../../schema/subscription/README.md)                                   | 复用 `event_subscription` 静态过滤、`decision` 门控与幂等投递状态机                                                                                                          |
| 关系型持久化与索引 | [AI Context Schema](../../schema/ai/context/README.md)                                       | 7 张核心表承载 Context、Source、Topic、Item、Decision、Action 与 Memory 的索引及运行面状态                                                                                   |

## 参考

- [AI Context Schema](../../schema/ai/context/README.md)
- [Model Service](../../service/model.md)
- [Agent Service](../../service/agent.md)
- [PI Agent Design](../pi.md)
- [我理解的 Agent Context](https://wener.me/story/my-understanding-of-agent-context)
