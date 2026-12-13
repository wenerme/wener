export type BrowserRequestOptions = { signal?: AbortSignal };
export type BrowserPage<T> = { items: readonly T[]; nextCursor?: string };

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

export interface IBrowserDiscoveryService {
  getBrowser(input: GetBrowserRequest, options?: BrowserRequestOptions): Promise<BrowserInstanceInfo | undefined>;
  listBrowser(input?: ListBrowserRequest, options?: BrowserRequestOptions): Promise<BrowserPage<BrowserInstanceInfo>>;
}

export type BrowserWindow = { id: string; focused?: boolean };
export type BrowserTab = { id: string; windowId: string; url?: string; title?: string; active?: boolean };
export type BrowserTabRef = { tabId: string };
export type ListBrowserTabRequest = { windowId?: string };
export type OpenBrowserTabRequest = { url: string; windowId?: string; foreground?: boolean };
export type NavigateBrowserTabRequest = BrowserTabRef & { url: string; foreground?: boolean };

export interface IBrowserService {
  getInfo(options?: BrowserRequestOptions): Promise<BrowserInfo>;
  listWindow(options?: BrowserRequestOptions): Promise<readonly BrowserWindow[]>;
  listTab(input?: ListBrowserTabRequest, options?: BrowserRequestOptions): Promise<readonly BrowserTab[]>;
  getTab(input: BrowserTabRef, options?: BrowserRequestOptions): Promise<BrowserTab | undefined>;
  openTab(input: OpenBrowserTabRequest, options?: BrowserRequestOptions): Promise<BrowserTab>;
  navigate(input: NavigateBrowserTabRequest, options?: BrowserRequestOptions): Promise<BrowserTab>;
  closeTab(input: BrowserTabRef, options?: BrowserRequestOptions): Promise<void>;
}
