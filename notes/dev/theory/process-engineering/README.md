---
title: Process Engineering & Tailoring
tags:
  - Theory
---

# Process Engineering & Tailoring

- 过程工程、情境裁剪与经验复用：研究组织如何结合外部参考模型、内部共享方法与本地约束，按情境组装工作方式，并在真实运行中持续提炼、迁移与控制漂移

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| SME | Situational Method Engineering | 情境方法工程 | 按项目情境选择并组装方法片段 |
| QIP | Quality Improvement Paradigm | 质量改进范式 | Basili 提出的六步经验闭环 |
| EF | Experience Factory | 经验工厂 | 独立于项目执行的跨项目经验积累与供应组织 |
| SPL / SPrL | Software Process Lines | 软件过程产品线 | 管理一族过程的共同基线、变化点与派生规则 |
| WAI / WAD | Work-as-Imagined vs Work-as-Done | 设想工作 vs 实际工作 | 韧性工程中文档规范与真实执行的结构性差异 |

## 五个核心理论与方法框架

| 框架 | 来源 | 核心抽象 | 解决的问题 |
| --- | --- | --- | --- |
| **MIT Process Handbook** | Malone et al. (1999) | 分解（Decomposition）、特化（Specialization）、协调（Coordination）与取舍矩阵（Bundle） | 跨组织系统化比较「完成同类工作的不同做法」及其权衡 |
| **Situational Method Engineering (SME)** | Brinkkemper (1996) | Method Fragment（方法片段）按情境特征选择、组装与完整性校验 | 避免一刀切流程，按具体情境组合可替换的方法模块 |
| **Experience Factory & QIP** | Basili, Caldiera & Rombach (1994) | Characterize → Set Goals → Choose Process → Execute → Analyze → Package | 把一次性的项目交付与跨项目的经验打包、验证和供应解耦 |
| **Software Process Lines & Tailoring** | SEI / ISO/IEC/IEEE 12207 / Armbrust / Kuhrmann | Scoping、共同核心 + 变化点（Variation Points）+ 派生/裁剪规则 | 避免复制标准流程后各自魔改导致上游改进无法合并 |
| **Resilience Engineering (WAI / WAD)** | Erik Hollnagel (2014) | Work-as-Imagined（纸面设想）与 Work-as-Done（真实执行）对照 | 揭示规范与现实之间的鸿沟，防止脱离运行事实做纸面优化 |

## 四层事实：从文档到结果（WAI → WAD）

分析一项真实工作时，单看规范文档无法判断偏差性质，需分层对照四种事实：

| 层面 | 回答 | 典型证据 |
| --- | --- | --- |
| 1. 约定的工作方式（WAI） | 规范写明应该怎么做 | README、SOP、角色授权表 |
| 2. 当前有效配置 | 系统实际加载了哪些规则与触发器 | 生效的 Prompt、定时调度、脚本版本 |
| 3. 实际执行（WAD） | 某次运行真实发生了什么 | 原始会话轨迹、工具调用、事件日志 |
| 4. 实际结果 | 业务承诺是否真正达成 | 外部交付物、生产指标、业务方确认 |

参考模型与本地实践之间的差异不是简单的「有意裁剪 vs 遗漏」二选一，常见包括：分类错位、等效实现、明确不适用、有意特化、执行偏离、历史遗留或已确认缺口。

## 变化点、裁剪与漂移管理

- **分析单位**：聚焦一项有明确目的、结果边界与责任关系的工作（工作族 → 本地工作方式 → 单次执行实例 → 运行证据），而非笼统比较整个团队或工作区。
- **变化点（Variation Point）**：同一工作族中允许按情境选择不同实现的位置（如触发方式、责任分配、验证方式、确定性边界——哪些下沉为脚本/状态机、哪些留给模型判断）。检验标准：改变该选择且其他不变，是否仍能实现同一目标并判定合格。
- **参考材料的约束力分层**：
  - 分类与术语表（如 APQC PCF）：核查工作覆盖面，不规定顺序
  - 生命周期标准（如 ISO/IEC/IEEE 12207）：对照必要过程与产物要求
  - 完整框架（如 Scrum Guide）：有边界构成，局部借用时须写明取舍
  - 实践案例与实践集（如 Google SRE、ITIL）：结合前提条件借鉴具体做法
- **差异不等于漂移**：区分有意特化（保留并写明前提）、实验性变化（限范围观察）、未同步更新（核实生效版本）与非预期偏离（调查影响）。
- **防止重型过程工程反噬**：在快速迭代的 Agent 系统中，SME、Process Lines 与 Experience Factory 宜作为思考工具与轻量方法片段（按需加载的 Skill/Rule）使用，避免维护滞后于现实的庞大分类树与配置 DSL。

## 参考

- Thomas W. Malone et al. (1999), [Tools for Inventing Organizations: Toward a Handbook of Organizational Processes](https://ccs.mit.edu/21c/mgtsci/index.htm) (Management Science)
- Sjaak Brinkkemper (1996), [Method Engineering: Engineering of Information Systems Development Methods and Tools](https://ris.utwente.nl/ws/files/6510242/Brinkkemper96method.pdf) (Information and Software Technology)
- Victor R. Basili, Gianluigi Caldiera & H. Dieter Rombach (1994), [The Experience Factory](https://www.cs.umd.edu/~basili/publications/technical/T103.pdf) (Encyclopedia of Software Engineering)
- Marco Kuhrmann et al. (2014), [Realizing Software Process Lines: Insights and Experiences](https://wwwbroy.in.tum.de/publ/papers/kmt2014b.pdf) · Ove Armbrust et al. (2009), [Scoping Software Process Lines](https://www.ove-armbrust.de/downloads/Armbrust-Software_Process_Scoping_SPIP.pdf)
- SEI, [Process Tailoring and the Software Capability Maturity Model](https://www.sei.cmu.edu/library/process-tailoring-and-the-software-capability-maturity-model/)
- Erik Hollnagel (2014), *Safety-I and Safety-II: The Past and Future of Safety Management*（Work-as-Imagined vs Work-as-Done）
- 相关：[Coordination Theory](../coordination/README.md) · [Case-Based Reasoning](../cbr/README.md) · [Modularity](../modularity/README.md)
- 应用：[Meta Agent](../../design/agent/context/meta-agent.md) · [Agent Workflow Modeling](../../design/agent/context/workflow-modeling.md)
