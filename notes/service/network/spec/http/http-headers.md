---
title: Headers
---

# HTTP Headers

```
If-Match: <etag_value>
If-Match: <etag_value>, <etag_value>, …

If-None-Match: "<etag_value>"
If-None-Match: "<etag_value>", "<etag_value>", …
If-None-Match: *

If-Modified-Since: <day-name>, <day> <month> <year> <hour>:<minute>:<second> GMT

If-Range: <day-name>, <day> <month> <year> <hour>:<minute>:<second> GMT
If-Range: <etag>

If-Unmodified-Since: <day-name>, <day> <month> <year> <hour>:<minute>:<second> GMT

Last-Modified: <day-name>, <day> <month> <year> <hour>:<minute>:<second> GMT

ETag: W/"<etag_value>"
ETag: "<etag_value>"
```

- Cache-Control, Content-Location, Date, ETag, Expires, Vary
- https://www.rfc-editor.org/rfc/rfc9110#field.etag
- https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers
- end-to-end header
  - 应该从客户端一路传到最终后端
  - User-Agent, Accept
- hop-by-hop header
  - 只对当前这一跳连接有效，代理不应该继续转发
  - Connection, Keep-Alive, Proxy-Authenticate, Proxy-Authorization, TE, Trailer, Transfer-Encoding, Upgrade
  - Connection 可以指定额外的 hop-by-hop header
    - `Connection: X-Foo`
    - 代理转发到后端前应该删除它

## Idempotency-Key

- [IETF HTTPAPI 草案](https://datatracker.ietf.org/doc/draft-ietf-httpapi-idempotency-key-header/)（[`-09`](https://www.ietf.org/archive/id/draft-ietf-httpapi-idempotency-key-header-09.html)，尚未发布为 RFC）。草案使用 Structured Field String，如 `Idempotency-Key: "8e03978e-40d5-43e8-bc93-6894a57f9324"`；现网 API 的值格式按各自文档。
  - 端点要求但缺少 Key：`400 Bad Request`
  - 相同 Key 的原请求仍在执行：`409 Conflict`
  - 相同 Key 但请求内容不同：`422 Unprocessable Content`
- 已有用法
  - [Stripe](https://docs.stripe.com/api/idempotent_requests)、[Adyen](https://docs.adyen.com/development-resources/api-idempotency/)、[Worldpay](https://docs.worldpay.com/apis/wpg/idempotency) - `Idempotency-Key`。Worldpay WPG 还有响应头 `Idempotency-Status`。
  - [OpenAI Agents API](https://developers.openai.com/api/docs/guides/agents-api/sessions) - `Idempotency-Key` 用于向既有会话提交消息，重放窗口 24 小时；创建会话不保证去重。
  - [Coinbase CDP](https://docs.cdp.coinbase.com/api-reference/v2/idempotency)、[Integrated Finance](https://developer.integrated.finance/docs/idempotency-support) - `X-Idempotency-Key`，与 `Idempotency-Key` 是不同字段。Integrated Finance 用 `X-Idempotency-Status` 返回 `processed` 或 `replayed`。
  - [PayPal](https://developer.paypal.com/api/rest/reference/idempotency/) - `PayPal-Request-Id`。AWS 部分 API 使用 `ClientToken`、`ClientRequestToken` 参数。
- Cache TTL（经验值；以端点公布的重试窗口为准）
  - 普通内部 API、短暂网络重试 1-6h
  - 常规公共 API 24h
  - 支付、下单、不可逆操作 24-72h
  - Idempotency-Key → resource_id / operation_id
- 落库与重放设计见 [Schema Pattern / Idempotency Key](../../../../dev/design/schema/pattern/idempotency.md)。
