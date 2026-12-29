---
title: DuckDB
---

# DuckDB

- [duckdb/duckdb](https://github.com/duckdb/duckdb)
  - MIT, C++
  - 嵌入式 OLAP 数据库
  - 类似 SQLite - 但列存储，面向分析
  - 支持查询 Parquet, CSV
  - 向量引擎，并行查询
  - 官方支持 SDK: Python, Java, C++, NodeJS, R
  - 语法类似 pg - 使用 libpg_query
  - 参考
    - [ClickHouse/ClickBench#141](https://github.com/ClickHouse/ClickBench/pull/141)：2023 年的历史测试更新到 DuckDB 0.9，测试用 c6a.4xlarge、500 GB gp2，每条查询执行三次。这些条件下的结果不代表现行性能。


:::caution

- musl binary [#12523](https://github.com/duckdb/duckdb/discussions/12523)
- external table [#14422](https://github.com/duckdb/duckdb/discussions/14422)

:::

```bash
brew install duckdb # by macOS Homebrew
# by Download
curl -LO https://echo.wener.cc/github.com/duckdb/duckdb/releases/download/v0.8.0/duckdb_cli-osx-universal.zip
unzip duckdb_cli-osx-universal.zip
./duckdb

duckdb -h
```

```sql
SELECT * FROM 'myfile.csv';
SELECT * FROM 'myfile.parquet';
SELECT * FROM 'myfile.json';
SELECT * FROM 'myfile.jsonl';

-- 行模式
.mode line
SELECT * FROM users WHERE id = 1;

-- csv, parquet
SELECT * FROM 'https://domain.tld/file.extension';

-- S3
SET s3_region='us-east-1';
SET s3_endpoint='<domain>.<tld>:<port>';
SET s3_url_style='path';
SET s3_access_key_id='<AWS access key id>';
SET s3_secret_access_key='<AWS secret access key>';
SET s3_session_token='<AWS session token>';
SELECT * FROM 's3://bucket/file.extension';

SELECT * FROM parquet_scan('s3://bucket/*.parquet');
SELECT COUNT(*) FROM parquet_scan('s3://bucket/folder*/100?/t[0-9].parquet');
SELECT * FROM parquet_scan('s3://bucket/*.parquet', FILENAME = 1);
SELECT * FROM parquet_scan('s3://bucket/*/file.parquet', HIVE_PARTITIONING = 1);

-- s3_uploader_max_parts_per_file, s3_uploader_max_filesize, s3_uploader_thread_limit
COPY table_name TO 's3://bucket/file.extension';

-- SQLite
CALL sqlite_attach('data.db');
PRAGMA show_tables;

-- PostgreSQL
-- connect string
CALL POSTGRES_ATTACH('');
SELECT * FROM POSTGRES_SCAN('', 'public', 'mytable');

-- CSV
SELECT * FROM read_csv_auto('test.csv');
-- HEADER=TRUE
-- read_csv_auto -> read_csv(AUTO_DETECT=TRUE)
SELECT * FROM read_csv_auto('test.csv', SAMPLE_SIZE=20000);
-- 导入
CREATE TABLE ontime AS SELECT * FROM read_csv_auto('test.csv');
-- 也可以先创建表再通过 COPY 导入
COPY ontime FROM 'test.csv' ( DELIMITER '|', HEADER, AUTO_DETECT TRUE );

-- PARQUET
SELECT * FROM parquet_scan('test.parquet');
SELECT * FROM 'test.parquet';
-- 多文件
SELECT * FROM parquet_scan('test/*.parquet');
-- 不导入但也提供查询
CREATE VIEW people AS SELECT * FROM parquet_scan('test.parquet');
-- 导入带压缩
COPY tbl TO 'result-zstd.parquet' (FORMAT 'PARQUET', CODEC 'ZSTD')

-- 导出表 - 可以 FORMAT PARQUET
COPY lineitem TO 'lineitem.tbl' ( DELIMITER '|', HEADER );
COPY lineitem(l_orderkey) TO 'orderkey.tbl' ( DELIMITER '|' );
COPY (SELECT 42 AS a, 'hello' AS b) TO 'query.csv' WITH (HEADER 1, DELIMITER ',');

-- 导出数据库
-- 导出到目录
EXPORT DATABASE 'target_directory';
-- 导出 CSV
EXPORT DATABASE 'target_directory' (FORMAT CSV, DELIMITER '|');
-- 导出 parquet 格式
EXPORT DATABASE 'target_directory' (FORMAT PARQUET);
-- 导入
IMPORT DATABASE 'target_directory'
```

## Awesome

- 参考
  - [marcboeker/go-duckdb](https://github.com/marcboeker/go-duckdb)
    - MIT, Go
    - DuckDB 的 Go `database/sql` 驱动；仓库已归档，v2.5.0 起迁移至 `duckdb/duckdb-go`。
- [duckdb/pg_duckdb](https://github.com/duckdb/pg_duckdb)
  - 作为 PG 插件使用 DuckDB
  - [supabase/postgres#1106](https://github.com/supabase/postgres/issues/1106)
- [duckdb/duckdb-wasm](https://github.com/duckdb/duckdb-wasm)
  - 在 Web 内执行，基于 FS API 进行 IO 交互
- https://news.ycombinator.com/item?id=32684424
- https://h2oai.github.io/db-benchmark/
- [duckdblabs/arrow](https://github.com/duckdblabs/arrow)
  - Arrow - Python Binding
- [evanwashere/duckdb](https://github.com/evanwashere/duckdb)
  - bun binding
- [duckdb/ducklake](https://github.com/duckdb/ducklake)
  - integrated data lake and catalog format
- DuckDB UI 的 API https://github.com/duckdb/duckdb-ui/discussions/83
- https://github.com/ibero-data/duck-ui
  - duckui.com
- extendsion
  - https://duckdb.org/community_extensions/list_of_extensions
  - [Query-farm/httpserver](https://github.com/Query-farm/httpserver)

```sql
INSTALL httpserver FROM community;
LOAD httpserver;

-- curl -X POST -d "SELECT 'hello', version()" "http://user:pass@localhost:9999/"
-- default_format=JSONEachRow,JSONCompact
-- curl -X POST -d "SELECT 'hello', version()" "http://localhost:9999/?default_format=JSONCompact"
-- SELECT httpserve_start('localhost', 9999, 'user:pass');
-- X-API-Key
SELECT httpserve_start('localhost', 9999, 'supersecretkey');
```

## Inspect

```sql
PRAGMA storage_info('table_name');

SELECT * EXCLUDE (column_path, segment_id, start, stats, persistent, block_id, block_offset, has_updates)
FROM pragma_storage_info('names') USING SAMPLE 10 ROWS
ORDER BY row_group_id;
```

## extension

```sql
select * from duckdb_extensions();

install 'fts';
load 'fts';

-- 下载 http://extensions.duckdb.org/v0.6.1/osx_amd64/httpfs.duckdb_extension.gz
-- 本地 ~/.duckdb/extensions/v0.6.1/osx_amd64/httpfs.duckdb_extension
install 'httpfs';
load 'httpfs';
```

- 不支持代理 https://github.com/duckdb/duckdb/issues/3836

```bash
ver=$(duckdb -version | cut -d ' ' -f 1)
mkdir -p ~/.duckdb/extensions/$ver/osx_amd64
cd ~/.duckdb/extensions/$ver/osx_amd64

# https://duckdb.org/docs/extensions/overview
for name in httpfs excel fts sqlite_scanner postgres_scanner json parquet jemalloc; do
  [ -e $name.duckdb_extension ] && continue
  echo Installing $name
  curl -LO http://extensions.duckdb.org/$ver/osx_amd64/$name.duckdb_extension.gz
  gzip -d $name.duckdb_extension.gz
done
```

```sql
load 'jemalloc';
load 'json';
load 'postgres_scanner';
load 'sqlite_scanner';
```

- sqlite_scanner
  - `sqlite_attach('data.sqlite')` - 创建 view - 只能查 **不能写**
  - sqlite_scan - `SELECT * FROM sqlite_scan('data.sqlite', 'tab');` - 直接查询单个表
- wasm
- visualizer
  - 测试结果 -> HTML
  - `pragma visualize_last_profiling_output('__TEST_DIR__/test.html')`
- sqlsmith
  - SQL 生成器，用于测试
- tpch
- tpcds

## Settings

| name                | value        |
| ------------------- | ------------ |
| memory_limit        |
| threads             |
| enable_progress_bar |
| default_null_order  | `nulls_last` |

```sql
SELECT current_setting('threads') AS threads;

SELECT *
FROM duckdb_settings()
WHERE name = 'threads';
```

- https://duckdb.org/docs/stable/configuration/overview

## NodeJS

- [duckdb/duckdb-node-neo](https://github.com/duckdb/duckdb-node-neo)
  - npm:@duckdb/node-api
    - 基于 @duckdb/node-bindings
  - 直接使用 DuckDB C API, 不依赖 SQLite Node API
  - 数据处理更高效
  - 直接使用 DuckDB binaries 而不是重新构建
- [duckdb/duckdb-node](https://github.com/duckdb/duckdb-node)
  - npm:duckdb
  - 基于 SQLite Node API
  - 使用的重新构建的 DuckDB

```tsx
import duckdb from '@duckdb/node-api';
import { test } from 'vitest';

test('duckdb info', async () => {
  console.log(duckdb.version());
  console.log(duckdb.configurationOptionDescriptions());
});
```

## Version

- 1.2.0
  - prefix alias `SELECT alias: column_name from t: table_name`
    - https://github.com/duckdb/duckdb/pull/14436
  - rename column `SELECT * RENAME (a TO b)`
  - star LIKE `SLEECT * LIKE '%_time'`
    - 也支持 `SIMILAR TO`
- 0.10.0
  - 隐式类型转换规则有破坏性变化：区分字符串字面量与 `VARCHAR` 列，许多类型不再隐式转换为 `VARCHAR`；整数字面量的转换规则也有变化。
  - 0.10.0 可以读取 0.9 写入的数据库文件。
  - 参考
    - [DuckDB v0.10.0](https://github.com/duckdb/duckdb/releases/tag/v0.10.0)
- upsert 0.6.2
  - 支持 insert or replace/ignore
  - 支持 on conflict

# FAQ

## duckdb vs SQLite3

| -           | duckdb | SQLite     |
| ----------- | ------ | ---------- |
| Since       | 2018   | 2000-08-17 |
| 架构        | 列存   | 行存       |
| 场景        | OLAP   | OLTP       |
| 语言        | C++    | C          |
| 多线程访问  | ❌     | ✅         |
| 生态        | ⭐️    | ⭐️⭐️⭐️  |
| 成熟        | ⭐️    | ⭐️⭐️⭐️  |
| 并发        | MVCC   | fs lock    |
| Native JSON | ✅     | ❌         |

- https://duckdb.org/why_duckdb.html
