import type { ApiType } from '@wener/client/api/schema';
import type {
  CountTokensRequest,
  DecideRequest,
  EditImageRequest,
  EmbedRequest,
  GenerateImageRequest,
  GenerateMessageRequest,
  ListModelRequest,
  ModelDecideResult,
  ModelEmbedResult,
  ModelImageResult,
  ModelListResult,
  ModelMessageResult,
  ModelRerankResult,
  ModelStreamPart,
  ModelTokenCountResult,
  RerankRequest,
} from '@wener/common/ai/model';
import type { ImageModel, LanguageModel } from 'ai';

export type { ApiType };
export type {
  CountTokensRequest,
  DecideRequest,
  EditImageRequest,
  EmbedRequest,
  GenerateImageRequest,
  GenerateMessageRequest,
  ListModelRequest,
  ModelDecideResult,
  ModelEmbedResult,
  ModelImageResult,
  ModelListResult,
  ModelMessageResult,
  ModelRerankResult,
  ModelStreamPart,
  ModelTokenCountResult,
  RerankRequest,
};

export type ModelServiceRequestOptions = Readonly<{
  /** 取消信号传给上游请求和读流，但不保证上游已撤销请求。 */
  signal?: AbortSignal;
}>;

// #region Model Catalog Types

export type GetModelRequest = { id: string };

export type ModelInfo = {
  id: string;
  title?: string;
  description?: string;
  ownedBy?: string;
  createdAt?: number; // Unix 时间戳，秒
  apis?: ApiType[];
  inputs?: string[]; // 输入模态，例如 text、image、audio
  outputs?: string[]; // 输出模态，例如 text、audio、embedding
  contextWindow?: number; // Token
  maxOutputTokens?: number;
  supportedParameters?: string[];
};

// #endregion

export interface IModelService {
  // #region Invocation

  generateMessage(input: GenerateMessageRequest, options?: ModelServiceRequestOptions): Promise<ModelMessageResult>;
  streamMessage(input: GenerateMessageRequest, options?: ModelServiceRequestOptions): AsyncIterable<ModelStreamPart>;

  embed(input: EmbedRequest, options?: ModelServiceRequestOptions): Promise<ModelEmbedResult>;
  rerank(input: RerankRequest, options?: ModelServiceRequestOptions): Promise<ModelRerankResult>;
  decide(input: DecideRequest, options?: ModelServiceRequestOptions): Promise<ModelDecideResult>;

  generateImage(input: GenerateImageRequest, options?: ModelServiceRequestOptions): Promise<ModelImageResult>;
  editImage(input: EditImageRequest, options?: ModelServiceRequestOptions): Promise<ModelImageResult>;
  countTokens(input: CountTokensRequest, options?: ModelServiceRequestOptions): Promise<ModelTokenCountResult>;

  // #endregion

  // #region Model Catalog

  listModel(input?: ListModelRequest, options?: ModelServiceRequestOptions): Promise<ModelListResult>;
  getModel(input: GetModelRequest, options?: ModelServiceRequestOptions): Promise<ModelInfo>;

  // #endregion
}

// #region Registry

export type ModelProviderInfo = Readonly<{
  name: string;
  title?: string;
  description?: string;
  /** Provider 层声明的协议；模型可单独覆盖。 */
  apis: readonly ApiType[];
}>;

export type RequestConf = {
  baseUrl?: string;
  apiKey?: string;
  headers?: Record<string, string>;
};

/** 内部配置；不作为 Provider 目录的返回类型。 */
export type ModelProviderConf = RequestConf & {
  name?: string; // 省略时取 baseUrl 的 host
  title?: string;
  description?: string;
  api?: ApiType; // 默认协议
  apis?: ApiType[];
  endpoints?: Partial<Record<ApiType, string>>; // 同源的上游路径覆盖
  models?: Record<string, ModelProviderModelConf>; // 以目录模型 ID 为键
};

export type ModelProviderModelConf = {
  name?: string;
  title?: string;
  description?: string;
  api?: ApiType;
  apis?: ApiType[];
  upstreamModelName?: string; // 省略时使用目录模型 ID
  inputs?: string[]; // 输入模态，例如 text、image、audio
  outputs?: string[]; // 输出模态，例如 text、audio、embedding
  contextWindow?: number; // Token
  maxOutputTokens?: number;
  supportedParameters?: string[];
};

export type GetProviderRequest = { name: string };
export type GetModelServiceRequest = { provider: string };

export type ResolveModelRequest = {
  model?: string;
  provider?: string;
  api?: ApiType;
};

export type ResolvedModel = {
  provider: ModelProviderInfo;
  model: ModelInfo;
};

export interface IModelProviderRegistry {
  listProvider(): ModelProviderInfo[];
  getProvider(input: GetProviderRequest): ModelProviderInfo | undefined;

  resolveModel(input: ResolveModelRequest): ResolvedModel | undefined;
  resolveLanguageModel(input: ResolveModelRequest): LanguageModel | undefined;
  resolveImageModel(input: ResolveModelRequest): ImageModel | undefined;
  getModelService(input: GetModelServiceRequest): IModelService | undefined;
}

// #endregion

// #region Functions

export type ModelFunctionConf = {
  provider?: string;
  model?: string;
  api?: string;
  systemPrompt?: string;
  /** 模板正文而非模板 ID；业务侧用当次输入与运行上下文渲染。 */
  systemPromptTemplate?: string;
  thinkingLevel?: string;
  params?: Record<string, unknown>;
};

// #endregion
