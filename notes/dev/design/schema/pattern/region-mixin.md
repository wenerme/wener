---
title: Schema Region Mixin
tags:
  - Design
---

# Schema Region Mixin

表定义以手写 SQL 为主，对重复的列、默认值和约束按区块原位生成。生成结果和手写 DDL 保存在同一个 `.pg.sql` 文件里，读表定义时不用先跑生成器，也能看到最终有哪些列和约束。

## 组合方式

- **Region** 标出生成器负责的范围。`--region include(name, ...)` 选择 Mixin 和参数，`--endregion` 结束区块。没有 `include(...)` 的 Region 只用于分组和折叠。
- **Mixin** 定义可复用的 SQL 片段。共享规则由 [Mixin 定义](../scripts/mixins.ts) 维护，每张表显式选择需要的片段和选项。
- **Renderer** 在开发时原位替换生成区块，其余 SQL 仍由表维护者编写。PostgreSQL 把标记当注释，只执行展开后的 DDL。各表之间没有继承关系，数据库运行时也不依赖渲染器。

例如 [`workflow_run`](../workflow/workflow_run.pg.sql) 复用幂等键的列定义，但由表自身决定去重范围：

```sql
--region include(idempotency, required)
idempotency_key text not null,
--endregion

-- 省略其他列和约束
unique (tid, workflow_id, idempotency_key),
```

## 提取边界

- 同名且语义相同的定义才适合复用，例如带前缀的 ID、审计时间、调度规则。表特有的组合唯一键、查询索引和业务约束留在表上；复用调度字段不要求复用调度目标或执行状态机。
- 少量稳定差异用显式参数，例如 ID 前缀、是否必填。只有一张表需要的例外直接写 SQL，避免给共享 Mixin 持续增加开关。已有区块不再适用时，可以移除标记、保留展开的 SQL，之后由该表独立维护。
- 与整表 DSL 生成相比，这里只抽取重复片段。表级结构还是原生 SQL，可以直接用 PostgreSQL 的约束和索引表达业务语义。

## 变更与迁移

- 改共享定义时编辑 Mixin，改某张表的组合方式时编辑 Region 参数。不要手改生成块内的 SQL，下次渲染会覆盖。生成结果随定义一同纳入版本控制，以实际 DDL diff 审查受影响的表；改默认值时也要看未显式传参的调用方。
- 对同一文件重复渲染应不再产生差异。[渲染器](../scripts/render-region.ts) 的 `--check` 只检查展开结果是否最新，不校验完整 SQL，也不判断已有数据能否满足新约束。
- 展开结果描述目标 Schema，不是迁移计划。修改 Mixin 不会改变已部署的数据库；已有库仍需单独处理 DDL、数据回填和上线顺序，也不要用新模板重写旧迁移。见 [Schema Migration](./migration.md)。

区块语法、可用字段和参数见 [SQL Region Mixin](../mixin.md#sql-region-mixin)。
