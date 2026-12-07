---
title: Browser Service
tags:
  - Design
  - Interface
---

# Browser Service

从可访问的浏览器实例中发现目标，选定实例后操作其中的窗口、标签页和页面。

| interface | for |
| --- | --- |
| `IBrowserDiscoveryService` | 发现实例，查询身份、在线登记和能力 |
| `IBrowserService` | 操作已选定的单个浏览器实例 |
| Browser Registry | 运行端注册、心跳、过期与注销，属于接入面 |

- Discovery 是只读接口，不负责启动浏览器、分配实例或批量操作。若以后需要管理浏览器进程和生命周期，再引入 Browser Manager。
- `instanceId` 标识一个可独立寻址的浏览器运行实例。一个主机可以有多个实例；`alias`、`hostName` 等用于搜索和展示，不作为操作路由。

## Browser Discovery

参考 [Service Catalog](./design-service-catalog.md)，但这里发现的是浏览器的运行实例，而非一般服务目录中的服务定义。

```ts
type BrowserRequestOptions = { signal?: AbortSignal };
type BrowserPage<T> = { items: readonly T[]; nextCursor?: string };

type BrowserInfo = {
  instanceId: string;
  alias?: string;
  hostName?: string;
  browserType?: string;
  capabilities: readonly string[];
};

type BrowserInstanceInfo = BrowserInfo & { lastSeenAt: string; expiresAt?: string };
type GetBrowserRequest = { instanceId: string };
type ListBrowserRequest = {
  query?: string;
  requiredCapabilities?: readonly string[];
  cursor?: string;
  limit?: number;
};

interface IBrowserDiscoveryService {
  getBrowser(input: GetBrowserRequest, options?: BrowserRequestOptions): Promise<BrowserInstanceInfo | undefined>;
  listBrowser(input?: ListBrowserRequest, options?: BrowserRequestOptions): Promise<BrowserPage<BrowserInstanceInfo>>;
}
```

- 返回当前主体可发现且登记未过期的实例。`lastSeenAt` 反映最近一次观测；发现成功不保证下一次请求仍然可达，也不代表拥有操作权限。
- Discovery 不返回连接凭据、标签页 URL、页面内容等信息。

## 单实例操作

`IBrowserService` 按明确的 `instanceId` 绑定一个实例。实例的解析和连接由调用端 Adapter 负责，不由 Discovery 返回远程对象。

```ts
type BrowserWindow = { id: string; focused?: boolean };
type BrowserTab = { id: string; windowId: string; url?: string; title?: string; active?: boolean };
type BrowserTabRef = { tabId: string };
type ListBrowserTabRequest = { windowId?: string };
type OpenBrowserTabRequest = { url: string; windowId?: string; foreground?: boolean };
type NavigateBrowserTabRequest = BrowserTabRef & { url: string; foreground?: boolean };

interface IBrowserService {
  getInfo(options?: BrowserRequestOptions): Promise<BrowserInfo>;
  listWindow(options?: BrowserRequestOptions): Promise<readonly BrowserWindow[]>;
  listTab(input?: ListBrowserTabRequest, options?: BrowserRequestOptions): Promise<readonly BrowserTab[]>;
  getTab(input: BrowserTabRef, options?: BrowserRequestOptions): Promise<BrowserTab | undefined>;
  openTab(input: OpenBrowserTabRequest, options?: BrowserRequestOptions): Promise<BrowserTab>;
  navigate(input: NavigateBrowserTabRequest, options?: BrowserRequestOptions): Promise<BrowserTab>;
  closeTab(input: BrowserTabRef, options?: BrowserRequestOptions): Promise<void>;
}
```

- Window / Tab ID 仅在目标实例范围内有效，由 Adapter 映射浏览器原生 ID。操作前校验实例、目标及实际操作权限；实例离线时不自动换一个实例执行。
- 打开与导航默认在后台执行，不隐式激活窗口。中止等待不意味着已经提交的操作被撤销，结果未知时先核对状态再决定是否重试。
- 页面观察、截图、页面交互等能力属于单实例操作面；具体 DTO 可随实现单独补充。

## 实现参考

- Chrome Nets：通过 NATS JetStream KV 的时效性登记实现 Discovery，通过选定 `instanceId` 的 request/reply 实现 Browser Service。`browserId` 是兼容的 profile 标识，不作为操作路由。
- `IBrowserService` 不依赖 NATS、Chrome Extension 或 CDP，具体协议及能力差异由 Adapter 处理；不支持的能力明确报错。
