---
title: nginx-ingress version
tags:
  - Version
---

# nginx-ingress version

- 社区 Ingress NGINX (`kubernetes/ingress-nginx`) 已于 2026-03 退休，仓库已归档。最终版本为 [controller-v1.15.1](https://github.com/kubernetes/ingress-nginx/releases/tag/controller-v1.15.1)。现有部署可继续运行，但项目停止提供新版本与安全修复。应迁移到 Gateway API 实现或仍受维护的 Ingress controller。[Kubernetes 官方公告](https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/)
- F5 NGINX Ingress Controller (`nginx/kubernetes-ingress`) 独立发布，[v5.8.1](https://github.com/nginx/kubernetes-ingress/releases/tag/v5.8.1) 于 2026-11-23 发布。迁移时核对 IngressClass、annotations 和 CRD 的兼容性。

| ver | release date |
| --- | ------------ |
| 1.0 | 2021-08-24   |

## 1.0

- 支持 Kubernetes v1.22 - v1.19+
- 移除 `networking.k8s.io/v1beta` -> networking.k8s.io/v1
