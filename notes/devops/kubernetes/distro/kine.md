---
title: kine
---

# kine

- 参考
  - [k3s-io/kine](https://github.com/k3s-io/kine)
    - Apache-2.0, Go
    - etcd 适配器，提供 Kubernetes API server 所需的部分 etcd v3 API，不是通用 etcd 服务器。
- kine -> Kine Is Not Etcd
- 后端支持 SQLite、MySQL/MariaDB、Postgres、内存、NATS 和 T4
- SQLite 和内存后端只支持单个 Kine 实例
- 可独立启动
- k3s 和 k0s 使用了 kine
