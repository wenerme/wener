---
title: Coordination Theory
tags:
  - Theory
---

# Coordination Theory

- Coordination Theory - 协调理论（Thomas W. Malone & Kevin Crowston, 1994）
  - 核心定义：协调 = 管理活动之间的依赖关系（Managing dependencies between activities）
  - 不同依赖对应不同协调机制，无需将全部协作集中到单一管理节点

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| | Coordination | 协调 | 管理活动之间的依赖关系 |
| | Stigmergy | 迹发协同 | 经由共享环境制品间接协作 |
| i\* | Distributed Intentionality | 战略依赖框架 | 分析参与者间目标/任务/资源依赖与脆弱性 |
| SD | Strategic Dependency Model | 战略依赖模型 | i\* 核心建模视图 |
| CNP | Contract Net Protocol | 合同网协议 | 公告 → 投标 → 授标 → 回报 |
| | Joint Intentions | 共同意图 | 团队协作与共同结束理论 |
| JPG | Joint Persistent Goal | 共同持久目标 | 团队共同持有的持久化目标 |
| | Mutual Belief | 共同信念 | 成员间同步达成的共享认知 |

## 依赖分类与协调机制（Malone & Crowston）

| 依赖类型                        | 含义                                     | 常见协调机制                     |
| ------------------------------- | ---------------------------------------- | -------------------------------- |
| Shared Resources（共享资源）    | 多活动竞争同一预算、配额、文件或执行槽位 | 优先级、配额、锁、预留与释放     |
| Producer / Consumer（产出依赖） | 下游依赖上游产出、可用性与通知           | 交付契约、状态机、队列、订阅通知 |
| Simultaneity（时间依赖）        | 多个活动需在特定时间窗口同步             | 排期、等待条件、超时重排         |
| Task / Subtask（整体与部分）    | 子任务完成后需整合验证整体目标           | 目标分解、总承接者验收与汇总     |

## 间接协同：Stigmergy 与 Shared Artifact / Blackboard

- Stigmergy - 迹发协同（Grassé 1959）：多个主体通过读写共享环境中的持久化制品（Artifact）间接协调，无需频繁点对点发消息
- Blackboard / Shared Workspace（如 CArtAgO Artifact、共享文件系统与 Case 文档） - 共享对象保存事实、状态与中间产物，协作者观察制品变化并按约定追加结果

## 依赖脆弱性：i\* 框架（Eric Yu）

- 从参与者之间的 Goal / Task / Resource / Softgoal 依赖分析战略关系（Strategic Dependency Model）
- 依赖外部参与者扩展自身能力，同时引入脆弱点（Vulnerability）：外部主体拥有独立目标与约束，不保证按预期响应
- 协调状态除记录“自己在做什么”，还需记录“在等谁、谁在等我、超时或违约影响范围”

## 任务分配：Contract Net Protocol（Reid Smith 1980）

- 分布式任务双向撮合协议：`Announcement（任务公告）-> Bid（候选响应）-> Award（委派授标）-> Report（结果回传）`
- 支持多层转包（Subcontracting），通过显式授标建立供给方与执行方的责任绑定

## 共同意图：Joint Intentions（Levesque, Cohen & Nunes 1990）

- 核心形式化概念：JPG（Joint Persistent Goal，共同持久目标）与 Mutual Belief（共同信念）
- 共同结束义务：团队任一成员获知目标已达成、已不可能实现或前提失效时，有义务同步更新共同信念，通知受影响成员并终止已无意义的下游动作

## 参考

- Thomas W. Malone & Kevin Crowston (1994), [The Interdisciplinary Study of Coordination](https://crowston.syr.edu/sites/crowston.syr.edu/files/acmcs94.pdf) (ACM Computing Surveys)
- Eric Yu, John Mylopoulos & Yves Lespérance (1996), [AI Models for Business Process Reengineering](https://www.cs.utoronto.ca/~eric/ieeeexp/ieeeexp2.html) (IEEE Expert)
- Eric Yu (1997), Towards Modelling and Reasoning Support for Early-Phase Requirements Engineering (RE'97, i\*)
- Reid G. Smith (1980), [The Contract Net Protocol: High-Level Communication and Control in a Distributed Problem Solver](https://reidgsmith.com/The_Contract_Net_Protocol_Dec-1980.pdf) (IEEE TC)
- Hector J. Levesque, Philip R. Cohen & José H. T. Nunes (1990), [On Acting Together](https://cdn.aaai.org/AAAI/1990/AAAI90-014.pdf) (AAAI-90)
- Philip R. Cohen & Hector J. Levesque (1991), Teamwork (Noûs)
- 案例解析：[Showcase](./showcase.md)
- 应用：[Agent Workflow Modeling](../../design/agent/context/workflow-modeling.md)
