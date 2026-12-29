---
tags:
- Version
---


# Temporal Version

- https://temporal.io/change-log

## Server 1.32

- Standalone Activities GA，默认启用。Standalone Nexus Operations 仍是预发布功能。
- Describe/List batch API 对 Workflow 批处理返回显式的 `*_WORKFLOW` 枚举，客户端若比较旧枚举值需更新。[发布说明](https://github.com/temporalio/temporal/releases/tag/v1.32.0)
- 自托管升级每一步先更新 Persistence 和 Visibility schema，再滚动更新 Server。[升级指南](https://docs.temporal.io/self-hosted-guide/upgrade-server)

## Server 1.20

- 1.20.0 的升级事项：Docker 镜像移除 `SERVICE_FLAGS`，改用 `SERVICES`；`matching.useOldRouting` 及旧路由被移除，从旧版本升级时需先将该动态配置设为 `false`，以减少部署期间的任务分发中断。
- SQL Advanced Visibility 在该版本为 beta：支持 MySQL 8.0.17+、PostgreSQL 12+ 和 SQLite；启用需要相应 schema 等迁移步骤，SQLite 文件存储不支持 schema 升级，需重建数据库。
- Elasticsearch 的列表类型兼容说明在发布正文中同时提及限制和向后兼容；迁移已有 Search Attribute 前应核对发布说明及实际数据类型。
- 参考
  - [Temporal Server v1.20.0](https://github.com/temporalio/temporal/releases/tag/v1.20.0)

## Go SDK 1.52

- Workflow 可通过 `workflow.Cause` 获取取消原因，通过 `workflow.WithCancelCause` 为本地 context 设置取消原因。SDK 版本按语言独立发布。[发布说明](https://github.com/temporalio/sdk-go/releases/tag/v1.52.0)
