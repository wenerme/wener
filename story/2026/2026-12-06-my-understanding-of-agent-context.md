---
title: 我理解的 Agent Context
slug: my-understanding-of-agent-context
tags:
  - Thoughts
---

# 我理解的 Agent Context

一个人、一个角色，由他所知、所理、所能构成一个持久的上下文个体。试着按照这样的方式去思考和建模 Agent。

<!-- more -->

## What is Context

- 角色定义
- 知识储备
- 决策行为
- 自我反思
- 周期沉淀

我理解这些信息和人类是没有太大区别的。
在越来越多的场景下，我们希望 Agent 能“替代”人去完成工作，如何像定义一个人那样去定义一个 Agent，本身就是一个大命题。
我认为这类似一个设计 Agent 元模型（Meta-model）的过程。

现在有非常多类似的概念：

- superagent
- OpenAI Dots
- role agent
- assistant
- RSI (Recursive Self-Improvement)

在我看来，这些内容都是在尝试把 Agent 放在某个上下文边界下持续 Running 的场景。
这就是我理解的 Agent Context。

举例来说，我可以有很多 Agent Context 或者很多角色：

1. 一个人物身份 - 例如去运营各种自媒体平台，保持固定的人设，感知长周期信息
2. 一个工作角色定位 - 例如把一个人的某一份工作职能提取出来
3. 一个信息助理 - 例如把各个地方的消息路由过来做汇总分析
4. 一个市场交易员 - 基于市场信息去做反馈和交易

这些事情都不是简单的一句话、一个 Prompt 能做好的，需要去设计和考虑它预期如何工作的问题。

## What makes it like a Context

我认为一个 Context 会有自己的关注点，在它的关注点内，它能主动地响应、反馈、跟踪和处理。

**原始的来源信息**

- Channel / 渠道 / 事件 / 告警 / 信号 / 新闻 / Feed
- 结构化业务数据 - 例如工单、CRM、监控指标、行情

**关注点**

- 订阅
- 分流筛选
- 分类决策判断 - 例如利用轻量决策模型基于 Context 的要求去订阅一个消息主题，从上千条消息里提取部分关注内容

**行为**

- 响应 - 例如直接回复
- 反馈 - 例如产出决策项，等待 HitL（人工评审）
- 处理 - 例如自主调整配置、推进操作

感知、判断、行动这套回路本身并不稀奇，真正决定它能否长期跑下去的，是上下文如何落盘、沉淀和受控演进。

## Make Agent Work Like a Context

用文件系统来建模一个 Agent Context，它首先是一个自包含的工作目录：

```text
.agents/              # The good old .agents（本地过程层，不入库）
  adr/
  sessions/
  logs/YYYY-MM-DD/
  context/            # Context 本地配置与同步状态
docs/
topic/KEY/
  .agents/
  README.md
case/YYYY-MM-DD-KEY/
  .agents/
  README.md
pattern/KEY/
decision/KEY/
```

`topic/KEY` 和 `case/KEY` 底下各自可以再带一个 `.agents/`，这样重度议题或复杂事项本身就能作为专项子 Agent 的独立工作目录来跑。

### 1. Markdown as Fact Source

```md
---
title: ''
type: case
key: xyz
start_time:
status:
meta: {}
---

# TITLE

Description

## Activities

<!-- region system:activities -->
<!-- endregion system:activities -->

## Comments

<!-- region Comment/cmt_1234 -->
<!-- endregion Comment/cmt_1234 -->
```

以半结构化的 Markdown 作为事实载体，提供 CLI 来同步系统信息：`<!-- region ... -->` 内由系统同步写入，外部归人与 Agent 自由编辑。

### 2. FS-based Context Design

基于文件系统表达的设计是最好理解和构建的，且最易于被 Agent 使用。
在 FS 之上建立 index 和旁路系统的设计非常容易渐进推进，因为不管是否存在后端系统，Agent 必然已经可以跑起来了。

实际跑下来，99% 的过程数据都不需要进入 DB，真正需要进 DB 做观察、索引和跨端展示的不到 1%。

### 3. 知识结构化分层

运行产出的 99% 都是过程性内容，只有不到 1% 会逐层沉淀下来，典型路径大致是 `logs -> case -> topic -> pattern`：

