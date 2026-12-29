---
title: Workflow Service
tags:
  - Design
  - Interface
---

# Workflow Service

Workflow 是可发布的定义，保有稳定身份和当前发布版本；Revision 固定可执行内容；Run 记录一次调用；Effect 记录一次跨出工作流的能力调用。发布、运行和外部操作各自有独立的状态与授权边界。

[Workflow Schema](../../schema/workflow/README.md)

```text
Source / Artifact ─▶ 冻结 Revision ─▶ 发布为当前版本

Caller ─────────────▶ 当前发布版本 ─┐
                                    ├─▶ Run ─▶ 执行引擎 ─▶ Effect 回执
Task / Subscription ▶ 已批准的绑定 ─┘
```

## 版本与发布

- Revision 在执行前校验并冻结源代码、入口、运行契约和编译产物。源码可以是直接提交的代码或已授权的不可变源码包；从 [Workspace](../workspace/README.md) 取源码时须冻结文件内容，可变路径不能充当运行版本。
- 发布与执行独立。发布原子切换当前版本，防止并发发布互相覆盖。
- Run 固定 Revision、执行身份和输入，避免等待、恢复或重放时因重新发布而换一份代码或运行契约。Task / Subscription 绑定也保留批准时的 Revision，切换新版要显式重绑。
- 发布审核的是版本声明的能力上限。运行时仍按当前主体、租户和目标鉴权，曾获发布批准不等于有权执行外部操作。

## 运行与查阅

- 手动调用面向当前发布版本。定时和事件触发以持久记录中的获批绑定确定版本、执行身份和输入，避免调用方临时改写授权范围。重试须经过授权并关联原 Run，避免一次触发因重新发布而启动不同版本。见 [Task](../../schema/task/README.md) 和 [Subscription Service](../subscription/README.md)。
- Run 重放复用已完成的 Effect 结果。Effect 的调用意图、尝试和回执用于判断能否重试，外部操作是否可以安全重试取决于目标能力的幂等保证。结果不明时先核对原执行和外部回执，避免重复产生副作用。
- Run 提供业务状态和结果。执行引擎保管可重放的执行历史，负责已启动流程的定时器和信号。业务观察可合并中间变化，重放依赖引擎历史。
- 观察与运行控制各有自己的生命周期。取消是持久请求，已发生的副作用需要单独处理。若提供对外信号，应独立设计授权、持久接收和幂等边界，内部 hook 凭据留在引擎侧。
