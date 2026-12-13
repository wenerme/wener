---
title: Browser Service
tags:
  - Design
  - Interface
---

# Browser Service

先按运行位置和能力选实例，再操作该实例中的窗口、标签页和页面。接入已有的远程会话只取得授权范围内的操作能力，浏览器进程的生命周期仍归运行端管理。

| interface | for |
| --- | --- |
| `IBrowserDiscoveryService` | 查找运行实例，了解实例所在主机、登记状态和声明的能力 |
| `IBrowserService` | 操作已选定且已获授权的单个实例 |
| Browser Registry | 运行端注册、心跳、过期与注销，属于接入面 |

Discovery 不启动浏览器、不分配实例，也不负责批量操作。若以后需要管理浏览器进程和生命周期，再单独考虑 Browser Manager。

## Browser Discovery

参考 [Service Catalog](./design-service-catalog.md)，但这里发现的是浏览器的运行实例，而非一般服务目录中的服务定义。

Discovery 和单实例操作接口见 [`IBrowserService.d.ts`](./IBrowserService.d.ts)。

- 同一主机可以登记多个实例。`alias`、`hostName` 和能力描述用于选目标；选定后用运行实例的 `instanceId` 寻址，不能拿主机名或别名代替。
- 只返回当前主体可发现、且登记未过期的实例。`lastSeenAt` 是最近一次观测；能看到登记不代表下一次请求仍可达，具备某项能力也不代表当前主体有权使用。连接凭据、标签页 URL 和页面内容不经 Discovery 暴露。

## 单实例操作

调用端 Adapter 解析并连接显式选定的 `instanceId`，而不是从 Discovery 取得远程对象。操作前校验实例、目标及实际操作权限。Window / Tab ID 只在所属实例内有效，由 Adapter 映射原生 ID；实例离线时不自动换目标。

打开标签页和导航默认在后台执行，不隐式激活窗口。中止等待不等于撤销已提交的操作；结果未知时先核对实例状态，再决定是否重试。页面观察、截图和交互也属于这一操作边界，是否支持以 Adapter 为准。

## 实现参考

- Chrome Nets：通过 NATS JetStream KV 的时效性登记实现 Discovery，通过选定 `instanceId` 的 request/reply 实现 Browser Service。`browserId` 是兼容的 profile 标识，不作为操作路由。
- `IBrowserService` 不依赖 NATS、Chrome Extension 或 CDP，具体协议及能力差异由 Adapter 处理；不支持的能力明确报错。
