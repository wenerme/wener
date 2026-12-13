---
title: Modularity
tags:
  - Theory
---

# Modularity

- Modularity & Information Hiding - 模块化与信息隐藏（David L. Parnas, 1972）
  - 模块本质是责任分配（Work Assignment），围绕困难或易变的设计决策（Secret）划定边界
  - 目标是将单点设计变化的影响隔离在单个模块内部

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| | Modularity | 模块化 | 按责任分配划定系统边界 |
| | Information Hiding | 信息隐藏 | 封装易变实现决策 |
| | Secret | 模块秘密 | 由单一模块独占封装的易变决策 |
| | Uses Hierarchy | 依赖层级 | 无环运行依赖，支持按子集构建与验证 |
| | Near-Decomposability | 近可分解性 | 子系统内部强交互、外部弱耦合 |
| | Conway's Law | 康威定律 | 模块边界趋同于组织沟通结构 |

## 分解准则对比

| 维度     | 按执行流程分解（Flowchart）  | 按信息隐藏 / Secret 分解（Parnas） |
| -------- | ---------------------------- | ---------------------------------- |
| 切分依据 | 步骤先后顺序（A -> B -> C）  | 易变决策、数据结构、外部接口       |
| 变化影响 | 任一底层假设变更波及整条链路 | 变更隔离在持有该 Secret 的模块内   |
| 跨界交换 | 需跨步骤反复传递内部表示     | 仅通过稳定接口交换契约与结论       |
| 适用场景 | 一次性脚本或固定流水线       | 长期演进的软件模块与职责单元       |

## 延伸概念

- Secret - 秘密：每个模块明确封装一类可能独立变化的决策（数据格式、外部协议、判断启发式）
- Uses Hierarchy（Parnas 1979） - 模块间“运行依赖关系”应形成无环层级，使系统可按子集渐进构建与验证
- Near-Decomposability（Simon 1962） - 复杂系统呈近可分解结构：子系统内部交互远密于子系统之间，短期可独立演进，长期仅通过聚合量互相影响
- Conway's Law - 系统模块边界与承担责任的组织通信结构趋于同构

## 信息隐藏 vs 可审查性

- 封装对象是内部实现细节（检索命令、临时草稿、重试过程）
- 对下游决策有影响的结论依据、未核实假设、适用范围与对外承诺仍需显式暴露

## 参考

- David L. Parnas (1972), [On the Criteria To Be Used in Decomposing Systems into Modules](https://john.cs.olemiss.edu/~hcc/csci658/notes/localcopy/Parnas_Criteria_Decomposing.pdf) (CACM)
- David L. Parnas (1979), Designing Software for Ease of Extension and Contraction (IEEE TSE)
- 相关：[Bounded Rationality](../bounded-rationality/README.md) · [MAS Organization](../mas-organization/README.md)
- 案例解析：[Showcase](./showcase.md)
- 应用：[Agent Role Modeling](../../design/agent/context/role-modeling.md)
