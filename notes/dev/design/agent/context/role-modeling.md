---
title: Agent Role Modeling
tags:
  - Design
  - Agent
  - Context
---

# Agent Role Modeling

[Agent Context](./README.md) 的角色与职责边界建模规范，将复合职责拆解为可委托、注意力可控、可跨会话延续的角色单元。

- 理论依据：[Bounded Rationality](../../../theory/bounded-rationality/README.md)（注意力净吸收）· [Modularity](../../../theory/modularity/README.md)（按 Secret 封装变化）· [MAS Organization](../../../theory/mas-organization/README.md)（Gaia / AGR / MOISE+）· [Organization Information Processing](../../../theory/org-info-processing/README.md)（Galbraith 信息处理观）

## 四层解耦：Role / Context / Actor / Session

| 层级 | 职责 | 生命周期 | FS / 运行载体 |
| --- | --- | --- | --- |
| Role | 稳定行为期待：关注面、权限、义务与协作协议 | 长期演进 | `.agents/roles/<role>.md` · Skill · `AGENTS.md` |
| Context | 持久工作区、来源关注、历史决策与记忆沉淀 | 周～年 | `<workspace>/` 目录树 |
| Actor | 承接角色的具体 Agent 配置（模型 + 工具集）或人工主体 | 可替换 | Agent 运行配置 / 人工主体 |
| Session / Run | 具体运行实例或单次执行 | 分钟～天 | 活跃会话进程 · `.agents/sessions/` |

- 同一个 Role 可采用不同实现形态：单 Agent、确定性脚本前置 + Agent 处理例外、或按需派生 Subagent
- Session 结束或重启不影响 Role 在 Context / Case 上已承接的责任

## Role Spec 与 FS 布局

角色契约直接落盘在工作区目录内，Agent 启动时按目录约定读取即可理解自己的职责、边界与交接协议：

```text
<workspace>/
  AGENTS.md                     # 全局角色索引、默认路由与硬约束
  .agents/
    context/
      sources.md                # 订阅来源、静态过滤与门控规则（看什么）
      policy.md                 # 自治级别、外发政策、升级路径与 Safety 边界（能做什么）
    roles/
      steward.md                # 主责协调角色定义
      ops.md                    # 值守与环境操作角色定义
      reviewer.md               # 独立审查角色定义
    skills/<skill>/SKILL.md     # 具体操作手法与检查清单
    sessions/                   # 各角色活跃会话元数据（role / summary / 绑定范围）
```

### Role Spec 七个维度

| 维度 | 契约内容 | FS 载体 |
| --- | --- | --- |
| 目标类型 | Achieve（交付 Case）或 Maintain（巡检守线） | `.agents/roles/<role>.md` · `topic/<KEY>/README.md` |
| 注意力范围（Gate） | 关注哪些来源、过滤哪些噪声、哪些事件必须唤醒 | `.agents/context/sources.md` · `.agents/inbox/` |
| 身份与口径 | 称呼、职责一句话、对外口径与汇报对象 | `AGENTS.md` · `.agents/roles/<role>.md` |
| 能力与权限分离 | 能力（可用 Tools/CLI）与权限（`Observe` / `DryRun` / `Assist` / `Autonomous`）分别声明 | `.agents/context/policy.md` · Skill 约束 |
| Safety / Liveness | 禁止越界项（Safety）与超时推进/升级条件（Liveness） | `.agents/context/policy.md` · `decision/` |
| 跨界交付契约 | 结论之外必须附带依据、未核实假设与适用边界 | `case/YYYY-MM-DD-<KEY>/.agents/handoffs/` · `pattern/` |
| Session 语义 | 所属工作区、分工 `role` 与当前 `summary` | `.agents/sessions/` |

### 最小 Role Spec 模板

