---
title: 控制回路
tags:
  - Theory
  - Control
---

# Control Loop

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| OODA | Observe–Orient–Decide–Act | 观察–调整–决策–行动 | 军事策略与决策科学闭环模型 |
| MAPE-K | Monitor–Analyze–Plan–Execute over Knowledge | 自治计算闭环 | IBM Autonomic Computing 架构蓝图 |
| Self-CHOP | Self-Configuring / Self-Healing / Self-Optimizing / Self-Protecting | 四大自管理特性 | 自治系统核心能力维度 |
| | Reconciliation Loop | 调谐循环 | 持续对齐期望状态与观测状态 |
| | Level-triggered | 电平触发 / 状态驱动 | 比对期望与观测，天然幂等 |
| | Edge-triggered | 边沿触发 / 事件驱动 | 响应状态跃迁事件，延迟低但需防漂移 |
| | Single-loop Learning | 单环学习 | 不改目标，修正做法与策略 |
| | Double-loop Learning | 双环学习 | 重审既有前提与上层目标 |
| | Hunting | 振荡 | 因过冲或延迟在目标值两侧反复摆动 |
| | Thrashing | 抖动 | 在阈值边缘频繁来回切换导致系统空耗 |

- Control Loop
- vs [Control Theory](./README.md)
  - 控制理论的一个核心模型和实践应用。
  - 具体的、可操作的框架
  - 描述了如何实现一个能自我调节的系统
  - 关注点：传感器 (Sensor)、控制器 (Controller)、执行器 (Actuator) 这三个组成部分如何协同工作。
  - 是控制理论最著名、最广泛的应用范式。
- fundamental building block of [Control System](https://en.wikipedia.org/wiki/Control_system)
- 案例解析：[Showcase](./showcase.md)
- 负反馈回路 (Negative Feedback Loop)。
- 开环控制 (Open-loop control)
  - 不关心 Feedback、结果
- 闭环控制 (Closed-loop control)
- “观察 -> 分析 -> 行动” (Observe/Measure -> Analyze/Decide -> Act)
- OODA - Observe - Orient - Decide - Act https://en.wikipedia.org/wiki/OODA_loop
  - 军事策略、决策科学
  - 认知 (Orient)
    - 将孤立的数据转化为有意义的、可供决策的“情报”和“态势感知”
    - 分析 (Analysis)
    - 综合 (Synthesis): 将多个不同来源的数据和信息组合起来，形成一个整体图像。
    - 结合上下文 (Contextualization): 将当前的图像放入更大的背景中去理解。这是 Orient 最关键的一步。
      - 过往经验: “这个服务上次出问题也是这个现象。”
      - 团队知识: “我们昨天刚刚上线了一个新版本，是不是和它有关？”
      - 环境状态: “是不是云服务商的某个区域出问题了？”
      - 文化和目标: “我们当前的目标是保稳定，而不是推新功能，所以处理这个问题的优先级最高。”
- Actuator Pattern
  - 执行器
  - “写操作”、“执行命令”、“手”
  - 将“决策”与“执行”解耦
  - Spring Boot Acturator
    - 暴露内部状态
    - 提供管理端点 (Expose)
  - 可观测性 (Observability)
  - 可操作性 (Operability)
  - 可自动化 (Automatability)
  - 为一个系统或服务，除了其核心业务逻辑接口外，还应该提供一个独立的、标准化的接口，专门用于对其进行监控、管理和自动化操作。
- Autonomous Systems - 自治系统
  - 在没有持续人类干预的情况下，能够感知其环境、做出决策并执行任务以实现特定目标。
- Autonomic Computing (Kephart & Chess 2003)
  - Self-CHOP: Self-Configuring / Self-Healing / Self-Optimizing / Self-Protecting
  - MAPE-K (IBM 架构蓝图): Monitor -> Analyze -> Plan -> Execute + 共享 Knowledge
  - 参考: [The Vision of Autonomic Computing](https://csis.pace.edu/~marchese/CS865/Papers/kephart_AC_Vision_Computer_Jan_2003.pdf)
- 多尺度自适应与学习
  - Kramer & Magee (2007) 三层架构: Component Control (即时纠偏) / Change Management (策略与结构调整) / Goal Management (高层目标重规划)
  - Argyris & Schön (1978): Single-loop Learning (修正做法) vs Double-loop Learning (重审前提与目标)
- Level-triggered (状态驱动 Reconciliation) vs Edge-triggered (事件驱动)
  - Level-triggered 对比期望状态与观测状态，天然幂等抗丢消息；Edge-triggered 延迟低但需防事件风暴与正反馈振荡 (Hunting/Thrashing)
- 必要多样性定律 (Ashby's Law of Requisite Variety)
  - 见 [复杂度不对称](../complexity-asymmetry.md)
- Feedback Control Systems - 反馈控制回路 / 反馈控制系统
  - 自我管理、自我决策
  - 感知 (Perception): 拥有传感器或数据输入来观察世界。
  - 推理与规划 (Reasoning & Planning): 能够基于观察和内部知识模型来分析情况并制定行动计划。
  - 行动 (Action): 能够通过执行器或API来改变自身或环境的状态。
  - 学习与适应 (Learning & Adaptation): 能够根据行动的反馈来优化未来的决策。
- Data-Driven Automation Framework - 数据驱动自动化框架
  - 现代的工程范式
  - Rule-Based Automation -> Model Based Automation
  - 动态学习
- 可操作性接口模式 (Operability Interface Pattern)
- 管理平面模式 (Management Plane Pattern)
- Webhook Action Pattern
- 调谐循环 Reconciliation Loop
- Controller / 控制器
- Ochestrator / 编排器
- Regulator / 调节器
- Autopilot / Sentinel / Cortex / Cerebrum / Resilience Engine / Optimizer
- 参考
  - wikipedia [Control Loop](https://en.wikipedia.org/wiki/Control_loop)

---

1. 目标 (Desired State)
1. 测量 (Measure/Observe)
1. 比较与决策 (Compare & Decide)
1. 行动 (Act)
1. 反馈 (Feedback)

---

例如:

1. 目标: 空调 你设定温度为 24°C。
1. 测量: 温度计（传感器）测量到当前室温是 26°C。
1. 比较与决策: 控制器发现 26°C > 24°C，存在偏差 (Error)。
1. 行动: 控制器向压缩机（执行器）发出指令，开始制冷。
1. 反馈: 制冷这个“行动”改变了环境（室温下降），这个变化又被温度计重新测量到，形成了一个闭环。当室温降到 24°C，行动就会停止。
