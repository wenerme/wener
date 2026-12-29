import type {
  AgentMessage,
  AgentPage,
  AgentPageRequest,
  AgentRequestOptions,
  CreateAgentInputRequest,
  IAgentSessionService,
} from './IAgentSessionService.d.ts';

// #region Sessions

export type AgentWorkspaceRef = { workspaceId: string; path?: string };
export type AgentSession = {
  id: string;
  templateId?: string;
  title: string;
  agentType?: string;
  runtimeMode: 'Native' | 'External' | 'StoreOnly';
  historySource: 'Platform' | 'Runtime';
  capabilities: readonly string[];
  state: 'Active' | 'Closed' | 'Archived';
  presence?: 'Online' | 'Expired' | 'Offline';
  workspace?: AgentWorkspaceRef;
};
export type CreateAgentSessionRequest = { templateId?: string; title?: string; workspace?: AgentWorkspaceRef; model?: string };
export type GetAgentSessionRequest = { sessionId: string };

// #endregion

// #region Messages and Runs

export type SendAgentMessageRequest = CreateAgentInputRequest & { sessionId: string };
export type SendAgentMessageResult = { inputId: string };

export type AgentRun = {
  id: string;
  sessionId: string;
  status: 'Queued' | 'Running' | 'Waiting' | 'Completed' | 'Failed' | 'Cancelled';
  usage?: Record<string, unknown>;
  cancelRequestedAt?: string;
};
export type AgentCommandReceipt = {
  id: string;
  status: 'Queued' | 'Dispatching' | 'Held' | 'Delivered' | 'DeliveryUnknown' | 'Failed' | 'Cancelled' | 'Expired';
  runId?: string;
};
/** `TextDelta` 未指定 `partId` 时对应消息的内联正文；流游标不是消息序号。 */
export type AgentRunEvent = { cursor?: string } & (
  | { type: 'RunChanged'; run: AgentRun }
  | { type: 'MessageChanged'; message: AgentMessage }
  | { type: 'TextDelta'; messageId: string; partId?: string; delta: string }
);

export type GetAgentRunRequest = { runId: string };
export type GetAgentCommandRequest = { commandId: string };
export type WatchAgentRunRequest = { runId: string; after?: string };
export type CancelAgentRunRequest = { runId: string };

// #endregion

/** 平台会话和执行的业务边界；在线运行器的直接控制由 IAgentRemoteControlService 提供。 */
export interface IAgentService {
  // #region Sessions

  createAgentSession(input: CreateAgentSessionRequest, options?: AgentRequestOptions): Promise<AgentSession>;
  getAgentSession(input: GetAgentSessionRequest, options?: AgentRequestOptions): Promise<AgentSession | undefined>;
  listAgentSession(input?: AgentPageRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentSession>>;
  /** 绑定会话 ID，不读取或创建会话，也不授予权限。 */
  session(sessionId: string): IAgentSessionService;

  // #endregion

  // #region Messages and Runs

  /** 走对应会话的 Input 受理逻辑，返回原 Input 引用，不等待执行。 */
  sendMessage(input: SendAgentMessageRequest, options?: AgentRequestOptions): Promise<SendAgentMessageResult>;
  getAgentRun(input: GetAgentRunRequest, options?: AgentRequestOptions): Promise<AgentRun | undefined>;
  getAgentCommand(
    input: GetAgentCommandRequest,
    options?: AgentRequestOptions,
  ): Promise<AgentCommandReceipt | undefined>;
  /** 不支持续读或游标已过期时，先回读持久消息和 Run 状态再继续观察。 */
  watchAgentRun(input: WatchAgentRunRequest, options?: AgentRequestOptions): AsyncIterable<AgentRunEvent>;
  cancelAgentRun(input: CancelAgentRunRequest, options?: AgentRequestOptions): Promise<AgentRun>;

  // #endregion
}
