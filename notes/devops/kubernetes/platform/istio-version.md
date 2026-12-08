---
title: Istio Version
tags:
  - Version
---

# Istio Version

| version | date       | kube version |
| ------- | ---------- | ------------ |
| 1.32    | 2026-11-09 | 1.33 - 1.37  |
| 1.31 | [2026-08-31](https://istio.io/latest/news/releases/1.31.x/announcing-1.31/) | [1.32 - 1.37](https://istio.io/v1.31/docs/releases/supported-releases/) |
| 1.30 | [2026-05-14](https://istio.io/latest/news/releases/1.30.x/announcing-1.30/) | [1.32 - 1.36](https://istio.io/v1.30/docs/releases/supported-releases/) |
| 1.29 | [2026-02-16](https://istio.io/latest/news/releases/1.29.x/announcing-1.29/) | [1.31 - 1.35](https://istio.io/v1.29/docs/releases/supported-releases/) |
| 1.28 | [2025-11-05](https://istio.io/latest/news/releases/1.28.x/announcing-1.28/) | [1.30 - 1.34](https://istio.io/v1.28/docs/releases/supported-releases/) |
| 1.27 | [2025-08-11](https://istio.io/latest/news/releases/1.27.x/announcing-1.27/) | [1.29 - 1.33](https://istio.io/v1.27/docs/releases/supported-releases/) |
| 1.26 | [2025-05-08](https://istio.io/latest/news/releases/1.26.x/announcing-1.26/) | [1.29 - 1.33](https://istio.io/v1.26/docs/releases/supported-releases/) |
| 1.25 | [2025-03-03](https://istio.io/latest/news/releases/1.25.x/announcing-1.25/) | [1.29 - 1.32](https://istio.io/v1.25/docs/releases/supported-releases/) |
| 1.24 | [2024-11-07](https://istio.io/latest/news/releases/1.24.x/announcing-1.24/) | [1.28 - 1.31](https://istio.io/v1.24/docs/releases/supported-releases/) |
| 1.23 | [2024-08-14](https://istio.io/latest/news/releases/1.23.x/announcing-1.23/) | [1.27 - 1.30](https://istio.io/v1.23/docs/releases/supported-releases/) |
| 1.22 | [2024-05-13](https://istio.io/latest/news/releases/1.22.x/announcing-1.22/) | [1.27 - 1.30](https://istio.io/v1.22/docs/releases/supported-releases/) |
| 1.21 | [2024-03-13](https://istio.io/latest/news/releases/1.21.x/announcing-1.21/) | [1.26 - 1.29](https://istio.io/v1.21/docs/releases/supported-releases/) |
| 1.20 | [2023-11-14](https://istio.io/latest/news/releases/1.20.x/announcing-1.20/) | [1.25 - 1.29](https://istio.io/v1.20/docs/releases/supported-releases/) |
| 1.19 | [2023-09-05](https://istio.io/latest/news/releases/1.19.x/announcing-1.19/) | [1.25 - 1.28](https://istio.io/v1.19/docs/releases/supported-releases/) |
| 1.18 | [2023-06-07](https://istio.io/latest/news/releases/1.18.x/announcing-1.18/) | [1.24 - 1.27](https://istio.io/v1.18/docs/releases/supported-releases/) |
| 1.17 | [2023-02-14](https://istio.io/latest/news/releases/1.17.x/announcing-1.17/) | [1.23 - 1.26](https://istio.io/v1.17/docs/releases/supported-releases/) |
| 1.16 | [2022-11-15](https://istio.io/latest/news/releases/1.16.x/announcing-1.16/) | [1.22 - 1.25](https://istio.io/v1.16/docs/releases/supported-releases/) |
| 1.15 | [2022-08-31](https://istio.io/latest/news/releases/1.15.x/announcing-1.15/) | [1.22 - 1.25](https://istio.io/v1.15/docs/releases/supported-releases/) |
| 1.14 | [2022-06-01](https://istio.io/latest/news/releases/1.14.x/announcing-1.14/) | [1.21 - 1.24](https://istio.io/v1.14/docs/releases/supported-releases/) |
| 1.13 | [2022-02-11](https://istio.io/latest/news/releases/1.13.x/announcing-1.13/) | [1.20 - 1.23](https://istio.io/v1.13/docs/releases/supported-releases/) |
| 1.12 | [2021-11-18](https://istio.io/latest/news/releases/1.12.x/announcing-1.12/) | [1.19 - 1.22](https://istio.io/v1.12/docs/releases/supported-releases/) |
| 1.11    | 2021-08-12 | 1.18 - 1.22  |
| 1.10    | 2021-05-18 | 1.18 - 1.21  |
| 1.9     | 2021-02-09 | 1.17 - 1.20  |
| 1.8     | 2020-11-19 | —            |

1.12–1.31 的日期采用官方首发公告，Kubernetes 范围采用各版本矩阵的 `Supported Kubernetes Versions` 栏。矩阵另列的 `Untested Kubernetes Versions` 可能运行，未计入表中。

## 1.32

- [1.32.1](https://github.com/istio/istio/releases/tag/1.32.1)，[Kubernetes 支持矩阵](https://istio.io/latest/docs/releases/supported-releases/)
- 从 1.31 升级时，检查按名称匹配 gateway RBAC filter 的 `EnvoyFilter` patch。[升级说明](https://istio.io/latest/news/releases/1.32.x/announcing-1.32/upgrade-notes/)

## 1.24

- Ambient 模式达到 GA。准备从 sidecar 迁移时，先核对所用功能的迁移限制。[发布公告](https://istio.io/latest/news/releases/1.24.x/announcing-1.24/) · [迁移指南](https://istio.io/latest/docs/ambient/migrate/)

## 1.22

- Ambient 模式进入 Beta，官方宣布可在采取适当预防措施后用于生产负载。[发布公告](https://istio.io/latest/news/releases/1.22.x/announcing-1.22/)

## 1.11

- 多集群服务支持 [KEP-1645: Multi-Cluster Services API](https://github.com/kubernetes/enhancements/tree/master/keps/sig-multicluster/1645-multi-cluster-services-api)
  Experimental

## 1.10

- Discovery Selectors
- Stable Revision Label istio.io/rev

## 1.9

- Virtual Machine Integration - Beta
- Request Classification - Beta
- Kubernetes Gateway API - Alpha
- Remote fetch and load of WebAssembly (Wasm) HTTP filters - Experimental
- 使用 gcr 镜像 gcr.io/istio-release

## 1.8

- 简化安装和使用
- 支持 HELM 安装
- 集成 Kubernetes CSR API
- 移除 Mixer 组件
- [Announcing Istio 1.8](https://istio.io/latest/news/releases/1.8.x/announcing-1.8/)
