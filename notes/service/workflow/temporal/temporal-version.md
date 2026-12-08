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

## Go SDK 1.52

- Workflow 可通过 `workflow.Cause` 获取取消原因，通过 `workflow.WithCancelCause` 为本地 context 设置取消原因。SDK 版本按语言独立发布。[发布说明](https://github.com/temporalio/sdk-go/releases/tag/v1.52.0)
