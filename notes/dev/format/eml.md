---
title: EML
---

# EML

- `.eml` 通常保存一封 Internet 邮件，由 RFC 5322 首部和可选正文组成。有正文时，两者用一个空行分隔。
- 行尾为 `CRLF`（`\r\n`）。首部可在允许的空白处折行，续行以空格或 Tab 开头。展开首部时移除紧跟空白的 `CRLF`，保留后面的空白。
- SMTP envelope 记录传输使用的 `MAIL FROM` 和 `RCPT TO`，可与邮件首部的 `From`、`To` 不同。参见 [邮件协议](../../service/email/email-protocol.md)。
- `message/rfc822` 是 MIME 类型，可在外层邮件的一个 part 中嵌套另一封邮件。`.eml` 则是保存邮件时常用的文件扩展名。

## 常用首部

| field        | for                                                                                                                              |
| ------------ | -------------------------------------------------------------------------------------------------------------------------------- |
| `Date`       | 写信方声明的时间，不是服务器收到邮件的时间。这里的 `+0000` 是 RFC 5322 的写法，区别于 [RFC 3339 的 `+00:00`](./format-date.md)。 |
| `Message-ID` | 消息标识；`In-Reply-To` 和 `References` 引用其他消息的 ID，用于串联回复。                                                        |
| `Subject`    | 主题。非 ASCII 主题可能用 [RFC 2047 encoded-word](https://www.rfc-editor.org/rfc/rfc2047) 表示，不能套用正文的 `charset` 解码。  |

## MIME 速查

| field / type                | for                                                                                      |
| --------------------------- | ---------------------------------------------------------------------------------------- |
| `Content-Type`              | 声明媒体类型。`charset` 指定文本字符集，`boundary` 指定 multipart 分隔标记。             |
| `Content-Transfer-Encoding` | 声明传输编码，如 `quoted-printable`、`base64`。先解码传输编码，再按 `charset` 解码文本。 |
| `Content-Disposition`       | 用 `inline` 或 `attachment` 表示展示意图，可用 `filename` 建议保存名称。                 |
| `multipart/mixed`           | 按顺序放置独立内容，常见组合是正文和附件。                                               |
| `multipart/alternative`     | 同一内容的不同表示，按保真度递增排列。客户端通常选最后一个能处理的 part。                |
| `multipart/related`         | 将根内容和依赖资源组合为整体，如 HTML 和它引用的内嵌图片。                               |

参见 [MIME](./mime.md) 和 [iCalendar（`text/calendar`）](./icalendar.md)。

## 数据结构

下面是解析后的简化结构。整封邮件和各 MIME 部分都有自己的首部与正文。首部用数组保留顺序和重复字段，如多行 `Received`；SMTP envelope 不在其中。

```ts
interface MailHeader {
  name: string;
  value: string; // 已展开折行；不等于原始字节
}

interface MimePart {
  headers: MailHeader[];
  contentType: { mediaType: string; parameters: Record<string, string> };
  transferEncoding?: string;
  disposition?: { type: string; filename?: string };
  body?: MimeBody;
}

type MimeBody =
  | { kind: 'multipart'; parts: MimePart[] }
  | { kind: 'message'; message: EmlMessage } // 如 message/rfc822
  | { kind: 'leaf'; bytes: Uint8Array; text?: string }; // bytes 已解传输编码，text 再按 charset 解码

interface EmlMessage extends MimePart {
  raw?: Uint8Array; // 整封邮件的原始字节，用于归档或验签
}
```

下例的根正文是 `multipart`，文本正文与附件分别是其中的两个 `leaf` 部分。

## 示例

复制到 `.eml` 文件时使用 CRLF 行尾。正文用 quoted-printable 编码 UTF-8 字节，附件解码为四个字节 `demo`。

```text
From: Alice Example <alice@example.com>
To: Bob Example <bob@example.com>
Date: Mon, 07 Dec 2026 10:00:00 +0000
Message-ID: <eml-demo-20261207@example.com>
Subject: EML example
MIME-Version: 1.0
Content-Type: multipart/mixed; boundary="example-mixed"

--example-mixed
Content-Type: text/plain; charset=UTF-8
Content-Transfer-Encoding: quoted-printable

=E4=BD=A0=E5=A5=BD
--example-mixed
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: attachment; filename="demo.txt"

ZGVtbw==
--example-mixed--
```

## 保存与提取

- 归档或验签时保留收到的原始字节。解析后重新序列化可能改变行尾、首部折行或编码。
- 附件名来自邮件输入。去掉目录成分并校验文件名，或生成本地文件名，避免路径穿越和覆盖现有文件。

## 参考

- Internet Message Format [RFC 5322](https://www.rfc-editor.org/rfc/rfc5322)
- MIME 首部与媒体类型 [RFC 2045](https://www.rfc-editor.org/rfc/rfc2045)、[RFC 2046](https://www.rfc-editor.org/rfc/rfc2046)
- Content-Disposition 与 multipart/related [RFC 2183](https://www.rfc-editor.org/rfc/rfc2183)、[RFC 2387](https://www.rfc-editor.org/rfc/rfc2387)
- SMTP envelope [RFC 5321](https://www.rfc-editor.org/rfc/rfc5321)
