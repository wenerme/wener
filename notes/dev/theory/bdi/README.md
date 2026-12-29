---
title: BDI
tags:
  - Theory
---

# BDI

- BDI (Belief–Desire–Intention) - Anand S. Rao & Michael P. Georgeff
  - 将理性 Agent 的内部状态分为信息态、动机态与承诺态，平衡长期执行的稳定性与环境变化时的重规划能力

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| BDI | Belief–Desire–Intention | 信念–愿望–意图 | 将内部状态分为信息态、动机态与承诺态 |
| PRS | Procedural Reasoning System | 过程推理系统 | BDI 经典执行运行时 |
| TMS | Truth Maintenance System | 真值维护系统 | 前提失效时自动回撤派生结论 |
| | Blind Commitment | 盲目承诺 | 坚持至目标达成才放弃 |
| | Single-minded Commitment | 专一承诺 | 达成或确认不可行时放弃 |
| | Open-minded Commitment | 开放承诺 | 达成、不可行或上层动机消失时重审 |
| | Bold Agent | 大胆型 Agent | 少重审，适合低变化率环境 |
| | Cautious Agent | 谨慎型 Agent | 勤重审，适合高变化率环境 |
| | Maintenance Goal | 维持型目标 | 偏离安全边界时主动触发恢复 |

## 三层语义

| 概念              | 状态类型 | 含义                           | 注意                                                                                      |
| ----------------- | -------- | ------------------------------ | ----------------------------------------------------------------------------------------- |
| Belief（信念）    | 信息态   | 对世界与自身状态的当前认识     | 信念 ≠ 客观事实，可能过时；可配合 TMS（Truth Maintenance System）在前提失效时回撤派生结论 |
| Desire（愿望）    | 动机态   | 希望达成的目标集合             | 愿望之间可能冲突或超出资源边界                                                            |
| Intention（意图） | 承诺态   | 已选定并承诺持续推进的行动方向 | 限制无休止重规划，提供执行连续性                                                          |

## PRS 执行模型（Rao & Georgeff 1995）

BDI 落地的经典运行时（Procedural Reasoning System）：

- Event Queue - 外部观测变化与内部子目标触发事件队列
- Plan Library - 预定义方案库，每条 Plan 包含 `Trigger`（触发事件）+ `Context Condition`（适用前提）+ `Body`（执行步骤/子目标）
- Intention Stack - 当前承诺执行的 Plan 实例栈，支持中断、挂起与恢复

## 承诺策略与重审频率

- 承诺策略（Rao & Georgeff 1991）
  - Blind Commitment - 坚持至目标达成才放弃
  - Single-minded Commitment - 坚持至目标达成，或确认已不可能实现时放弃
  - Open-minded Commitment - 坚持至目标达成、不可实现，或支撑该意图的上层动机消失时重审
- Bold vs Cautious Agent（Kinny & Georgeff 1991）
  - Bold - 大胆型：少重审，适合低变化率环境，节省规划开销
  - Cautious - 谨慎型：勤重审，适合高变化率环境（变化率 $\gamma$ 高），避免沿过期方案盲跑
- Maintenance Goals in BDI（Duff, Thangarajah & Harland 2014） - 在 BDI 架构中引入维持型目标，当监测条件偏离安全边界时主动触发恢复 Plan

## 承诺在执行中如何辨认

实现时可以把同一件事分开看。下表是工程观察方法，不从日志反推模型有心理状态。

| 观察 | 能说明什么 | 不能推出什么 |
| --- | --- | --- |
| 看到「某批文稿尚未审定」 | 对当前情况的信念，保留版本与时间，可能已过时 | 一定没人处理 |
| 团队希望及时出版 | 有值得追求的方向 | 谁已经承诺审这批稿 |
| 编辑接下今天的审定并预留时间 | 承诺有了资源与重审条件；若缺材料先找作者 | 已经开始或审完 |
| 编辑决定先审时效最短的一篇 | 为承诺选择了具体计划 | 首篇通过即全批完成 |
| 编辑交出审定意见 | 有可核执行结果 | 已经正式刊出 |

若审稿人临时不可用，先重审执行方案；若活动取消，再核原承诺是否仍有意义以及谁能撤销。**换计划、暂停执行和解除承诺是三种决定。** 仅在待办上填了角色名，还缺接受依据；若本来就有明确的持续职责，则不要求逐件补发确认消息。见[目标推理](../goal-reasoning/README.md)。

## 参考

- Anand S. Rao & Michael P. Georgeff (1991), Modeling Rational Agents within a BDI-Architecture (KR'91)
- Anand S. Rao & Michael P. Georgeff (1995), [BDI Agents: From Theory to Practice](https://cdn.aaai.org/ICMAS/1995/ICMAS95-042.pdf) (ICMAS-95)
- David Kinny & Michael P. Georgeff (1991), Commitment and Effectiveness of Situated Agents (IJCAI'91)
- Simon Duff, John Thangarajah & James Harland (2014), [Maintenance Goals in Intelligent Agents](https://onlinelibrary.wiley.com/doi/abs/10.1111/coin.12000) (Computational Intelligence, 30(1): 71–114)
- 案例解析：[Showcase](./showcase.md)
- 应用：[Agent Workflow Modeling](../../design/agent/context/workflow-modeling.md)
