---
tags:
  - Version
---

# ArangoDB Version

| version        | date       |
| -------------- | ---------- |
| [ArangoDB 3.12](#arangodb-312) | 2024-03-27 |
| [ArangoDB 3.11](#arangodb-311) | 2023-05-30 |
| [ArangoDB 3.10](#arangodb-310) | 2022-10-04 |
| [ArangoDB 3.9] | 2022-02-15 |
| [ArangoDB 3.8] | 2021-07-29 |
| [ArangoDB 3.7] | 2020-09-16 |
| [ArangoDB 3.6](https://github.com/arangodb/arangodb/releases/tag/v3.6.0) | 2020-01 |

[arangodb 3.9]: #arangodb-39
[arangodb 3.8]: #arangodb-38
[arangodb 3.7]: #arangodb-37

- 3.7–3.12 采用官方 GA 公告日期，不采用源码 `CHANGELOG` 中早于 GA 的日期。[3.7–3.11 支持公告](https://arango.ai/arangodb-product-support-end-of-life-announcements/) · [3.12 发布公告](https://arango.ai/blog/arangodb-3-12-performance-for-all-your-data-models/)。3.6 按[官方回顾](https://arangodb.com/2020/02/alpha-1-arangodb-3-7/)只列到月。
- [Release Notes](https://docs.arangodb.com/3.12/release-notes/)
- ArangoML

## ArangoDB 3.12

- 源代码许可证从 Apache 2.0 改为 BUSL-1.1，升级前核对生产用途和再分发条款。
- 使用 vector index 时单独规划回滚。3.12.9 起创建的索引无法回退到 3.12.8 或更早的 3.12 版本，3.12.10 又引入了新索引格式。
- [Incompatible changes](https://docs.arangodb.com/3.12/release-notes/version-3.12/incompatible-changes-in-3-12/)

## ArangoDB 3.11

- Enterprise Edition 的 ArangoSearch 支持列缓存。[What's new](https://docs.arangodb.com/3.12/release-notes/version-3.11/whats-new-in-3-11/)

## ArangoDB 3.10

- 新增原生 ARM 支持。[What's new](https://docs.arangodb.com/3.12/release-notes/version-3.10/whats-new-in-3-10/)

## ArangoDB 3.9

- Multi-dimensional Indexes (experimental)
  - zkd
  - https://www.arangodb.com/docs/stable/indexing-multi-dim.html
- AQL Decay 函数
- AQL Vector 函数 - 计算相似
- Upsert with Index Hint
- **Enterprise**
  - Hybrid Smart Graphs

```aql
UPSERT { a: 1234 }
  INSERT { a: 1234, name: "AB"}
  UPDATE {name: "ABC"} IN myCollection
  // hint
  OPTIONS { indexHint: "index_name", forceIndexHint: true }
```

## ArangoDB 3.8
- AQL window 操作 - 分析时间序列数据
- Weighted Traversal
- Pipeline Analyzer
- Search GEO
  - ArangoSearch 支持分析 GeoJSON, GeoPoint
## ArangoDB 3.7

- Fuzzy Search - ArangoSearch
  - N-gram
  - Levenshtein
- Insert-Update, Insert-Ignore
- Schema Validation
- Security Enhancements
  - rotate JWT, TLS
- Cluster Performance
- **Enterprise**
  - Satellite Graphs
  - Disjoint SmartGraphs
  - Parallel Graph Traversals
  - SNI
- https://www.arangodb.com/2020/08/arangodb-3-7-a-big-step-forward-for-multi-model/

## ArangoDB 3.5

- ArangoSearch 搜索支持中文
  - TFIDF BM25
    - 不支持中文

## ArangoDB 3.2

- arangoimp
  - 支持 key 转换
  - 支持 jsonl 格式
  - 可指定类型 auto 通过文件扩展名检测类型