```md
---
role: delivery-steward
goal_type: maintain       # achieve | maintain
autonomy: assist          # observe | dryrun | assist | autonomous
escalate_to: portfolio
---

# delivery-steward

- 负责范围：跟进交付类 Topic 与活跃 Case，维护 `items.md` 状态与阻塞升级
- 注意力边界：关注 CI 回归、发布阻塞与依赖超时；忽略未立项的日常讨论
- 权限边界：可更新本工作区 `items.md` 与所辖 `case/`；对外发布与跨团队排期变更需先提议确认
- 交付契约：交接或汇报需附带当前证据链接、阻塞对象与下次检查时间
```

## 边界划分准则

### 按变化轴与领域所有权切分

- 避免按执行步骤硬切（`搜索 -> 摘要 -> 写作 -> 检查 -> 发布` 直接建 5 个长期角色会导致跨步反复重传背景）
- 优先按易变决策（Secret）与领域所有权切分：
  - 领域研究 - 对事实、证据与当前判断负责
  - 方案与表达 - 对架构设计、结构组织与受众理解负责
  - 渠道与环境操作 - 封装易变的外部平台接口与 CLI 细节
  - 质量与对抗审查 - 独立于实现视角，负责挑刺、回归与发布前检查

### 拆分前四项核对

- 共享背景密度 - 需共同理解的背景优先留在同一角色内
- 共同变化轴 - 外部接口变化只波及渠道角色，领域事实变化只波及领域角色
- 注意力净吸收 - 新增角色吸收并压缩的信息量必须大于其向上产出的汇报噪音（Simon 1971）
- 局部自治与协调成本 - 局部复杂度下降需大于新增跨角色同步开销

## 组织形态与多图并存

### 三类协作单元

| 形态 | 适用场景 | 优点 | 代价 |
| --- | --- | --- | --- |
| 常驻职能角色（`ops` / `reviewer` / `sre`） | 高频、需持续积累领域热上下文与 Pattern | 经验复利、标准统一 | 容易排队，缺单事项完整上下文 |
| Case 临时小组 / Subagent | 一次性或复杂跨模块事项 | 背景完整、端到端推进快 | 局部重复投入，结束后需回写沉淀 |
| 多 Context 组织树（`Principal -> Leader -> Team`） | 多产品线/多仓库并行 | 控制单点负荷、对外口径收敛 | 需维护 Context 目录清单与升级规则 |

- 单 Context 内多 Session 常见分工：`primary / steward`（路由与态势汇总）、`ops`、`cron`（巡检与自检）、`chore`、`reviewer`、`worker`
- 允许平级角色围绕同一 `Case` 直接横向交接（Handoff），减少顶层中转

### 六类正交关系图

复杂 Agent 组织由六张不同性质的关系图叠合，不能压成单一组织树：

| 关系图 | 表达内容 | 自然形态 |
| --- | --- | --- |
| 目标分解 | 整体结果由哪些子目标支撑 | DAG / 树 |
| 责任与委派 | 谁承接、谁升级、谁拍板（Context Tree） | 树 |
| 工作依赖 | 谁等待谁的产出或共享资源 | 有向网 |
| 信息与订阅 | 哪些事件投递给哪些 Context / Session | Pub/Sub 网 |
| 知识关联 | Topic / Case / Decision / Pattern 互引 | 知识图 |
| 运行时派生 | 哪次 Run 启动了哪个 Subagent | 执行树 |

:::caution 常见失灵模式
- 角色过多症 - 拆分过细导致人每天陷于读汇报、转发背景与调度协调
- 能力与权限混同 - 挂载发消息/写配置工具后未在 `policy.md` 中区分“可查询”与“可对外承诺”
- 信息黑箱 - 隐藏实现细节时连同证据、未核实假设与适用边界一起隐去
- 注意力盲区 - 聚焦过窄且缺少跨领域变化通知，环境前提失效仍按旧目标执行
:::

## 参考

- [Agent Context Design](./README.md)
- [Agent Workflow Modeling](./workflow-modeling.md)
- [Meta Agent](./meta-agent.md)
- [Agent Work Tracking](./work-tracking.md)
- [MAS Organization](../../../theory/mas-organization/README.md) · [Modularity](../../../theory/modularity/README.md) · [Bounded Rationality](../../../theory/bounded-rationality/README.md) · [Organization Information Processing](../../../theory/org-info-processing/README.md)
