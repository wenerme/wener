---
title: wire
---

# wire

- 参考
  - [wireapp/wire](https://github.com/wireapp/wire)
    - 开源代码索引，服务端和客户端实现位于独立仓库；各仓库许可证分别确认。
- 实现
  - [wire-server](https://github.com/wireapp/wire-server)
    - AGPLv3, Haskell
    - Cassandra, Elasticsearch, Etcd, Minio, Restund (TURN)
  - [wire-desktop](https://github.com/wireapp/wire-desktop)
  - [wire-webapp](https://github.com/wireapp/wire-webapp)
  - [wire-android](https://github.com/wireapp/wire-android)
  - [wire-ios](https://github.com/wireapp/wire-ios)
  - [wireapp/kalium](https://github.com/wireapp/kalium)
    - GPLv3, Kotlin
    - SDK for Android, iOS, Web
  - https://docs.wire.com/

## Server

- [wire-server](https://github.com/wireapp/wire-server)
  - AGPLv3, Haskell
  - Cassandra, Elasticsearch, Etcd, Minio, Restund (TURN)
- 组件
  - brig - 用户管理
  - cannon - WebSocket
  - cargohold - Asset Storage
  - galley - Conversations and Teams
  - nginz - Nginx + libzauth
  - spar - SSO + SCIM
  - gundeck - Push Notification Hub
  - federator - 联邦
  - Restund - TURN+STUN
  - SFT - Conference Calling
- MLS - Messaging Layer Security
- nginz
  - https://staging-nginz-https.zinfra.io/api/swagger-ui/
