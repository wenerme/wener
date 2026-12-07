---
title: Subscription Service
tags:
  - Design
  - Interface
---

# Subscription Service

- 订阅把一个来源的事件按 `filter` / `decision` 投递到一个目标。来源模块负责产生事件，目标模块负责实际操作；Subscription Service 管理订阅、匹配与投递记录。
- [Subscription Schema](../schema/subscription/README.md) 定义存储、CloudEvents 信封、NATS Subject 和状态机。这里定义模块之间的调用边界。

```text
Source ──▶ publishEvent ──▶ filter ──▶ Delivery ──▶ decision? ──▶ Target
```

## 订阅管理

接口从可信调用上下文取得租户和操作主体。创建或改路线时，检查 owner 可读来源、可写目标。更新使用 `revision`；暂停或归档不再匹配新事件，已经生成的投递仍保留其快照。

```ts
type SubscriptionRef = { type: string; id: string };
type SubscriptionState = 'Active' | 'Paused' | 'Archived';
type SubscriptionRequestOptions = { signal?: AbortSignal };
type PageRequest = { limit?: number; cursor?: string };
type Page<T> = { items: readonly T[]; nextCursor?: string };

type CreateSubscriptionRequest = {
  source: SubscriptionRef;
  eventType: string;
  filter?: Record<string, unknown>;
  decision?: string | null;
  target: SubscriptionRef;
  targetOptions?: Record<string, unknown>;
};

type Subscription = CreateSubscriptionRequest & { id: string; state: SubscriptionState; revision: number };
type GetSubscriptionRequest = { id: string };
type ListSubscriptionRequest = PageRequest & { source?: SubscriptionRef; target?: SubscriptionRef; state?: SubscriptionState };
type UpdateSubscriptionRequest = {
  id: string;
  revision: number;
  patch: Partial<CreateSubscriptionRequest & { state: SubscriptionState }>;
};
type ListSubscriptionDeliveryRequest = PageRequest & { subscriptionId: string };
type SubscriptionDeliverySummary = {
  id: string;
  status: 'Pending' | 'Deciding' | 'Ready' | 'Delivering' | 'Delivered' | 'Suppressed' | 'Failed';
  attemptCount: number;
  deliveredAt?: string;
  errorCode?: string;
};

interface ISubscriptionService {
  createSubscription(input: CreateSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Subscription>;
  getSubscription(input: GetSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Subscription | undefined>;
  listSubscription(input?: ListSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Page<Subscription>>;
  updateSubscription(input: UpdateSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Subscription>;
  listSubscriptionDelivery(input: ListSubscriptionDeliveryRequest, options?: SubscriptionRequestOptions): Promise<Page<SubscriptionDeliverySummary>>;
}
```

创建时省略 `filter` 或传 `{}` 表示不过滤；更新补丁只修改传入的字段，`decision: null` 清除自然语言条件。`filter` 只支持明确列出的操作符，不承诺完整 MongoDB 查询语义。

## 发布与接收

`SubscriptionEvent` 和 `SubscriptionDeliveryPayload` 复用 Schema 的类型。事件中的 `source` 是 CloudEvents URI；匹配用的 `type` / `id` 来自已授权的来源模块，不从事件 `data` 推断租户或权限。入口应校验来源引用与信封一致。

```ts
type PublishEventRequest = { source: SubscriptionRef; event: SubscriptionEvent };

interface ISubscriptionPublisher {
  /** 匹配并持久化应投递的记录后确认入口；不等待目标处理。 */
  publishEvent(input: PublishEventRequest, options?: SubscriptionRequestOptions): Promise<void>;
}

interface ISubscriptionTarget {
  /** 目标接收后返回自己的命令或请求引用。 */
  deliverEvent(input: SubscriptionDeliveryPayload, options?: SubscriptionRequestOptions): Promise<{ referenceId?: string }>;
}
```

- 静态过滤在前；需要 `decision` 时，通过 [Model Service](./model.md#model-service) 的 `decide` 判定，决策只返回结果，不替代权限检查，也不执行目标操作。投递重试复用已保存的决策。
- 每条订阅按 `event.source` + `event.id` 去重；投递行冻结订阅版本、目标和事件。目标用 `deliveryId` 去重，租约 token 用于拒绝过期 worker 的写回。NATS 可唤醒 worker，DB 投递记录才是补偿与重试的依据，不承诺端到端 exactly-once。
- `Delivered` 表示目标已接收：Channel 或 Agent 命令入队、Webhook 返回成功。Channel 是否 `Sent`、Agent 是否完成，分别由目标模块查询。需要跟进时使用 `referenceId`。
- 实际投递前复检权限。渠道转发需保留来源或回环标记，避免消息回流后再次触发同一订阅；Webhook 只走已授权端点和出站策略。
