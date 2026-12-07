---
title: EDMS 著录
tags:
  - Design
---

# EDMS 著录

| subject                                         | for                                                                                                               |
| ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| [`edms_catalog`](./edms_catalog.pg.sql)         | 档案库及归属；`description_config` 保存各层级的著录字段、必填规则与档号模板，`explorer_config` 保存查阅侧分组配置 |
| [`edms_record`](./edms_record.pg.sql)           | 案卷（`File`）或件（`Item`）的档号、题名、责任者、日期、保管与利用信息                                            |
| [`edms_record_file`](./edms_record_file.pg.sql) | 档案与电子原文、利用副本或附件的挂接；文件字节和存储信息不进著录记录                                              |

- 独立的 `Item` 用于按件著录；有 `parent_id` 的 `Item` 是卷内件，只能挂到同租户、同档案库的 `File`。全宗号、门类与年度可先作为记录字段，不强制先建主数据。
- `reference_code` 是档号，在档案库内唯一，软删除不释放档号；`eid` 用于迁移对账。档号模板辅助生成，不改写已经保存的档号。`date_text` 保留原著录日期，只有能确定的日期才写入日期列。
- `Draft` 供著录编辑，`Filed` 才可能进入 [Explorer](../explorer/README.md)，`Withdrawn` 停止提供查阅。`description_data` 放库内配置的扩展字段；归档前由写入服务检查必填、格式和父卷。`access_status` 记录开放审核结果，密级和开放标识都不代替查阅授权。
- 归档服务用已授权的 `tid` 和档案库 ID 为[持久对象](../../system/object_meta.pg.sql)分配 `namespace = 'edms/<tid>/<catalog_id>'`。挂接和读取时检查命名空间匹配、对象已 `Processed`、未删除且无 `expires_at`。归档命名空间和存储键由服务端控制，普通上传对象须先经入库；对象外键只验证存在。
- 一条记录可以有多个 `Original`，例如同一档案的多个电子原文件。按 `(display_order, id)` 列出，查阅时指定挂接 ID，不猜测唯一原文。更换文件时挂接新对象；解除挂接删除关联行、由服务写审计，不删除或覆盖旧对象。
