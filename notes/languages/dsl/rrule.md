---
title: RRULE
redirects:
  - /notes/service/document/rrule
---

# RRULE

- [RFC 5545 §3.3.10](https://www.rfc-editor.org/rfc/rfc5545#section-3.3.10) - 规则值的语法与求值。
- [RFC 5545 §3.8.5.3](https://www.rfc-editor.org/rfc/rfc5545#section-3.8.5.3) - iCalendar 的 `RRULE` 属性与重复时点集合。

## Syntax

```text
RRULE:FREQ=WEEKLY;BYDAY=MO,WE
```

`RRULE:` 是 iCalendar 属性前缀；如果字段只收规则值，则从 `FREQ=...` 开始。规则项用 `;` 分隔，列表值用 `,` 分隔。`FREQ` 必填并写在首位，各规则项只能出现一次。

| field                              | for                                                                                                                     |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| `FREQ`                             | 频率：`SECONDLY`、`MINUTELY`、`HOURLY`、`DAILY`、`WEEKLY`、`MONTHLY`、`YEARLY`。                                        |
| `INTERVAL`                         | 以频率为单位的步长，正整数，默认 `1`。`FREQ=WEEKLY;INTERVAL=2` 表示每两周。                                             |
| `BYDAY`                            | 星期，如 `MO,WE`。月规则可用 `-1FR` 表示当月最后一个周五。                                                              |
| `BYMONTHDAY`                       | 月中的日期，负数从月末倒数，如 `-1` 表示最后一天。不能与 `FREQ=WEEKLY` 一起用。                                         |
| `BYMONTH`                          | 月份，`1` 到 `12`。                                                                                                     |
| `BYHOUR` / `BYMINUTE` / `BYSECOND` | 时、分、秒。只用于带时间的规则，不用于日期型 `DTSTART`。                                                                |
| `BYSETPOS`                         | 在每个频率周期的候选时点中按位置选取，须与其他 `BY...` 项搭配；`-1` 选最后一个。                                        |
| `WKST`                             | 周起始日，默认 `MO`。例如会影响每两周一次且指定了 `BYDAY` 的规则。                                                      |
| `COUNT`                            | 生成次数，`DTSTART` 算第一个；与 `UNTIL` 互斥。                                                                         |
| `UNTIL`                            | 截止边界（含）。值类型须与 `DTSTART` 相同；`DTSTART` 带 `TZID` 或用 UTC 时，`UNTIL` 须用 UTC，例如 `20261231T010000Z`。 |

`COUNT` 与 `UNTIL` 都省略时，规则没有截止边界。

## DTSTART、RDATE、EXDATE

`DTSTART` 给出起点，可以是日期或日期时间；本地时间可用 `TZID` 指定时区。起点应符合规则，不符合时 RFC 不定义展开结果。`RDATE` 添加额外时点，`EXDATE` 排除指定时点。合并时去重，排除后不会为了凑够 `COUNT` 再补一次。无效日期或夏令时中不存在的本地时刻应跳过，也不计入 `COUNT`。

```text
DTSTART;TZID=Asia/Shanghai:20261207T090000
RRULE:FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE;COUNT=6
EXDATE;TZID=Asia/Shanghai:20261209T090000
```

从 12 月 7 日周一开始，每两周的周一和周三在上海时间 09:00 触发。规则先生成 6 个时点，再排除 12 月 9 日，实际留下 5 个。

| rule                                            | for                                            |
| ----------------------------------------------- | ---------------------------------------------- |
| `FREQ=MONTHLY;BYMONTHDAY=-1`                    | 每月最后一天。                                 |
| `FREQ=MONTHLY;BYDAY=MO,TU,WE,TH,FR;BYSETPOS=-1` | 每月最后一个周一至周五中的日期，不考虑节假日。 |

## 实现

- [jkbrzt/rrule](https://github.com/jkbrzt/rrule)
  - BSD-3-Clause, TypeScript
  - 解析与展开 iCalendar 重复规则。
- [volkanunsal/postgres-rrule](https://github.com/volkanunsal/postgres-rrule)
  - MIT, PL/pgSQL
  - 在 PostgreSQL 中展开重复规则。
- 调度的存储、游标和投递见 [Schedule Pattern](../../dev/design/schema/pattern/schedule.md)。
