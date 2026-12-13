export type SubscriptionRef = { type: string; id: string };
export type SubscriptionState = 'Active' | 'Paused' | 'Archived';
export type SubscriptionRequestOptions = { signal?: AbortSignal };
export type PageRequest = { limit?: number; cursor?: string };
export type Page<T> = { items: readonly T[]; nextCursor?: string };

export type CreateSubscriptionRequest = {
  source: SubscriptionRef;
  eventType: string;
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
  patch: Partial<CreateSubscriptionRequest & { state: SubscriptionState }>;
};
export type ListSubscriptionDeliveryRequest = PageRequest & { subscriptionId: string };
export type SubscriptionDeliverySummary = {
  id: string;
  status: 'Pending' | 'Deciding' | 'Ready' | 'Delivering' | 'Delivered' | 'Suppressed' | 'Failed';
  attemptCount: number;
  deliveredAt?: string;
  errorCode?: string;
};

export interface ISubscriptionService {
  createSubscription(input: CreateSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Subscription>;
  getSubscription(input: GetSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Subscription | undefined>;
  listSubscription(input?: ListSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Page<Subscription>>;
  updateSubscription(input: UpdateSubscriptionRequest, options?: SubscriptionRequestOptions): Promise<Subscription>;
  listSubscriptionDelivery(input: ListSubscriptionDeliveryRequest, options?: SubscriptionRequestOptions): Promise<Page<SubscriptionDeliverySummary>>;
}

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
  /** 匹配并持久化应投递的记录后确认入口；不等待目标处理。 */
  publishEvent(input: PublishEventRequest, options?: SubscriptionRequestOptions): Promise<void>;
}

export interface ISubscriptionTarget {
  /** 目标接收后返回输入、命令或请求引用。 */
  deliverEvent(input: SubscriptionDeliveryPayload, options?: SubscriptionRequestOptions): Promise<{ referenceId?: string }>;
}
