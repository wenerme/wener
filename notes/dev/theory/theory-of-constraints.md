---
title: 限制理论
---

# 限制理论

- [Theory of constraints](https://en.wikipedia.org/wiki/Theory_of_constraints)
- 主要问题
  1. 什么要改变？
  2. 要改变成什么？
  3. 如何造成改变？
- 其他问题
  1. 为什么要改变？
  2. 如何保持持续改善的过程（英语：Process of ongoing improvement-POOGI）？
- 参考
  - [DevOps Explained Using ToC Logical Thinking Process](https://www.prodops.io/blog/devops-explained-using-toc-logical-thinking-process)

## 约束理论（Theory of Constraints, TOC）

先确定系统边界和想提高的整体产出。约束是当前限制系统更接近目标的因素，可能是资源、策略、市场需求或验收条件。忙碌程度、积压最多的队列、最近一次报错都只能提供线索。试问：**只多给这个环节一单位能力，整体交付会增加吗？** 若不会，查阻塞、缺料、并列约束和下游容量。

### 五个聚焦步骤

假设流水线稳定、库存充足、每件都必须过审，日能力分别为起稿 12、审定 4、交付 6。忽略返工时，长期吞吐上界为每天 4 件；这不是当天必达的预测。

| 步骤 | 在例子里做什么 |
| --- | --- |
| Identify 识别约束 | 核可审稿是否排队、审核是否实际满载、下游能否接收。若缺原件使审核空等，先查供应 |
| Exploit 用好现有约束 | 送审前备齐证据，按时效排序，减少审核人找资料的时间；不省必需审查 |
| Subordinate 让其他环节配合 | 保持少量已备齐的候审稿，优先修退稿，避免每天再放入 12 件挤占注意力 |
| Elevate 提升能力 | 仍不够时，经授权引入合格的独立审稿资源，或改变能安全并行的流程 |
| Repeat 重新识别 | 审定提高到 8 后，交付 6 成为新上界。继续给审核加人不能把吞吐提高到 8 |

**换目标再推一次。** 若委托终点只是交付 10 份完整初稿，审定并非这项验收的必经步骤。反过来，即使有 12 份合格库存，当天仅余两次单件发布窗口，新增也至多两篇。库存、单位时间流量和期限内剩余机会不能直接取最小值。

### 如何检验瓶颈判断

对同一类对象对照干预前后完成量、在制品、端到端耗时和质量。在一段时间里限制新开工，若交付不降、积压减少，支持先消化在制品；若关键资源开始等料，检查缓冲或到达波动。只有一个周期或需求同时变化时，不能仅凭数字归因。

TOC 解释应把改进资源放在哪里；[管理控制](./management-control.md)解释谁有能力改变安排；[目标推理](./goal-reasoning/README.md)解释原路线失效后哪些承诺需要重审。

- Eliyahu M. Goldratt、Jeff Cox，*The Goal*（1984）。
- [Theory of Constraints Institute: Five Focusing Steps](https://www.tocinstitute.org/five-focusing-steps.html)
- [The Kanban Guide](https://kanbanguides.org/the-kanban-guide/)：流动指标，另一区别于 TOC 的实务来源。
