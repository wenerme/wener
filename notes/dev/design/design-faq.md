---
tags:
  - Design
  - FAQ
---

# Design FAQ

## Case 的几种含义 {#case}

「Case」在不同领域指不同的东西。设计 Agent Context 时，下面几种会同时出现，混用会让跟踪表膨胀、经验提炼不出来。

| 含义                     | 来源                                                       | 回答什么                             | 生命周期                       | 例子                                                                                  |
| ------------------------ | ---------------------------------------------------------- | ------------------------------------ | ------------------------------ | ------------------------------------------------------------------------------------- |
| 工作项 Work Item / Issue | 任务管理（Linear、Jira）                                   | 谁在做、到哪一步、在等什么           | 开 → 关                        | Linear issue、`ai_context_item`、看板一行                                             |
| 业务 Case                | Case Management（CMMN、ACM）、客服工单、法律案件、医疗病例 | 这件事为什么存在、证据、判断、下一步 | 开 → 关，带完整档案            | 一张客诉、一次故障调查、一个待答的知乎题                                              |
| 经验案例 Experience      | Case-Based Reasoning（CBR）                                | 下次遇到类似问题，能复用什么         | 有足够结果证据时产生，长期保留 | 「12-08 v3 安装验收：先核构建 SHA 与单文件摘要，再跑叶子 --help；只适用于单文件分发」 |
| 测试用例 Test Case       | 软件测试                                                   | 给定输入，期望什么输出               | 随被测对象                     | `it('...')`                                                                           |
| 用例 Use Case            | 需求工程（UML）                                            | 用户怎样使用系统达成目标             | 随需求                         | 「用户导出对话」                                                                      |

前三种在 Agent Context 里最常一起出现：

- **工作项**回答谁负责、到哪、在等什么；业务 Case 可以直接在 frontmatter 里携带这些字段
- **业务 Case**保存需要持续恢复的事实、判断与过程；一次性小事不需要 Case，一个 Case 内也可以有多个独立承诺的工作项
- **经验案例**是可供以后检索的一段具体经验：哪一次、什么条件、做了什么、结果如何。它保留改变判断的过程，不复制流水账；概括成规则已是 Pattern

三者是三种用途，不是依次升级的三级实体。

```text
工作状态 ◀──同一份记录可兼任──▶ 业务 Case 档案 ──某个片段有结果证据──▶ 经验案例 ──多例同机制──▶ Pattern
```

### 为什么要分开

- 跟踪表里混入证据和过程，Agent 每轮都要读完；状态与档案分开，每轮只扫状态，按需读证据
- 经验埋在进行中的 Case 里，没有被提炼和检索的时机。CBR 的 Swamping / Utility Problem 指案例库增大后检索成本侵蚀复用收益，是另一层问题，不等同于跟踪表变长
- 业务 Case 的「相似」看的是当前怎么推进，经验案例的「相似」看的是影响判断的前提条件，两者检索方式不同

### 业务 Case 与 CBR 的 case

CBR 文献里，_new case_ 指待解决的新问题，保留到案例库的 case 才是「问题 + 解法 + 结果」，也可以带解释、推理路径和失败经验。业务 Case 是正在处理的一件事。一个业务 Case 可以在处理中或关闭时产出零份、一份或多份经验，不要求每个 Case 都产出，按以后的检索与复用价值选择。

### Case 与 Topic

Topic 是长期关注的主题，跨渠道、跨时间串联多个 Case，也可以归档、合并或退出关注。Case 有起点和收敛终点。长期职责（例如运营一个账号、维护一个服务）由角色承担，以 Topic 组织持续关注与知识，以有边界的 Case 推进具体事项；只建一个 Topic 而没有承担结果的角色，只有信息组织，没有责任。把长期职责写成一个永不关闭的 Case，会让「完成」失去意义。

### CMMN 与 Workflow

- 流程建模（BPMN）更常以活动与控制流组织重复执行；它也有不要求固定顺序的 Ad-Hoc Sub-Process
- Case 建模（CMMN）更突出个案资料（Case File）、条件（Sentry）和运行时选择（裁量任务）；它也包含预定义任务，并能通过 ProcessTask 调用业务流程

两者不是「步骤固定 / 不固定」的二分，可以结合。长期、多依赖、需要按证据调整路径的 Agent 事项，更多用到 Case 建模的个案资料与条件。

### 参考

- [Agent Work Tracking](./agent/context/work-tracking.md) - 工作项、Case、经验案例的最小字段与状态
- [Agent Workflow Modeling](./agent/context/workflow-modeling.md) - Case 契约与维持型目标转 Case
- [Agent Context Design](./agent/context/README.md) - Case、Topic、Decision、Pattern 的知识漏斗
- [Case-Based Reasoning](../theory/cbr/README.md) - 4R 循环与案例库维护
- [OMG CMMN](https://www.omg.org/cmmn/) · [OMG BPMN](https://www.omg.org/bpmn/)
- Aamodt & Plaza (1994)，new case 与 retained case 的区分；Smyth & Keane (1995)，Swamping / Utility Problem
