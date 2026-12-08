---
tags:
  - Version
---

# MySQL Version

| version     | GA         | eol        |
| ----------- | ---------- | ---------- |
| [MySQL 26.10](#mysql-2610) · Innovation | 2026-10-20 | — |
| [MySQL 26.7](#mysql-267) · Innovation | 2026-07-28 | 2026-10-20 |
| [MySQL 9.7](#mysql-97) · LTS | 2026-04-21 | — |
| [MySQL 8.4](#mysql-84) · LTS | 2024-04-30 | — |
| [MySQL 8.0](#mysql-80) | 2018-04-19 | 2026-04    |
| [MySQL 5.7](#mysql-57) | 2015-10-21 | 2023-10    |
| MySQL 5.6 | 2013-02-05 | 2021-02-05 |

- [MySQL 5.7 Release Notes](https://dev.mysql.com/doc/relnotes/mysql/5.7/en/)
- Oracle 的 LTS 政策包含 5 年 Premier Support 和 3 年 Extended Support。Innovation 支持到下一个 Innovation 版本发布；`—` 表示表中未列具体结束日期。[Oracle 发行模式](https://docs.oracle.com/cd/E17952_01/mysql-9.7-en/mysql-releases.html)

## MySQL 26.10

- `VERSION_WITH_UPDATE()` 可读取包含 update 段的四段版本号；`VERSION()` 和现有客户端握手仍保留三段兼容语义。MySQL 不再支持低于 1.1.1 的 OpenSSL。[26.10.0 Release Notes](https://docs.oracle.com/cd/E17952_01/mysql-26.10-relnotes-en/news-26-10-0.html)

## MySQL 26.7

- 自 26.7.0 起改用日历版本号 `YY.M.P`。LTS 和 Innovation 仍分别发布；`26.7` 是 Innovation，不是比 9.7 LTS 更新的一条长期维护线。[26.7.0 Release Notes](https://docs.oracle.com/cd/E17952_01/mysql-26.7-relnotes-en/news-26-7-0.html)

## MySQL 9.7

- 9.7.0 发布于 2026-04-21。跨系列升级前按官方升级路径逐段验证，先处理仍使用 `mysql_native_password` 的账号和客户端，该插件已在 9.0 移除。
- [9.7 Release Notes](https://docs.oracle.com/cd/E17952_01/mysql-9.7-relnotes-en/news-9-7-0.html)

## MySQL 8.4

- LTS。`mysql_native_password` 默认禁用。升级前检查账号认证插件，确认连接器支持 `caching_sha2_password`。
- 多项 InnoDB 参数的默认值变化，升级前后对比实际配置，并复测代表性负载。
- [MySQL 8.4 in a Nutshell](https://docs.oracle.com/cd/E17952_01/mysql-8.4-en/mysql-nutshell.html)
- [8.4.0 Release Notes](https://docs.oracle.com/cd/E17952_01/mysql-8.4-relnotes-en/news-8-4-0.html)

## MySQL 8.0

## MySQL 5.7

## MySQL 5.6.5

- `DATETIME(3)` 支持

## MySQL 5.6.4

- 动态默认值