- `logs` - Agent 在做行为、决策、操作的时候都会落本地日志
- `case` - 有时间边界的事件性行为，作为具体事项跟踪维护
- `topic` - 跨会话、跨渠道的长周期水平主题
- `pattern` - 从复盘、已发回复与人工改写中提炼的经验、风格与规则
- `decision` - 人类或明确策略作出的拍板记录，通常在 `case` 推进当下实时产生，作为后续判断的权威依据

这个漏斗也不是严格单向串联的：很多 `pattern` 会直接从单次 `case` 的人工改写里提炼，不需要先升格成 `topic`。

### 4. Role & Workflow Modeling

这里的工作流不是写死的固化节点编排，而是通过角色建模与协作建模，让一组会话围绕目标自己运转起来，最终形成自治：

- Role Modeling - 明确每个会话/岗位的职责边界、关注点与对外口径（如主会话、ops、cron、reviewer）
- Workflow Modeling - 明确工作目标、路由规则与协同方式：复杂 `case` 或长周期 `topic` 路由给专项会话跟进，跨度变大时拆成多 Context 组织树（类似 `CEO -> Leader -> Team`）做委派、升级和平级交接

## 渐进自治与护栏

让一个 Context 真正敢在真实环境里长期跑起来，重点是自治节奏和几条基础护栏：

**四级渐进自治（`Observe -> DryRun -> Assist -> Autonomous`）**

- `Observe` - 只做感知、摘要与状态跟踪，禁止任何外部副作用，适合新接入渠道观察信噪比
- `DryRun` - 产出草稿和预期动作提案但不真实执行，靠人的批准、驳回与改写来校准判断和风格
- `Assist` - 日常主力模式，低风险内部准备按策略放行，外发与高风险动作经审批执行
- `Autonomous` - 在明确策略与配额边界内全链路自主处理并留存完整审计

实际落地时，四级自治并不是僵硬地“全局一刀切”，如果所有提案都堆进 `DryRun` 等人逐条审批，很快就会陷入评审疲劳。更实用的方式是按动作风险和置信度分层：低风险高置信的动作逐步放权或批量日报确认，只把高风险外发和低置信度判断留给 `HitL`。

**几条关键护栏**

- 决策权威 - 人工确认的 `decision` 追加记录，后续分拣、起草与规划必须服从有效裁决，同时支持新决策替代旧决策，避免历史规则互相打架
- 记忆防毒化 - 反哺门控和起草的 `pattern / memory` 需要定期审视与淘汰，对门控拦截丢弃的消息也要保留抽检手段，避免偶发错误固化成规则后把重要信号静默挡掉
- 双轨草稿保护 - AI 生成的草稿与人工编辑的草稿严格分离，新消息到来或子 Agent 回传建议时只更新 AI 草稿，绝不静默覆盖人的手工修改

## FAQ

### 为什么叫 Agent Context？不会和 Prompt Context 混淆吗？

确实存在命名过载的问题。这里说的 `Agent Context` 不是单次模型调用里的 Prompt / Runtime Context（窗口里的 `systemPrompt + messages + tools`），更接近 DDD 里 **Bounded Context** 的概念。

放在整个系列里看，几个概念的边界是分开的：

- `Runtime / Prompt Context` - 单次模型请求或单段会话的瞬态窗口
- `Agent / Session` - 瞬态执行算力，可以随时销毁重启
- `Assistant` - 事件驱动的运行形态
- `Agent Context` - 脱离具体会话持久存在的角色/岗位工作区（状态、记忆、目标与权限边界），多个 Session 可以进出同一个 Context 协同工作

### FS 和 DB 的同步边界怎么处理？

不建议把 FS 和 DB 做成对等双向镜像。绝大多数（99%）过程状态本来就只留在本地 FS，只有不到 1% 的沉淀对象和运行面状态需要进 DB 做观察与跨端检索。按职责锁死归属（外部消息流、审批状态、人工草稿归 DB，本地分析与过程产物归 FS，通过受控 `region` 和 CLI 同步）就能把复杂度压到最低。

## 参考

- [Agent Context Design](https://wener.me/notes/dev/design/agent/context)
- [AI Context Schema](https://wener.me/notes/dev/design/schema/ai/context)
- [我理解的企业 AI Infra](https://wener.me/story/my-understanding-of-aiinfra)
- [什么让 Agent 成为 Assistant](https://wener.me/story/what-makes-agent-become-an-assistant)
