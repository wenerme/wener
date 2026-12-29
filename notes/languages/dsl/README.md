---
title: DSL
---

# DSL

领域特定语言（Domain-Specific Language）的语法、求值规则与方言差异。运行时配置、运维和执行器设计留在对应专题。

| 层次              | 典型方案                 | 适用场景                         |
| ----------------- | ------------------------ | -------------------------------- |
| Expression DSL    | CEL、JEXL、Expr、Filtrex | 条件判断、过滤、规则、计算       |
| Functional DSL    | JSONata、ZEN Expression  | 数据转换、映射、决策             |
| Minimal Scripting | Elk、mJS、Tengo、JS      | 多步骤逻辑、变量、分支、业务编排 |

| DSL                                     | for                                                                                                      |
| --------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| [Cron](../../dev/design/design-cron.md) | 按日历字段匹配触发时点。区分五字段和带秒、年的方言；[crontab](../../ops/admin/crontab.md) 管理实际任务。 |
| [RRULE](./rrule.md)                     | RFC 5545 重复规则，结合 `DTSTART` 和 `EXDATE` 等属性定义重复时点。                                       |
| [PromQL](./promql.md)                   | 时序指标查询：标签选择器、即时与区间向量、聚合和向量匹配。                                               |

[通用 SQL](../sql.md) 单独维护；数据库方言见各自专题：[MySQL](../../db/relational/mysql/README.md)、[PostgreSQL](../../db/relational/postgresql/README.md)。

## 参考

- [TomFrost/Jexl](https://github.com/TomFrost/Jexl)
  - MIT, JavaScript
  - 在给定 context 中求值表达式，支持对象属性、数组过滤、自定义运算符和异步 transform。
