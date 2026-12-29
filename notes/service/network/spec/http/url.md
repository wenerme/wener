---
title: URL
---

# URL

```
https://example.com/products/123?q=hello#details
└─scheme ──host───────path────── query ─fragment
```

- 安全字符 / URL Safe characters
- unreserved / 未保留字符
- 安全字符 - `[0-9a-zA-Z-._~]`
- 不安全字符 - ` <>[]{}|\^%#`
- 开发时可考虑用作分隔符的字符
  - `-`, `.`, `~`, `_`

**保留字符**

| name          | char |
| ------------- | ---- |
| ampersand     | `&`  |
| dollar        | `$`  |
| plus sign     | `+`  |
| comma         | `,`  |
| forward slash | `/`  |
| colon         | `:`  |
| semi-colon    | `;`  |
| equals        | `=`  |
| question mark | `?`  |
| 'At' symbol   | `@`  |
| pound         | `#`  |

**不安全字符**

| name                       | char |
| -------------------------- | ---- |
| space                      | ` `  |
| less than and greater than | `<>` |
| open and close brackets    | `[]` |
| open and close braces      | `{}` |
| pipe                       | `\|` |
| backslash                  | `\`  |
| caret                      | `^`  |
| percent                    | `%`  |

- 参考
  - [rfc3986#section-2](https://datatracker.ietf.org/doc/html/rfc3986#section-2)
  - [ada v1.0.0](https://github.com/ada-url/ada/releases/tag/v1.0.0) 首版发布 C++17 WHATWG URL 解析器，支持异常和无异常两种用法。
  - [balazsbotond/urlcat](https://github.com/balazsbotond/urlcat)
    - MIT, TypeScript, JavaScript
    - 构造 URL，支持路径参数和查询参数编码。
