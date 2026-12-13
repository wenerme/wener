---
title: Organization Information Processing 案例解析
tags:
  - Theory
  - Showcase
---

# Organization Information Processing 案例解析

- 理论原文：[Organization Information Processing](./README.md)

## 案例一：从 5 个 Agent 扩到 100 个，为什么人被汇报淹没

当任务只有少量明确规则时，Galbraith 的三层基线（规则 → 例外上报 → 目标下放）就够用。一旦规模扩到上百个群、几十个并行仓库，不确定性激增，常规规则覆盖不住，所有例外都会向上涌向唯一中心节点（人或主 Mgr），形成信息处理瓶颈。

```mermaid
flowchart TD
    B["瓶颈: 100 个 Agent 不断上报例外 -> 人沦为消息路由器"]

    B --> L1["降低信息处理需求"]
    B --> L2["提高信息处理能力"]

    L1 --> S1["Slack Resources: 预留缓冲容量与宽限窗口，减少争抢"]
    L1 --> S2["Self-Contained Tasks: 复杂 Case 拉起自足小组，内部消化依赖"]

    L2 --> S3["Vertical Info Systems: 脚本汇总逾期/阻塞面板，只推待决事项"]
    L2 --> S4["Lateral Relations: reliability 与 delivery 直接平级交接，绕过顶层"]
```

### 四种策略的具体落点

| 策略 | 没做之前 | 调整之后 | 付出的代价 |
| --- | --- | --- | --- |
| Slack Resources（保留余量） | 队列排满 100%，一个故障引发全盘重排与密集上报 | 留出 20% 应急与异常缓冲，局部波动内部消化 | 表面利用率降低 |
| Self-Contained Tasks（自足小组） | 一个复杂需求跨 5 个部门来回派单、反复重传背景 | 围绕该 Case 拉起具备调研/实现/核验的临时小组端到端推进 | 能力有局部重复投入 |
| Vertical Information Systems（纵向信息系统） | 人逐个点开 30 个会话读长文找卡点 | 脚本按最小字段汇总状态、逾期与共享阻塞，人只看增量与待拍板项 | 需要维护统一状态字段与汇总脚本 |
| Lateral Relations（横向联系） | `reliability` 发现 Bug -> 报给人 -> 人转给 `delivery` | 授权 `reliability` 直接向 `delivery` 发起 Handoff，仅在优先级冲突时升级 | 需要清晰的交接契约与权限边界 |

## 案例二：共享职能角色 vs 自足 Case 小组怎么选

| 场景 | 推荐形态 | 原因 |
| --- | --- | --- |
| 常规高频检查（如安全扫描、发布合规审查、常规商品比价） | 共享职能角色 | 专业标准统一、经验可跨事项复利，排队成本可控 |
| 高不确定性、强上下文耦合的复杂攻关（如跨库重构、疑难故障） | 自足 Case 小组 | 跨部门传递背景极易失真，聚合在同一小组内推进最快 |
| 长期演进的多产品线组织 | 混合形态 | 职能角色沉淀规范与 Skill，复杂 Case 临时拉小组并保留横向交接 |

## 自检

- 100 个 Agent 局部都能干活，但人每天花 3 小时读报告、转背景、分下一步：这不是单个 Agent 智商不够，而是组织信息处理结构失配。优先排查：哪些跨角色依赖能改为横向直连？哪些常规事项缺明确承接人？哪些上报能压成结构化异常视图？
