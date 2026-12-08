---
title: Rancher Version
tags:
  - Version
---

# Rancher Version

| version                    | date       | k8s       |
| -------------------------- | ---------- | --------- |
| [Rancher 2.16](#rancher-216) | 2026-11-30 | 1.35-1.37 |
| [Rancher 2.15](https://github.com/rancher/rancher/releases/tag/v2.15.0) | 2026-07-30 | 1.34-1.36 |
| [Rancher 2.14](https://github.com/rancher/rancher/releases/tag/v2.14.0) | 2026-03-26 | 1.33-1.35 |
| [Rancher 2.13](https://github.com/rancher/rancher/releases/tag/v2.13.0) | 2025-11-25 | 1.32-1.34 |
| [Rancher 2.12](https://github.com/rancher/rancher/releases/tag/v2.12.0) | 2025-07-31 | 1.31-1.33 |
| [Rancher 2.11](https://github.com/rancher/rancher/releases/tag/v2.11.0) | 2025-03-31 | 1.30-1.32 |
| [Rancher 2.10](https://github.com/rancher/rancher/releases/tag/v2.10.0) | 2024-11-19 | 1.28-1.31 |
| [Rancher 2.9](https://github.com/rancher/rancher/releases/tag/v2.9.0) | 2024-07-31 | 1.27-1.30 |
| [Rancher 2.8](https://github.com/rancher/rancher/releases/tag/v2.8.0) | 2023-12-06 | 1.25-1.27 |
| [Rancher 2.7](#rancher-27) | 2022-11-17 | 1.23+     |
| [Rancher 2.6](#rancher-26) | 2021-08-31 | 1.20-1.24 |

2.8–2.16 的 `k8s` 范围以各 `.0` 发布说明列出的下游 RKE2/K3s 版本为准。安装 Rancher 的管理集群和其他下游发行版应分别核对 [SUSE Support Matrix](https://www.suse.com/suse-rancher/support-matrix/all-supported-versions/)。

- https://ranchermanager.docs.rancher.com/versions

## Rancher 2.16

- [v2.16.0](https://github.com/rancher/rancher/releases/tag/v2.16.0) 新增 Kubernetes 1.37 支持，移除 1.34 支持。
- 升级前备份 Rancher，并分别核对管理集群和下游集群的兼容性。升级前检查会阻止仍含 RKE1 资源的环境通过。[安装要求](https://ranchermanager.docs.rancher.com/v2.16/getting-started/installation-and-upgrade/installation-requirements)

## Rancher 2.12

- 从 2.12.0 起停止支持创建和管理下游 RKE1 集群。仍有 RKE1 集群的环境需先迁移到受支持的发行版。[发布说明](https://github.com/rancher/rancher/releases/tag/v2.12.0)

## Rancher 2.7

- K3s Provisioning

## Rancher 2.6

- 自定义 UI
- New cluster explorer navigation
- New home page
- New global navigation
- New cluster manager navigation
- [v2.6.0](https://github.com/rancher/rancher/releases/tag/v2.6.0)

## 2.5

- 集群浏览器
  - 管理所有集群
  - 部署和管理应用市场中的 Helm 应用
  - kubectl shell
- Prometheus 监控告警 - 可管理自定义 Grafana 面板
- FluentBit/Fluentd [Banzai](https://banzaicloud.com/docs/one-eye/logging-operator/) [banzaicloud/logging-operator](https://github.com/banzaicloud/logging-operator)
- kube-bench CIS 扫描
- Istio 1.7+ - 支持多 ingress, egress 网关
- Fleet CI/CD - GitOps
  - Kubernetes 资源部署 - manifests, kustomize, Helm
  - 部署扩容
  - 集群分组
  - 映射 Git 仓库到集群分组目标
- 备份
  - 支持通过 UI 备份
  - 支持恢复任意集群
