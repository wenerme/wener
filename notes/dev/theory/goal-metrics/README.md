---
title: Goal & Metrics
tags:
  - Theory
---

# Goal & Metrics

- 组织目标与度量理论：解决「没有北极星就盲目优化」与「只盯单一指标反而跑偏」两类根本问题
- 核心区分：**达成型（Achieve / Change）**目标与**维持型（Maintain / Run）**目标在评价单位、时间边界与度量体系上完全不同，混用会导致系统空转或盲目求变

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| NSM | North Star Metric | 北极星指标 | 锚定长期核心价值的单一或极少数一阶结果指标 |
| | Guardrail / Counter-Metric | 护栏 / 反向制约指标 | 防止为拉高北极星而牺牲质量、安全或成本的配对指标 |
| OKR | Objectives and Key Results | 目标与关键结果 | 面向变化与突破的目标对齐框架（Grove / Doerr） |
| BSC | Balanced Scorecard | 平衡计分卡 | Kaplan & Norton 提出的多维度结果与驱动指标平衡框架 |
| SLI / SLO | Service Level Indicator / Objective | 服务水平指标 / 目标 | Google SRE 量化维持型稳定性的水位与错误预算体系 |
| | Leading vs Lagging Indicator | 领先指标 vs 滞后指标 | 过程先导信号与最终真实结果指标的区分 |
| | Exploration vs Exploitation | 探索 vs 利用 | March (1991) 组织适应中寻找新机会与优化现有运行的张力 |

## 目标型（Achieve）vs 维持型（Maintain）

来自 [GORE / KAOS](../gore/README.md) 的形式化目标分类与组织管理中的「Change the Business vs Run the Business」，两类工作的方向设计截然不同：

| 维度 | 目标型 / 达成型（Achieve / Change） | 维持型 / 守线型（Maintain / Run） |
| --- | --- | --- |
| **本质** | 从当前状态推进到新的期望终态（有明确终点） | 把关键属性长期维持在安全/健康水位内（无终点） |
| **代表管理框架** | OKR、项目管理、Shape Up | SLI / SLO / Error Budget、SRE 巡检、SLA / 质量门禁 |
| **评价单位** | 里程碑、交付物、外部验收闭环、周期耗时 | 覆盖率、漏报率、水位健康时长、异常发现到恢复时长（MTTD/MTTR） |
| **典型失灵** | 进度停滞、假闭环（做了动作未达结果）、范围蔓延 | 假忙碌（每轮空写「无异常」但未扩大覆盖）、漏报、告警疲劳（Toil） |
| **两类衔接** | 交付完成后转入维持型守线 | 监测破线时触发「破线立项」，转化为一个有边界的达成型 Case |

## 指标配对与防失真（Counter-Metrics）

单看任何单一指标都会在优化压力下触发 **Goodhart's Law**（当指标成为目标时就不再是好指标）与 **Campbell's Law**（指标越被用于重大决策，越容易被扭曲）：

- **Balanced Scorecard（Kaplan & Norton 1992）**：避免只看单一滞后结果（如短期产出）或只看内部过程量，要求在最终结果、外部对象价值、内部流程效率与长期学习演进之间保持多维平衡。
- **Leading vs Lagging 配对**：
  - **滞后指标（Lagging）**反映真实结果（线上故障数、真实发布与读者反馈、对账准确结清），客观但反馈慢；
  - **领先指标（Leading）**反映可干预的早期信号（指令落账时延、检查覆盖率、规则净增厚度），反馈快但易被刷。
  - **铁律**：领先指标只能作为诊断线索，必须定期拿滞后结果回校准。
- **North Star + Guardrails 配对**：
  - 每个工作族最多定 **1–2 个不可伪造的一阶北极星**；
  - 必须配对 **安全/质量护栏**（如越权/假闭环 = 0）与 **系统熵/成本护栏**（如维护负担、人工救火次数、规则膨胀度），防止靠透支质量和制造新琐事来刷北极星。

## 组织运行的方向切换

借鉴 March（1991）与 SRE Error Budget 思路，组织优化不能永远停留在同一模式：

- **管道未通 / 水位失守**：优先保底线（堵漏单、建入口、修确定性故障），不追求锦上添花。
- **水位健康、结果卡住**：说明瓶颈不在协调或监控本身，而在具体工具能力或业务策略，应停止继续加流程规则。
- **水位健康、结果达标**：主动降低元级干预频率，把注意力让渡给新探索或保持健康空闲。

## 参考

- Robert S. Kaplan & David P. Norton (1992), *The Balanced Scorecard—Measures That Drive Performance* (Harvard Business Review)
- James G. March (1991), *Exploration and Exploitation in Organizational Learning* (Organization Science)
- John Doerr (2018), *Measure What Matters*（OKR）；Andrew S. Grove (1983), *High Output Management*
- Betsy Beyer et al. (2016), *Site Reliability Engineering*（Service Level Objectives, Error Budgets）
- Donald T. Campbell (1979), *Assessing the Impact of Planned Social Change*（Campbell's Law）
- 相关：[GORE / KAOS](../gore/README.md) · [Metareasoning](../metareasoning/README.md) · [Control Loop](../control/control-loop.md) · [Case Management & Process Mining](../case-management/README.md)
- 应用：[Meta Agent](../../design/agent/context/meta-agent.md) · [Agent Workflow Modeling](../../design/agent/context/workflow-modeling.md)
