---
title: Date Format
---

# Date Format

- [RFC 3339](https://www.rfc-editor.org/rfc/rfc3339#section-5.6) - ISO 8601 的互联网时间戳格式。
- [RFC 9557](https://www.rfc-editor.org/rfc/rfc9557) - 在时间戳上附加时区等信息（IXDTF）。

## 日期、当地时间与绝对时点

| kind               | example                                    | for                                                                 |
| ------------------ | ------------------------------------------ | ------------------------------------------------------------------- |
| 日期               | `2026-12-07`                               | 生日、账期、全天事件等日历日期，不指定一天中的时刻。                |
| 本地日期时间       | `2026-12-07T09:00:00`                      | 墙上时间，没有偏移，单凭这个值不能确定绝对时点。                    |
| 带偏移的日期时间   | `2026-12-07T09:00:00+08:00`                | RFC 3339 时间戳，可确定绝对时点。偏移不是时区名称。                 |
| UTC 时间戳         | `2026-12-07T01:00:00Z`                     | 与上一行是同一时点，`Z` 表示 UTC。                                  |
| 带时区注解的时间戳 | `2026-12-07T09:00:00+08:00[Asia/Shanghai]` | RFC 9557 扩展，同时保留时点与 IANA 时区；不是原始 RFC 3339 时间戳。 |

`+08:00` 只描述一个偏移，不能反推出 `Asia/Shanghai`；IANA 时区名用来查该地区在某个日期的偏移规则。

## API 与存储

- API 交换绝对时点时，用带 `Z` 或偏移的 RFC 3339 字符串。用 Unix 时间戳时明确单位：上表的时点是 `1796605200` 秒或 `1796605200000` 毫秒。
- 如果要按时间戳字符串排序，先统一成 UTC、同一种偏移表示（如 `Z`）和固定的小数秒位数。带不同偏移的字符串不能直接按字典序比较先后。
- PostgreSQL 的 `date` 保存日期，`timestamp` 保存无时区的日期时间，`timestamptz` 保存绝对时点、按会话时区显示，不保留原始偏移或时区名。需要保留用户的时区时，另存 `timezone`。[PostgreSQL Date/Time Types](https://www.postgresql.org/docs/current/datatype-datetime.html)

## 调度与展示

- 每天当地 `09:00` 和每隔 `24h` 是不同的计划。前者应保存本地时间与 IANA 时区，按日历展开；后者按经过的时间推进。见 [iCalendar](./icalendar.md) 和 [RRULE](../../languages/dsl/rrule.md)。
- 夏令时切换可能让一个当地时间不存在或出现两次。例如 `America/New_York` 的 `2026-03-08T02:30:00` 不存在，而 `2026-11-01T01:30:00` 分别对应 `05:30Z` 和 `06:30Z`。创建计划时应明确如何处理这两种情况。[时区](../timezone.md)
- 展示日期用 locale 和时区配置，如 [Intl.DateTimeFormat](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Intl/DateTimeFormat)。`03/04/2026` 在不同地区可能表示不同日期，不适合作为交换格式。参考[各地区的日期格式](https://en.wikipedia.org/wiki/List_of_date_formats_by_country)。
