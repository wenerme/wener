---
title: Case-Based Reasoning
tags:
  - Theory
---

# Case-Based Reasoning

- Case-Based Reasoning - CBR - 案例推理（Agnar Aamodt & Enric Plaza, 1994）
  - 直接复用既往具体情境的经验求解新问题，无需将全部经验提前抽象为通用规则

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| CBR | Case-Based Reasoning | 案例推理 | 复用具体旧案求解新问题 |
| 4R | Retrieve / Reuse / Revise / Retain | 四步循环 | 检索、复用、修正、保留 |
| | Swamping / Utility Problem | 案例库膨胀效应 | 存量过大拖慢检索并污染匹配精度 |
| CBM | Case-Base Maintenance | 案例库维护 | 淘汰、合并、泛化与适用条件失效管理 |
| | Ladder of Causation | 因果阶梯 | 观察关联、主动干预、反事实推演三层 |

## 4R 循环（Aamodt & Plaza）

```text
New Problem -> [1. Retrieve 检索] -> [2. Reuse 适配复用] -> [3. Revise 检验修正] -> [4. Retain 沉淀保留] -> Case Base
```

1. Retrieve - 按影响判断的关键条件检索相似旧案例（非表面关键词匹配）
2. Reuse - 将旧方案映射到新情境，按前提差异调整参数与步骤
3. Revise - 在真实环境或测试中验证方案并修正偏差
4. Retain - 仅保留经过验证、具备复用价值的新案例视图

## 案例库维护：Swamping / Utility Problem

- Swamping / Utility Problem（Smyth & Keane 1995） - 无节制 Retain 会导致案例库膨胀，检索耗时增加且低质量旧案例污染匹配精度
- Case-Base Maintenance - CBM - 案例库维护：需配套淘汰、合并、泛化与适用条件失效机制，保证案例库高信噪比

## 因果学习与复盘分层（Judea Pearl）

经验复盘需避免把混淆相关直接当成因果规律。Pearl 因果阶梯（Ladder of Causation）分为三层：

| 层级 | 英文 | 问题形态 | 所需依据 |
| --- | --- | --- | --- |
| 1. 观察关联 | Association | 看到 X 时，Y 出现概率如何？ | 历史观测数据 |
| 2. 主动干预 | Intervention | 主动改变 X 后，Y 会如何变化？ | 受控实验或显式因果假设 |
| 3. 反事实推演 | Counterfactuals | 当时若未做 X，结果会怎样？ | 结构因果模型与归因复盘 |

- 经验沉淀保留三层结构：Observation（实际观测）· Hypothesis（解释假设与适用前提）· Actionable Pattern（待验证建议、依据案例与失效重审条件）

## 参考

- Agnar Aamodt & Enric Plaza (1994), [Case-Based Reasoning: Foundational Issues, Methodological Variations, and System Approaches](https://static.aminer.org/pdf/PDF/000/746/412/case_based_reasoning_foundational_issues_methodological_variations_and_system_approaches.pdf) (AI Communications, 7(1): 39–59)
- Barry Smyth & Mark T. Keane (1995), Remembering to Forget: A Competence-Preserving Case Deletion Policy for Case-Based Reasoning Systems (IJCAI'95)
- Judea Pearl (2009), [Causal Inference in Statistics: An Overview](https://pmc.ncbi.nlm.nih.gov/articles/PMC2836213/)
- 案例解析：[Showcase](./showcase.md)
- 应用：[Agent Workflow Modeling](../../design/agent/context/workflow-modeling.md) · [Agent Work Tracking](../../design/agent/context/work-tracking.md)（工作项、Case 与经验案例分开，Retain 门槛）
