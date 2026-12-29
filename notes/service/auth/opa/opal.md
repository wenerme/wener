---
title: opal
---

## opal

- [permitio/opal](https://github.com/permitio/opal)
  - Apache-2.0, Python
  - 为 OPA、Cedar 等策略引擎分发策略和数据更新，用于自有服务的授权策略管理。
- https://raw.githubusercontent.com/permitio/opal/master/docker/docker-compose-example.yml
  - postgres
    - broadcast
  - permitio/opal-server
    - 7002
  - permitio/opal-client
    - sidecar

```bash
curl -Lo docker-compose.yml https://raw.githubusercontent.com/permitio/opal/master/docker/docker-compose-example.yml
docker-compose up
```
