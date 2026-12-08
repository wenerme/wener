---
title: cert-manager version
tags:
  - Version
---

# cert-manager version

## 1.21

- [v1.21.3](https://github.com/cert-manager/cert-manager/releases/tag/v1.21.3) - 2026-10-23，包含 Go 安全修复。
- 从 1.20 升级时，Helm chart 不再默认授权 controller 为自身 ServiceAccount 创建 token。如果 `serviceAccountRef.name` 指向该账号，需自行授予 `serviceaccounts/token: create` 或改用专用 ServiceAccount。[升级说明](https://cert-manager.io/docs/releases/upgrading/upgrading-1.20-1.21/)

## 1.5

- 支持 kubernetes 1.22 - 该版本移除了 kube 移除的资源
  - ingress 默认使用 v1, 失败则尝试 v1beta1
- 废弃版本 v1alpha2, v1alpha3, v1beta1 - 1.6 移除
- cert-manager.io/v1
  - secretTemplate
    - 可为 secret 添加 annotation,labels - 方便与 kubed 配合使用
    - 移除 secretTemplate 并不会移除实际 kubed 同步出来的 secret - 由 argocd 这样的服务处理
    - 默认忽略 annotations - 可强制修改规则 `--copied-annotations=*`
      - kubectl.kubernetes.io
      - fluxcd.io
      - argocd.argoproj.io
- 实验特性
  - Gateway API
    - 使用 HTTPRoute 替代 Ingress
    - gateway-shim controller
      - 支持通过注解 Gateways 来自动获取 cert
  - CertificateSigningRequest 支持所有 issuser

```yaml
apiVersion: cert-manager.io/v1
kind: Certificate
spec:
  secretTemplate:
    annotations:
      my-secret-annotation: 'foo'
    labels:
      my-secret-label: bar
```

## 1.4

- 实验特性
  - CertificateSigningRequests
    - 目前只支持 CA Issuer
