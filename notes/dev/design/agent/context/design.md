---
title: Design
---

# Design Context

- 达成型工作
  - 例如: 研发交付、对账、内容发布
  - 关注: 外部验收闭环 + 停留时长
- 维持型工作
  - 例如: SRE 巡检、持续测试、环境维护
  - 关注: 覆盖游标 + 漏报率 + 破线转 Case 闭环
- 高风险代理工作
  - 例如: 交易、对客、财务、生产变更
  - 关注: 不可逆越权

| role         | for                              |
| ------------ | -------------------------------- |
| ops          | 操作、运维、运营                 |
| reviewer     | 审核                             |
| dev          | 开发                             |
| mgr          | 管理、编排                       |
| orchestrator | 编排                             |
| research     | 研究                             |
| editor       | 编辑                             |
| observe      | 观察                             |
| main         | 主要、默认、ops                  |
| meta         | 改进工作方式                     |
| chore        | 杂事                             |
| hunt         | 发现问题                         |
| steward      | 管家、调度、编排、协调           |
| agent        | 代理、助手                       |
| cron         | 定时任务、周期                   |
| routine      | 日常任务、周期、检查、核对、记录 |
| patrol       | 巡检、周期、发现、转交           |
| tester       | 测试                             |
| watch        | Watch Dog, 持续推进              |
| maintainer   | 维护、判断、修复、验证           |
| decide       | 决策判断                         |
| scheduler    | 决策判断                         |
| delivery     | 制作、交付内容                   |
| sales        | 销售、客户维护                   |
| sourcing     | 买方采购、寻货                   |
| creative     | 商品素材、图片、文案制作         |

- ops - 日常经营、客户沟通、需求挖掘、售前销售、持续跟进
- research - 每周选品、跟踪时事、发现商机、验证服务交付能力
- meta - 检查经营效果、客户需求满足情况、选品质量及协作方式，持续改进

| domain     | for                |
| ---------- | ------------------ |
| ui         | 前端、组件、基础   |
| auth       | authz, authn, rbac |
| fix        | 修复、adhoc fix    |
| service    | 服务               |
| agent      |                    |
| cli        | 命令行, AgentDX    |
| secrets    | 密钥、安全、Vault  |
| mcp        |                    |
| foundation | 基础底层框架       |
| build      | 构建               |
| workflow   | 工作流             |
| channel    | 渠道、事件、通讯   |
| resource   | 底层资源           |
| o11y       | 可观测             |
| crm        | 客户关系管理       |
| csm        | 客户维护           |
| db         | schema migration   |
| harness    |                    |
| compliance | 合规               |
| security   | 安全               |
| infra      | 基础设施           |

| specialist   | for                |
| ------------ | ------------------ |
| reviewer     |                    |
| observe      |                    |
| hunt         |                    |
| release prep | 发布准备、发布检查 |
| release      | 发布               |

- specialist
  - 公共职能
- 一个 Project 下会有 N 个 Role, M 个 Domain
- 可能存在水平或者横向的穿插交互
- 基于本地文件系统方式来协作

| 概念      | 回答的问题                     |
| --------- | ------------------------------ |
| Context   | 我在哪个持续工作范围内？       |
| Role      | 我承担什么职责？               |
| Goal      | 我要达到什么结果？             |
| Task      | 为了达到结果，目前需要做什么？ |
| Skill     | 具体怎么做？                   |
| Schedule  | 什么时候唤醒我？               |
| Routine   | 每次唤醒后如何判断和推进？     |
| Scorecard | 实际取得了什么结果？           |
| Meta      | 是否在正确推进，是否需要纠偏？ |

```text
Mission                  长期使命
   │
   ├── Objective         阶段目标
   │     │
   │     ├── Daily Goal  每日目标
   │     │     │
   │     │     └── Task  具体执行
   │     │
   │     └── Project     专项建设
   │
   └── Standing Goals    持续性责任
```

| 类型                      | 例子                       | 如何评价                     |
| ------------------------- | -------------------------- | ---------------------------- |
| Delivery Goal 交付目标    | 发布三篇笔记、完成十篇稿件 | 看实际完成数量和质量         |
| Outcome Goal 经营目标     | 阅读量增长、成交、收入     | 看结果、趋势和有效尝试       |
| Service Goal 服务目标     | 新询单及时答复、到期履约   | 看符合条件的事件是否得到处理 |
| Improvement Goal 改善目标 | 恢复发布能力、改善商品展示 | 看实际问题是否得到解决       |
| Exploration Goal 探索目标 | 验证一种新的变现模式       | 看是否获得足以支持决策的证据 |

| 字段        | 含义                         |
| ----------- | ---------------------------- |
| Goal        | 希望达到的结果               |
| Owner       | 对结果负责的角色             |
| Target      | 目标值或完成条件             |
| Deadline    | 截止时间                     |
| Priority    | 与其他目标冲突时的优先级     |
| Acceptance  | 如何确认完成                 |
| Progress    | 已验证的实际进展             |
| Forecast    | 按当前状态是否能按时完成     |
| Next Action | 下一步最有价值的行动         |
| Blocker     | 当前未解决的阻塞             |
| Recovery    | 无法按原计划完成时的恢复路径 |

## Meta Agent

- 负责怎么观测设计的Agent
- 负责和人来沟通交流纠正的会话
- skills
  - meta-agent-guide

metrics

- 救火次数 - 人为干预
- 规则产出 - AGENTS.md / SKILL.md / patterns / tools
- 实际交付

## Orchestrator Agent

- 负责编排的会话
- 负责维护各个 Case Agent 的协作
- 星形组织的中心
- skills
  - orchestrator-guide

## Steward Agent

- 管家
- 某个领域的持续推进
- 因为 Orchestrator 可能会 Lost focus
- 某个领域或者某个目标需要持续的去跟踪推进才更可能出结果
- skills
  - steward-guide
  - DOMAIN-steward-guide

## Case Agent

- 具体某件事的工作会话
- 主要负责具体事情推进
- skills
  - dev-guide

# FAQ

## role vs domain

- Domain
  - 接近一个 Topic
  - 一个 Domain 下依然可以有一组 role
- Role
  - 单个会话的责任维度
  - 多个 Role 组成一组 Agent
  - 一组 Agent 可以负责一个更大的 Topic

## Orchestrator vs Steward

- 从小规模星形（Orchestrator → Case）演化为分层/联邦（Orchestrator → Steward → Case）
