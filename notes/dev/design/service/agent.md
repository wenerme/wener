---
title: Agent Service
tags:
  - Design
  - Interface
---

# Agent Service

| subject  | for                                                |
| -------- | -------------------------------------------------- |
| Template | 可选的创建配置，初始值复制到 Session，不随模板修改 |
| Session  | 持久会话、消息历史、模型和 Workspace 绑定          |
| Run      | 会话内的一次执行，记录状态、输出和用量汇总         |
| Command  | 发给外部运行实例的命令；确认投递不表示 Run 已完成  |

## 会话与消息

```ts
type AgentRequestOptions = { signal?: AbortSignal };
type AgentPageRequest = { cursor?: string; limit?: number };
type AgentPage<T> = { items: readonly T[]; nextCursor?: string };
type AgentWorkspaceRef = { workspaceId: string; path?: string };

type AgentSession = {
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

type AgentInputPart = { type: 'text'; text: string } | { type: 'file'; attachmentId: string };
type AgentMessageContent =
  | string
  | number
  | boolean
  | null
  | readonly AgentMessageContent[]
  | { readonly [key: string]: AgentMessageContent };
type AgentMessagePart = { id: string; type: string; text?: string; data?: unknown };
type AgentMessage = {
  id: string;
  sessionId: string;
  runId?: string;
  sequence: number;
  role: 'system' | 'developer' | 'user' | 'assistant' | 'tool';
  status: 'Pending' | 'Streaming' | 'Completed' | 'Failed' | 'Cancelled';
} & ({ content: AgentMessageContent; parts?: never } | { content?: never; parts?: readonly AgentMessagePart[] });

type CreateAgentSessionRequest = { templateId?: string; title?: string; workspace?: AgentWorkspaceRef; model?: string };
type GetAgentSessionRequest = { sessionId: string };
type GetAgentMessageRequest = { messageId: string };
type ListAgentMessageRequest = AgentPageRequest & { sessionId: string };
type SendAgentMessageRequest = {
  sessionId: string;
  content: readonly AgentInputPart[];
  idempotencyKey: string;
  delivery?: { type: 'FollowUp' } | { type: 'Steer'; runId: string };
};

type SendAgentMessageResult =
  | { acceptance: 'MessageRecorded'; messageId: string; runId?: string }
  | { acceptance: 'CommandQueued'; commandId: string; messageId?: string };
```

- `FollowUp` 是默认值：会话忙时排队，空闲时可以启动新一轮。`Steer` 必须指向还在运行的指定 Run，并由执行端确认支持；出队时也核对目标，不把过期的 steer 送到下一轮，也不回退到 `FollowUp`。`StoreOnly` 不支持 `sendMessage`；历史推送另走写入接口，不触发执行。
- 读取消息时正文只返回内联 `content` 或独立 `parts`，未生成正文时两者都可省略。`sendMessage` 的输入是统一 DTO，不要求把每段拆成存储行。`historySource` 为 `Runtime` 时，先看 Adapter 能否回读；本地副本可能不完整。
- 写入方按主体和会话为幂等键设作用域，匹配原请求后返回原受理结果。发送结果只确认已记录或已入队，忙时可能还没有 Run；分配后可从消息或 Command 回执取得 `runId`。

## 运行、观察与取消

```ts
type AgentRun = {
  id: string;
  sessionId: string;
  status: 'Queued' | 'Running' | 'Waiting' | 'Completed' | 'Failed' | 'Cancelled';
  usage?: Record<string, unknown>;
  cancelRequestedAt?: string;
};
type AgentCommandReceipt = {
  id: string;
  status: 'Queued' | 'Dispatching' | 'Held' | 'Delivered' | 'DeliveryUnknown' | 'Failed' | 'Cancelled' | 'Expired';
  runId?: string;
};
type AgentRunEvent = { cursor?: string } & (
  | { type: 'RunChanged'; run: AgentRun }
  | { type: 'MessageChanged'; message: AgentMessage }
  | { type: 'TextDelta'; messageId: string; partId?: string; delta: string }
);

type GetAgentRunRequest = { runId: string };
type GetAgentCommandRequest = { commandId: string };
type WatchAgentRunRequest = { runId: string; after?: string };
type CancelAgentRunRequest = { runId: string };

interface IAgentService {
  createAgentSession(input: CreateAgentSessionRequest, options?: AgentRequestOptions): Promise<AgentSession>;
  getAgentSession(input: GetAgentSessionRequest, options?: AgentRequestOptions): Promise<AgentSession | undefined>;
  listAgentSession(input?: AgentPageRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentSession>>;
  getAgentMessage(input: GetAgentMessageRequest, options?: AgentRequestOptions): Promise<AgentMessage | undefined>;
  listAgentMessage(input: ListAgentMessageRequest, options?: AgentRequestOptions): Promise<AgentPage<AgentMessage>>;
  sendMessage(input: SendAgentMessageRequest, options?: AgentRequestOptions): Promise<SendAgentMessageResult>;
  getAgentRun(input: GetAgentRunRequest, options?: AgentRequestOptions): Promise<AgentRun | undefined>;
  getAgentCommand(
    input: GetAgentCommandRequest,
    options?: AgentRequestOptions,
  ): Promise<AgentCommandReceipt | undefined>;
  watchAgentRun(input: WatchAgentRunRequest, options?: AgentRequestOptions): AsyncIterable<AgentRunEvent>;
  cancelAgentRun(input: CancelAgentRunRequest, options?: AgentRequestOptions): Promise<AgentRun>;
}
```

- 会话 `state`、运行实例的 `presence` 和 Run 的 `status` 分开。停止 watch 只停止等待；`cancelAgentRun` 记录协作式取消，不能撤销已完成的工具操作。外部运行不支持取消时明确报错。
- `cursor` 仅用于支持可续读的 Run 事件流，不是消息 `sequence`。游标过期或 Adapter 不支持续读时，重新读取持久消息和 Run 状态，再观察新事件。`TextDelta` 无 `partId` 时对应整个内联文本；最终内容以持久历史为准，不依赖客户端把 delta 拼全。
- 有效用户和实际执行主体分别记录；非人类执行身份使用 [Service Account](../schema/service-account/README.md)。执行前按实际主体校验 [Workspace](./workspace.md)、工具和 [Model Service](./model.md#model-service) 权限。Channel / Subscription 通过同一个受理入口触发消息；底层模型网关不依赖 Agent Session 或 Run。

## Session Type

- `Native` 由服务驱动
- `External` 由 Adapter 转发支持的操作
- `StoreOnly` 提供会话持久化
