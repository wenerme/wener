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

| 维度     | Runtime / Prompt Context              | Domain / Agent Context                                          |
| -------- | ------------------------------------- | --------------------------------------------------------------- |
| 生命周期 | 单次模型请求或单段会话（分钟～小时）  | 长期持续运行（周～年），跨会话、跨渠道                          |
| 承载内容 | 当前窗口内的提示词、消息、工具定义    | 角色边界、来源关注、事项/主题、决策记录、动作策略与经验沉淀     |
| 存在形态 | 内存结构 / Session 转录               | 文件系统工作区（FS Layout）与半结构化 Markdown                  |
| 关注问题 | 如何在上下文窗口内高质量完成当前 turn | 如何让 Agent 像一个持续在岗的角色一样感知、分拣、行动并持续积累 |

## 设计前提

1. **角色先于 Prompt**：持续运营的账号、岗位职能、跨渠道助理或运维值守，本质上都是在明确边界内长期运转的上下文，不能靠静态 System Prompt 解决，需要显式建模关注面、职责、权限与沉淀回路。
2. **FS 优先，独立可运行**：基于目录结构与半结构化 Markdown 的工作区本身就是完整事实源，Agent 直接用文件读写、检索与脚本即可运转，不依赖特定后端或数据库 Schema；外部索引、看板或消息网关只作为可选外围能力叠加。
3. **过程与沉淀分层**：Agent 工作时会产出大量中间状态（会话记录、排查日志、临时脚本、草稿），留在工作区过程层供回溯，默认不进入常规上下文装载；只有筛选沉淀后的结构化文档参与后续推理与复用。
4. **自治渐进，事实不可篡改**：外部观测事实只追加不篡改，人类决策高于模型推测，人工编辑与 AI 草稿严格分轨，高风险动作默认先经 `DryRun` 提案与人工评审。

## 核心概念

先用[目标与达成](./goal-execution.md)说明「世界要发生什么变化、凭什么算完成」，再用[工作项](./work-tracking.md)跟踪谁在推进哪一步。一次唤醒可以推进多个工作项，唤醒次数不计作目标进度。

