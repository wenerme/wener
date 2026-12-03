---
tags:
  - Reference
  - Bot
  - HTML
---

# Telegram HTML

Telegram Bot API 的 HTML 格式化模式（`parse_mode: "HTML"`）。本质是一个严格的白名单 HTML 子集 + Telegram 专用标签，能力与 [MarkdownV2](./telegram-bot-markdownv2.md) 完全等价，但转义规则简单得多，工程中通常优先使用。

## 支持标签速查

| Entity                  | 标签                                                                    | 说明                                                       |
| ----------------------- | ----------------------------------------------------------------------- | ---------------------------------------------------------- |
| `bold`                  | `<b>...</b>`、`<strong>...</strong>`                                    | 粗体                                                       |
| `italic`                | `<i>...</i>`、`<em>...</em>`                                            | 斜体                                                       |
| `underline`             | `<u>...</u>`、`<ins>...</ins>`                                          | 下划线                                                     |
| `strikethrough`         | `<s>...</s>`、`<strike>...</strike>`、`<del>...</del>`                  | 删除线                                                     |
| `spoiler`               | `<tg-spoiler>...</tg-spoiler>`、`<span class="tg-spoiler">...</span>`   | 防剧透遮罩                                                 |
| `code`                  | `<code>...</code>`                                                      | 行内等宽代码（不支持单独指定语言）                         |
| `pre`                   | `<pre>...</pre>`、`<pre><code class="language-python">...</code></pre>` | 代码块，嵌套 `code` 的 `class="language-xxx"` 指定语法高亮 |
| `text_link`             | `<a href="https://example.com/">text</a>`                               | 行内超链接                                                 |
| `text_mention`          | `<a href="tg://user?id=123456789">name</a>`                             | 按用户 ID 提及（仅作用于 `<a>`，直接写纯文本无效）         |
| `custom_emoji`          | `<tg-emoji emoji-id="5368324170671202286">👍</tg-emoji>`                | 标签内必须为合法标准 emoji 作为降级显示                    |
| `date_time`             | `<tg-time unix="1647531900" format="wDT">22:45</tg-time>`               | 格式化日期时间，`format` 可省略                            |
| `blockquote`            | `<blockquote>...</blockquote>`                                          | 引用块                                                     |
| `expandable_blockquote` | `<blockquote expandable>...</blockquote>`                               | 默认折叠的引用块                                           |

### 完整示例

```html
<b>bold</b>, <strong>bold</strong> <i>italic</i>, <em>italic</em> <u>underline</u>, <ins>underline</ins>
<s>strikethrough</s>, <strike>strikethrough</strike>, <del>strikethrough</del> <span class="tg-spoiler">spoiler</span>,
<tg-spoiler>spoiler</tg-spoiler>
<b
  >bold
  <i
    >italic bold <s>strikethrough <tg-spoiler>spoiler</tg-spoiler></s> <u>underline</u></i
  >
  bold</b
>
<a href="https://www.example.com/">inline URL</a>
<a href="tg://user?id=123456789">inline mention of a user</a>
<tg-emoji emoji-id="5368324170671202286">👍</tg-emoji>
<tg-time unix="1647531900" format="wDT">22:45 tomorrow</tg-time>
<tg-time unix="1647531900" format="r">22:45 tomorrow</tg-time>
<tg-time unix="1647531900">22:45 tomorrow</tg-time>
<code>inline fixed-width code</code>
<pre>pre-formatted fixed-width code block</pre>
<pre><code class="language-python">print("hello")</code></pre>
<blockquote>Block quotation started The last line of the block quotation</blockquote>
<blockquote expandable>Expandable block quotation Hidden by default part</blockquote>
```

## 转义与语法约束

- **严格白名单**：只允许上表列出的标签；`<p>`、`<div>`、`<br>`、`<ul>`、`<li>`、`<h1>`、`<table>` 等标准 HTML 标签全部**不支持**，直接传会返回 `400 Bad Request`。换行直接使用 `\n`。
- **必须转义的符号**：所有非标签、非实体的 `<`、`>`、`&` 必须转义为 `&lt;`、`&gt;`、`&amp;`；属性值里的双引号转义为 `&quot;`。
- **HTML 实体限制**：
  - **命名实体仅支持 4 个**：`&lt;`、`&gt;`、`&amp;`、`&quot;`（**不支持** `&nbsp;`、`&apos;`、`&copy;` 等）。
  - **数值实体全部支持**：如 `&#39;`、`&#x27;`、`&#160;`。
- **嵌套规则**：标签必须严格闭合、不可交叉嵌套；`pre` / `code` 内不可嵌套其他样式；`blockquote` 与 `<blockquote expandable>` 不可互相或自嵌套。
- **`<tg-time>` 格式串**：`format` 遵循正则 `r|w?[dD]?[tT]?`（`r` 相对时间，`w` 星期，`d`/`D` 短/长日期，`t`/`T` 短/长时间）。
- **`<tg-emoji>` 限制**：标签内容必须是合法标准 emoji（用于通知或非 Premium 转发降级）；Bot 需在 Fragment 购买附加用户名，或 Bot 拥有者有 Premium 且由 Bot 直接发往私聊/群/超级群。

## 选型建议：HTML vs MarkdownV2 vs `entities[]`

| 方案                         | 优点                                                | 缺点                                            | 适用场景                                  |
| ---------------------------- | --------------------------------------------------- | ----------------------------------------------- | ----------------------------------------- |
| `parse_mode: "HTML"`         | 转义只需 3～4 个字符，不易出错；表达能力完整        | 需将标准 Markdown 渲染为 Telegram HTML 子集     | 绝大多数 Bot 业务首选                     |
| `parse_mode: "MarkdownV2"`   | 类 Markdown 书写直观                                | 18 个字符按区域分规则转义，极易因漏转义报 `400` | 使用成熟转换库时                          |
| 直接传 `text` + `entities[]` | 零转义，可直接复用同一套逻辑对接 Bot API 与 MTProto | 需按 UTF-16 code units 计算 `offset` / `length` | 跨平台 Channel Adapter、LLM 流式/AST 渲染 |

# 参考

- [Telegram MarkdownV2](./telegram-bot-markdownv2.md)
- [Telegram Bot API Reference](./telegram-bot-reference.md)
- [tdlib/td - `td/telegram/MessageEntity.cpp`](https://github.com/tdlib/td/blob/master/td/telegram/MessageEntity.cpp)
- https://core.telegram.org/bots/api#html-style
- https://core.telegram.org/bots/api#formatting-options
