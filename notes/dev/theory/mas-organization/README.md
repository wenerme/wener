---
title: MAS Organization
tags:
  - Theory
---

# MAS Organization

- Multi-Agent System (MAS) Organization - 多 Agent 组织理论
  - 将角色、群体结构、交互协议与规范约束独立于单个 Agent 的内部推理算法显式建模
  - 用于在个体自治与全局目标一致之间建立可演进的组织边界

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| MAS | Multi-Agent System | 多 Agent 系统 | 多智能体协作与组织研究领域 |
| | Gaia | Gaia 方法 | 面向角色与交互协议的 MAS 分析设计方法 |
| AGR | Agent / Group / Role | 执行者 / 分组 / 角色 | 以 Group 为通信硬边界的三元组织模型 |
| MOISE+ | Model of Organization for multI-agent SystEms | MOISE+ 模型 | 结构、功能、规范三维正交组织模型 |
| | Deontic Specification | 规范层 | 以 Permission / Obligation 绑定角色与任务 |
| JaCaMo | Jason + CArtAgO + MOISE | JaCaMo 框架 | BDI + 共享环境 + 组织规范的综合工程框架 |
| | Safety | 安全性 | 始终必须守住的红线约束 |
| | Liveness | 活性 | 在一定条件下持续推进直至终态 |

## 三种经典组织模型

| 模型                                      | 核心抽象                      | 关键机制                                                                                                                                       |
| ----------------------------------------- | ----------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| Gaia (Zambonelli / Jennings / Wooldridge) | 角色建模                      | Role = Responsibilities (Liveness + Safety) + Permissions + Activities + Protocols                                                             |
| AGR (Ferber / Gutknecht)                  | Agent / Group / Role 三元解耦 | Group 是通信与可见性硬边界，Agent 仅在同一 Group 内按角色协议交互；一个 Agent 可同时扮演多角色                                                 |
| MOISE+ (Hübner / Sichman / Boissier)      | 三维正交组织建模              | Structural（角色/组/继承与权限链）· Functional（全局目标/Social Scheme/Mission）· Deontic（以 Permission / Obligation 将 Role 绑定到 Mission） |

- 规范扩展：经典 MOISE+ 的 Deontic 层只含 Permission 与 Obligation；Prohibition（禁止）及惩罚制裁见于后续规范扩展（如 N-MOISE+）
- 工程框架参考：JaCaMo = Jason（[BDI](../bdi/README.md) 推理）+ CArtAgO（共享环境/Artifact）+ MOISE（组织与规范层）

## 角色要素分离

- Capability - 能力：技术上可调用的工具或动作
- Permission - 权限：当前委托下允许执行的动作范围
- Obligation - 义务：已承接、必须持续推进到终态的责任
- Safety - 安全性：始终必须守住的约束（不越权、不超预算）
- Liveness - 活性：在一定条件下必须持续推进直至达成、取消或显式阻塞

:::caution
只守 Safety 不推 Liveness 会导致系统静默停滞；只推 Liveness 不守 Safety 会导致越权与失控。
:::

## 参考

- Zambonelli, Jennings & Wooldridge (2003), [Developing Multiagent Systems: The Gaia Methodology](https://www.cs.ox.ac.uk/people/michael.wooldridge/pubs/tosem2003.pdf) (ACM TOSEM)
- Jacques Ferber, Olivier Gutknecht & Fabien Michel (2004), [From Agents to Organizations: An Organizational View of Multi-Agent Systems](https://www.lirmm.fr/~fmichel/publi/pdfs/ferber04ocmas.pdf) (AGR)
- Jomi Fred Hübner, Jaime Simão Sichman & Olivier Boissier (2002), MOISE+: Towards a Structural, Functional, and Deontic Model for MAS Organization (AAMAS'02)
- Jomi Fred Hübner, Jaime Simão Sichman & Olivier Boissier (2007), Developing Organised Multi-Agent Systems Using the MOISE+ Model: Programming Issues at the System and Agent Levels (IJAOSE)
- 案例解析：[Showcase](./showcase.md)
- 应用：[Agent Role Modeling](../../design/agent/context/role-modeling.md)
