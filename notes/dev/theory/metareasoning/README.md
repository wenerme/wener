---
title: Metareasoning
tags:
  - Theory
---

# Metareasoning

- Metareasoning - 元推理与元级控制（Stuart Russell & Eric Wefald, 1991；Michael T. Cox & Anita Raja, 2011）
  - 将系统显式拆分为**对象级（Object-level）**推理执行与**元级（Meta-level）**监控控制，对推理过程、策略选择与计算资源本身进行决策
  - 核心约束：元级监控与调整本身消耗时间、算力与注意力，只有当元控制带来的期望净收益高于元开销时才值得介入

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| | Object-level | 对象级 | 直接面向环境感知与任务执行的推理和行动 |
| | Meta-level | 元级 | 对对象级过程进行监控、诊断、资源分配与策略调整 |
| VOC / VOI | Value of Computation / Information | 计算价值 / 信息价值 | 继续思考或获取新信息的预期净收益减去时间与算力成本 |
| | Anytime Algorithm | 随时算法 | 随时可中止并给出当前最优近似解，时间越长质量越高的算法 |
| | Goodhart's Law | 古德哈特定律 | 当一项指标成为优化目标时，它就不再是好指标 |
| | Meta-Toil | 元级琐事 | 监控、复盘或改进机制本身反客为主，制造超过收益的维护负担 |

## 对象级与元级闭环（Cox & Raja）

```text
           ┌──────────────────────────────────────────┐
           │                Meta-level                │
           │   Meta-Monitoring ──▶ Meta-Control       │
           └────────▲─────────────────────────┬───────┘
          运行状态与轨迹                     策略/预算/停止决策
           ┌────────┴─────────────────────────▼───────┐
           │               Object-level               │
           │     Perception ──▶ Reasoning ──▶ Action  │
           └────────▲─────────────────────────┬───────┘
                    └──────── 环境反馈 ────────┘
```

- **有限最优（Bounded Optimality）与 VOC**（Russell & Wefald 1991）：现实系统无法付出无限算力追求理论最优，每一步元决策权衡「继续推理/重规划带来的预期结果改善」与「延迟和算力成本」；当边际计算价值 $\text{VOC} \le 0$ 时立即终止思考并行动。
- **元开销边界**：元级分析若全量通读日志、频繁中断对象级执行或陷入无限反思，会导致元开销吞噬业务收益，形成过度思考（Overthinking）。

## 五类元控制与系统自改进实践对照

不同学科在「系统如何观察并改进自身」上形成了互补范式：

| 实践 | 核心机制 | 观察信号与调整 | 权限管控 | 常见失灵 |
| --- | --- | --- | --- | --- |
| **Metareasoning** | 拆分对象级与元级，基于 VOC 分配算力与决策停止 | 预算余量、不确定性、边际收益 → 分配算力、剪枝或提前终止 | 仅控自身计算资源，不改外部规范 | 元开销大于收益（陷入过度思考） |
| **MAPE-K**（[Control Loop](../control/control-loop.md)） | Monitor → Analyze → Plan → Execute 围绕共享 Knowledge 闭环 | 指标、日志、SLA 偏差 → 调参、扩缩容、切策略 | 预设策略阈值 + 效应器白名单 | 控制环震荡（Hunting）、多自治环策略打架 |
| **MOISE+ 重构**（[MAS Organization](../mas-organization/README.md)） | 解耦结构、功能与规范三层，支持动态重构角色与任务绑定 | 目标达成率、角色过载、违约 → 增删角色、重绑任务与义务 | 组织经理审批 + 规范一致性校验 | 重构期状态断层、职责边界漂移 |
| **SRE 复盘与 Toil 消除** | 无指责复盘转化为工程改进项，限制人工重复琐事占比 | SLO 燃烧率、事故、Toil 占比 → 提 Action Item、下沉脚本 | 变更评审、错误预算门禁、专人签收 | 复盘流于文档、改进项积压成新 toil |
| **LLM Agent 自改进 / 编排** | Supervisor 路由中断、基于 Eval 优化 Prompt/流程、自编辑记忆与反思 | Eval 分数、轨迹报错、人工打回 → 改 Prompt、更记忆、换路由 | 沙箱测试、Eval 门禁、人工审批 | 过拟合单条失败、规则膨胀与退化 |

## 指标失真与防元级琐事

- **Goodhart's Law**：用过程活动量（消息数、报告长度、建议采纳率、活跃频率）直接考核或驱动元控制，会诱发局部优化——对象级学会制造活动或换壳复述，元级学会只提容易被采纳的浅层建议。
- **冷却窗口与规则剪枝**：调整频率高于效果显现周期会引发控制环震荡；只增不删的规则补丁会拖慢后续推理并引入冲突，需要配套冷静观察期与旧规则淘汰机制。
- **低打扰与自审退场**：借鉴 SRE 的可行动告警原则，元级产出应按结果级信号做确定性初筛与周期汇总；若元机制长期未改善业务结果或降低人工负担，应主动降频、重设边界或退场。

## 参考

- Stuart J. Russell & Eric H. Wefald (1991), *Do the Right Thing: Studies in Limited Rationality* (MIT Press)
- Michael T. Cox & Anita Raja (2011), *Metareasoning: Thinking about Thinking* (MIT Press)
- Jeffrey O. Kephart & David M. Chess (2003), *The Vision of Autonomic Computing* (IEEE Computer)
- Betsy Beyer et al. (2016), *Site Reliability Engineering: How Google Runs Production Systems* (Postmortem Culture, Eliminating Toil)
- 相关：[Control Loop](../control/control-loop.md) · [MAS Organization](../mas-organization/README.md) · [Bounded Rationality](../bounded-rationality/README.md) · [Complexity Asymmetry](../complexity-asymmetry.md)
- 应用：[Meta Agent](../../design/agent/context/meta-agent.md)
