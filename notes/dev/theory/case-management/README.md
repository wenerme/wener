---
title: Case Management & Process Mining
tags:
  - Theory
---

# Case Management & Process Mining

- 面向非结构化知识工作的事项建模与运行诊断：结合 **CMMN / Adaptive Case Management**（个案状态与条件驱动）、**Process Mining**（基于真实日志的一致性与停滞检测），以及 **SRE / Linear / Shape Up** 的工程化工作跟踪实践

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| CMMN | Case Management Model and Notation | 案例管理建模与标记法 | OMG 面向知识工作与事件驱动个案的标准 |
| ACM | Adaptive Case Management | 自适应案例管理 | 允许运行时按证据动态调整路径的案例管理范式 |
| | Case File | 案卷 | 围绕单个个案持续累积的共享状态、文档与证据集合 |
| | Sentry | 哨兵 | 由事件与条件组成的准入（Entry）或退出（Exit）触发器 |
| | Discretionary Task | 裁量任务 | 运行时由执行者按情境动态决定是否派生的任务 |
| | Conformance Checking | 一致性检查 | 将实际事件日志与预期模型对照，识别停滞、返工与偏离 |
| | Sojourn Time | 停留时长 | 个案在某个非终态节点滞留的时间 |
| | Symptom-based Alerting | 症状导向告警 | 基于端到端结果退化而非中间过程指标触发告警 |

## CMMN / ACM 与 BPMN 的互补

知识工作（排障、研发交付、审核运营）的路径难以提前写死为固定控制流，CMMN 与 BPMN 侧重点不同但可组合使用：

| 维度 | BPMN（流程建模） | CMMN / ACM（案例建模） |
| --- | --- | --- |
| 驱动方式 | 活动与控制流顺序为主 | 个案资料（Case File）与事件/条件（Sentry）为主 |
| 运行时弹性 | 偏向预定义路径（亦含 Ad-Hoc Sub-Process） | 天然支持运行时按证据选择与派生 Discretionary Task |
| 适用工作 | 步骤稳定、高重复、边界清晰的常规流 | 长周期、多依赖、需人工/Agent 持续判断的非确定性事项 |

- **Case File** 将分散在短生命周期会话中的事实收敛到持久共享对象。
- **Sentry** 定义清晰的唤醒与结案条件，避免依赖人工凭记忆轮询。
- **Discretionary Task** 允许主责角色动态拆出临时子任务，但须配套预算上限防止无限展开。

## Process Mining 与运行异常诊断（van der Aalst）

流程挖掘从真实事件日志（Event Log）而非主观汇报出发，通过一致性检查识别三类典型异常：

| 异常类型 | 日志特征 | 工程含义 |
| --- | --- | --- |
| **Stuck（停滞）** | 非终态节点的停留时长（Sojourn Time）超过历史分位数（如 P90/P95）或阶段窗口 | 事项卡住、等待超期或名义活跃但无实质推进 |
| **Rework（返工）** | 短窗口内出现活动自环（`A → A`）或乒乓往返（`A → B → A`）且关键状态未迁移 | 反复打回、交接口径不清或排查陷入死循环 |
| **Deviation（偏离）** | 跳过必经节点、乱序执行或出现未定义状态跃迁 | 绕过门禁、规则失效或出现未建模的新变体 |

### 时序检测的前瞻验证原则（Tatbul et al. 2018）

验证停滞/异常检测规则时，不能用设计规则的同一批历史样本自证有效：

- **严格时间切分**：按时间顺序切分开发窗口与留出盲测窗口，禁止随机打乱防止未来信息泄漏。
- **事件级（Episode）计量**：同一事项连续多轮卡住记为 1 次持续事件，避免单次轮询重复计数扭曲指标。
- **分层抽样核验**：全量复核告警样本，同时对未告警样本按临近阈值灰区与普通区分层抽样，避免漏报被海量正常样本淹没。
- **精度与召回权衡**：人工带宽紧张时优先控假阳性（减 toil）；高损场景（资金对账、生产故障）优先保召回。

## 现代工程工作系统实践

| 来源 | 核心做法 | 对 Agent 工作系统的启示 |
| --- | --- | --- |
| **Google SRE** | 基于症状（Symptom）而非原因告警；告警必须紧迫、真实且可行动；把消除 Toil 定为硬约束 | 不以活动量或日志长度告警，聚焦「持续运行但结果/外部产物停滞」；低价值提醒本身就是 toil |
| **Linear Method** | 固定少量标准化状态类别；用独立 Triage 队列隔离未承接噪音；超期无动态自动清理 | 避免过度自定义状态破坏跨团队可比性；区分「未承接噪音」与「已承诺队列」 |
| **Shape Up** | Appetite（预算/周期封顶）替代精确工时预估；不养永久 Backlog；周期性 Cooldown 冷静期 | 用 Token/轮次/日历熔断止损；用冷静期集中做规则剪枝、稳定性修复与复盘 |

## 参考

- OMG, [Case Management Model and Notation (CMMN)](https://www.omg.org/cmmn/) · [Business Process Model and Notation (BPMN)](https://www.omg.org/bpmn/)
- Wil van der Aalst (2016), *Process Mining: Data Science in Action*（见 [processmining.org](https://processmining.org)）
- Nesime Tatbul et al. (2018), *Precision and Recall for Time Series* (NeurIPS 2018)
- Betsy Beyer et al. (2016), *Site Reliability Engineering*（Monitoring Distributed Systems, Practical Alerting, Eliminating Toil）
- Ryan Singer (2019), *Shape Up: Stop Running in Circles and Ship Work that Matters*
- 相关：[Case-Based Reasoning](../cbr/README.md) · [Coordination Theory](../coordination/README.md) · [Process Engineering & Tailoring](../process-engineering/README.md)
- 应用：[Agent Work Tracking](../../design/agent/context/work-tracking.md) · [Agent Workflow Modeling](../../design/agent/context/workflow-modeling.md) · [Design FAQ - Case 的几种含义](../../design/design-faq.md#case)
