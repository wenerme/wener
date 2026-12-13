export type AcquireRouteRequest = {
  requestId: string;
  taskId: string;
  model: string;
  operation: string;
  clientApi?: string;
  inputModalities?: readonly string[];
  outputModalities?: readonly string[];
  requiredCapabilities?: readonly string[];
  requiredParameters?: readonly string[];
  estimatedInputTokens?: number;
  maxOutputTokens?: number;
  deadlineAt?: string;
  continuationId?: string;
};

export type ModelRouteLease = {
  leaseId: string;
  expiresAt: string;
  route: {
    id: string;
    providerId: string;
    accountId: string;
    endpointId: string;
    api: string;
    upstreamModel: string;
  };
};

export type ReportRouteAttemptRequest = {
  leaseId: string;
  result: 'Success' | 'RateLimited' | 'Unavailable' | 'Rejected' | 'Cancelled' | 'Error';
  upstreamAcceptance: 'NotAccepted' | 'Accepted' | 'Unknown';
  clientOutputStarted: boolean;
  durationMs: number;
  retryAfterMs?: number;
  upstreamUsage?: { inputTokens?: number; outputTokens?: number };
};

export type RouteContinuation =
  | { action: 'Stop' | 'Reconcile' }
  | { action: 'Retry' | 'Fallback'; continuationId: string; notBeforeAt?: string };

export interface IModelRouter {
  /** 按当前策略选路并预留本次尝试的额度。 */
  acquireRoute(input: AcquireRouteRequest, options?: { signal?: AbortSignal }): Promise<ModelRouteLease>;

  /** 幂等回报结果并结算占用；重复回报不应重复扣额度。 */
  reportRouteAttempt(input: ReportRouteAttemptRequest): Promise<RouteContinuation>;
}
