---
title: Bounded Rationality
tags:
  - Theory
---

# Bounded Rationality

- Bounded Rationality - 有限理性（Herbert A. Simon）
  - 决策者面临信息不完整、后果不可完全预测、计算与认知资源有限三项硬约束
  - 实际决策采用选择性搜索，达到可接受标准即停止

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| | Bounded Rationality | 有限理性 | 信息、预测与算力受限下的决策理论 |
| | Satisficing | 满意化 | Satisfy + Suffice，达到可接受标准即停止，不求全局最优 |
| | Aspiration Level | 抱负水平 | 最低可接受门槛 |
| | Aspiration Adaptation | 抱负适应 | 搜索受阻时下调标准，顺利时上调 |
| | Substantive Rationality | 实质理性 | 仅以最终结果是否最优衡量 |
| | Procedural Rationality | 过程理性 | 以有限资源下的搜索与判断过程是否合理衡量 |

## 核心概念

- Satisficing - 满意化（Satisfy + Suffice）
  - 寻找达到最低可接受水平（Aspiration Level）的方案，无需证明全局最优
  - Aspiration Adaptation - 抱负适应：搜索困难时下调标准，进展顺利时上调标准
- Substantive vs Procedural Rationality（Simon 1976）
  - Substantive Rationality - 实质理性：只看最终结果是否最优
  - Procedural Rationality - 过程理性：在有限算力与时间内，搜索与判断过程本身是否合理

## 可执行搜索的五项边界

- 接受标准 - 必需条件与可权衡项
- 搜索范围 - 允许检索的数据源与候选空间
- 预算上限 - 时间、费用、Token 或尝试次数
- 停止规则 - 达标或边际信息增益不足时终止搜索
- 兜底路径 - 预算耗尽仍未达标时的降级、放宽或升级策略

## 注意力经济学（Simon 1971）

> A wealth of information creates a poverty of attention.

- 注意力是组织内最稀缺的决策资源
- 注意力净吸收铁律（Simon 1971） - 信息处理子系统只有做到“吸收与压缩的信息 > 产出的信息”（listens and thinks more than it speaks），才能净降低上层注意力负荷；否则只会制造更多噪音
- 缩小局部关注范围可降低认知负荷，但存在跨领域盲区风险，需配合跨界变化通知与定期复核关注面
- 分工权衡：拆分同时评估局部复杂度下降幅度与新增协调成本

## 参考

- Herbert A. Simon (1978), [Rational Decision-Making in Business Organizations (Nobel Prize Lecture)](https://www.nobelprize.org/uploads/2018/06/simon-lecture.pdf)
- Herbert A. Simon (1971), Designing Organizations for an Information-Rich World
- Herbert A. Simon (1976), From Substantive to Procedural Rationality
- 相关：[Organization Information Processing](../org-info-processing/README.md) · [Modularity](../modularity/README.md)
- 案例解析：[Showcase](./showcase.md)
- 应用：[Agent Role Modeling](../../design/agent/context/role-modeling.md)
