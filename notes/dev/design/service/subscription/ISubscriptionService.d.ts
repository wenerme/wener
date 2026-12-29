export type SubscriptionRef = { type: string; id: string };
export type SubscriptionState = 'Active' | 'Paused' | 'Archived';
export type SubscriptionRequestOptions = { signal?: AbortSignal };
export type PageRequest = { limit?: number; cursor?: string };
export type Page<T> = { items: readonly T[]; nextCursor?: string };

// #region Subscriptions

export type CreateSubscriptionRequest = {
  source: SubscriptionRef;
  eventType: string;
  /** 缺省或空对象表示不过滤，仅支持约定的筛选操作符。 */
  filter?: Record<string, unknown>;
  decision?: string | null;
  target: SubscriptionRef;
  targetOptions?: Record<string, unknown>;
};

export type Subscription = CreateSubscriptionRequest & { id: string; state: SubscriptionState; revision: number };
export type GetSubscriptionRequest = { id: string };
export type ListSubscriptionRequest = PageRequest & { source?: SubscriptionRef; target?: SubscriptionRef; state?: SubscriptionState };
export type UpdateSubscriptionRequest = {
  id: string;
  revision: number;
  /** 仅修改传入字段；`decision: null` 清除自然语言条件。 */
  patch: Partial<CreateSubscriptionRequest & { state: SubscriptionState }>;
};

// #endregion

// #region Delivery History

export type ListSubscriptionDeliveryRequest = PageRequest & { subscriptionId: string };
export type SubscriptionDeliverySummary = {
  id: string;
  status: 'Pending' | 'Deciding' | 'Ready' | 'Delivering' | 'Delivered' | 'Suppressed' | 'Failed';
  attemptCount: number;
  deliveredAt?: string;
  errorCode?: string;
};

// #endregion

export interface ISubscriptionService {
  /** 从可信调用上下文取租户和操作主体，校验订阅 owner 对来源的读权限和对目标的写权限。 */
  createSubscription(input: CreateSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Subscription>;
  getSubscription(input: GetSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Subscription | undefined>;
  listSubscription(input?: ListSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Page<Subscription>>;
  /** 改路线时，重新校验订阅 owner 对新来源的读权限和对新目标的写权限。 */
  updateSubscription(input: UpdateSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Subscription>;
  listSubscriptionDelivery(input: ListSubscriptionDeliveryRequest, options?: SubscriptionRequestOptions): Promise<Page<SubscriptionDeliverySummary>>;
}

// #region Event Publishing and Delivery

/** CloudEvents 1.0 结构化事件信封 */
export interface SubscriptionEvent<T extends Record<string, unknown> = Record<string, unknown>> {
  specversion: '1.0';
  id: string;
  source: string; // e.g. urn:channel:chn_1 / urn:service:tickets
  type: string;   // e.g. channel.message.created.v1 / entity.status.changed.v1
  time: string;   // RFC 3339 timestamp
  subject?: string;
  dataschema?: string;
  datacontenttype?: 'application/json';
  data: T;
}

/** 传给 Target 模块的投递载荷（NATS target subject 消息体） */
export interface SubscriptionDeliveryPayload<T extends Record<string, unknown> = Record<string, unknown>> {
  deliveryId: string;
  subscriptionId: string;
  subscriptionRevision: number;
  targetType: string;
  targetId: string;
  targetOptions: Record<string, unknown>;
  event: SubscriptionEvent<T>;
}

export type PublishEventRequest = { source: SubscriptionRef; event: SubscriptionEvent };

export interface ISubscriptionPublisher {
  /**
   * 校验获授权的来源引用与事件信封的 `source` 一致。每个订阅按事件来源及事件 ID 去重，
   * 匹配并持久化投递后确认受理，不等待目标处理。
   */
  publishEvent(input: PublishEventRequest, options?: SubscriptionRequestOptions): Promise<void>;
}

export interface ISubscriptionTarget {
  /** 返回接收回执引用，不等待执行完成；Agent Session 的引用是已受理的 Input ID。 */
  deliverEvent(input: SubscriptionDeliveryPayload, options?: SubscriptionRequestOptions): Promise<{ referenceId?: string }>;
}

// #endregion
