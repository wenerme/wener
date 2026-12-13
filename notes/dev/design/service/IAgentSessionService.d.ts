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

export type AgentInputPart = { type: 'text'; text: string } | { type: 'file'; attachmentId: string };
export type AgentInputDelivery = { type: 'FollowUp' } | { type: 'Steer'; runId: string };
export type CreateAgentInputRequest = {
  content: readonly AgentInputPart[];
  idempotencyKey: string;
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

/** 只操作已绑定会话的历史、Input 和 Schedule。 */
export interface IAgentSessionService {
  readonly sessionId: string;
  getAgentMessage(input: GetAgentMessageRequest, options?: AgentRequestOptions): Promise<AgentMessage | undefined>;
  listAgentMessage(input?: ListAgentMessageRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentMessage>>;

  createAgentInput(input: CreateAgentInputRequest, options?: AgentRequestOptions): Promise<AgentInputReceipt>;
  getAgentInput(input: GetAgentInputRequest, options?: AgentRequestOptions): Promise<AgentInput | undefined>;
  listAgentInput(input?: ListAgentInputRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentInputReceipt>>;
  /** 修改排队中的正文，保留原 inputId。 */
  updateAgentInput(input: UpdateAgentInputRequest, options?: AgentRequestOptions): Promise<AgentInputReceipt>;
  /** 撤下排队中的输入，保留 Cancelled 回执和幂等键。 */
  deleteAgentInput(input: DeleteAgentInputRequest, options?: AgentRequestOptions): Promise<AgentInputReceipt>;

  createAgentSchedule(input: CreateAgentScheduleRequest, options?: AgentRequestOptions): Promise<AgentSchedule>;
  getAgentSchedule(input: GetAgentScheduleRequest, options?: AgentRequestOptions): Promise<AgentSchedule | undefined>;
  listAgentSchedule(input?: ListAgentScheduleRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentSchedule>>;
  updateAgentSchedule(input: UpdateAgentScheduleRequest, options?: AgentRequestOptions): Promise<AgentSchedule>;
  deleteAgentSchedule(input: DeleteAgentScheduleRequest, options?: AgentRequestOptions): Promise<void>;
}
