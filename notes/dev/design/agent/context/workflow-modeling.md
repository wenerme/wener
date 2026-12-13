---
title: Agent Workflow Modeling
tags:
  - Design
  - Agent
  - Context
---

# Agent Workflow Modeling

[Agent Context](./README.md) 的动态协作与闭环建模规范。面对多变环境与不完整信息，以**目标 + 依赖 + 承诺 + 反馈 + 沉淀**替代固化节点 DAG 编排。

- 理论依据：[GORE / KAOS](../../../theory/gore/README.md)（Goal/Obstacle）· [BDI](../../../theory/bdi/README.md)（意图与重审）· [Coordination Theory](../../../theory/coordination/README.md)（依赖/Stigmergy/共同结束）· [Control Loop](../../../theory/control/control-loop.md)（MAPE-K/Reconciliation）· [Case-Based Reasoning](../../../theory/cbr/README.md)（4R/Swamping/因果阶梯）

## 目标、终态与 Case 契约

- 区分目标结果（外部世界成立状态）、实现活动（执行步骤）与结果证据（外部验证观测）；发消息成功或提交 PR 仅算活动完成
- AND 分解核对充分性（$D \land G_1 \land \cdots \land G_n \Rightarrow G$），防止子任务全部完成但整体漏掉验收或回执
- 建 Case 时同时写清接受标准、资源预算、停止规则与 Obstacle 退出路径
- 轻量单步事项先记入工作项跟踪表，满足跨会话/多依赖/需留证等条件再升级为 Case（见 [Agent Work Tracking](./work-tracking.md#何时补-case-档案)）

### Case 目录与 Markdown 契约

每个复杂事项对应独立目录，将主文档与过程产物在文件系统上物理隔离：

```text
case/YYYY-MM-DD-<KEY>/
  README.md                     # 主文档：唯一 owner 维护，含最小跟踪 frontmatter
  .agents/
    drafts/                     # AI 草稿与人工草稿分文件保存（ai.md / manual.md）
    handoffs/                   # 协作者与 Subagent 的阶段报告（<role>-<ts>.md）
    evidence/                   # 原始日志片段、命令输出与外部回执快照
    logs/                       # 排查与执行过程记录（不进入常规上下文装载）
```

`README.md` 在 [Agent Context Design](./README.md#半结构化-markdown-契约) 与 [Agent Work Tracking](./work-tracking.md#字段) 的基础上补充工作流运行语义：

```md
---
key: vendor-routing-policy
type: case
status: active                  # open | active | waiting | deferred | done | dropped
owner: delivery-steward         # 唯一写主文档的当前主责角色或会话
waiting_on:                     # waiting 状态必填，写到具体可催对象
start_when:                     # deferred 状态必填，写清可判断的唤醒条件
next_check: 2026-12-10T12:00Z   # waiting 必填；逾期未更新视为违规
progress_at: 2026-12-08T13:09Z  # 仅在产生实质进展时更新
evidence:                       # done 必填，指向可验证的结果证据
upstream:                       # 关联的正式系统链接（Linear / 工单 / MR）
budget: { max_hops: 4 }
---

# TITLE

## Goal & Acceptance
- 目标结果、必需条件、停止规则与 Obstacle 退出路径

## Current Plan (BDI)
- Observations / Judgments / Unknowns（区分直接观测、推断与待核实项）
- Intention & Reconsideration（当前主方案、备选与触发重审的条件）

## Activities
- 关键推进记录与外部验证结果（附 `.agents/evidence/` 或上游链接）

## Handoffs & Notes
- 协作者交接结论摘要与人工批注（原始详情留在 `.agents/handoffs/`）
```

## 维持型目标（Maintenance Goal）转 Case 链路

长期角色（`sre` / `ops` / `cron`）承担无终点的维持型目标，日常与异常分两条轨道在工作区内流转：

1. 常态监测 - 指标基线、巡检规则与健康水位维护在 `topic/<KEY>/README.md` 与定时巡检脚本中，每次巡检记录落 `.agents/logs/YYYY-MM-DD/`，无异常时不建 Case
2. 破线立项 - 监测条件越界时，按幂等 `key` 或故障指纹创建或唤醒 `case/YYYY-MM-DD-<KEY>/README.md`（并登记到工作项视图），转入达成型目标闭环
3. 恢复回写 - `Case` 附带 `evidence` 进入 `done` 后，将根因结论与新水位回写 `topic/<KEY>/README.md`，有复用价值时再提炼经验或 `pattern/`

### 同一 scope 内两种工作方式并存

研发交付类 scope 常同时承担两类目标：达成型（Linear issue → 开发 → 评审 → 发布，有明确终点）与维持型（持续 review、testing、hunt 潜在问题，没有终点）。两者的跟踪和评价方式不同，混在一张看板里会互相干扰：

| | 达成型 | 维持型 |
| --- | --- | --- |
| 单位 | 一个 issue / Case | 一个关注面（模块、风险主题、质量维度） |
| 状态 | 开 → 关，按完成条件结案 | 水位与覆盖：上次检查到哪、发现了什么、下次查哪里 |
| 触发 | 派单、依赖满足 | 周期、变更事件（新合入、新发布）、假设驱动的主动排查 |
| 结果 | 交付物与验收证据 | 发现（转成达成型 Case 或判为无需处理）与覆盖记录 |
| 失灵 | 卡住、交接失联 | 空转（每轮「无发现」但没扩大覆盖）、发现了没人承接 |

- 维持型发现越线时转成达成型 Case（上面的「破线立项」），由交付链路承接；维持型本身不按 Case 数评价
- 「无发现」要写明这轮查了哪里、读了什么，否则无法区分没问题和没查
- 达成型交付时多会话配合（开发、评审、测试、发布各一方）的，每一跳写明谁承接、以什么为完成；自主推进型（一个 steward 端到端）可以少写交接，但更需要外部观察

## 依赖管理、责任承接与写入所有权

按依赖性质选择协调机制，优先通过共享工作区制品（`items.md`、`case/`、`topic/`）进行 Stigmergy 间接协同：

| 依赖类型 | 典型场景 | 协调机制 |
| --- | --- | --- |
| 共享资源 | 预算、模型配额、代码目录/分支 | 配额、锁、子目录分工或独立 worktree |
| 产出依赖 | 审查等待实现、协商等待核实 | `.agents/handoffs/` 交付契约、状态更新、显式通知 |
| 时间依赖 | 预约窗口、发布排期、定时巡检 | 定时触发器、`next_check`、`start_when` 与超时提醒 |
| 外部参与者（i*） | 客户回复、供应商确认、人工审批 | `waiting_on` + `next_check` 显式追踪等待对象与逾期影响 |

### 责任承接三态

将事件处理拆为三个独立状态，避免“送达即遗忘”：

| 状态 | 语义 | FS / 会话落点 |
| --- | --- | --- |
| Matched | 信号命中角色关注面 | 经 `sources.md` 过滤规则命中，落入 `.agents/inbox/` 或触发队列 |
| Delivered | 信号或指令送达在线会话 | 目标角色会话读入 inbox 或收到投递消息 |
| Owned | 明确执行者承接后续推进 | 写入工作项或 `case/*/README.md` 的 `owner`，状态转为 `active` / `waiting` |

### 并发写入所有权与共同结束协议

- 单 Case 唯一 Steward 写入契约 - 同一 `case/YYYY-MM-DD-<KEY>/README.md` 仅由当前 `owner` 修改；协作者与 Subagent 将报告写入 `case/YYYY-MM-DD-<KEY>/.agents/handoffs/<role>-<ts>.md` 并通知 Steward 汇总，避免多人并发覆写冲突
- 跨 Context Handoff - 双方各自在所属工作区维护自己的工作项或 Case，通过 `upstream` 或跨目录引用互指，不直接修改对方工作区主文档，也不共享跨边界目录写锁
- 共同结束协议（Joint Intentions） - 任一参与者确认目标达成、前提失效或已取消时，更新共享 Case 为 `done`（附 `evidence`）或 `dropped`（附理由），通知受影响协作者并终止下游无效动作

## 反馈闭环与三尺度调整

```mermaid
flowchart TD
    G["目标、约束与策略"] --> P["判断与规划 (Plan)"]
    W["外部世界"] --> O["观察与证据 (Monitor)"]
    O --> S["当前理解与 Case 状态 (Analyze)"]
    S --> P
    P --> A["行动与协作 (Execute)"]
    A --> W
    P -->|高风险或越界取舍| H["人工决策 (HitL)"]
    H --> G
    O --> L["复盘与经验检验 (Knowledge)"]
    L --> S
```

- 即时纠偏（Component Control） - 单次缺证据或执行偏差，原地补充验证
- 策略调整（Change Management / Single-loop） - 同类失误多次复现，修正过滤规则、Skill 或 `pattern/`
- 目标重审（Goal Management / Double-loop） - 上层前提变化，交由人或父级 Context 重新拍板

## 经验沉淀与 Context Compilation

沉淀遵循 [Agent Context 知识漏斗](./README.md#知识分层与沉淀漏斗)、[Work Tracking 经验什么时候写](./work-tracking.md#经验什么时候写) 与 CBR 4R 循环，单次 `Case` 完结不必强行抽象 `Pattern`。

### FS 到 Prompt 的选择性装配（Context Compilation）

- 启动或推进任务时，按「`AGENTS.md` + 角色定义 -> 当前活跃 `case/*/README.md` -> 关联 `topic/*/README.md` 摘要 -> 生效 `decision/*.md` -> 适用 `pattern/*.md`」的顺序按需装载，对抗 CBR Swamping
- 默认跳过 `.agents/logs/`、`*/.agents/` 过程目录与 `archived/`，只在排障或复核证据时显式按路径读取
- 历史 `Case` 仅引用 `experience/` 里的轻量经验视图（问题、前提、做法、结果、不适用条件），不回灌完整过程记录

### 规则与经验的文件级演进

`decision/<KEY>.md` 与 `pattern/<KEY>.md` 通过 frontmatter 管理生命周期与淘汰，不依赖外部数据库：

```md
---
key: gate-risk-tiering
type: pattern
status: active                  # active | superseded | archived
supersedes: gate-uniform-review
valid_when: 多角色并行、高噪声事件流
expires_at: 2027-06-01
provenance:
  - case/2026-12-01-alert-fatigue/README.md
---
```

- 新裁决或新规则通过 `supersedes` 显式替代旧文件，被替代或过期的文档标记为 `superseded` / `archived` 或移入 `archived/`，保证默认检索面只保留有效规则
- `pattern/` 区分已确认事实、机制解释、行动建议、适用条件与反例，避免把单次观察固化成普适规律

:::caution 关键运行护栏
- 防规则毒化 - `pattern/` 反哺门控（Gate）时保留对已拦截样本的低频抽检，避免偶发特例固化后静默漏掉重要信号
- 防事件回环与振荡 - 横向 Handoff 与跨角色投递必须携带关联标识、最大跳数（`max_hops`）与冷却窗口，阻断 A↔B 乒乓死循环
- 防评审疲劳 - 渐进自治（`Observe -> DryRun -> Assist -> Autonomous`）按“动作风险 × 置信度”分层放权：低风险高置信自动放行或定期批量确认，仅高风险外发与低置信判断进入逐条 HitL
:::

## 系统评估与接入清单

### 四项健康指标

1. 结果质量 - 外部世界的真实目标是否达成
2. 责任连续性 - 等待、异常与未完成承诺是否持续受控无遗漏
3. 协调成本 - 跨角色重传背景、重复劳动与空等开销是否可控
4. 人的注意力负担 - 人介入救火、重读上下文与转发协调的时间是否下降

### 新业务八步接入清单

1. 定义目标结果、环境假设与 Obstacles（GORE）
2. 标明已有观测证据与待核实项（BDI / Feedback）
3. 设定接受标准、预算上限与停止规则（Bounded Rationality）
4. 划定角色、权限与唯一 Steward（[Role Modeling](./role-modeling.md)）
5. 梳理内部/外部依赖与等待超时影响（Coordination / i*）
6. 写明当前意图与 Reconsideration 条件（BDI）
7. 落实 `Matched -> Delivered -> Owned`、最小跟踪字段与共同结束通知链（[Work Tracking](./work-tracking.md) / Joint Intentions）
8. 约定复盘口径（Observation / Hypothesis / Actionable Pattern）与失效归档规则（CBR）

## 参考

- [Agent Context Design](./README.md)
- [Agent Role Modeling](./role-modeling.md)
- [Meta Agent](./meta-agent.md)
- [Agent Work Tracking](./work-tracking.md)
- [Design FAQ - Case 的几种含义](../../design-faq.md#case)
- [GORE / KAOS](../../../theory/gore/README.md) · [BDI](../../../theory/bdi/README.md) · [Coordination Theory](../../../theory/coordination/README.md) · [Control Loop](../../../theory/control/control-loop.md) · [Case-Based Reasoning](../../../theory/cbr/README.md)
