---
title: 什么是 Agent Native
slug: what-is-agent-native
tags:
  - Thoughts
---

# 什么是 Agent Native

今年我觉得可以算是 Agent 的元年，它正式地进入到工作与生活；但对于新来的 Agent 来说，它还在适应这个人类的世界。

<!-- more -->

## 打造适合 Agent 的生态环境

如果把 Agent 看作一个 first-class citizen，那么我们现在的生活工作环境还远远没有适配它们。
Agent Native 的过程，就是把这个环境打造为适合 Agent “生活”的“社会环境”。
对人类来说，一个事情处理一天，一个消息半个小时回复，一个流程走逐级申请审批，一碗饭要一口一口吃，一台电脑有 8 核 32G 已经完全足够，这些都是我们默认如此的。
对人类来说，打开微信发消息，打开美团点外卖，打开小红书搜索信息，打开百度找骗子，打开微博去吃瓜，这些都是本能或者天经地义的。

但是这些事情的路径和过程都不是 Agent 友好的。

我认为的 Agent Native 是：

- Agent 友好的 - 有足够的内存、CPU、磁盘空间
- Agent 熟悉的 - 一切交互都能通过命令行操作，持久化的状态都能通过代码直接读写
- Agent 自由的 - 没有缓慢的人类审批卡点，没有各种网络“限制”

外部商业世界短期内不会主动开放，但至少在我们自己能掌控的工作环境里，可以先为它们准备一个合适的“生态环境”：

- 减少使用繁重的 IDE - free up memory
- 不要使用 Windows - too much friction to get right（POSIX 工具链对模型和 Agent 友好得多）
- 做自己的铲子 - build your own tools, fast and right
- 避免或者减少权限确认 - [Pi coding agent](https://wener.me/notes/ai/agent/pi) 默认没有权限确认；安全靠沙箱和环境隔离兜底，我们并不是 Yes/Allow 工程师

## 不可阻挡的自动化 / Agent Native 化

往后这样的事情只会往更快、更稳、对 Agent 更顺手的方向去发展：

- 如果现在还有繁琐的流程，注定会被绕过或者被工具替代
  - 需要人类频繁操作的地方注定会被自动化，原本的流程也就失去了意义
- 如果现在还需要频繁的沟通，迟早会因为某一方率先引入 Agent 而被打破
  - 人是无法赶上 Agent 的沟通速度、信息和上下文的
- 凡是不能自动化的，都会被自动化

> Nothing can stop what's happening.

在这股趋势里，前提是：

- You must know what the model is capable of
- Own your thoughts and what you want

## 我们在 Agent 之上的价值

当工作环境真正 Agent Native、执行层的摩擦趋近于零时，瓶颈就会重新回到人身上，因为 Agent 依然卡在发散与取舍上。

Where do agents fall short?

- 条条大路通罗马
- 知识过载
- Agents don't know what they know

我们在这之上，需要提供我们的：

- "This is the way"
  - 路太多了，也就意味着没有路了
  - 我们需要有明确的拍板和方向预判，才能更好地引导它
- Understanding
  - 理解和知识相关，但又不完全和知识相关
- Big picture
  - 我做这个不只是为了做这个
  - 我会通过不断 try and fail 来探索；对 Agent 来说任务已经做完了，但这个“做完了”的结果对我来说可能只是一次 trial
- Taste

Where does the fun come from?

- Design
- Architecture

归根结底：

- The only limit is your ambition
- Embrace the new world

## What's left for us

- Life
  - 能按时下班
  - 能有时间陪伴家人、玩游戏、看剧、发呆
- Communication
  - 让 Agent 和 Agent 去沟通，让人和人去沟通
  - 我并不是一个沉默的人，只是没有时间去找到共同话题

Most importantly, we can enjoy life again.
