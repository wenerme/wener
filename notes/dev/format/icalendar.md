---
title: iCalendar
---

# iCalendar

- `.ics` · `text/calendar` · [RFC 5545](https://www.rfc-editor.org/rfc/rfc5545)
- 交换日历事件、待办、提醒和时区定义。

| component   | for                                                                     |
| ----------- | ----------------------------------------------------------------------- |
| `VCALENDAR` | 外层日历对象，包含 `VERSION:2.0`、`PRODID` 和组件。                     |
| `VEVENT`    | 事件，常见字段有 `UID`、`DTSTAMP`、`DTSTART`、`DTEND` 和 `SUMMARY`。    |
| `VTODO`     | 待办，可用 `DUE` 表示截止时间。                                         |
| `VALARM`    | `VEVENT` 或 `VTODO` 内的提醒，由 `TRIGGER` 和 `ACTION` 指定触发与动作。 |
| `VTIMEZONE` | 定义 `TZID` 引用的时区及其 UTC 偏移变化。                               |

## 数据结构

这是解析后的简化结构，仅用于说明数据模型，不能替代交换格式或完整规范。

```ts
type UtcTime = { kind: 'utc'; value: string };

// 保留原始日期或日期时间文本，包括没有时区的值。
type CalendarTime =
  | { kind: 'date'; value: string }
  | { kind: 'floating'; value: string }
  | UtcTime
  | { kind: 'zoned'; value: string; tzid: string };

type VAlarm = { action: string; trigger: string };

interface VEvent {
  kind: 'VEVENT';
  uid: string;
  dtStamp: UtcTime;
  dtStart: CalendarTime;
  dtEnd?: CalendarTime;
  summary?: string;
  rrule?: string; // 仅规则值，如 FREQ=WEEKLY;COUNT=3
  rDates?: CalendarTime[]; // 此处只示意日期和日期时间，不含 PERIOD
  exDates?: CalendarTime[];
  alarms?: VAlarm[];
}

interface VTodo {
  kind: 'VTODO';
  uid: string;
  dtStamp: UtcTime;
  dtStart?: CalendarTime;
  due?: CalendarTime;
  summary?: string;
  alarms?: VAlarm[];
}

interface VTimeZone {
  kind: 'VTIMEZONE';
  tzid: string;
  observances: {
    kind: 'STANDARD' | 'DAYLIGHT';
    dtStart: string; // 本地日期时间
    tzOffsetFrom: string;
    tzOffsetTo: string;
    rrule?: string;
  }[];
}

interface VCalendar {
  version: '2.0';
  prodId: string;
  components: (VEvent | VTodo | VTimeZone)[];
}
```

## 示例

```text
BEGIN:VCALENDAR
VERSION:2.0
PRODID:-//Example//Calendar Demo//EN
BEGIN:VEVENT
UID:weekly-sync-20261207@example.com
DTSTAMP:20261206T120000Z
DTSTART:20261207T010000Z
DTEND:20261207T013000Z
SUMMARY:Weekly sync
RRULE:FREQ=WEEKLY;COUNT=3
END:VEVENT
END:VCALENDAR
```

## 时间与内容行

- `DTSTART:20261207T010000Z` 是 UTC。带 `TZID` 的本地时间引用同一日历对象中的 `VTIMEZONE`；既无 `Z` 也无 `TZID` 的日期时间是浮动时间，不绑定时区。
- `DTSTART;VALUE=DATE:20261207` 表示全天事件的起始日期。`VEVENT` 的 `DTEND` 不含结束边界；单日全天事件如显式写 `DTEND`，应写 `DTEND;VALUE=DATE:20261208`。
- 内容行形如 `NAME;PARAM=VALUE:内容`，以 CRLF 结束。超过 75 字节的行应折行，续行用空格或制表符开头；解析前先去掉折行标记。
- `RRULE`、`RDATE` 和 `EXDATE` 定义重复时点；规则语法见 [RRULE](../../languages/dsl/rrule.md)。[CalDAV](https://www.rfc-editor.org/rfc/rfc4791) 是访问和同步日历的协议。

## 参考

- [adamgibbons/ics](https://github.com/adamgibbons/ics)
  - ISC, JavaScript
  - 生成 iCalendar 事件和 `.ics` 文件。
