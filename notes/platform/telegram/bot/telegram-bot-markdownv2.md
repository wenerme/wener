---
tags:
  - Reference
  - Bot
  - Markdown
---

# Telegram MarkdownV2

Telegram Bot API 官方定义的自有 Markdown 方言（`parse_mode: "MarkdownV2"`），取代已弃用的旧版 `Markdown` 模式，可表达所有允许手动指定的文本 `MessageEntity`。对比更易转义的 [Telegram HTML](./telegram-bot-html.md)，工程上一般优先 HTML 或直接构造 `entities[]`。

## 语法速查

| Entity                  | 语法                                             | 说明                                                       |
| ----------------------- | ------------------------------------------------ | ---------------------------------------------------------- |
| `bold`                  | `*bold text*`                                    | 注意是单星号，不是 CommonMark 的 `**`                      |
| `italic`                | `_italic text_`                                  | 单下划线                                                   |
| `underline`             | `__underline__`                                  | 双下划线                                                   |
| `strikethrough`         | `~strikethrough~`                                | 单波浪线                                                   |
| `spoiler`               | `\|\|spoiler\|\|`                                | 防剧透遮罩                                                 |
| `code`                  | `` `inline code` ``                              | 行内等宽代码，不可嵌套其他样式                             |
| `pre`                   | ` ```lang\ncode\n``` `                           | 代码块，首行可指定语法高亮语言（见 libprisma）             |
| `text_link`             | `[inline URL](https://example.com/)`             | 客户端打开前通常会弹出完整 URL 确认框                      |
| `text_mention`          | `[user](tg://user?id=123456789)`                 | 仅在 inline link 中生效，纯文本直接写不生效                |
| `custom_emoji`          | `![👍](tg://emoji?id=5368324170671202286)`       | 方括号内必须是合法标准 emoji 作为降级显示                  |
| `date_time`             | `![22:45](tg://time?unix=1647531900&format=wDT)` | 格式化时间，`format` 省略时按原文显示但可交互查看本地时间  |
| `blockquote`            | `>line1\n>line2`                                 | 多行连续引用                                               |
| `expandable_blockquote` | `**>line1\n>line2\|\|`                           | 末行以 `\|\|` 结尾；紧接上一引用块时开头加空粗体 `**` 分隔 |

- 自动识别类实体（`mention`、`hashtag`、`cashtag`、`bot_command`、`url`、`email`、`phone_number`、`bank_card_number`、`ton_address`）直接写纯文本即可，无需标记语法。
- **不支持** CommonMark/GFM 的标题（`#`）、无序/有序列表、表格、水平分割线；这些字符若出现在正文中必须转义。

### 完整示例

````text
*bold \*text*
_italic \*text_
__underline__
~strikethrough~
||spoiler||
*bold _italic bold ~italic bold strikethrough ||italic bold strikethrough spoiler||~ __underline italic bold___ bold*
[inline URL](https://www.example.com/)
[inline mention of a user](tg://user?id=123456789)
![👍](tg://emoji?id=5368324170671202286)
![22:45 tomorrow](tg://time?unix=1647531900&format=wDT)
`inline fixed-width code`
```python
print("hello")
```
>Block quotation started
>The last line of the block quotation
**>Expandable block quotation
>Hidden by default part
>Last line||
````

## 转义规则

ASCII `1`～`126` 范围内的任意字符都可以用反斜杠 `\` 转义。不同区域的强制转义集合不同：

| 位置                                    | 必须转义的字符                                                                                     |
| --------------------------------------- | -------------------------------------------------------------------------------------------------- |
| `pre` 与 `code` 内部                    | `` ` ``、`\`                                                                                       |
| 链接 / `custom_emoji` 的 `(...)` URL 内 | `)`、`\`                                                                                           |
| 其他所有正文区域                        | `_`、`*`、`[`、`]`、`(`、`)`、`~`、`` ` ``、`>`、`#`、`+`、`-`、`=`、`\|`、`{`、`}`、`.`、`!`、`\` |

- **斜体与下划线歧义**：`__` 总是从左到右贪婪解析为 `underline`，因此斜体加下划线不能写成 `___italic underline___`，必须插入空粗体作为分隔：`___italic underline_**__`。

## 嵌套与特殊实体约束

- **嵌套规则**：
  - 两个有重叠字符的实体必须严格嵌套，不能交叉。
  - `bold`、`italic`、`underline`、`strikethrough`、`spoiler` 可以包含或被包含于除 `pre`、`code` 外的任意实体。
  - `blockquote` 与 `expandable_blockquote` 不能互相或自嵌套。
  - 其余实体之间不能互相包含。
- **`date_time` 格式串**：需匹配正则 `r|w?[dD]?[tT]?`：
  - `r`：相对时间（不可与其他字符组合）
  - `w`：本地化星期
  - `d` / `D`：短日期（如 `17.03.22`）/ 长日期（如 `March 17, 2022`）
  - `t` / `T`：短时间（`22:45`）/ 长时间（`22:45:00`）
- **`custom_emoji` 权限**：仅通过 Fragment 购买了附加用户名的 Bot，或 Bot 拥有者订阅了 Telegram Premium 且由 Bot 直接发往私聊/群/超级群时可用。

## 开源实现与转换工具

- 官方解析器源码：[tdlib/td - `td/telegram/MessageEntity.cpp`](https://github.com/tdlib/td/blob/master/td/telegram/MessageEntity.cpp)（Bot API Server 底层实现，边界行为以此为准）
- [sudoskys/telegramify-markdown](https://github.com/sudoskys/telegramify-markdown)
  - MIT, Python
  - 标准 Markdown 转 Telegram `MarkdownV2`
- [yym68686/md2tgmd](https://github.com/yym68686/md2tgmd)
  - GPL-3.0, Python
  - Markdown 转 Telegram `MarkdownV2`
- [skoropadas/telegramify-markdown](https://github.com/skoropadas/telegramify-markdown)
  - MIT, JavaScript
  - 标准 Markdown 转 Telegram `MarkdownV2`
- [grammyjs/parse-mode](https://github.com/grammyjs/parse-mode)
  - MIT, TypeScript
  - 通过模板字面量直接构造安全的 `{ text, entities }`，无需 `parse_mode` 转义
- [mtcute/mtcute](https://github.com/mtcute/mtcute)
  - MIT, TypeScript
  - 内置 Markdown / HTML 解析器，直接输出 MTProto `MessageEntity`

# 参考

- [Telegram HTML](./telegram-bot-html.md)
- [Telegram Bot API Reference](./telegram-bot-reference.md)
- https://core.telegram.org/bots/api#markdownv2-style
- https://core.telegram.org/bots/api#formatting-options
