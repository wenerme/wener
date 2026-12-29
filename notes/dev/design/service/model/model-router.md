---
title: Model Router
tags:
  - Design
  - Interface
---

# Model Router

一个模型可以有多个可执行的接入位置。Router 先排除不满足授权和能力约束的位置，再按容量、价格或延迟选择一次尝试的 Route。换接入位置不能改变调用方允许的执行范围。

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
| Route    | 一次调用可用的 Provider、Account、Endpoint、协议和上游模型组合。                         |

## 选路

1. **筛候选**：模型、协议、模态、上下文和参数要满足请求。账号授权、地域、数据策略和价格上限是硬约束，优先级、权重、预估成本、延迟和负载用于给合格候选排序。
2. **占位**：为本次尝试预留并发和配额。没有合格 Route 和合格 Route 暂时无容量是两种失败；前者要查约束，后者才可能等待容量。限额可能在 Account 层共享，也可能按部署单独设置。
3. **回报实测**：以实际使用的 Route 记录耗时、结果和上游用量。并发、延迟、错误率与冷却时间随运行变化，应与模型目录里的静态能力分开。

## Router 和 Adapter 分工 {#内部接口}

把选路和上游调用分开，Router 可以仅凭能力需求和可信授权上下文作决定，不接触完整请求正文或凭据。Adapter 在选定范围内完成协议适配和鉴权。Router 预留容量只表示某条路可以试一次，不能当作上游的受理回执。

## 重试与回退

- `Retry` 重试同一 Route，`Fallback` 尝试其他允许的 Route。续接标识绑定原请求和授权范围，不默认替换调用方指定的模型。同一个逻辑请求可以产生多次独立尝试，要能分别归因。[AI Model Schema](../../schema/ai/model/README.md)
- 所有尝试共享总 deadline 和次数预算。`429` 按限额范围处理，遵守 `Retry-After`；熔断按实际故障范围隔离，不因单个 Account 失败就下线整个 Provider。无效请求或权限拒绝不靠换账户解决。
- 已向客户端输出后，不能在原请求中静默地从头重跑，即使沿用同一 Route。尚未输出也不等于上游未受理；已受理的异步任务回到原 Provider / Account 查询或取消。提交结果未知且可能产生费用时先对账，幂等键只能在上游承诺的范围内复用。
- Adapter 在完成、取消或失败后归还占用；租约到期只释放容量，不表示上游已取消。选路或占用结算成功都不能代替实际的供应商成本和客户端用量记录。

## 参考

- [LiteLLM Load Balancing](https://docs.litellm.ai/docs/proxy/load_balancing) · [Fallbacks](https://docs.litellm.ai/docs/proxy/reliability)
- [OpenRouter Provider Routing](https://openrouter.ai/docs/guides/routing/provider-selection)
