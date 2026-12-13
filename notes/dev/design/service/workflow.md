---
title: Workflow Service
tags:
  - Design
  - Interface
---

# Workflow Service

Workflow 是可发布的定义，保有稳定身份和当前发布版本；Revision 固定可执行内容；Run 记录一次调用；Effect 记录一次跨出工作流的能力调用。发布、运行和外部操作各自有独立的状态与授权边界。

[Workflow Schema](../schema/workflow/README.md) · [`IWorkflowService.d.ts`](./IWorkflowService.d.ts)

```text
Source / Artifact ─▶ 冻结 Revision ─▶ 发布为当前版本

Caller ─────────────▶ 当前发布版本 ─┐
                                    ├─▶ Run ─▶ 执行引擎 ─▶ Effect 回执
Task / Subscription ▶ 已批准的绑定 ─┘
```

## 版本与发布

- Revision 在执行前校验并冻结源代码、入口、运行契约和编译产物。源码可以是直接提交的代码或已授权的不可变源码包；从 [Workspace](./workspace.md) 取源码时须冻结文件内容，可变路径不能充当运行版本。
- 发布只切换当前版本，不执行代码。用观察到的当前版本做原子替换；`null` 表示预期尚未发布，防止并发发布覆盖彼此。
- Run 固定 Revision、执行身份和输入，避免等待、恢复或重放时因重新发布而换一份代码或运行契约。Task / Subscription 绑定也保留批准时的 Revision，切换新版要显式重绑。
- 发布审核的是版本声明的能力上限。运行时仍按当前主体、租户和目标鉴权，曾获发布批准不等于有权执行外部操作。

## 运行与查阅

- **启动来源**：手动启动新 Run 时选当前发布版本。定时和事件触发复用 [Task](../schema/task/README.md) 和 [Subscription Service](./subscription.md) 的持久记录。服务核对租户和调用模块，按 `taskRunId` 或 `deliveryId` 读取冻结的绑定及输入；绑定确定工作流和 Revision，不接受调用方临时指定 `runAs` 或改选旧版本。同一触发类型及记录 ID 的请求，经授权且匹配原请求时返回原 Run，不随发布变化。
- **外部副作用**：Run 的重放与 Effect 的重试是两件事。Effect 记录调用意图、尝试和回执；重放复用已有结果，不再次发出同一个已完成的调用。请求去重不保证外部操作只发生一次，重试要看回执和外部能力的幂等保证。Run 或 Effect 处于 `Unknown` 时，先核查原执行和外部回执，不能视作失败直接重跑。
- **运行观察**：Run 提供业务状态和结果；执行引擎保管执行历史，负责已启动流程的定时器和信号。观察先返回当前快照，再跟随状态直到终态，可合并中间变化，不能当作可重放的引擎日志。
- **运行控制**：停止观察不会取消 Run。取消是持久请求，不能撤回已经发生的副作用。对外信号接口按授权、持久接收和幂等能力另定，不暴露内部 hook 凭据。
