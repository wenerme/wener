export type ChannelRequestOptions = Readonly<{ signal?: AbortSignal }>;
/** `before` 用于向前翻页，不是事件流游标。 */
export type PageRequest = { limit?: number; before?: string };
export type Page<T> = { items: readonly T[]; beforeCursor?: string };

export type Channel = { id: string; platform: string; name?: string };
export type Conversation = { id: string; channelId: string; title?: string };

export type MessagePart = { type: 'text'; text: string } | { type: 'image'; attachmentId: string };

export type Message = {
  id: string;
  conversationId: string;
  senderId?: string;
  threadId?: string;
  replyToMessageId?: string;
  content: readonly MessagePart[];
  createdAt: string;
} & ({ direction: 'inbound' } | { direction: 'outbound'; deliveryStatus: 'pending' | 'sent' | 'failed' });

export type GetChannelRequest = { channelId: string };
export type ListConversationRequest = PageRequest & { channelId?: string };
export type GetConversationRequest = { conversationId: string };
export type ListMessageRequest = PageRequest & { conversationId: string; threadId?: string };
/** `streamCursor` 是与本次快照衔接的事件位置，用于开始订阅后续变化。 */
export type ListMessageResult = Page<Message> & { streamCursor: string };

/** 线程和回复目标必须属于目标会话；不支持所请求的投递方式时不改投其他位置。 */
export type SendMessageRequest = {
  conversationId: string;
  threadId?: string;
  replyToMessageId?: string;
  content: readonly MessagePart[];
  /** 重试同一次发送时复用同一个键。 */
  idempotencyKey: string;
};

/** 首次订阅用快照的 `streamCursor`；断线续接用最后已处理事件的 `cursor`。 */
export type SubscribeMessageRequest = { conversationId: string; after?: string };
export type MessageEvent = { type: 'message.created' | 'message.updated'; cursor: string; message: Message };

export interface IChannelService {
  listChannel(options?: ChannelRequestOptions): Promise<readonly Channel[]>;
  getChannel(input: GetChannelRequest, options?: ChannelRequestOptions): Promise<Channel | undefined>;
  listConversation(input?: ListConversationRequest, options?: ChannelRequestOptions): Promise<Page<Conversation>>;
  getConversation(input: GetConversationRequest, options?: ChannelRequestOptions): Promise<Conversation | undefined>;
  listMessage(input: ListMessageRequest, options?: ChannelRequestOptions): Promise<ListMessageResult>;
  /** 只确认本地已受理，返回时可以是 `pending`；`sent` 表示上游接受，不表示送达或已读。 */
  sendMessage(input: SendMessageRequest, options?: ChannelRequestOptions): Promise<Message>;
  subscribeMessage(input: SubscribeMessageRequest, options?: ChannelRequestOptions): AsyncIterable<MessageEvent>;
}
