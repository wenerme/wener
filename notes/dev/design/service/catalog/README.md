---
title: Service Catalog
tags:
  - Design
  - Interface
---

# Service Catalog

- 服务目录、服务注册

| subject       | ops                               | for            |
| ------------- | --------------------------------- | -------------- |
| ServiceSchema | list、get                         | 服务类型描述   |
| Service       | list、get、inspect、create、call  | 已配置的服务   |
| Invocation    | list、get                         | 调用、调用记录 |

## 职责边界

| 边界             | for                                            |
| ---------------- | ---------------------------------------------- |
| Catalog          | 查找调用方能发现的服务，返回目录元数据         |
| Registry / Admin | 登记和维护归属、端点、连接配置与凭据引用       |
| Adapter / Proxy  | 校验实际操作权限、注入凭据、调用上游并记录审计 |

## 为什么类型和实例分开？ {#接口}

类型来自 provider 注册，实例来自当前配置。当前 context 没配置某类服务，不代表它不受支持；能看到类型，也不代表有权查看实例。分开列出，类型选项就不用从实例列表反推，也不必写死在客户端。

类型可以公开配置结构，方便 CLI 或 UI 提示填写内容；实际连接配置仍留在 Registry。

## 发现与调用

- 发现、调用和管理分开授权。目录可以让用户知道某个服务可申请使用，但实际权限由负责调用的服务校验，不能把目录查询当成一次预授权。[RBAC & Access Control](../../schema/rbac/README.md)
- 目录不探测上游，也不选择实际调用路径。连接、凭据注入和审计留给 Adapter / Proxy；这样换端点或轮转凭据时，调用方既不用改引用，也不用接触连接信息。[Service as Secret Broker](../design-service-faq.md#service-as-secret-broker)

## CLI 的内存目录

`woctl svc` 使用同一个[只读合同](./IServiceCatalog.d.ts)。宿主先合并 YAML 和所选 context，再把实例投影到内存目录；工具调用仍使用同一份配置快照，不从目录反推连接信息。实例的目录 ID 是该 context 内的配置名，和转发所用的远端 ID 无关。类型来自 provider 注册，不依赖当前 context 是否配置了该类型的实例。

宿主动态加入的描述和初始化描述使用同一套内存登记；命令级临时实例也从叠加后的配置生成目录，命令结束后不保留。登记入口归宿主所有，不放进 `IServiceCatalog`。将来换成远程或持久化目录时，调用方仍只依赖发现接口；目录返回的游标和 ID 不应被用来推导连接、权限或存储位置。
