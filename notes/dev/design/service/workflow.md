---
title: Workflow Service
tags:
  - Design
  - Interface
---

# Workflow Service

```text
Source / Artifact ─▶ createWorkflowRevision ─▶ publishWorkflowRevision

Caller ─────────────▶ startWorkflowRun ───────┐
                                             ├─▶ Run ─▶ Durable Engine ─▶ Effect 回执
Task / Subscription ▶ startBoundWorkflowRun ─┘
```

## 版本与发布

- `createWorkflowRevision` 校验并冻结源代码、入口、运行合同和编译产物，不执行工作流。可以直接提交单段代码，或引用已授权的不可变源码包；[Workspace](./workspace.md) 的可变路径不是可执行版本。
- 发布要求传入观察到的当前版本 ID；`null` 表示当前未发布。服务原子替换当前版本，不更改已有 Run。现有 Task / Subscription 绑定保留批准过的版本，切新版需要显式重绑。

```ts
type WorkflowRequestOptions = { signal?: AbortSignal };
type WorkflowPageRequest = { cursor?: string; limit?: number };
type WorkflowPage<T> = { items: readonly T[]; nextCursor?: string };

type WorkflowInfo = {
  id: string;
  key: string;
  title: string;
  state: 'Active' | 'Disabled' | 'Archived';
  publishedRevisionId?: string;
};
type WorkflowRevision = {
  id: string;
  workflowId: string;
  number: number;
  state: 'Draft' | 'Published' | 'Superseded' | 'Retired';
  sourceSha256: string;
  bundleSha256: string;
};

type CreateWorkflowRequest = { key: string; title: string; description?: string };
type ListWorkflowRevisionRequest = WorkflowPageRequest & { workflowId: string };
type CreateWorkflowRevisionRequest = {
  workflowId: string;
  source: { language: string; text: string } | { artifactId: string };
  entrypoint: string;
  capabilities?: readonly { name: string; version: string }[];
  inputSchema?: Record<string, unknown>;
  outputSchema?: Record<string, unknown>;
};
type PublishWorkflowRevisionRequest = {
  workflowId: string;
  revisionId: string;
  expectedPublishedRevisionId: string | null;
};

interface IWorkflowAdminService {
  createWorkflow(input: CreateWorkflowRequest, options?: WorkflowRequestOptions): Promise<WorkflowInfo>;
  listWorkflowRevision(
    input: ListWorkflowRevisionRequest,
    options?: WorkflowRequestOptions,
  ): Promise<WorkflowPage<WorkflowRevision>>;
  createWorkflowRevision(
    input: CreateWorkflowRevisionRequest,
    options?: WorkflowRequestOptions,
  ): Promise<WorkflowRevision>;
  publishWorkflowRevision(
    input: PublishWorkflowRevisionRequest,
    options?: WorkflowRequestOptions,
  ): Promise<WorkflowRevision>;
}
```

## 运行与查阅

```ts
type WorkflowRun = {
  id: string;
  workflowId: string;
  workflowRevisionId: string;
  status: 'Queued' | 'Running' | 'Waiting' | 'Completed' | 'Failed' | 'Cancelled' | 'Unknown';
  output?: unknown;
  error?: { code?: string; message?: string };
  cancelRequestedAt?: string;
};

type WorkflowEffect = {
  slotKey: string;
  capability: string;
  status: 'Pending' | 'Running' | 'Succeeded' | 'Failed' | 'Unknown';
  attemptCount: number;
};

type GetWorkflowRequest = { workflowId: string };
type StartWorkflowRunRequest = { workflowId: string; input: unknown; idempotencyKey: string };
type GetWorkflowRunRequest = { runId: string };
type WatchWorkflowRunRequest = { runId: string };
type CancelWorkflowRunRequest = { runId: string };
type ListWorkflowEffectRequest = WorkflowPageRequest & { runId: string };

interface IWorkflowService {
  getWorkflow(input: GetWorkflowRequest, options?: WorkflowRequestOptions): Promise<WorkflowInfo | undefined>;
  listWorkflow(input?: WorkflowPageRequest, options?: WorkflowRequestOptions): Promise<WorkflowPage<WorkflowInfo>>;
  /** 返回已受理的 Run，不等待工作流结束。 */
  startWorkflowRun(input: StartWorkflowRunRequest, options?: WorkflowRequestOptions): Promise<WorkflowRun>;
  getWorkflowRun(input: GetWorkflowRunRequest, options?: WorkflowRequestOptions): Promise<WorkflowRun | undefined>;
  watchWorkflowRun(input: WatchWorkflowRunRequest, options?: WorkflowRequestOptions): AsyncIterable<WorkflowRun>;
  cancelWorkflowRun(input: CancelWorkflowRunRequest, options?: WorkflowRequestOptions): Promise<WorkflowRun>;
  listWorkflowEffect(
    input: ListWorkflowEffectRequest,
    options?: WorkflowRequestOptions,
  ): Promise<WorkflowPage<WorkflowEffect>>;
}

type StartBoundWorkflowRunRequest = { type: 'Schedule'; taskRunId: string } | { type: 'Event'; deliveryId: string };

interface IWorkflowTriggerService {
  /** 内部入口：从持久化的触发记录解析已批准的工作流和版本。 */
  startBoundWorkflowRun(input: StartBoundWorkflowRunRequest, options?: WorkflowRequestOptions): Promise<WorkflowRun>;
}
```

- 手动启动取当前发布版本。自动触发由服务核对租户和调用模块，按 `taskRunId` 或 `deliveryId` 读取已冻结的绑定和输入；绑定含 `workflowId` 与 `workflowRevisionId`，不接受临时指定的 `runAs` 或旧版本。自动入口以触发类型和记录 ID 去重；重复请求经授权且匹配原请求时返回原 Run，不跟随发布变化。
- `watchWorkflowRun` 先返回当前快照，再跟随状态，收到终态后结束。允许合并中间变化，不是引擎的可重放事件日志。停止 watch 不取消 Run。取消是持久请求，不能撤回已经发生的副作用。
- 定时、事件入口复用 [Task](../schema/task/README.md) 和 [Subscription Service](./subscription.md)。引擎负责已运行工作流的定时器和信号；对外信号接口按引擎的授权、持久接收和幂等能力另定，不暴露内部 hook 凭据。
- Run 处于 `Unknown` 时先核查原执行和外部回执，不能把它当失败直接重跑。发布审核声明的能力，执行时仍按当前主体、租户和目标鉴权。
