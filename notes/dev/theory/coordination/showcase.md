---
title: Coordination Theory 案例解析
tags:
  - Theory
  - Showcase
---

# Coordination Theory 案例解析

- 理论原文：[Coordination Theory](./README.md)

## 案例一：核实 Agent 退出后，协商 Agent 还在跟卖家砍价（Joint Intentions）

多角色并行采购同一台显示器时，如果各自只维护局部会话状态、缺少共同结束协议，就会出现典型脱节：

```mermaid
sequenceDiagram
    participant Lead as 采购负责人
    participant Verify as 核实 Agent
    participant Comm as 协商 Agent
    participant Case as 共享 Case 文档

    Note over Verify,Comm: 缺少 Joint Intentions（反例）
    Verify->>Verify: 发现候选 A 已售出，直接结束会话
    Comm->>Comm: 浑然不知，继续向卖家发砍价消息
    Lead->>Lead: 持续空等核实结果

    Note over Lead,Case: 有 Joint Intentions + Stigmergy（正例）
    Verify->>Case: 写入证据（商品已下架）与建议
    Verify->>Lead: 通知目标前提失效（同步 Mutual Belief）
    Lead->>Case: 更新候选 A 为失效，切换至候选 B
    Lead->>Comm: 通知终止 A 的沟通，转而联系 B
```

- **共同结束是协作动作，不是静默退出**：发现目标达成、已售出或取消的一方，有义务同步更新共享事实并通知受影响的协作者，终止下游无效动作。

## 案例二：四种依赖与对应协调机制

无需把所有协作都路由给单一管理节点，先看依赖类型，再选最轻量的协调机制（Malone & Crowston）：

| 依赖类型 | 采购 / 工程场景 | 合适机制 | 避免的做法 |
| --- | --- | --- | --- |
| Shared Resources（共享资源） | 多个采购争抢同一月度预算；多个 Agent 改同一代码仓 | 预算预留、配额、独立 Git worktree | 不声明占用直接并发覆盖 |
| Producer / Consumer（产出依赖） | 协商需要核实结论；代码审查需要构建与测试产物 | 约定交付物（handoff 报告）、状态变更通知 | 靠反复发消息催问「好了没」 |
| Simultaneity（时间依赖） | 同城面交约时间；多服务按发布窗口协同上线 | 显式排期、`next_check`、超时重排 | 无截止时间地无限挂起 |
| Task / Subtask（整体与部分） | 核实、议价、验机分别完成后判断采购是否收口 | 指定唯一总承接者做验收整合 | 各自宣称完成、没人核对总目标 |

## 案例三：i\* 外部依赖脆弱点与 Stigmergy

- **i\* 外部依赖**：买方依赖卖家提供真机实拍，卖家依赖买方及时拍板，交付依赖快递时效。外部参与者有独立目标，不保证按时响应。协调状态里除了写「我在做什么」，必须显式记录 **「在等谁、谁在等我、超时会影响什么」**。
- **Stigmergy（共享制品协同）**：把候选参数、已问问题、待核实项、等待对象统一沉淀在共享 Case 文档里，各角色按约定读取并追加自己的报告，远比在群里来回转发几十条对话更低噪音、更抗会话重启。

## 自检

- 某任务发消息给了对应 Agent 却没人推进：对照 Contract Net 区分「已公告 / 已送达 / 已授标承接」，送达消息不等于建立责任绑定，必须有显式认领与总承接人。
