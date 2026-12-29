---
title: Chord
---

# Chord

- [earendil-works/pi](https://github.com/earendil-works/pi)
  - MIT, TypeScript
  - `@earendil-works/chord` 是 Pi Roam 的跨进程对象运行时。浏览器拿到对象的引用，可以调方法、订阅状态；对象本身由 Server 或 Worker 持有。Chord 也提供存储和插件热重载。
- 源码基线：[v1.11.0][chord-readme]。这里的 Chord 指 Pi 的运行时，与同名的 Chord DHT 无关。

## 在 Pi Roam 中

```text
Browser Host
  │ WebSocket /chord：持有对话引用、发送输入、接收视图
  ▼
Server Host：认证、按 Session 地址做准入和转发
  │ IPC
  ▼
Session Worker Host：提供 AgentConversation，打开会话自己的 SQLite Store
  └─ Pi Durable Harness：受理输入、调模型和工具、保存检查点
```

给 Agent 发一条消息时，浏览器调用 `AgentConversation.submit`。契约根据 `session` 参数把对象定位到对应 Worker；Server 依据 `SessionAccess` 检查调用方是否能访问该会话，按需启动或连接 Worker。Worker 里的 Roam 插件把消息转成 Durable 的输入，由 Harness 受理，不在这次方法调用里等待模型回答。[Roam 拓扑][roam-base] · [对话契约][roam-contract] · [提交输入][roam-submit]

Worker 在会话 Store 上用 `StoreStorage` 打开 Harness。Roam 从 Durable 的 `observeConversation` 派生界面所需的 `view`，再通过 Chord 把它送回浏览器。这样页面不必直连 Worker，也不必自己打开 SQLite。[Harness 装配][roam-harness] · [视图接入][roam-view]

- **Roam** 决定谁能访问哪个会话、何时启动 Worker，以及提供哪些模型和工具环境。
- **Chord** 管对象放在哪里、如何调用、谁能获得哪些成员、状态如何传给引用持有者；具体权限策略由应用定义。
- **[Pi Durable](../pi-durable.md)** 管 Agent 的 Submission、Run、工具调用与恢复。Chord 的重连恢复的是引用和视图，不等于重跑一轮 Agent。

## 对象与插件

| 对象 | 职责 |
| --- | --- |
| Host / Link | Host 是浏览器、Server 或 Worker 中运行对象的一方；Link 连接两端。Roam 用 WebSocket 连页面，用 IPC 连会话 Worker。 |
| Object Contract | `local` 只在所在 Host 内使用；`remote` 还声明 `hostAddress`。契约包含实例参数、状态、方法和版本。 |
| Principal / Admission | 链路为调用标注身份，业务参数不能替代身份。远端对象按类型、参数和 Principal Key 区分；准入决定能否绑定及可用成员。共享数据可以留在一个本地对象内，对不同调用者提供各自的视图。 |
| Reference | 调用方得到的是引用，不是对象实例。`get` 等待对象可用，`hold` 可先得到等待中的引用；不再使用时释放引用。 |
| Facet / Registry | 一个插件可为不同 Host 提供 Facet。Facet 声明要提供的对象和注册项；Registry 让插件在运行时获取其他插件贡献的能力。 |

热重载切换的是各 Host 上的插件。对象可能重新初始化，进行中的调用可以在限定时间内由旧代码收尾；如果新旧契约不兼容，引用可能暂时不可用。插件重载不是全局原子切换，也不等于更新 Chord 或 Roam 的基础代码而无需重启。[Chord 设计：Reload and rollout][chord-reload]

## 状态、持久化与断线

- **Document 与 Store**：对象通过事务写自己拥有的 Document 或 Table。Document 默认在内存；声明持久化并接入 Store 才能在新 Host 上读回。Roam 的会话 Worker 使用各自的 SQLite Store；这不是跨 Worker 的共享事务。
- **Watch 与 Delta**：先拿当前快照，再收后续结构化增量；慢消费者的更新可能合并。适合把界面追到最新状态，不适合用来逐条审计发生过的动作。Published value 当成只读，修改应走 owner 的方法与事务。
- **断线**：引用可保留旧快照等待重新绑定，重连拿到新快照。在途方法调用可能因断线报错，但错误不能证明服务端没有执行；需要重试写入时，由业务层提供请求标识或查询回执。[断线示例][example-drops]

## 参考与例子

- [Chord README][chord-readme] · [Plugins & Hosts 教程][chord-guide] · [Store][chord-store] · [Delta][chord-delta]
- [远端对象与权限][example-remote]：用内存链路模拟客户端和服务端；访客只读，服务端写入后客户端收到增量。
- [持久文档][example-store]：关闭第一个 Host，在同一 SQLite 上打开新 Host，读回之前写入的文档。
- [插件重载][example-reload]：旧调用收尾，新调用用新代码，文档不因重载清空。
- 相关：[Pi Roam](../roam/README.md)、[Pi Durable](../pi-durable.md)。

[chord-readme]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/chord/README.md
[chord-reload]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/chord/docs/design.md#21-reload-and-rollout
[chord-guide]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/chord/docs/guide-plugins-hosts/book.md
[chord-store]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/chord/docs/store/book.md
[chord-delta]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/chord/src/delta/README.md
[roam-base]: https://github.com/earendil-works/pi/blob/v1.11.0/apps/roam/docs/base.md#what-runs-where
[roam-contract]: https://github.com/earendil-works/pi/blob/v1.11.0/apps/roam/plugins/sessions/contract.ts#L669-L693
[roam-submit]: https://github.com/earendil-works/pi/blob/v1.11.0/apps/roam/plugins/harness/runtime.ts#L343-L362
[roam-harness]: https://github.com/earendil-works/pi/blob/v1.11.0/apps/roam/plugins/harness/runtime.ts#L474-L501
[roam-view]: https://github.com/earendil-works/pi/blob/v1.11.0/apps/roam/plugins/sessions/agent-conversation.ts#L56-L75
[example-remote]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/chord/test/examples/08-remote.ts
[example-drops]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/chord/test/examples/10-drops.ts
[example-store]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/chord/test/examples/21-persisted-documents.ts
[example-reload]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/chord/test/examples/33-reload.ts
