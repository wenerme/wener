---
title: Thanos 版本
---

# Thanos 版本

- https://github.com/thanos-io/thanos/blob/main/CHANGELOG.md

## 0.42

- Query UI 支持查看 fanout 信息，Receive 改进租户生命周期处理。
- 升级前从 Receive 移除 `--shipper.ignore-unequal-block-size`，从 Store 移除 `--debug.advertise-compatibility-label`。[发布说明](https://github.com/thanos-io/thanos/releases/tag/v0.42.0)

## 0.41

- Receive 的 shuffle sharding 改用一致性哈希。升级会改变现有租户分配，先评估接收节点负载。[Changelog](https://github.com/thanos-io/thanos/blob/main/CHANGELOG.md)

## 0.22–0.40

| 版本 | 首发日期 | 主要变化 | 上游发布 |
| --- | --- | --- | --- |
| 0.40 | 2025-10-27 | Query 完成首次端点发现后才就绪。 | [v0.40.0](https://github.com/thanos-io/thanos/releases/tag/v0.40.0) |
| 0.39 | 2025-06-25 | Receive 支持 shuffle sharding。 | [v0.39.0](https://github.com/thanos-io/thanos/releases/tag/v0.39.0) |
| 0.38 | 2025-04-03 | 修复 Receive 启用 `split-tenant-label-name` 时本地写入可能死锁的问题。 | [v0.38.0](https://github.com/thanos-io/thanos/releases/tag/v0.38.0) |
| 0.37 | 2024-11-25 | 修复 Query Frontend 对响应体重复做 gzip 压缩的问题。 | [v0.37.0](https://github.com/thanos-io/thanos/releases/tag/v0.37.0) |
| 0.36 | 2024-07-31 | gRPC 中间件的延迟指标改用原生直方图，启用原生直方图抓取时需调整相关 PromQL。 | [v0.36.0](https://github.com/thanos-io/thanos/releases/tag/v0.36.0) |
| 0.35 | 2024-05-02 | Store 和 Compactor 默认恢复 0.31 的块发现策略，可用 `--block-discovery-strategy` 选择递归列举。 | [v0.35.0](https://github.com/thanos-io/thanos/releases/tag/v0.35.0) |
| 0.34 | 2024-01-26 | 修复 Sidecar 的 `/api/v1/series` 在外部标签与序列标签冲突时的返回结果。 | [v0.34.0](https://github.com/thanos-io/thanos/releases/tag/v0.34.0) |
| 0.33 | 2023-12-18 | 对象存储客户端支持 Azure Workload Identity。 | [v0.33.0](https://github.com/thanos-io/thanos/releases/tag/v0.33.0) |
| 0.32 | 2023-08-23 | Receive 的 Ketama 哈希环支持感知可用区的复制。 | [v0.32.0](https://github.com/thanos-io/thanos/releases/tag/v0.32.0) |
| 0.31 | 2023-03-22 | Redis 缓存可通过 `master_name` 使用 Redis Sentinel。 | [v0.31.0](https://github.com/thanos-io/thanos/releases/tag/v0.31.0) |
| 0.30 | 2023-01-02 | Query 将用于选择实验性 PromQL 引擎的 `--query.promql-engine` 改为公开参数。 | [v0.30.0](https://github.com/thanos-io/thanos/releases/tag/v0.30.0) |
| 0.29 | 2022-11-03 | Compactor 启用块元数据缓存。 | [v0.29.0](https://github.com/thanos-io/thanos/releases/tag/v0.29.0) |
| 0.28 | 2022-08-26 | 修复从多租户 Receive 查询 exemplars 的问题。 | [v0.28.0](https://github.com/thanos-io/thanos/releases/tag/v0.28.0) |
| 0.27 | 2022-07-05 | 对象存储配置支持 `prefix`，可将数据放在桶内指定前缀下。 | [v0.27.0](https://github.com/thanos-io/thanos/releases/tag/v0.27.0) |
| 0.26 | 2022-05-05 | Query Frontend 支持按配置将请求头转发给下游 Query。 | [v0.26.0](https://github.com/thanos-io/thanos/releases/tag/v0.26.0) |
| 0.25 | 2022-02-23 | Receive 可从客户端证书提取租户。 | [v0.25.0](https://github.com/thanos-io/thanos/releases/tag/v0.25.0) |
| 0.24 | 2021-12-22 | Query 新增 `--endpoint`，后续将替代 `--store`。 | [v0.24.0](https://github.com/thanos-io/thanos/releases/tag/v0.24.0) |
| 0.23 | 2021-09-23 | Query 和 Store 的缓存客户端支持自动发现 Memcached。 | [v0.23.0](https://github.com/thanos-io/thanos/releases/tag/v0.23.0) |
| 0.22 | 2021-07-22 | Receive 支持摄取 exemplars。 | [v0.22.0](https://github.com/thanos-io/thanos/releases/tag/v0.22.0) |

## 0.21

- api 添加 tls 和 basic auth
- ui 支持 暗黑主题
- label matcher

## 0.20

- query 联邦 exemplars 接口
- ui 默认 react 版

## 0.19

- frontend 添加 --query-range.request-downsampled
  - 响应为空或不完整时请求下采样的数据
- cache 支持内存缓存 bucket
- receiver 添加 --tsdb.allow-overlapping-blocks
  - 支持上传有交叉的数据块

## 0.18

- 查询性能优化
- `thanos tools bucket rewrite`
  - 重写删除序列
- `thanos tools bucket replicate`
  - 支持基于 block ID 复制
- Query Frontend 代理 labels 和 series
- [v0.18.0](https://github.com/thanos-io/thanos/releases/tag/v0.18.0)

## 0.17

- BlockViewer 支持下载 meta.json - Compact/Web UI
- `thanos query-frontend` - 支持 label 名字和值 查询分片、重试
- `thanos tools bucket replicate` - 支持通过 ID 和时间段 复制
- `thanos query` - using dynamic lookback delta when downsampled data is used by default
- Compactor 会注意 64GB 索引限制，会避免进行压缩 - 通过上传 no-compact-mark.json 也能控制不压缩
- `thanos tools bucket mark` 标记不压缩或删除
- `--store.enable-index-header-lazy-reader` - 启用后 store 只会 mmap 部分必要信息，下一个版本为默认开启
