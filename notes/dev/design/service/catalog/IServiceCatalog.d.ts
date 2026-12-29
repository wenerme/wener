// #region Catalog primitives

export type CatalogRequestOptions = { signal?: AbortSignal };

/** Provider 注册的服务类型标识，不是固定枚举。 */
export type ServiceType = string;

// #endregion

// #region Service instances

export type ServiceInfo = {
  /** 在当前目录作用域内唯一的实例标识，不是上游连接或路由参数。 */
  id: string;
  /** 可用于配置和 CLI 引用的稳定短名。 */
  key?: string;
  type: ServiceType;
  title?: string;
  summary?: string;
  description?: string;
  /** 描述服务的操作模式，不表示调用方有读或调用权限。 */
  readonly: boolean;
};

export type GetServiceRequest = { id: string; key?: never } | { key: string; id?: never };
export type ListServiceRequest = {
  /** 精确匹配类型标识；别名由调用方转换。 */
  type?: ServiceType;
  query?: string;
  /** 只能续查发出游标的目录、实例列表与相同筛选条件。 */
  cursor?: string;
  limit?: number;
};
export type ListServiceResult = { items: readonly ServiceInfo[]; nextCursor?: string };

// #endregion

// #region Service schemas

/** JSON Schema 文档，可为布尔值或包含 schema keywords 的对象。 */
export type ServiceConfigSchema = boolean | Readonly<Record<string, unknown>>;

/** 一个已注册的服务类型，不是服务实例。用 `type` 与 {@link ServiceInfo} 关联。 */
export type ServiceSchema = {
  type: ServiceType;
  title?: string;
  summary?: string;
  description?: string;
  /**
   * 可向调用方公开的配置 JSON Schema，不含实例配置、端点或凭据；
   * `default`、`examples` 和引用目标也遵守可见范围。缺省不表示无配置约束。
   */
  publicConfigSchema?: ServiceConfigSchema;
};

export type ListServiceSchemaRequest = {
  /** 精确筛选已注册的类型。 */
  type?: ServiceType;
  query?: string;
  /** 只能续查发出游标的目录、类型列表与相同筛选条件。 */
  cursor?: string;
  limit?: number;
};
export type ListServiceSchemaResult = { items: readonly ServiceSchema[]; nextCursor?: string };

// #endregion

/** 只读发现接口；返回的实例或类型描述都不授予调用权限。 */
export interface IServiceCatalog {
  /** 返回调用方可发现的服务；不可见的服务按未找到处理。 */
  getService(input: GetServiceRequest, options?: CatalogRequestOptions): Promise<ServiceInfo | undefined>;

  /** 按调用方可见范围查询目录，分页游标由服务端生成。 */
  listService(input?: ListServiceRequest, options?: CatalogRequestOptions): Promise<ListServiceResult>;

  /** 列出调用方可发现的已注册类型，即使该类型当前没有可见实例。 */
  listServiceSchema(input?: ListServiceSchemaRequest, options?: CatalogRequestOptions): Promise<ListServiceSchemaResult>;
}