| 概念                     | 职责                                                                                                                            | 形态特征                                 |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------- |
| **Context**              | 上下文根个体：归属主体、角色边界、自治模式（`Observe` / `DryRun` / `Assist` / `Autonomous`）与安全策略                          | 长期稳定，一个主体可拥有多个独立 Context |
| **Source**               | 上游输入来源（消息渠道、事件流、告警、工单、Feed、代码仓）及订阅过滤与外发策略                                                  | 声明“看什么”与“能往哪发”                 |
| **Work Item / Case**     | 最小跟踪行与有起止边界的具体事项，记录状态、主责、等待对象、证据与推理过程（概念辨析见 [Design FAQ](../../design-faq.md#case)） | 有明确起点与收敛终点                     |
| **Topic**                | 跨会话、跨渠道、长周期的水平主题聚合，串联相关 `Case`、`Decision`、基线水位与资料                                               | 持续演进，无固定结束时间                 |
| **Decision**             | 人类或有权角色作出的权威拍板记录（追加演进），作为后续分拣、起草与规划的依据                                                    | Append-only，优先级高于模型推断          |
| **Action**               | 面向外部世界的预期动作与执行记录：涵盖 `DryRun` 提案、人工评审、外发/派发与结果回执                                             | 副作用的唯一审计出口                     |
| **Experience / Pattern** | 从已关闭 `Case`、人工改写与复盘中提炼的经验视图、风格、规则与反例                                                               | 高信噪比，反哺下一轮门控与起草           |

## 核心运行回路

一个 Context 对外部世界的响应构成闭环，每一步对应清晰的能力边界（动态协作、依赖管理与维持型目标转 Case 规范见 [Agent Workflow Modeling](./workflow-modeling.md)）：

```text
原始信号（Channel / 事件 / 告警 / 工单 / Feed）
        │
        ▼
[1. 感知与门控 Gate]     静态规则过滤 + 轻量判定筛选（从海量噪声中挑出关注项）
        │
        ▼
[2. 分拣与路由 Triage]   归并到 Work Item / Case / Topic，判定是否需 HitL 或交接给专项角色
        │
        ▼
[3. 规划与提案 Plan]     结合 Decision 与 Pattern 产出建议草稿或 DryRun Action
        │
        ▼
[4. 评审与执行 Act]      按自治级别经人工审批或策略放行，执行外发 / 变更并记录回执
        │
        ▼
[5. 复盘与沉淀 Distill]  将过程日志与人工改写压缩为 Case 结论、Topic 演进与 Experience / Pattern
        │
        └────────────────── 反哺 Gate / Triage / Plan ──────────────────┘
```

- **Gate（门控）**：避免把全部原始消息直接塞进主推理窗口。先用低成本静态规则过滤，再用轻量判定对照 Context 关注面做筛选。
- **Triage & Route（分拣与路由）**：围绕线程或事件聚合成可跟踪的 `Work Item / Case`，明确主责与等待对象（等我 / 等对方 / 等事件），必要时路由给长期负责该 `Topic / Case` 的角色。
- **Plan & Act（规划与执行）**：把“想做什么”和“实际做了什么”收敛到同一个 `Action` 生命周期，评审记录、幂等键与下游回执集中留痕。
- **Distill（沉淀）**：只有形成回流，Context 才会随运行时间越来越贴合主体风格与判断标准，而不是每轮从零开始。

## 知识分层与沉淀漏斗

知识流（Knowledge Flow）只沉淀值得跟进或复用的记录：

```text
Signal / Observation
        ↓
       Log       发生了什么
        ↓        需要立项时
       Case      怎么处理，结果如何
        ↓        有可复用的经验时
      Pattern    下次可以复用什么
        ↓        需要反复执行时
       Skill     怎么执行，如何验证
        ↓
    下一次实际工作
```

- 普通日志用于回溯，默认不参与常规检索和 Prompt 装载。单步小事记一行 Work Item，不必建 Case；Case 结束后保留结论与证据。
- Topic 横向串联多个 Case、Decision 和资料，维护长期理解与判断，不是 Case 的下一阶段。
- Pattern 可以直接用于后续判断，不必都转成 Skill。Decision 单独记录人类或有权角色的裁决，优先于经验和模型推断。

## 工作区 FS Layout 设计

整个 Context 以文件系统工作区作为 Agent 的直接操作界面，按数据热度与读写职责划分为三层：

| 平面                | 目录落点                                                                   | 承载内容                                                    | 访问约定                                                |
| ------------------- | -------------------------------------------------------------------------- | ----------------------------------------------------------- | ------------------------------------------------------- |
| **1. 入口与规则层** | `AGENTS.md` · `.agents/roles/` · `.agents/skills/` · `.agents/context/`    | 身份边界、角色分工、来源订阅、外发策略与专用 Skill          | 会话启动优先加载，变更频率低                            |
| **2. 工作与沉淀层** | `items.md` · `topic/` · `case/` · `decision/` · `pattern/` · `experience/` | 跟踪表、长周期主题、活跃/归档 Case、权威决策与可复用经验    | 半结构化 Markdown，人与 Agent 共同维护的单一事实源      |
| **3. 过程与运行层** | `.agents/sessions/` · `.agents/logs/` · `.agents/inbox/` · `*/.agents/`    | 会话转录、每日巡检日志、原始抓取、草稿、协作者 handoff 报告 | 约 99% 的过程产物，默认排除在常规检索与 Prompt 装载之外 |

### 目录结构约定

```text
<workspace>/
  AGENTS.md                     # Context 入口：目标边界、角色导航、默认加载顺序与硬约束
  items.md                      # 轻量工作项跟踪表（单步、无须建 Case 的事项）
  .agents/                      # 本地过程层与运行配置（默认不进入上层知识检索）
    context/                    # 来源订阅、门控规则、自治模式与外发策略定义
    roles/                      # 角色职责、权限与交接契约（见 role-modeling.md）
    skills/                     # 该 Context 专用 Skill 与操作流程
    sessions/                   # 会话记录、角色映射与当前摘要
    inbox/                      # 待分拣的外部信号摘要与跨角色投递
    logs/YYYY-MM-DD/            # 每日巡检、分拣、动作与排查过程日志
    adr/                        # 局部工作方式与规则演进记录
  docs/                         # 背景资料、参考文档与长期手册
  topic/<KEY>/                  # 长周期议题与维持型目标
    README.md                   # 当前理解、基线水位、待办与关联 Case 索引
    .agents/                    # 主题专属过程资料、调研草稿与脚本
  case/YYYY-MM-DD-<KEY>/        # 有明确起止边界的具体事项
    README.md                   # Case 主文档（唯一 owner 维护，含最小跟踪 frontmatter）
    .agents/                    # 过程日志、草稿、原始证据快照与协作者 handoff 报告
  decision/<KEY>.md             # 权威拍板记录（append-only，以 supersedes 演进）
  experience/<KEY>.md           # 从已关闭 Case 提炼的经验视图（可选）
  pattern/<KEY>.md              # 经多案例归纳的可复用规则、风格与反例
  archived/                     # 已过期或被替代的归档文档（移出默认检索面）
```

- **按目录隔离信噪比**：Agent 执行搜索或装配上下文时，只扫描工作与沉淀层，默认忽略 `.agents/` 与 `archived/`，从存储形态上避免过程日志淹没推理窗口。
- **按目录隔离并发写入**：每个 `case/` 与 `topic/` 自带局部 `.agents/` 目录，主文档 `README.md` 归当前 `owner` 维护，协作者与子 Agent 的调研报告、草稿、原始抓包放进局部 `.agents/`，避免并发覆写。
- **单工作区即可自洽**：不依赖外部服务或数据库，只用标准文件读写、grep 与脚本即可完成分拣、跟踪、巡检、复盘与一致性校验。

### 半结构化 Markdown 契约

受管文档采用「YAML Frontmatter + 自由正文 + 可选自动化 Region」的结构，兼顾人类阅读、Agent 编辑与脚本检查（工作项最小字段与状态不变式见 [Agent Work Tracking](./work-tracking.md)）：

```md
---
key: vendor-routing-policy
type: case
status: waiting
owner: delivery-steward
waiting_on: vendor-ops（确认切换窗口）
next_check: 2026-12-10T12:00Z
progress_at: 2026-12-08T13:09Z
upstream: https://tracker.example/issues/396
---

# TITLE

目标、证据、判断与推进结论（人与 Agent 自由编辑区）

## Activities

<!-- region auto:activities -->

由脚本或外部同步工具生成的关联事件摘要与回执链接（可选）

<!-- endregion auto:activities -->

## Notes

人工批注或协作者引用说明
```

保持 FS 契约简单可靠的三条约束：

1. **Frontmatter 最小化**：只放可被脚本自动校验的状态字段（`key`、`status`、`owner`、`waiting_on`、`next_check`、`progress_at`、`evidence`、`upstream`），推理过程与证据正文留给 Markdown。
2. **Region 边界隔离**：如果接入了脚本汇总或外部工单同步，工具只覆写 `<!-- region auto:* -->` 内区域，绝不改写 region 外的人机正文。
3. **汇总视图由脚本生成**：看板总览、逾期列表、共享阻塞视图通过扫描目录与 frontmatter 动态生成，不手写维护第二份重复状态。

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
- **双轨草稿保护**：AI 生成的草稿与人工修改稿分文件或分区域保存（如 `.agents/drafts/ai.md` 与 `manual.md`），新消息到来或子 Agent 回传建议时只更新 AI 草稿，绝不静默覆盖人工内容。
- **决策权威不可变**：人工确认的 `Decision` 以追加方式保存（新决策通过 `supersedes` 显式替代旧决策）；只要存在有效裁决，后续分拣、起草与规划必须服从，避免模型在多轮交互中反复摇摆。

## 多 Context 树与组织协同（CEO → Leader → Team）

角色边界划分、能力/权限/义务分离与组织关系图规范见 [Agent Role Modeling](./role-modeling.md)。

单个 Context 不必承载所有职责。以工程团队为例，可以用多个平行或分层的工作区分别跟踪产品、稳定性与交付，再通过统一的 Context 目录协同：

```text
Principal Context（`portfolio`：跨领域决策与对外协调）
├── Domain Leader Context（`product-planning`：产品规划与议题跟踪）
├── Domain Leader Context（`reliability`：告警、事件与复盘）
│   ├── Role Session（`alert-triage`：告警分拣）
│   └── Role Session（`incident-review`：根因分析）
└── Domain Leader Context（`delivery-planning`：分配任务与跟进交付）
```

### 1. Context 目录与跨界协同

- 每个 Context 在共享目录清单（如顶层 `contexts.yaml` 或根工作区 `AGENTS.md`）中声明自身身份与边界：`key`、`parent`、层级（`principal` / `leader` / `team`）、职责范围、工作区路径、主责会话与交接入口。
- 任意 Context 或 Agent 都可以按主题定位对口 Context，并发起结构化的 **委派（Dispatch）**、**升级（Escalation，向父级请求拍板）** 或 **平级交接（Handoff，如 `reliability` 将修复任务交给 `delivery-planning`）**。
- 跨 Context 协同默认传递明确的文件路径、Case Key 与结论摘要，不直接修改对方工作区内的受管主文档。

### 2. 单 Context 多 Session、主会话与角色语义

一个 Context 是一个比单次对话更大的协作单元，内部可以同时运行多个围绕不同议题或职能运转的 Session：

- **主会话（Primary / Steward Session）**：每个 Context 可指定一个主协调会话负责全局态势维护与对外接收派发，避免外部调用方硬编码易变的运行时会话 ID。
- **Session 角色与摘要（`role` & `summary`）**：在 `.agents/sessions/` 或会话元数据中维护语义层信息：
  - `context`：所属工作区与 Context 标识。
  - `role`：在 Context 内的分工角色（如 `primary` / `steward` / `ops` / `cron` / `chore` / `reviewer` / `worker`）。
  - `summary`：1～2 句当前职责与进展摘要，让人类和 Meta Agent 在面对数十个并行会话时快速定位对象。
- **对外口径收敛**：子 Session 可深度读写代码、查日志、调工具，但对外沟通与高风险动作默认收敛到主 Context 的评审与外发出口，避免多个 Agent 各自对外发声导致口径分裂。

### 3. Agent 协作关系（Responsibility Flow）

角色按负责的范围区分，不是固定层级；同一 Agent 可以兼任。

| 角色         | 主要责任                         |
| ------------ | -------------------------------- |
| Subagent     | 完成一次有限委派，回传结果       |
| Worker Agent | 负责具体实现与交付               |
| Case Agent   | 负责单个事项从立项到收尾         |
| Topic Agent  | 维护长期主题，关联多个 Case      |
| Steward      | 在负责范围内持续跟进并协调       |
| Meta Agent   | 观察协作中的问题，推进并验证改进 |

一次复杂事项中的协作示例：

```text
任务委派：Steward → Case Agent → Worker Agent → Subagent
结果回流：Subagent → Worker Agent → Case Agent → Steward
知识回写：Topic 关联 Case，有可复用经验时从 Case 提炼 Pattern
持续改进：Meta Agent → 观察 → 调整 → 验证
```

## 与外围系统的解耦边界

Agent Context 聚焦「工作区结构、角色分工与协作机制」，与具体后端存储、消息网关或调度平台保持解耦：

- **正式跟踪系统（Linear / Jira / 工单）**：只有需要对外承诺、跨团队可见或正式验收的事项才上升到正式系统，工作区通过 `upstream` 链接引用，不把外部工单表结构搬进本地设计。
- **消息渠道与事件流**：原始消息由外部采集器或 CLI 按需读取，或提炼摘要投递到 `.agents/inbox/`，工作区不囤积全量聊天记录。
- **持久化索引与可视化控制台（可选）**：当需要跨多工作区全局搜索、Web 看板或统一审计时，可将沉淀层文档单向投影到外部索引或服务层；后端数据模型独立演进，不反向约束工作区 FS 设计。

## Concept

| 问题                        | 信息模型       |
| --------------------------- | -------------- |
| Who is who?                 | Identity       |
| Who knows what?             | Expertise      |
| Who does what?              | Responsibility |
| Who owns what?              | Ownership      |
| Who decides what?           | Authority      |
| Who works with whom?        | Relationship   |
| Who owes what to whom?      | Commitment     |
| Who is doing what now?      | Activity       |
| Who should know about this? | Subscription   |

## 参考

- [Agent Role Modeling](./role-modeling.md)
- [Agent Workflow Modeling](./workflow-modeling.md)
- [Meta Agent](./meta-agent.md)
- [Agent Work Tracking](./work-tracking.md)
- [Design FAQ - Case 的几种含义](../../design-faq.md#case)
- [AI Context Schema](../../schema/ai/context/README.md)（独立的关系型存储与索引模型）
- [PI Agent Design](../pi.md)
- [我理解的 Agent Context](https://wener.me/story/my-understanding-of-agent-context)
