---
title: OpenEBS Version
tags:
  - Version
---

# OpenEBS Version

- 参考
  - https://openebs.io/docs/main/introduction/releases

## OpenEBS 4.6

- [v4.6.2](https://github.com/openebs/openebs/releases/tag/v4.6.2) - 2026-10-07。Loki 使用的 MinIO 镜像迁移至 OpenEBS 的 Docker Hub 镜像仓库。
- `kubectl openebs upgrade` 自动迁移旧默认值并保留自定义仓库。直接使用 `helm upgrade --reuse-values` 会沿用旧值，升级前需核对 MinIO 镜像仓库配置。

## OpenEBS 3.0

- cStor Stable
- OpenEBS ZFS LocalPV
  - Velero 增量备份
  - waitForFirstConsumer - 使用 k8s scheduler
- 废弃 non-csi
- [Why OpenEBS 3.0 for Kubernetes and Storage?](https://blog.mayadata.io/why-openebs-3.0-for-kubernetes-and-storage)
