import type {
  AgentMessage,
  AgentPage,
  AgentPageRequest,
  AgentRequestOptions,
  CreateAgentInputRequest,
  IAgentSessionService,
} from './IAgentSessionService.d.ts';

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
export type AgentRunEvent = { cursor?: string } & (
  | { type: 'RunChanged'; run: AgentRun }
  | { type: 'MessageChanged'; message: AgentMessage }
  | { type: 'TextDelta'; messageId: string; partId?: string; delta: string }
);

export type GetAgentRunRequest = { runId: string };
export type GetAgentCommandRequest = { commandId: string };
export type WatchAgentRunRequest = { runId: string; after?: string };
export type CancelAgentRunRequest = { runId: string };

export interface IAgentService {
  createAgentSession(input: CreateAgentSessionRequest, options?: AgentRequestOptions): Promise<AgentSession>;
  getAgentSession(input: GetAgentSessionRequest, options?: AgentRequestOptions): Promise<AgentSession | undefined>;
  listAgentSession(input?: AgentPageRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentSession>>;
  /** 绑定会话 ID，不读取或创建会话。 */
  session(sessionId: string): IAgentSessionService;

  sendMessage(input: SendAgentMessageRequest, options?: AgentRequestOptions): Promise<SendAgentMessageResult>;
  getAgentRun(input: GetAgentRunRequest, options?: AgentRequestOptions): Promise<AgentRun | undefined>;
  getAgentCommand(
    input: GetAgentCommandRequest,
    options?: AgentRequestOptions,
  ): Promise<AgentCommandReceipt | undefined>;
  watchAgentRun(input: WatchAgentRunRequest, options?: AgentRequestOptions): AsyncIterable<AgentRunEvent>;
  cancelAgentRun(input: CancelAgentRunRequest, options?: AgentRequestOptions): Promise<AgentRun>;
}
