---
tags:
- FAQ
---


## Dat vs IPFS vs GUNDB

- IPFS 更像是替代 internet
  - IPNS 替代 DNS
  - 可以直接托管网站
- Dat 更多是分发数据
- GUNDB 每个节点都有数据副本 - 主数据持有密钥

## 如何按主题发现 P2P 节点？

- 参考
  - [holepunchto/hyperswarm](https://github.com/holepunchto/hyperswarm)
    - MIT, JavaScript
    - 通过 DHT 找到加入同一主题的节点并建立连接；主题由 32 字节键标识，连接上的应用消息由调用方定义。
