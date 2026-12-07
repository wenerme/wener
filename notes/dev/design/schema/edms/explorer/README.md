---
title: EDMS Explorer
tags:
  - Design
---

# EDMS Explorer

[`edms_explorer_record`](./edms_explorer_record.view.pg.sql) 读取在用档案库中已归档、开放审核为 `Open` / `Controlled` 的候选记录；卷内件的父卷也须满足这些条件。`Unreviewed` / `Deferred` 不进入查阅视图，首版不按日期自动开放。视图不包含文件地址或原始扩展载荷。

| subject | for |
| --- | --- |
| 浏览 | 按档案库的 `explorer_config` 对全宗、门类、年度分组；案卷按 `parent_id` 展开卷内件 |
| 检索 | 按档号、文号、题名或责任者查找；结合全宗、门类、年度和档案层级过滤，按档号与 ID 稳定分页 |
| 查阅 | 按档案 ID 取详情和文件列表，按挂接 ID 读取指定文件；授权后解析存储引用 |

- 视图不是授权边界。先确认 `tid` 和档案库的读取权限，复用目录归属与 [`entity_access_control`](../../rbac/README.md) 的 `EdmsCatalog` / `EdmsRecord` 授权。记录及父卷分别检查可见性与密级；凡是 `Controlled`，还要求对应记录有有效的 `read` grant。`Open` 不免除库级检查。权限过滤适用于分组计数、分页、详情和文件读取。
- 首版做结构化筛选及档号／题名等基础查找，不承诺文号、题名、责任者的包含查询走索引。分组和查询字段用白名单映射，目录树由查询生成。以后需要中文全文索引、文件内容搜索或离线查阅包时，再从授权范围内的著录记录生成独立产物，不把它当著录真源。
