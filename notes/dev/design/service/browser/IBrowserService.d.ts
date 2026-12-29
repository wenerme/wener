export type BrowserRequestOptions = { signal?: AbortSignal };
export type BrowserPage<T> = { items: readonly T[]; nextCursor?: string };

// #region Discovery

export type BrowserInfo = {
  instanceId: string;
  alias?: string;
  hostName?: string;
  browserType?: string;
  capabilities: readonly string[];
};

export type BrowserInstanceInfo = BrowserInfo & { lastSeenAt: string; expiresAt?: string };
export type GetBrowserRequest = { instanceId: string };
export type ListBrowserRequest = {
  query?: string;
  requiredCapabilities?: readonly string[];
  cursor?: string;
  limit?: number;
};

/**
 * 只返回当前主体可发现且登记未过期的实例，不承诺下次仍可达或可操作。
 * 不返回连接凭据、标签页 URL 或页面内容。
 */
export interface IBrowserDiscoveryService {
  getBrowser(input: GetBrowserRequest, options?: BrowserRequestOptions): Promise<BrowserInstanceInfo | undefined>;
  listBrowser(input?: ListBrowserRequest, options?: BrowserRequestOptions): Promise<BrowserPage<BrowserInstanceInfo>>;
}

// #endregion

// #region Tabs

export type BrowserWindow = { id: string; focused?: boolean };
export type BrowserTab = { id: string; windowId: string; url?: string; title?: string; active?: boolean };
export type BrowserTabRef = { tabId: string };
export type ListBrowserTabRequest = { windowId?: string };
export type OpenBrowserTabRequest = { url: string; windowId?: string; foreground?: boolean };
export type NavigateBrowserTabRequest = BrowserTabRef & { url: string; foreground?: boolean };

/** 窗口和标签页标识仅在选定实例内有效；实例离线时不改投别处。 */
export interface IBrowserService {
  getInfo(options?: BrowserRequestOptions): Promise<BrowserInfo>;
  listWindow(options?: BrowserRequestOptions): Promise<readonly BrowserWindow[]>;
  listTab(input?: ListBrowserTabRequest, options?: BrowserRequestOptions): Promise<readonly BrowserTab[]>;
  getTab(input: BrowserTabRef, options?: BrowserRequestOptions): Promise<BrowserTab | undefined>;
  /** 默认在后台打开，不激活窗口。 */
  openTab(input: OpenBrowserTabRequest, options?: BrowserRequestOptions): Promise<BrowserTab>;
  /** 默认在后台导航，不激活窗口。 */
  navigate(input: NavigateBrowserTabRequest, options?: BrowserRequestOptions): Promise<BrowserTab>;
  closeTab(input: BrowserTabRef, options?: BrowserRequestOptions): Promise<void>;
}

// #endregion
