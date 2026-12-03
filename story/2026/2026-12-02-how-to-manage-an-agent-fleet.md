---
title: 如何管理一个 Agent 舰队
slug: how-to-manage-an-agent-fleet
tags:
  - Thoughts
---

# 如何管理一个 Agent 舰队

> 我们从干活的变成了管理干活的，变成了管理“管理干活的”。

<!-- more -->

| en          | cn   | meaning                               |
| ----------- | ---- | ------------------------------------- |
| Agent Fleet | 舰队 | 所有 Agent 与多个虚拟团队             |
| Agent Team  | 团队 | 一组 work on same thing 的 Agent      |
| Team Leader | 队长 | `*-mgr`，负责编排、沟通与对接人       |
| Agent       |      | 运行态的个体，对应一个常驻会话        |
| Session     | 会话 | 本地落盘的 jsonl 数据与聊天历史       |
| Subagent    |      | Agent 自己启动的临时子会话            |

**基础概念**

- Agent self-awareness - Agent 自我感知
  - 能知道自己的情况
  - Session as data
- Agent communication - Agent 通讯 - A2A
  - 能知道别人的情况
  - Session as a service
- Context pattern - 上下文
  - 能知道 common sense
  - 不需要重复传导相同的内容

**前情提要**

- [怎么信任 Agent](https://wener.me/story/how-to-trust-agent)
  - 你觉得它能做什么
  - 它做到了什么
  - 你知道它能做什么
  - 作为构建的基础
- [什么让 Agent 成为 Assistant](https://wener.me/story/what-makes-agent-become-an-assistant)
  - 它能主动地去管理一组会话
  - 它能去协同
- [让 Agent 更好地在项目里工作](https://wener.me/story/make-agent-work-with-project)
  - 项目内上下文信息与 Harness 协同
- [我理解的企业 AI Infra](https://wener.me/story/my-understanding-of-aiinfra)
  - Agent 如何协同

## 我的基础设施

- 我主要是用 [pi](https://wener.me/notes/ai/agent/pi)，因为我清楚它能做什么、自己能改什么
- 我能 Build things from the ground up
- 我能自始至终贯彻我的想法

## A2A

Agent 互相通讯，目标是能让 Agent 去感知并操作其他的 Agent，阅读会话、控制会话。

**方案**

- 通过 Terminal 通讯
  - tmux、zellij
  - 通过命令行感知其他会话并交互，通用但效率低
- 通过 Modern Agent Terminal 通讯
  - [Herdr](https://github.com/herdrdev/herdr) - 它本身会针对不同的 Agent 注入信息来辅助控制
- 使用各种有类似能力的 Harness
  - 这类 Harness 变化太快，没有深入研究
- 理解 Agent session 位置去直接读取 jsonl

:::caution 误区

- A2A 不是说 subagent（父子绑定的临时任务）
- A2A 不是说业内的 A2A 协议
- 这里指的是平级常驻会话之间的直接感知与控制（读历史 + 发指令）

:::

**我的方案**

`pilocal` 和 `pictl` 操作的维度不同，一个面向本地落盘的 Session 数据面，一个面向在线运行的 RPC 控制面：

- pilocal - 围绕本地 session 打交道，本质是 session 数据管理操作（Session as data）
  - 快速搜索、分析、查找会话信息，以及归档、修复、清理等本地维护
- pictl - 基于 RPC 的在线会话交互（Session as a service）
  - 基于 extensions 构建，通过 NATS 通讯
  - 侧重在线状态发现、实时发消息与控制；因为走 RPC，本身不适合直接做全量 session 分析
- 自我感知
  - 插件会注入 `PI_SESSION_ID` 到 bash
  - `pilocal current` 能自己搜索自己的会话历史
  - 能实现回顾历史会话能力

通过一下的功能内容能最直观的感受:

<details>
<summary>pilocal --help</summary>

```text
Usage: pilocal [options] [command]

Pi local session and workspace maintenance CLI

Options:
  -j, --json                              pretty JSON output
  -h, --help                              display help for command

Commands:
  exec <command...>                       run a local shell command
  session|sessions [options]              local Pi JSONL session inspection and maintenance
  prune [options] [pattern]               preview scoped session cleanup; --force archives, --delete --force permanently deletes
  restore [options] <batch>               preview restoring one prune archive batch; --force restores without overwriting
  ls [options]                            list local Pi JSONL sessions
  grep [options] [pattern]                grep local Pi JSONL sessions line-by-line
  find|search [options] <pattern>         locate sessions by transcript content and group matches by session
  tail [options] <query>                  show compact tail of a local Pi JSONL session
  view [options] <query>                  render a local Pi JSONL session as a readable terminal transcript
  conversation|conv [options] <query>     show user turns and final assistant replies without tool noise
  info [options] <query>                  show concise information for one local Pi JSONL session; names resolve exactly like resume, so it
                                          previews what resume would open
  resume [options] <query> [piArgs...]    resume a local Pi session by name or id with pi --session (or --bin, e.g. pi-bolt)
  doctor [options] <query>                diagnose tools a session lost on resume (subagent origin, GPT swap, removals); --fix declares them
                                          again
  inspect|stat [options] <query>          show deep statistics for one local Pi JSONL session
  stats [options] [query]                 show local Pi session activity dashboard
  current|cur [options]                   show current Pi session conversation from PI_SESSION_FILE or PI_SESSION_ID
  where [options]                         print matched local Pi JSONL session file paths
  get-cwd [options] <query>               print a local Pi JSONL session header cwd
  mv [options] <query> <target-cwd>       move a local Pi JSONL session to another cwd and update header cwd
  set-cwd [options] <query> <target-cwd>  update a local Pi JSONL session header cwd without moving the file
  del|rm [options] <query>                delete a local Pi JSONL session file
  digest|triage [options]                 low-noise attention digest: recent attention sessions with task/latest, historical counts, baseline
                                          delta
  monitor [options]                       interactive local Pi session monitor
  help [command]                          display help for command
```

</details>

<details>
<summary>pictl --help</summary>

```text
Usage: pictl [options] [command]

Pi NATS control CLI

Options:
  -s, --server <url>                   NATS URL (defaults to env/project/global wode-pi.json)
  --prefix <subject>                   NATS subject prefix (defaults to env/project/global wode-pi.json)
  --instance <id>                      target Pi instance id
  --iid <id>                           alias for --instance
  --session <id>                       target session key, Pi session id, or session name
  --sid <id>                           alias for --session
  --token-env <name>                   environment variable containing NATS token (default: "NATS_TOKEN")
  --timeout <duration>                 request timeout, e.g. 10000 or 10s (default: "10000")
  --discovery <mode>                   session discovery mode: kv, legacy, merge (default: "kv")
  -j, --json                           pretty JSON output
  --raw                                compact JSON output
  -v, --verbose                        show full session identity columns in table output
  -h, --help                           display help for command

Commands:
  config                               print effective pictl NATS config without secrets
  doctor                               check NATS connectivity and Pi session listing
  info                                 print pictl config, system, connection, session, and subjects
  ls [options]                         list online Pi sessions
  overview [options]                   read-only Pi session overview; defaults to this host and cwd subtree
  inspect [options] [instanceId]       inspect one Pi instance
  brief|triage [options] [instanceId]  summarize Pi instance progress for triage
  subjects                             print NATS subjects for an instance
  status|state                         get current Pi instance status
  message|msg [options]                list recent session messages
  entries [options]                    list session entries in append order
  context [options]                    read the active effective context or current branch history over NATS
  tree                                 get the full session entry tree
  resource|res                         inspect session resources and capabilities
  send [options] [message...]          send a user message; when the target is busy, pass --steer or --follow-up (see below)
  broadcast|broardcast                 send one message to multiple online Pi sessions
  custom [options] <content...>        send a custom extension message
  set-name <name...>                   set Pi session name
  append <customType> <json>           append a custom JSON session entry
  compact [options]                    compact the target session and wait for the persisted result; never send a follow-up
  abort                                abort current Pi run
  shutdown                             shutdown Pi session
  raw <json>                           send raw command JSON to the session command subject
  event [options]                      subscribe to session event subject
  monitor [options]                    interactive NATS Pi session monitor
  watch [options]                      wait once for a session state, event, or message; read-only
  cleanup [options]                    preview or shut down local Pi sessions idle for a threshold
  queue                                show a session's queued messages: Pi's native steering/follow-up queues (read-only)
  help [command]                       display help for command
```

</details>

## Agent Console

Agent Console 即 Agent Web UI.

有了自己的 A2A 后，通常就可以以 sidecar / 旁路的方式搭一层 Web UI。在管理大量会话时，它主要解决三件事：

1. 交互 - 无法在终端现场处理时随时接入对话，同时保留本地 TUI 和远程 RPC 并行，不存在排他性切换
2. 分析 - 跨会话检索和查看状态，不必逐个切终端翻记录
3. 旁路分类与全局判断 - 旁路读取各会话的最后消息并做分类，在面对大量任务会话时方便做更全局的判断和注意力分配

社区里也有不少现成方案（更多见 [AI Agent Awesome](https://wener.me/notes/ai/agent/agent-awesome)），例如 [paseo](https://wener.me/notes/ai/agent/paseo)（[getpaseo/paseo](https://github.com/getpaseo/paseo)）、[happy](https://wener.me/notes/ai/agent/happy)（[slopus/happy](https://github.com/slopus/happy)），以及 [pi](https://wener.me/notes/ai/agent/pi) 生态的 [jmfederico/pi-web](https://github.com/jmfederico/pi-web)、[BlackBeltTechnology/pi-agent-dashboard](https://github.com/BlackBeltTechnology/pi-agent-dashboard) 和 `@mariozechner/pi-web-ui` 等。

但这些现成方案主要有两个问题：

1. 过于通用 - 必然丢失部分特性，很难贴合自己的旁路分析和分类逻辑
2. 排他性控制 - 大多不能在使用 Terminal 的同时走 RPC

自己构建能很好地实现 TUI 和 RPC 同时使用，不存在切换这样的概念，功能能力扩展也可以跟着自己的管理方式走。

## 角色管理

在有了这些基础设施后，你至少能完成类似这样的 prompt：

```
这个问题让 web-ui-dev 那个会话去处理分析
```

在这基础之上，有意地建设形成固定的上下文模式和团队协作。

例如我有一个 repo：

```
~/gits/wenerme/wode
```

我通常会启动多个会话：

- wode-dev-mgr - 负责编排协调，我的主要沟通对象
- wode-chore - 临时的事情处理
- wode-ops - 运维部署
- wode-ui-dev
- wode-common-dev
- wode-fix
- wode-reviewer

这样的一组会话会形成一个虚拟的 Team。不同项目或领域各自都有对应的 `*-mgr` 和角色组，多个 Team 合起来就是我的 Agent Fleet，我的工作方式也变成围绕多个 `mgr` 去推进，甚至会出现跨组协作。

在这里，`mgr` 类似一个路由角色，但又不只是路由：

- 对我来说，它是每个项目/领域的主要对接入口，负责拆解、协调和汇总进度
- 对整个 Team 来说，把具体工作分流给独立会话，让每个会话专注一件事，各自的上下文更干净，也更容易长期维护和优化

我通常会有一些 skills：

- dev-guide - 通用的、项目维度的
- subagents-dev - 基于 subagent 或者 session 的开发方式和信息
- orchestrator-guide - 面向编排的 Agent 的基础信息

这些 skill 都包含了启发式的自我更新维护说明。
在长期多轮次后，对 Agent 能达到什么样的管理方式和效果有所预期，开始逐步进入角色的转变和固化。

`mgr` 会话我通常会有一些定时任务让基础的工作转起来：

- 巡检 - 工作日 15 分钟一次
- 目标 - 工作日 30 分钟一次
- 自我审视 - 3~6 小时一次
- 自我提升 - 每周一次

如果存在更多协作会话，还可以按场景和需求细化分工，例如：

- `tester` 负责对抗性测试
- `reviewer` 负责周期性的 prerelease 检查分析

具体怎么做、怎么转起来，都需要结合实际和个人的想法去配合迭代。

### 实际形态与一次协作流转

跑顺之后，舰队规模比想象中更容易铺开：本地可以同时挂着上百个常驻会话，绝大多数处于 `idle` 待命，同一时间真正 `busy` / `streaming` 的通常在十个以内。实际组织上大致有三种目录形态：

- 单仓按子模块分工 - 大仓库里按业务模块或子目录（如 `apps/xxx`、`packages/ui`、`db/`）挂不同常驻会话，各管一块，减少改动冲突
- 多副本目录隔离 - 需要多角色并行改同一代码库时，直接起多个独立工作目录（如 `repo`、`repo-1`、`repo-2`），开发、测试、审查各占一份
- 纯 `context/<domain>` 目录 - 很多跨仓库的 `mgr`、`ops`、`sre`、`release`、`review`、`tasks`、`cron` 会话并不开在代码仓里，而是开在专门的上下文目录里，用来汇总跨仓状态和长期任务

常驻会话都是交互式的 TUI（人随时可切进去看或插话），遇到独立并行任务或重活时，再由常驻会话临时派生 `subagent` 去跑。

一次典型的端到端流转大概是这样：

1. 人 -> `wode-dev-mgr`: 交代目标和上下文线索（例如参考历史 session 习惯实现某个功能，完成后把经验回写到 skill）
2. 拆解与派活: `wode-dev-mgr` 读取 `.agents/` 上下文和任务状态，通过 `pictl ls` / `pictl brief` 看团队状态，用 `pictl send --follow-up` 派发给对应常驻会话，或直接拉起 `subagent` 并行推进
3. 执行与自检: 对应角色完成开发与本地校验（fmt / lint / test），遇到环境或配置阻塞时由人介入拍板
4. 独立复审与交付: 交给 `wode-reviewer` 做复审，校验通过后在本地提交（不越权 push），`wode-dev-mgr` 汇总最终结果汇报给我

长周期跑下来，单个 `mgr` 会话轻松累计上万条消息，但其中人发出的指令往往只占 2% 左右，其余都是 Agent 自主拆解、调用工具、派发子任务与校验的过程。

## 成为管理者

- 编排: 从亲自做事，到关注做什么、谁来做
  - 脱离具体细节后，更多精力放在目标定义、架构设计和角色分工，像管理者一样去调校这套协作机制
- 设计: 从怎么做完，到关注怎么做好
  - 以前精力有限，很多时候能跑就行；现在有专门的 tester、reviewer 和定期审视来兜底质量
  - 以前因为改动太大、工期太紧而做的 tradeoff 现在都可以重新决策
- 优化: 从怎么做到，到怎么做对、做快
  - 把精力放在 skill、规则和工作节奏的迭代上，让整个过程越跑越顺
- RSI / Recursive Self-Improvement: 从靠人迭代，到系统自我演进
  - 借助定期的自我审视、复盘和启发式 skill 维护，Agent 舰队自己发现流程摩擦、沉淀经验、更新规则和工具
  - 长周期跑下来，整套协作体系能持续自我改进，人只需要在关键节点把关方向和边界，提供人的理解

## FAQ

### 共享任务状态放哪？

上下文组织和阶段产物大多放在 `.agents/` 目录里，正式的任务看板协同则配合 Linear 这类工单/issue 系统，不靠单个会话的聊天记录硬记。

### 常驻会话上下文满了怎么续命？

底层都是标准的 Pi Coding Agent，上下文满了本来就会自动 `compact`。配合 `.agents/` 的文件沉淀，长期角色会话可以连续跑上万条消息；需要手动干预时再通过 `pictl compact` 或 `pilocal prune` 做维护。

### 多 Agent 互相发消息会不会死循环？

这点和之前的“信任 Agent”一脉相承：实际跑下来并没有出现互相踢皮球死循环。即便出现异常，本质上也是上下文管理和规则设计本身要处理的问题；至于 push 或生产变更这类高危操作，则通过明确的边界约定来兜底。

### 成本与适用边界怎么看？

常驻会话在 `idle` 状态下不消耗 Token，挂着上百个会话时真正在干活的通常也只有个位数到十来个。一次性或短周期任务直接单会话 + Subagent 就够了；只有需要长期保留领域热上下文、多线并行推进的项目或运维域，才值得拉起常驻 Team 和 `mgr`。
