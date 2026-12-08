---
title: Linkerd Version
tags:
  - Version
---

# Linkerd Version

- 2.9–2.14 使用 `stable-*` 制品在 [GitHub Releases](https://github.com/linkerd/linkerd2/releases) 的首发日期（UTC）。自 2.15 起，开源项目只提供 edge 制品，稳定制品由发行商打包；表中采用[上游版本公告](https://linkerd.io/releases/)的日期。

| ver          | release date |
| ------------ | ------------ |
| [2.20](#220) | 2026-06-23   |
| [2.19](#219) | 2025-10-31   |
| [2.18](#218) | 2025-04-23   |
| [2.17](#217) | 2024-12-05   |
| [2.16](#216) | 2024-08-13   |
| [2.15](#215) | 2024-02-21   |
| [2.14](#214) | 2023-08-22   |
| [2.13](#213) | 2023-04-11   |
| [2.12](#212) | 2022-08-23   |
| [2.11](#211) | 2021-09-30   |
| [2.10](#210) | 2021-03-10   |
| [2.9](#29)   | 2020-11-06   |

## 2.20

- 限流感知负载均衡、降低 proxy 内存开销，改进入站指标。升级后复核依赖入站指标的告警和仪表盘。
- `version-2.20` 对应上游 `edge-26.6.3`。编号版本和持续发布的 edge 制品分别查上游索引。
- [Releases and Versions](https://linkerd.io/releases/)

## 2.19

- 引入后量子密钥交换。升级后复核混合版本下的 mesh TLS 行为。
- native sidecar 从 Alpha 升至 Beta。
- [发布公告](https://linkerd.io/2025/10/31/announcing-linkerd-2.19/)

## 2.18

- 多集群 `Link` 资源可用声明式配置创建，便于 GitOps；Windows proxy 为实验性功能。
- 最后一个默认安装 Gateway API CRD 的版本。往后升级前确认 CRD 由谁安装和维护。
- [发布公告](https://linkerd.io/2025/04/23/announcing-linkerd-2.18/)

## 2.17

- 增加 egress 管理、限流和 federated services。
- [发布公告](https://linkerd.io/2024/12/05/announcing-linkerd-2.17/)

## 2.16

- Gateway API 的 `HTTPRoute` 和 `GRPCRoute` 增加路由级指标，并支持通过注解配置重试与超时。
- 授权策略增加 audit mode，可先观测拒绝情况再启用强制执行。
- [发布公告](https://linkerd.io/2024/08/13/announcing-linkerd-2.16/)

## 2.15

- 引入 mesh expansion、native sidecars 和 SPIFFE。选择 native sidecar 前核对 Kubernetes 版本和集群支持。
- [发布公告](https://linkerd.io/2024/02/21/announcing-linkerd-2.15/)

## 2.14

- 符合 Gateway API mesh profile，开始使用 `gateway.networking.k8s.io` 的标准资源。
- 跨集群 Pod 可在共享扁平网络上直连，不必经过 multicluster gateway；不满足直连条件时仍可使用原模式。
- [发布公告](https://linkerd.io/2023/08/23/announcing-linkerd-2.14/) · [stable-2.14.0](https://github.com/linkerd/linkerd2/releases/tag/stable-2.14.0)

## 2.13

- `HTTPRoute` 可挂到 `Service` 上配置客户端出站路由，例如按请求头选择后端。
- 支持 HTTP circuit breaking，客户端 proxy 可暂时避开连续失败的 endpoint。
- [stable-2.13.0](https://github.com/linkerd/linkerd2/releases/tag/stable-2.13.0)

## 2.12

- 新增 `AuthorizationPolicy`，可授权到 `Server` 或单条 `HTTPRoute`，而不是只在 `Server` 层授权。
- Helm chart 拆成 `linkerd-crds` 和 `linkerd-control-plane`，先安装或升级 CRD chart，再处理控制面。
- [stable-2.12.0](https://github.com/linkerd/linkerd2/releases/tag/stable-2.12.0)

## 2.11

- 服务策略 - 限定服务交互
  - 内置 all-authenticated、all-unauthenticated、deny
  - CRD Server、ServerAuthorization
- gRPC 请求重试
- 有 Body 的 HTTP 重试 - 最大 64K
- `linkerd check -o short`
- [Announcing Linkerd 2.11](https://linkerd.io/2021/09/30/announcing-linkerd-2.11/)

## 2.10

- Control Plane 支持扩展
  - 核心资源占用减少 - 2.9 cp ~500mb -> 200mb
  - viz - Prometheus, Grafana, Dashboard
  - multicluster
  - jaeger
- multi-cluster TCP
  - 2.8 引入 多集群 HTTP 支持
- proxy 支持 opaque ports
  - 不透明端口 - 不会做协议检测
  - 之前是忽略，现在是标记为 opaque
  - annotation config.linkerd.io/opaque-ports
  - linkerd inject --opaque-ports
  - 默认 25,443,587,3306,5432,11211
- proxy 使用 tlsv1.3
- docker 使用 cr.l5d.io 仓库

## 2.9

- mTLS TCP
- ARM
- proxy 支持多核
- 支持 [Service Topology](https://kubernetes.io/docs/concepts/services-networking/service-topology/)
  - 例如优先请求本节点服务
- 支持 EndpointSlice - `--enable-endpoint-slices`
- 支持外部 Prometheus - `global.prometheusUrl`
- 新增注解 `linkerd.io/inject: ingress`
  - 代理支持 service profiles
  - 支持路由
  - 支持 HTTP 流量切分
- 配置存放于 `linkerd-config` ConfigMap
- 参考
  - [Announcing Linkerd 2.9](https://linkerd.io/2020/11/09/announcing-linkerd-2.9/)
  - [stable-2.9.0](https://github.com/linkerd/linkerd2/releases/tag/stable-2.9.0)
