---
title: GORE / KAOS
tags:
  - Theory
---

# GORE / KAOS

- GORE - Goal-Oriented Requirements Engineering - 目标导向需求工程
  - 从希望成立的 Goal 出发，经分解、障碍分析与责任分配，推导系统需求与环境假设
- KAOS - Keep All Objects Satisfied / Knowledge Acquisition in autOmated Specification
  - GORE 最具代表性的形式化框架（Axel van Lamsweerde 等），统一建模目标、对象、责任与操作
- 同属 GORE 的早期依赖分析框架：[i\*](../coordination/README.md)
- 参与者（Agent）可以是软件组件、人、硬件设备或 LLM Agent

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| GORE | Goal-Oriented Requirements Engineering | 目标导向需求工程 | 从目标出发经分解、障碍分析与责任分配推导需求 |
| KAOS | Knowledge Acquisition in autOmated Specification | KAOS 框架 | 目标导向形式化建模框架（原始缩写） |
| KAOS | Keep All Objects Satisfied | KAOS 框架 | 目标导向形式化建模框架（后补释义） |
| | AND-refinement | 与分解 | 一组子目标联合充分支撑父目标 |
| | OR-refinement | 或分解 | 备选实现路径，择一满足 |
| | Softgoal | 软目标 | 无二元判定标准的非功能质量目标 |
| | Requirement | 系统需求 | 分配到单个软件/Agent 上的子目标 |
| | Expectation | 环境期望 | 分配到外部环境/人类上的子目标（又称 Assumption） |
| | Obstacle | 障碍 | 阻碍目标成立的反条件或异常情况 |

## KAOS 核心概念

| 概念                     | 含义                                    | 说明                                   |
| ------------------------ | --------------------------------------- | -------------------------------------- |
| Goal                     | 跨多个参与者共同实现的目标状态          | 高层意图与验收基准                     |
| Softgoal                 | 无二元判定标准的非功能质量目标          | 用于在多个 OR 备选方案之间权衡择优     |
| Requirement              | 经责任分配落到单个软件/Agent 上的子目标 | 系统自身必须保证满足的约束             |
| Expectation (Assumption) | 经责任分配落到外部环境/人类上的子目标   | 系统无法控制、只能依赖的前提           |
| Domain Property ($D$)    | 领域内客观成立的物理/业务规律           | 支撑目标推导的背景事实                 |
| Operation                | 原子状态转换动作                        | 实现叶节点 Requirement 的操作手段      |
| Obstacle                 | 阻碍目标成立的反条件或异常情况          | 设计阶段前置枚举，用于规避、缓解或退出 |

## 三个分析方向

- Why - 向上追问更高层目标，防止把过时实现方案固化成需求
- How / How else - 向下分解子目标与备选路径
  - AND-refinement - 一组子目标联合支撑父目标（表达充分推导，不隐含执行顺序）
  - OR-refinement - 备选实现路径，择一满足即可
- Obstacle Analysis - 反向推导使目标失效的条件，前置设计恢复、补偿或退出路径

## AND 分解的三项形式化准则

$$
D \land G_1 \land G_2 \land \cdots \land G_n \Rightarrow G
$$

- Completeness - 充分性：子目标 $G_1 \dots G_n$ 结合领域性质与假设 $D$ 足以推出 $G$（单向蕴含，非充要）
- Consistency - 一致性：$D \land G_1 \land \cdots \land G_n$ 不自相矛盾
- Minimality - 最小性：去掉任一 $G_i$ 后推导不再成立，无冗余子目标

## 四种时序目标模式

| 模式     | 语义               | 工程对应              |
| -------- | ------------------ | --------------------- |
| Achieve  | 某状态最终成立     | 一次性交付任务 / Case |
| Cease    | 某状态最终停止     | 止损、关停、清理      |
| Maintain | 某状态持续成立     | 长期巡检、SLA 守护    |
| Avoid    | 某危险状态永不发生 | Safety 红线约束       |

## 参考

- Axel van Lamsweerde (2001), [Goal-Oriented Requirements Engineering: A Guided Tour](https://webperso.info.ucl.ac.be/~avl/files/RE01.pdf) (RE'01)
- Axel van Lamsweerde & Emmanuel Letier (2000), [Handling Obstacles in Goal-Oriented Requirements Engineering](https://webperso.info.ucl.ac.be/~avl/files/TSE-Obstacles.pdf) (IEEE TSE)
- 案例解析：[Showcase](./showcase.md)
- 应用：[Agent Workflow Modeling](../../design/agent/context/workflow-modeling.md)
