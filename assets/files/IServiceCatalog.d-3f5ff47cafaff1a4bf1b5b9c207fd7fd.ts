export type CatalogRequestOptions = { signal?: AbortSignal };

export type ServiceInfo = {
  id: string;
  key?: string;
  type: string;
  title?: string;
  summary?: string;
  description?: string;
  readonly: boolean;
};

export type GetServiceRequest = { id: string } | { key: string };
export type ListServiceRequest = { type?: string; query?: string; cursor?: string; limit?: number };
export type ListServiceResult = { items: readonly ServiceInfo[]; nextCursor?: string };

export interface IServiceCatalog {
  /** 返回调用方可发现的服务；不可见的服务按未找到处理。 */
  getService(input: GetServiceRequest, options?: CatalogRequestOptions): Promise<ServiceInfo | undefined>;

  /** 按调用方可见范围查询目录，分页游标由服务端生成。 */
  listService(input?: ListServiceRequest, options?: CatalogRequestOptions): Promise<ListServiceResult>;
}
