---
title: Nats Version
tags:
  - Version
---

# Nats Version

:::caution

- nats.go 最好匹配服务端版本

:::

| ver                    | date       | nats.go |
| ---------------------- | ---------- | ------- |
| [Nats 2.15](#nats-215) | 2026-09-17 |         |
| [Nats 2.14](#nats-214) | 2026-04-30 |         |
| [Nats 2.12](#nats-212) | 2025-09-22 |
| [Nats 2.11](#nats-211) | 2025-03-20 |
| [Nats 2.10](#nats-210) | 2023-09-20 |
| [Nats 2.9](#nats-29)   | 2022-09-09 |
| [Nats 2.8](#nats-28)   | 2022-04-19 |         |
| [Nats 2.7](#nats-27)   | 2022-01-04 |         |
| [Nats 2.6](#nats-26)   | 2021-09-22 | v1.13   |
| [Nats 2.5](#nats-25)   | 2021-09-10 | v1.12.1 |
| [Nats 2.4](#nats-24)   | 2021-08-27 | v1.12.0 |
| [Nats 2.3](#nats-23)   | 2021-06-24 | v1.11.0 |
| [Nats 2.2](#nats-22)   | 2021-03-15 | v1.10.0 |
| [Nats 2.1](#nats-21)   | 2019-09-21 |         |
| [Nats 2.0](#nats-20)   | 2019-05-05 |         |

:::tip

- JetStream based Key-Value Stores - [ADR-8](https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-8.md)
  - KV: 支持历史记录，支持限定大小，Watch
  - Object Store: 支持 Chunks，Watch
- Service API [ADR-32](https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-32.md)

:::

- https://github.com/nats-io/nats-server/releases
- https://github.com/nats-io/nats-architecture-and-design/tree/main/adr

## Nats 2.15

- JetStream 通过 desired state 协调 stream 和 consumer 的迁移、扩缩容与副本调整。
- 滚动升级前先到 2.14.7 或更高的 2.14.x。每个 stream 默认最多 1000 个 consumer，升级前检查现有容量需求和 `default_max_consumers`。[升级指南](https://docs.nats.io/release-notes/upgrade-to-2.15)
- v2.15.3 · 2026-11-11
  - `-t --test_reload <file>` 可在应用配置前检查能否热重载；需要重启时退出码为 `3`。
  - Leafnode 和 Gateway 连接可配置 `ping_interval`；修复 JetStream 在 R1 与多副本之间调整时可能丢失写入或 ACK 的问题。
  - 参考
    - [Release v2.15.3](https://github.com/nats-io/nats-server/releases/tag/v2.15.3)

## Nats 2.14

- JetStream 支持批量 fast-ingest 发布和周期消息调度。升级路径从 2.12.x 到 2.14.x，上游跳过了 2.13。[发布说明](https://github.com/nats-io/nats-server/releases/tag/v2.14.0)

## Nats 2.12

- JetStream API level -> 2
- Added delayed message scheduling
  - `Nats-Schedule: @at 2009-11-10T23:00:00Z` - 时间
    - CORN
    - @at
    - preset @hourly, @yearly, @annually, @monthly, @weekly, @daily, @midnight
    - Intervals @every 1m
  - `Nats-Schedule-TTL: 5m`
  - `Nats-Schedule-Target: orders` - 目标 Stream
  - Nats-Schedule-Source - 从哪里读取 last message
  - 返回
    - Nats-Scheduler
    - Nats-Schedule-Next - 下次调度时间, 只调度一次的为 `purge`
    - `Nats-TTL` = `Nats-Schedule-TTL`
  - https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-51.md
- Atomic batch publishes
  - 开启 Nats-Batch-Id:uuid, Nats-Batch-Sequence:1
  - 增加 Nats-Batch-Id:uuid, Nats-Batch-Sequence:n
  - 提交 Nats-Batch-Id:uuid, Nats-Batch-Sequence:n, Nats-Batch-Commit:1
  - https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-50.md
- Counter
  - Nats-Incr
  - https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-49.md
- Prioritised mode for consumer priority groups
  - https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-42.md
- Support for trusted proxies
  - https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-55.md
- Added the ability to promote mirrors to normal streams by removing the mirror configuration
- streams to opt into async writes
- max_buffered_msgs 默认值 x10 -> 100,000
- https://github.com/nats-io/nats-server/releases/tag/v2.12.0

## Nats 2.11

- pub/sub message tracing - OpenTelemetry
  - [ADR#41](https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-41.md) NATS Message Path Tracing
- JetStream
  - [ADR#31](https://github.com/nats-io/nats-architecture-and-design/blob/main/adr/ADR-31.md#batched-requests) batched requests
    - batched direct-gets
    - batched direct multi-get requests
  - pausing/resuming consumers

## Nats 2.10

- 确保先升级到了 2.9.22+ 再升级 2.10
- `$SYS.REQ.USER.INFO`
  - userinfo
- `$SYS.REQ.SERVER.{server-id}.RELOAD`
  - 重新加载配置
- S2 压缩
  - cluster
  - leafnode
  - jetstream 存储
- Auth Callout - external auth providers
- JetStream
  - subject transforms
    - InputSubjectTransform
    - 语法同核心的 transform
  - metadata 配置信息
  - consumers filtering on multiple subjects
  - 允许 republish
  - re-encrypt
- 监控
  - $SYS.REQ.SERVER.PING.IDZ
  - `$SYS.REQ.SERVER.<id>.PROFILEZ`
- MQTT
  - QoS2 exactly-once delivery
- Subject Mapping
  - 支持指定 cluster 过滤
- `$SYS.REQ.SERVER.<id>.KICK` - disconnect client by id/name
- `$SYS.REQ.SERVER.<id>.LDM` - send lame duck mode

## Nats 2.9

- https://nats.io/blog/nats-server-29-release/

## Nats 2.8

## Nats 2.7

- JetStream
  - 新增配置 max_file_store, max_memory_store
  - 支持客户端 临时 Pull 消费
- MQTT
  - 支持 WebSocket - /mqtt
- 新增配置: max_connections, max_subscriptions, max_payload, max_leafnodes

:::note

- JetStream LeafNode domains [#2693](https://github.com/nats-io/nats-server/pull/2693#issuecomment-996212582)

:::

## Nats 2.6

- JetStream's reserved memory and memory used
  - /jsz, /varz

## Nats 2.5

- MQTT/Monitoring
  - /connz

## Nats 2.4

- JetStream
  - Push Consumer 行为发生变化 - **客户端和服务端都需要升级**
    - 避免相同 durable consumer 重复 sub
    - 避免相同 durable consumer 创建多个 queue group
    - queue sub 时，如果没有 consumer 和 durable 则创建临时 js consumer
  - ConsumerConfig.DeliverGroup consumer 关联 queue
  - ConsumerInfo.PushBound 表示已经绑定 push 关系
- [v2.4.0](https://github.com/nats-io/nats-server/releases/tag/v2.4.0)

## Nats 2.3

- OCSP - Online Certificate Status Protocol
- JetStream
  - stream purge by subject
  - per-subject message limit
  - encryption data at rest

```ini
[ ext_ca ]
authorityInfoAccess = OCSP;URI:http://ocsp.example.net:80
tlsfeature = status_request
```

```
# ocsp: true

ocsp {
  # auto, must, always, never
  mode: must
  url: "http://ocsp.example.net"
}
```

## Nats 2.2

- 新增 JetStream
- 支持 MQTT 3.1.1
- 支持 WebSocket 链接
- Message Header
- Security & Account
  - CIDR Block
  - Time-Based Account Restrictions
  - Default User Permissions
- Monitoring
  - jsz
  - /accountz
  - /varz
  - /leafz
- JWT

## Nats 2.1

- add rtt /routez
- /leafz

## Nats 2.0

- NKey
- Accounts
- JWT
- Gateway
- Lean Nodes
- System events
- new route protocol
