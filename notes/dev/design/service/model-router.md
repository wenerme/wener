---
title: Model Router
tags:
  - Design
  - Interface
---

# Model Router

```text
Model Service ──▶ acquire route ──▶ Provider Adapter ──▶ Upstream
                       ▲                  │
                       └── attempt      ──┘
```

| subject  | for                                                                                      |
| -------- | ---------------------------------------------------------------------------------------- |
| Model    | 调用方使用的模型名、能力与协议限制；一个模型可以有多条 Route。                           |
| Provider | 上游供应商及其协议适配。                                                                 |
| Account  | 供应商侧的调用身份与用量归属，例如项目、采购账号或 BYOK；凭据只由 Adapter 在服务端解析。 |
| Endpoint | 实际接入点，例如地域、部署或 API base。                                                  |
| Route    | 一组可执行的 `providerId`、`accountId`、`endpointId`、`api` 和 `upstreamModel`。         |

## 选路

1. **筛候选**：保留符合模型、协议、模态、上下文与所需参数的 Route，再按调用方授权、地域、数据策略和价格上限过滤。换 Account 或做 fallback 也不能绕过这些约束。
2. **选并占位**：在可用候选中按优先级、权重、成本、延迟或负载选择，申请本次调用所需的并发和配额。没有合格候选与候选暂时无容量，应返回不同的错误。
3. **回报实测**：记录真实 Provider / Account / Route、耗时、结果及上游用量。`rpm` / `tpm` 可以是 Account 共享配额，也可以是部署独立限制；当前并发、延迟、错误率与冷却时间是运行数据，不写进 `ai_model.capabilities`。

## 内部接口

`acquireRoute` 只返回引用和短期额度占用，不暴露密钥或接收完整模型请求体。授权上下文由网关注入；调用方传入的模型名和偏好不等于账户使用权限。

```ts
type AcquireRouteRequest = {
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

type ModelRouteLease = {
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

type ReportRouteAttemptRequest = {
  leaseId: string;
  result: 'Success' | 'RateLimited' | 'Unavailable' | 'Rejected' | 'Cancelled' | 'Error';
  upstreamAcceptance: 'NotAccepted' | 'Accepted' | 'Unknown';
  clientOutputStarted: boolean;
  durationMs: number;
  retryAfterMs?: number;
  upstreamUsage?: { inputTokens?: number; outputTokens?: number };
};

type RouteContinuation =
  | { action: 'Stop' | 'Reconcile' }
  | { action: 'Retry' | 'Fallback'; continuationId: string; notBeforeAt?: string };

interface IModelRouter {
  /** 按当前策略选路并预留本次尝试的额度。 */
  acquireRoute(input: AcquireRouteRequest, options?: { signal?: AbortSignal }): Promise<ModelRouteLease>;

  /** 幂等回报结果并结算占用；重复回报不应重复扣额度。 */
  reportRouteAttempt(input: ReportRouteAttemptRequest): Promise<RouteContinuation>;
}
```

## 重试与回退

- `Retry` 重试同一 Route，`Fallback` 尝试其他允许的 Route。替换用户请求的模型只在策略明确允许时进行。续接标识绑定原请求和授权范围；每次实际尝试分配新的 `taskId`，沿用 `requestId`。[AI Model Schema](../schema/ai/model/README.md)
- 所有尝试共享总 deadline 和次数预算。`429` 按限额范围处理，遵守 `Retry-After`；熔断按实际故障范围隔离，不因单个 Account 失败就下线整个 Provider。无效请求或权限拒绝不靠换账户解决。
- 流式内容已经发给客户端时，不静默切换 Route。上游已接受异步任务后，查询和取消都回到原 Provider / Account；提交结果未知且可能产生费用时先对账，不能把超时当成未受理。幂等键只能在其上游承诺的范围内复用。
- Adapter 在完成、取消或失败后归还占用；租约到期是故障兜底，不表示上游已取消。Router 的成功回报不替代 `ai_model_usage` 的供应商成本或客户端用量记录。

## 参考

- [LiteLLM Load Balancing](https://docs.litellm.ai/docs/proxy/load_balancing) · [Fallbacks](https://docs.litellm.ai/docs/proxy/reliability)
- [OpenRouter Provider Routing](https://openrouter.ai/docs/guides/routing/provider-selection)
