---
title: PromQL
---

# PromQL

- [Querying basics](https://prometheus.io/docs/prometheus/latest/querying/basics/)
- [Operators](https://prometheus.io/docs/prometheus/latest/querying/operators/)
- [Functions](https://prometheus.io/docs/prometheus/latest/querying/functions/)

## 类型

| type           | for                                                |
| -------------- | -------------------------------------------------- |
| `scalar`       | 单个浮点数，如 `0.9`。                             |
| `string`       | 字符串，如 `"job"`，常用作函数参数。               |
| instant vector | 同一求值时刻，每条匹配的时间序列最多返回一个样本。 |
| range vector   | 每条时间序列在指定时间窗口内的一组样本。           |

Prometheus 的区间查询会按步长多次求值，顶层表达式须返回即时向量或标量。区间选择器则是在**单次求值**中取一段样本，例如传给 `rate()`。

## Syntax

| syntax                                         | for                                                                                |
| ---------------------------------------------- | ---------------------------------------------------------------------------------- |
| `http_requests_total{job="api"}`               | 即时选择器，按指标名和标签选择时间序列。                                           |
| `http_requests_total{job="api"}[5m]`           | 区间选择器，窗口为 `(t - 5m, t]`，左开右闭。                                       |
| `rate(http_requests_total[5m])`                | 从区间向量计算计数器的每秒平均增长率，返回即时向量。                               |
| `sum by (job) (rate(http_requests_total[5m]))` | 按 `job` 分组求和；`without (...)` 保留除指定标签外的其余标签。                    |
| `http_requests_total offset 5m`                | 把选择器的求值时刻往前移 5 分钟。                                                  |
| `http_requests_total @ 1700000000`             | 把选择器的求值时刻固定为指定的 Unix 时间戳（秒）。                                 |
| `rate(http_requests_total[5m])[1h:1m]`         | 子查询：在过去 1 小时内每隔 1 分钟求值，返回区间向量。                             |
| `errors / on (job) group_left requests`        | 按 `job` 匹配两侧向量。`group_left` 允许左侧多条匹配右侧一条；`group_right` 反之。 |
| `up == bool 0`                                 | 比较后返回 `0` 或 `1`；不用 `bool` 时，比较运算默认过滤掉不满足条件的样本。        |
| `a unless b`                                   | 保留 `a` 中没有在 `b` 匹配到的序列；`and` 取交集，`or` 取并集。                    |

- `{...}` 内用 `=`、`!=`、`=~`、`!~` 匹配标签，正则匹配整个值。省略指标名时，至少要有一个不匹配空字符串的条件。
- `[5m]` 只能直接跟在选择器后。要对即时向量表达式取一段结果，用 `[范围:分辨率]` 子查询；省略分辨率时沿用全局求值间隔。
- `on (...)` 只用指定标签做向量匹配；`ignoring (...)` 从匹配条件中排除指定标签。

## 函数 {#functions}

`iv` 表示即时向量，`rv` 表示区间向量，`p` 表示分位点，如 `0.95`。

| func                                                          | for                                                                                 |
| ------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| `rate(rv)`                                                    | 计数器在窗口内的每秒平均增长率，处理计数器重置。                                    |
| `irate(rv)`                                                   | 只用最后两个样本计算计数器的每秒增长率。                                            |
| `increase(rv)`                                                | 计数器在整个窗口内的增长量，包含外推，结果可能不是整数。                            |
| `resets(rv)`                                                  | 统计窗口内计数器重置的次数。                                                        |
| `delta(rv)`                                                   | 取首尾样本之差并外推到整个窗口，用于 Gauge。                                        |
| `changes(rv)`                                                 | 统计窗口内样本值变化的次数。                                                        |
| `avg_over_time(rv)`、`min_over_time(rv)`、`max_over_time(rv)` | 对每条序列的窗口样本取平均、最小或最大值。                                          |
| `sum_over_time(rv)`、`count_over_time(rv)`                    | 对每条序列的窗口样本求和或计数。                                                    |
| `last_over_time(rv)`                                          | 取窗口中最近一次采样的值。                                                          |
| `quantile_over_time(p, rv)`                                   | 对每条序列的窗口样本计算分位数。                                                    |
| `histogram_quantile(p, iv)`                                   | 估算直方图分位数。经典直方图的 `_bucket` 通常先算 `rate()`，跨序列聚合时保留 `le`。 |
| `absent(iv)`、`absent_over_time(rv)`                          | 输入没有数据时返回值为 `1` 的单元素向量；只要有数据就返回空向量。                   |
| `label_replace(iv, dst, replacement, src, regex)`             | 正则匹配源标签 `src`，用替换模板（如 `$1`）写入 `dst`。                             |
| `label_join(iv, dst, sep, src...)`                            | 用分隔符连接多个源标签的值，写入 `dst`。                                            |
| `time()`、`timestamp(iv)`                                     | 分别取查询求值时刻和样本自身的 Unix 时间戳（秒）。                                  |

`sum_over_time()` 在每条序列的时间窗口内求和；`sum by (...)` 则在同一求值时刻跨序列聚合。

实际查询与 Grafana 示例见 [Prometheus / PromQL](../../service/observability/metrics/prometheus/promql.md#examples)。

## MetricsQL（VictoriaMetrics） {#metricsql}

[MetricsQL](https://docs.victoriametrics.com/victoriametrics/metricsql/) 兼容常用的 PromQL 写法。以下是 VictoriaMetrics 的扩展，不适用于 Prometheus 的查询或告警规则。

| syntax | for |
| --- | --- |
| `rate(http_requests_total)` | 可省略窗口；MetricsQL 为 `rate()` 选用 `max(step, scrape_interval)`。 |
| `rate(http_requests_total[10i] offset 5i)` | `i` 是当前查询的步长；取 10 个步长的窗口，向过去偏移 5 个步长。 |
| `http_requests_total{env="prod",job="api" or env="dev",job="worker"}` | 在一个选择器里写多组标签条件，匹配任意一组即可。 |
| `WITH (r = rate(http_requests_total[5m])) sum by (job) (r)` | 给子表达式命名，供同一查询复用。`WITH` 也能定义标签条件。 |
| `q1 default q2` | 用 `q2` 对应的样本填补 `q1` 的空缺。 |
| `q1 if q2`、`q1 ifnot q2` | 分别保留 `q2` 有样本、没有样本的位置。判断依据是样本是否存在，不是值是否为 `0`。 |
| `kube_pod_info * on (namespace) group_left(*) prefix "ns_" kube_namespace_labels` | 从匹配的右侧序列复制除匹配键外的标签，并加上 `ns_` 前缀。 |
| `rate(http_requests_total[5m]) keep_metric_names` | 保留原指标名 `__name__`。 |
| `label_set(up, "env", "prod")` | 直接设置标签值，不需要通过正则生成。 |

同样的 `rate()` / `increase()` 在两个后端也可能得出不同结果：MetricsQL 纳入窗口前最后一个原始样本，不做 PromQL 的窗口边界外推。迁移仪表盘或告警时，尤其要核对低频采样的计数器与短窗口查询。
