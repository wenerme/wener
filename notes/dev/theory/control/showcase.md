---
title: Control Loop 案例解析
tags:
  - Theory
  - Showcase
---

# Control Loop 案例解析

- 理论原文：[控制理论](./README.md) · [控制回路](./control-loop.md) · [PID 控制器](./pid.md)

## 案例一：服务运维与 Agent 值守（MAPE-K + 三尺度调整）

一个在线 API 服务由值守 Agent 持续守护延迟与错误率。把 MAPE-K 闭环与 Kramer & Magee / Argyris 的三尺度调整叠在一起，能清楚区分「当下怎么修」「规则怎么改」「目标要不要变」：

```mermaid
flowchart TD
    Goal["期望状态: P99 < 200ms / 成本预算"] --> P["Plan: 选择动作或升级"]
    Env["真实服务与外部世界"] --> M["Monitor: 指标、日志、外部验收观测"]
    M --> A["Analyze: 对比 Desired vs Observed"]
    A --> P
    P --> E["Execute: 切流、扩容、修复变更"]
    E --> Env

    A -->|"尺度 1: Component Control"| L1["即时纠偏: 单次超时 -> 重试/切备用节点"]
    A -->|"尺度 2: Single-loop / Change"| L2["策略调整: 本周同类超时 5 次 -> 改熔断阈值与过滤规则"]
    A -->|"尺度 3: Double-loop / Goal"| L3["目标重审: 业务转向离线批处理 -> 放宽延迟 SLA，由人拍板"]
    L2 -.更新.-> K["共享 Knowledge: 规则/Pattern/基线"]
    L3 -.更新.-> Goal
    K --> A
```

### 行动成功 ≠ 目标达成

| 场景 | 动作执行成功（Actuator 回执） | 目标真实达成（Monitor 观测） |
| --- | --- | --- |
| 空调温控 | 压缩机已通电启动 | 温度传感器测得室温降至 24°C |
| 服务值守 | 扩容命令返回 `200 OK` | 新实例就绪且 P99 延迟回落到 200ms 内 |
| 二手采购 | 付款消息与订单提交成功 | 实物到货、通电点亮且坏点检测通过 |
| 内容发布 | 帖子调用接口发布成功 | 读者真实讨论质量达标、无重大事实勘误 |

只凭执行器返回「成功」就关闭任务，等价于开环控制（Open-loop），环境偏差会被彻底忽略。

## 案例二：Level-triggered vs Edge-triggered 与防振荡

设想目标副本数 `Desired = 3`，需要应对实例崩溃或流量突刺：

| 机制 | 工作方式 | 丢一次通知 / 重复通知时 | 典型工程风险 |
| --- | --- | --- | --- |
| Edge-triggered（事件驱动） | 收到 `PodDied` 事件就执行 `replicas + 1` | 丢事件导致永久少 1 个副本；重复事件导致多扩 1 个副本 | 对消息可靠性和顺序极敏感，易累积状态漂移 |
| Level-triggered（状态调谐 Reconciliation） | 周期或唤醒时对比 `Observed (2)` vs `Desired (3)`，补齐差值 | 天然幂等，丢通知在下轮对账自愈，重放通知无副作用 | 需注意观测延迟，否则易发生过冲 |

### 正反馈振荡（Hunting / Thrashing）翻车与止振

```mermaid
flowchart LR
    High["CPU 81% > 阈值 80%"] --> ScaleOut["触发扩容 (+2 实例)"]
    ScaleOut --> Drop["CPU 降到 45% < 缩容阈值 50%"]
    Drop --> ScaleIn["立即缩容 (-2 实例)"]
    ScaleIn -->|"无冷却期与迟滞区"| High
```

- **止振手段**：加入**死区 / 迟滞（Hysteresis）**（例如 >80% 扩容、<40% 才缩容）、**冷却窗口（Cooldown）**（等待观测稳定后再评估），以及按异常持续时长触发而非单点毛刺触发。

## 自检

- 自动化值守系统频繁误报或反复来回切换状态时，按三步查：传感器测的是真实目标还是中间代理指标？有没有把单次事件当成了状态真相？策略调整的频率是否快于系统生效与观测回流的延迟？
