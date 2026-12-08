---
tags:
  - Version
---

# Consul Version

- 日期为各分支首个社区版在 [Consul Releases](https://github.com/hashicorp/consul/releases) 的发布时间（UTC）；Enterprise 的支持周期另见[官方发布说明](https://developer.hashicorp.com/consul/docs/release-notes/consul/v2_0_x)。

| version                      | date       |
| ---------------------------- | ---------- |
| [Consul v2.1](#consul-v21)   | 2026-10-22 |
| [Consul v2.0](#consul-v20)   | 2026-05-24 |
| [Consul v1.22](#consul-v122) | 2025-10-27 |
| [Consul v1.21](#consul-v121) | 2025-05-06 |
| [Consul v1.20](#consul-v120) | 2024-10-15 |
| [Consul v1.19](#consul-v119) | 2024-06-12 |
| [Consul v1.18](#consul-v118) | 2024-02-27 |
| [Consul v1.17](#consul-v117) | 2023-11-03 |
| [Consul v1.16](#consul-v116) | 2023-06-26 |
| [Consul v1.15](#consul-v115) | 2023-02-24 |
| [Consul v1.14](#consul-v114) | 2022-11-15 |
| [Consul v1.13](#consul-v113) | 2022-08-09 |
| [Consul v1.12](#consul-v112) | 2022-04-20 |
| [Consul v1.11](#consul-v111) | 2021-12-15 |
| [Consul v1.10](#consul-v110) | 2021-06-22 |
| [Consul v1.9](#consul-v19)   | 2020-11-24 |

## Consul v2.1

- Service mesh 和 agent 支持配置 TLS 密钥交换组，包括混合后量子密钥交换。
- API Gateway 的 `TLS.Enabled = true` 现在会对所有 listener 启用 TLS 终止。升级前检查依赖明文 HTTP 的 listener，并为 Envoy listener 重建预留连接排空时间。
- 等 server 和相关 client agent 都升级后，再启用 `http2` / `grpc` listener、header 取反匹配或 `PassiveHealthCheck`。2.0 会静默丢弃 `PassiveHealthCheck`，导致网关不会按该配置摘除故障实例。
- [版本特定升级说明](https://developer.hashicorp.com/consul/docs/upgrade/version-specific)

## Consul v2.0

- 转用 IBM 的 Version–Modification–Fix（VMF）节奏：`2.0` 开始一个支持周期，`2.1` 增加功能但不重启支持周期。
- agent HTTP 默认读写超时由 30 秒增至 15 分钟。检查负载均衡器的超时和 blocking query 客户端配置。
- [v2.0.0 发布记录](https://github.com/hashicorp/consul/releases/tag/v2.0.0)

## Consul v1.22

- 服务发现支持多端口服务注册（`ports`）；VM 和 Kubernetes 上的 agent、服务配置支持 IPv6。
- KV 增加键名校验；升级前验证使用非标准键名的应用。
- [发布说明](https://developer.hashicorp.com/consul/docs/release-notes/consul/v1_22_x) · [v1.22.0](https://github.com/hashicorp/consul/releases/tag/v1.22.0)

## Consul v1.21

- Consul External Service Monitor（ESM）可直接连接 Consul server，不再要求同节点运行 client agent，也不再参与 gossip。
- Enterprise LTS。Raft 增加 pre-vote，可通过 `raft_prevote_disabled` 关闭。
- [发布说明](https://developer.hashicorp.com/consul/docs/release-notes/consul/v1_21_x) · [v1.21.0](https://github.com/hashicorp/consul/releases/tag/v1.21.0)

## Consul v1.20

- 移除实验性的 v2 tenancy、catalog 和 mesh API，不影响已有的 v1 Catalog。
- `1.20.1` 起该分支的 mesh 入站请求默认做路径规范化。使用按路径匹配的 L7 intentions 时，升级前复测匹配结果。
- [v1.20.0](https://github.com/hashicorp/consul/releases/tag/v1.20.0) · [升级说明](https://developer.hashicorp.com/consul/docs/upgrade/version-specific#consul-1-20-x)

## Consul v1.19

- 新 DNS 实现默认启用；client 不再本地处理 `?passing` 过滤，滚动升级时先升级 server，再升级 client agent。
- 移除 Helm chart 中旧的 `.apiGateway` 配置，迁移到 `connectInject.apiGateway`。使用 `consul.consul.state.*` 的监控应改用 `consul.state.*`。
- [发布说明](https://developer.hashicorp.com/consul/docs/release-notes/consul/v1_19_x) · [v1.19.0](https://github.com/hashicorp/consul/releases/tag/v1.19.0)

## Consul v1.18

- 新 DNS 实现可通过 `v2dns` 实验项试用，下一版才默认启用。
- `default_intention_policy` 可单独配置 mesh intention 的默认行为，不必跟随 ACL 的默认策略。
- [v1.18.0](https://github.com/hashicorp/consul/releases/tag/v1.18.0)

## Consul v1.17

- ACL 引入 templated policies，可为常见工作负载生成对应的 token 权限。混合版本期间，旧 agent 不识别此类策略，升级完成后再使用。
- API Gateway 的 HTTP route 支持重试、超时和响应头改写。
- [v1.17.0](https://github.com/hashicorp/consul/releases/tag/v1.17.0) · [升级说明](https://developer.hashicorp.com/consul/docs/upgrade/version-specific#consul-1-17-x)

## Consul v1.16

- API Gateway 内置到 Consul，Kubernetes 上的独立旧版实现进入弃用。新增 permissive mTLS，便于逐步把服务接入 mesh。
- `/v1/health/connect/` 和 `/v1/health/ingress/` 在 ACL 权限不足时返回 `403`，不再返回成功和空列表。
- 许可证在此分支内变化：[`v1.16.4`](https://github.com/hashicorp/consul/blob/v1.16.4/LICENSE) 是 MPL-2.0，[`v1.16.5`](https://github.com/hashicorp/consul/blob/v1.16.5/LICENSE) 改用 BUSL-1.1。
- [发布说明](https://developer.hashicorp.com/consul/docs/release-notes/consul/v1_16_x) · [v1.16.0](https://github.com/hashicorp/consul/releases/tag/v1.16.0)

## Consul v1.15

- API Gateway 新增 VM 部署（Beta）；Lambda 集成迁移到 `service-defaults` 的 `EnvoyExtensions`。
- 移除旧 ACL 及其迁移逻辑；HTTP API 的 `?token=` 弃用，迁移到 `X-Consul-Token` 或 `Authorization: Bearer`。
- [发布说明](https://developer.hashicorp.com/consul/docs/release-notes/consul/v1_15_x) · [v1.15.0](https://github.com/hashicorp/consul/releases/tag/v1.15.0)

## Consul v1.14

- Cluster Peering GA，支持跨 peer 故障转移；Kubernetes 引入 `consul-dataplane`，无需为每个节点部署 Consul client agent。
- `peering`、`connect` 默认启用；新增 TLS 专用 gRPC 端口 `ports.grpc_tls`（默认 `8503`），`ports.grpc` 改为只接收明文。
- [发布说明](https://developer.hashicorp.com/consul/docs/release-notes/consul/v1_14_x) · [v1.14.0](https://github.com/hashicorp/consul/releases/tag/v1.14.0)

## Consul v1.13

- Cluster Peering Beta，用于跨集群服务发现与 mesh 互通；透明代理可通过 terminating gateway 访问注册目录之外的目标。
- 新增 UDP 健康检查。恢复带有旧版 mesh proxy 注册数据的 snapshot 时至少使用 1.13.1。
- [发布说明](https://developer.hashicorp.com/consul/docs/release-notes/consul/v1_13_x) · [v1.13.0](https://github.com/hashicorp/consul/releases/tag/v1.13.0)

## Consul v1.12

- 自动配置重载 auto-reload-config

## Consul v1.11

- Virtual IPs for services deployed with Consul Service Mesh
- Replace boltdb with etcd-io/bbolt for raft log store
- TLS Certificates for Ingress Gateways via an SDS source
- Vault Auth Method support for Connect CA Vault Provider
- 企业版
  - Admin Partitions

## Consul v1.10

- Transparent Proxy
  - `consul connect redirect-traffic`
  - 操作 iptables
- Streaming Enabled by Default for Service Health
- Redesigned UI and Observability Enhancements
- Deprecation of Legacy ACL System
- xDS v3 and Incremental xDS

## Consul v1.9

- Application-Aware Intentions
- Service Mesh Visualization
- Custom Resources for Kubernetes
- Active Health Checks for Consul on Kubernetes
- Streaming
