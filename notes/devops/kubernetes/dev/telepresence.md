---
title: telepresence
---

# telepresence

- [telepresenceio/telepresence](https://github.com/telepresenceio/telepresence)
  - Apache-2.0, Go
  - 将本地开发环境连接到 Kubernetes 集群，可将服务流量拦截到本地进程。
  - 通过集群内的 traffic-manager 路由流量；连接和操作集群仍需相应授权。

```bash
curl -fLo telepresence https://github.com/telepresenceio/telepresence/releases/download/v2.10.6/telepresence-darwin-amd64
chmod +x telepresence
cp telepresence ~/bin

# 通过 HELM 安装 Traffic Manager
# --values values.yaml
# --upgrade
# 也可以通过 https://app.getambassador.io 安装
telepresence helm install --set ambassador-agent.enabled=false --single-user-mode
```

:::caution

- 以下命令和 team mode 说明对应历史版本，使用前需核对当前版本文档。
- team mode 依赖 Ambassador Cloud [#2996](https://github.com/telepresenceio/telepresence/issues/2996)

:::

- intercept
  - global
    - 一个服务只能一个人拦截
  - personal
- single-user-mode - 默认
  - 全局拦截
- team-mode
  - 依赖 Ambassador Cloud
