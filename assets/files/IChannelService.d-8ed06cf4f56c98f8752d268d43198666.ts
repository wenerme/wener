export type ChannelRequestOptions = Readonly<{ signal?: AbortSignal }>;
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
export type ListMessageResult = Page<Message> & { streamCursor: string };

export type SendMessageRequest = {
  conversationId: string;
  threadId?: string;
  replyToMessageId?: string;
  content: readonly MessagePart[];
  idempotencyKey: string;
};

export type SubscribeMessageRequest = { conversationId: string; after?: string };
export type MessageEvent = { type: 'message.created' | 'message.updated'; cursor: string; message: Message };

export interface IChannelService {
  listChannel(options?: ChannelRequestOptions): Promise<readonly Channel[]>;
  getChannel(input: GetChannelRequest, options?: ChannelRequestOptions): Promise<Channel | undefined>;
  listConversation(input?: ListConversationRequest, options?: ChannelRequestOptions): Promise<Page<Conversation>>;
  getConversation(input: GetConversationRequest, options?: ChannelRequestOptions): Promise<Conversation | undefined>;
  listMessage(input: ListMessageRequest, options?: ChannelRequestOptions): Promise<ListMessageResult>;
  sendMessage(input: SendMessageRequest, options?: ChannelRequestOptions): Promise<Message>;
  subscribeMessage(input: SubscribeMessageRequest, options?: ChannelRequestOptions): AsyncIterable<MessageEvent>;
}
