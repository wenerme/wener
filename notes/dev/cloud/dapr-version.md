---
title: Dapr Version
tags:
  - Version
---

# Dapr Version

**关注特性**

- [dapr/dapr#1339](https://github.com/dapr/dapr/issues/1339)
  状态查询
- [dapr/dapr#2836](https://github.com/dapr/dapr/issues/2836)
  Trace 支持 OpenTelemetry
- [dapr/go-sdk#21](https://github.com/dapr/go-sdk/issues/21)
  golang 支持 actor
- [Dapr Roadmap](https://github.com/orgs/dapr/projects/52)

:::caution

- 不支持基本的 Name resolve
  - 因此 不支持 VM 场景
- sidecar 和应用必须绑定运行 - [dapr/dapr#2864](https://github.com/dapr/dapr/issues/2864)

:::

发版日期取自 [Dapr 发布与支持策略](https://docs.dapr.io/operations/support/support-release-policy/)。

| version                | release date |
| ---------------------- | ------------ |
| [Dapr v1.19](#dapr-v119) | 2026-10-22 |
| [Dapr v1.18](#dapr-v118) | 2026-06-10 |
| [Dapr v1.17](#dapr-v117) | 2026-02-27 |
| [Dapr v1.16](#dapr-v116) | 2025-09-16 |
| [Dapr v1.15](#dapr-v115) | 2025-02-27 |
| [Dapr v1.14](#dapr-v114) | 2024-08-14 |
| [Dapr v1.13](#dapr-v113) | 2024-03-06 |
| [Dapr v1.12](#dapr-v112) | 2023-10-11 |
| [Dapr v1.11](#dapr-v111) | 2023-06-12 |
| [Dapr v1.10](#dapr-v110) | 2023-02-14 |
| [Dapr v1.9](#dapr-v19)   | 2022-10-13 |
| [Dapr v1.8](#dapr-v18)   | 2022-07-07 |
| [Dapr v1.7](#dapr-v17) | 2022-04-08   |
| [Dapr v1.6](#dapr-v16) | 2022-01-25   |
| [Dapr v1.5](#dapr-v15) | 2021-11-13   |
| [Dapr v1.4](#dapr-v14) | 2021-09-14   |
| [Dapr v1.3](#dapr-v13) | 2021-07-27   |
| [Dapr v1.2](#dapr-v12) | 2021-05-27   |
| [Dapr v1.1](https://github.com/dapr/dapr/releases/tag/v1.1.0) | 2021-04-02 |
| [Dapr v1.0](https://github.com/dapr/dapr/releases/tag/v1.0.0) | 2021-02-17 |

- 因为由 Alibaba+Azure 配合开发，因此大多开发时间会花费在对接自家平台组建，所以从非云角度来说开发的很慢

## Dapr v1.19

- Helm 不会在升级时更新 CRD。先应用 1.19 的 `Configuration` 和 `WorkflowAccessPolicy` 两个 CRD，再 `helm upgrade`。前者添加 Workflow 延迟直方图的分桶配置；后者不更新时，API Server 会丢弃新规则的 `requires` 字段。
- [v1.19 Release Notes](https://github.com/dapr/dapr/releases/tag/v1.19.0) 的 `Upgrading to Dapr 1.19` 一节列出两个 CRD 的应用命令。

## Dapr v1.18

- 新增 `WorkflowAccessPolicy` 控制跨应用调用。目标应用未配置策略时默认允许，配置策略后默认拒绝未匹配规则的跨应用调用。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.18.0)

## Dapr v1.17

- Workflow 支持版本管理，在途实例可继续按原版本重放。Bulk Pub/Sub API 转为稳定。[官方公告](https://blog.dapr.io/posts/2026/02/27/dapr-v1.17-is-now-available/)

## Dapr v1.16

- Workflow 支持跨应用运行 activity 和子工作流。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.16.0)

## Dapr v1.15

- Workflow 和 Scheduler 转为稳定。升级时默认将已有 actor reminders 从 Placement 迁移至 Scheduler。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.15.0)

## Dapr v1.14

- 首次预览 Jobs API 和 Scheduler 服务。此版可选择用 Scheduler 承载新的 actor reminders，已有 reminder 数据与其不兼容。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.14.0)

## Dapr v1.13

- 预览组件热重载。Go 和 JavaScript/TypeScript SDK 增加 Workflow 支持。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.13.0)

## Dapr v1.12

- 服务调用的 HTTP 流式传输转为稳定并默认启用。Workflow 进入 Beta，并支持 Java。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.12.0)

## Dapr v1.11

- Configuration API 升为稳定的 v1。Workflow 预览 API 有破坏性变化，启动工作流时 `instanceID` 改用查询参数传递。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.11.0)

## Dapr v1.10

- 首次预览 Dapr Workflow。Resiliency 策略转为稳定。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.10.0)

## Dapr v1.9

- 支持可插拔组件和应用健康检查。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.9.0)

## Dapr v1.8

- Pub/Sub 支持死信主题，分布式锁 API 进入 Alpha。[发布说明](https://github.com/dapr/dapr/releases/tag/v1.8.0)

## Dapr v1.7

- resiliency
  - 支持策略 tiemout, 重试, 熔断
  - 支持对象 服务调用, 组件, actor
- stable/稳定
  - MQTT pub/sub
  - RabbitMQ pub/sub
- 新的 state store 组件
  - CockroachDB
  - NATS

## Dapr v1.6

- Kafka OAuth 2.0 for pub/sub & binding
- Apache Pulsar pub/sub 新增特性
- 租户空间
- backoff 策略
- token authn
- disable batching

## Dapr v1.5

- Kafka Pub/sub Stable
- 状态 查询接口 - Alpha
- 新增 配置 - Alpha
- Go SDK 支持 Actor

## Dapr v1.4

- Block cross Pods calls to Dapr sidecar
- state store 加密
- actor timers / reminder ttl

## Dapr v1.3

- state store ttl
- graphql binding
- preview
  - grpc proxying to enable bring-your-own-proto
  - actor reentrancy
  - actor reminder storage partitioning

## Dapr v1.2

- Pub/Sub without [CloudEvents](https://github.com/cloudevents/spec)
- Sidecar API ACL
- 允许开启预览特性
  - Actor Re-entrancy
    - 默认一个 Actor 同时只能处理一个请求 - Lock
    - 重入使得在处理请求时能再被同一个上下文请求
    - 请求头添加 `Dapr-Reentrancy-Id`
- Consul 作为 DNS 组件
- Name resolution components is first class component
- 新组件

  - 钉钉 Webhook 绑定
  - Zeebe 工作流引擎
  - 阿里 Sentinel 中间件
  - Consule name resolution 组件

  ## Dapr v1.1

  - Sidecar env var
  - Local storage 绑定

  ## Dapr v1.0
