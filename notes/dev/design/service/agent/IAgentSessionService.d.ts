export type AgentRequestOptions = { signal?: AbortSignal };
export type AgentPageRequest = { cursor?: string; limit?: number };
export type AgentPage<T> = { items: readonly T[]; nextCursor?: string };

export type AgentJsonValue =
  | string
  | number
  | boolean
  | null
  | readonly AgentJsonValue[]
  | { readonly [key: string]: AgentJsonValue };

// #region Messages

export type AgentMessageContent = AgentJsonValue;
export type AgentMessagePart = { id: string; type: string; text?: string; data?: unknown };
export type AgentMessage = {
  id: string;
  sessionId: string;
  runId?: string;
  sequence: number;
  role: 'system' | 'developer' | 'user' | 'assistant' | 'tool' | 'function';
  status: 'Pending' | 'Streaming' | 'Completed' | 'Failed' | 'Cancelled';
} & ({ content: AgentMessageContent; parts?: never } | { content?: never; parts?: readonly AgentMessagePart[] });

export type GetAgentMessageRequest = { messageId: string };
export type ListAgentMessageRequest = AgentPageRequest;

// #endregion

// #region Inputs

/** 引用附件时须检查调用方对该附件的使用权限。 */
export type AgentInputPart = { type: 'text'; text: string } | { type: 'file'; attachmentId: string };
export type AgentInputDelivery = { type: 'FollowUp' } | { type: 'Steer'; runId: string };
export type CreateAgentInputRequest = {
  content: readonly AgentInputPart[];
  /** 按提交主体与会话去重，比较首次受理的请求；同键不同请求返回冲突。 */
  idempotencyKey: string;
  /** 默认 `FollowUp`，等待会话空闲。`Steer` 的目标失效时不改投下一轮。 */
  delivery?: AgentInputDelivery;
};
export type GetAgentInputRequest = { inputId: string };
export type UpdateAgentInputRequest = { inputId: string; expectedRevision: number; content: readonly AgentInputPart[] };
export type DeleteAgentInputRequest = { inputId: string };

export type AgentInputReceipt = {
  id: string;
  sessionId: string;
  revision: number; // 正文版本
  status: 'Queued' | 'Forwarding' | 'Consumed' | 'Skipped' | 'Failed' | 'Cancelled' | 'Expired';
  statusReason?: string;
  delivery: AgentInputDelivery | { type: 'Prompt' };
  availableAt: string;
  expiresAt?: string;
  runId?: string;
  messageId?: string;
  commandId?: string;
};
export type AgentInput = AgentInputReceipt & { content?: Exclude<AgentJsonValue, number | boolean | null> };
export type ListAgentInputRequest = AgentPageRequest & { status?: AgentInputReceipt['status'] };

// #endregion

// #region Schedules

/** 新建或更换 Interval / RRule 规则需要起算点；旧记录读取可缺省。 */
export type AgentScheduleRule = (
  | { kind: 'Once'; runAt: string }
  | { kind: 'Interval'; intervalSeconds: number; anchorAt?: string }
  | { kind: 'Cron'; cron: string }
  | { kind: 'RRule'; rrule: string; anchorAt?: string }
) & { timezone?: string; exdates?: readonly string[] };

export type AgentScheduleConfig = {
  title?: string;
  description?: string | null;
  rule: AgentScheduleRule;
  prompt: string;
  input?: AgentJsonValue;
  /** `FollowUp` 默认排队；`Prompt` 只在 Native 会话空闲时触发，忙则跳过。 */
  delivery?: 'FollowUp' | 'Prompt';
  misfirePolicy?: 'Skip' | 'RunOnce';
  misfireGraceSeconds?: number;
  maxRuns?: number | null;
};
export type AgentSchedule = Omit<AgentScheduleConfig, 'delivery'> & {
  id: string;
  sessionId: string;
  revision: number;
  state: 'Active' | 'Paused' | 'Completed' | 'Archived';
  delivery: 'FollowUp' | 'Prompt' | 'Steer';
  nextRunAt?: string;
};

export type CreateAgentScheduleRequest = AgentScheduleConfig & { state?: 'Active' | 'Paused' };
export type GetAgentScheduleRequest = { scheduleId: string };
export type ListAgentScheduleRequest = AgentPageRequest & { state?: AgentSchedule['state'] };
export type UpdateAgentScheduleRequest = {
  scheduleId: string;
  expectedRevision: number;
  patch: Partial<AgentScheduleConfig> & { state?: 'Active' | 'Paused' };
};
export type DeleteAgentScheduleRequest = { scheduleId: string; expectedRevision: number };

// #endregion

/**
 * 只操作已绑定的平台会话。每次调用都须校验调用方对该会话及目标资源的操作权限。
 * Message、Input、Schedule 和 Steer 的目标 Run 须归属该会话；列表只返回有权查看的记录。
 * StoreOnly 会话不受理入队 Input 或 Schedule。
 */
export interface IAgentSessionService {
  readonly sessionId: string;

  // #region Messages

  getAgentMessage(input: GetAgentMessageRequest, options?: AgentRequestOptions): Promise<AgentMessage | undefined>;
  listAgentMessage(input?: ListAgentMessageRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentMessage>>;

  // #endregion

  // #region Inputs

  /** 同一请求重试返回原 Input 的回执，不覆盖已编辑正文，也不恢复已取消的输入。 */
  createAgentInput(input: CreateAgentInputRequest, options?: AgentRequestOptions): Promise<AgentInputReceipt>;
  /** 正文只在调用方有权查看时返回。 */
  getAgentInput(input: GetAgentInputRequest, options?: AgentRequestOptions): Promise<AgentInput | undefined>;
  listAgentInput(input?: ListAgentInputRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentInputReceipt>>;
  /** 原提交者可按正文版本编辑未过期且仍排队的手动输入；保留身份、顺位和投递目标。 */
  updateAgentInput(input: UpdateAgentInputRequest, options?: AgentRequestOptions): Promise<AgentInputReceipt>;
  /** 只撤回尚未被认领的排队输入；保留 Cancelled 回执与幂等键，重复撤回返回原回执。 */
  deleteAgentInput(input: DeleteAgentInputRequest, options?: AgentRequestOptions): Promise<AgentInputReceipt>;

  // #endregion

  // #region Schedules

  createAgentSchedule(input: CreateAgentScheduleRequest, options?: AgentRequestOptions): Promise<AgentSchedule>;
  getAgentSchedule(input: GetAgentScheduleRequest, options?: AgentRequestOptions): Promise<AgentSchedule | undefined>;
  listAgentSchedule(input?: ListAgentScheduleRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentSchedule>>;
  /** 规则改变或重新启用时重算下次触发。 */
  updateAgentSchedule(input: UpdateAgentScheduleRequest, options?: AgentRequestOptions): Promise<AgentSchedule>;
  /** 删除后从常规查询隐藏；不撤回已经受理的 Input。 */
  deleteAgentSchedule(input: DeleteAgentScheduleRequest, options?: AgentRequestOptions): Promise<void>;

  // #endregion
}
