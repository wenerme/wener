export type WorkflowRequestOptions = { signal?: AbortSignal };
export type WorkflowPageRequest = { cursor?: string; limit?: number };
export type WorkflowPage<T> = { items: readonly T[]; nextCursor?: string };

// #region Admin

export type WorkflowInfo = {
  id: string;
  key: string;
  title: string;
  state: 'Active' | 'Disabled' | 'Archived';
  publishedRevisionId?: string;
};
export type WorkflowRevision = {
  id: string;
  workflowId: string;
  number: number;
  state: 'Draft' | 'Published' | 'Superseded' | 'Retired';
  sourceSha256: string;
  bundleSha256: string;
};

export type CreateWorkflowRequest = { key: string; title: string; description?: string };
export type ListWorkflowRevisionRequest = WorkflowPageRequest & { workflowId: string };
export type CreateWorkflowRevisionRequest = {
  workflowId: string;
  source: { language: string; text: string } | { artifactId: string };
  entrypoint: string;
  capabilities?: readonly { name: string; version: string }[];
  inputSchema?: Record<string, unknown>;
  outputSchema?: Record<string, unknown>;
};
export type PublishWorkflowRevisionRequest = {
  workflowId: string;
  revisionId: string;
  /** 比较并切换发布版本；`null` 表示预期尚未发布。 */
  expectedPublishedRevisionId: string | null;
};

export interface IWorkflowAdminService {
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

// #endregion

// #region Runtime

export type WorkflowRun = {
  id: string;
  workflowId: string;
  workflowRevisionId: string;
  status: 'Queued' | 'Running' | 'Waiting' | 'Completed' | 'Failed' | 'Cancelled' | 'Unknown';
  output?: unknown;
  error?: { code?: string; message?: string };
  cancelRequestedAt?: string;
};

export type WorkflowEffect = {
  slotKey: string;
  capability: string;
  status: 'Pending' | 'Running' | 'Succeeded' | 'Failed' | 'Unknown';
  attemptCount: number;
};

export type GetWorkflowRequest = { workflowId: string };
export type StartWorkflowRunRequest = { workflowId: string; input: unknown; idempotencyKey: string };
export type GetWorkflowRunRequest = { runId: string };
export type WatchWorkflowRunRequest = { runId: string };
export type CancelWorkflowRunRequest = { runId: string };
export type ListWorkflowEffectRequest = WorkflowPageRequest & { runId: string };

export interface IWorkflowService {
  getWorkflow(input: GetWorkflowRequest, options?: WorkflowRequestOptions): Promise<WorkflowInfo | undefined>;
  listWorkflow(input?: WorkflowPageRequest, options?: WorkflowRequestOptions): Promise<WorkflowPage<WorkflowInfo>>;
  /** 返回已受理的 Run，不等待工作流结束。 */
  startWorkflowRun(input: StartWorkflowRunRequest, options?: WorkflowRequestOptions): Promise<WorkflowRun>;
  getWorkflowRun(input: GetWorkflowRunRequest, options?: WorkflowRequestOptions): Promise<WorkflowRun | undefined>;
  /** 先返回当前快照，再跟随状态直到终态；允许合并中间变化。 */
  watchWorkflowRun(input: WatchWorkflowRunRequest, options?: WorkflowRequestOptions): AsyncIterable<WorkflowRun>;
  cancelWorkflowRun(input: CancelWorkflowRunRequest, options?: WorkflowRequestOptions): Promise<WorkflowRun>;
  listWorkflowEffect(
    input: ListWorkflowEffectRequest,
    options?: WorkflowRequestOptions,
  ): Promise<WorkflowPage<WorkflowEffect>>;
}

// #endregion

// #region Triggers

export type StartBoundWorkflowRunRequest = { type: 'Schedule'; taskRunId: string } | { type: 'Event'; deliveryId: string };

export interface IWorkflowTriggerService {
  /**
   * 内部入口，从持久触发记录取已批准的绑定和输入。
   * 同一触发类型与记录 ID，授权且匹配原请求后返回原 Run。
   */
  startBoundWorkflowRun(input: StartBoundWorkflowRunRequest, options?: WorkflowRequestOptions): Promise<WorkflowRun>;
}

// #endregion
