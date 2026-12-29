---
title: CloudEvents
---

# CloudEvents

- [cloudevents/spec](https://github.com/cloudevents/spec)
  - Apache-2.0
  - 跨系统交换事件的信封规范。路由和订阅可以先按信封筛选，无需理解每种业务负载。
- 参考：[核心规范 v1.0.2](https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/spec.md) · [JSON 格式](https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/formats/json-format.md) · [HTTP 绑定](https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/bindings/http-protocol-binding.md)

## 信封

| attribute       | required | for |
| --------------- | -------- | --- |
| specversion     | 是 | 信封规范版本。v1.0.2 规范中的值仍是 `1.0`。 |
| source          | 是 | 事件发生的上下文，用稳定的 URI 引用标识。无需是可访问的 URL。 |
| id              | 是 | 事件标识，与 source 一起区分不同事件。 |
| type            | 是 | 事件类型，消费者据此选择处理逻辑。 |
| subject         | 否 | source 范围内受影响的对象，如某张工单。不是消息系统的 topic。 |
| time            | 否 | 事件发生时间，格式为 RFC 3339。 |
| datacontenttype | 否 | 业务负载的媒体类型。 |
| dataschema      | 否 | 描述业务负载结构的 URI。 |

业务负载放在 `data`，JSON 对象直接嵌入，不用再转成字符串。用 JSON 信封承载原始二进制字节时改用 `data_base64`，两者不同时出现。

## 同一个事件的两种 HTTP 表示

**Structured**：整个事件放进 HTTP body，`Content-Type: application/cloudevents+json`。

```json
{
  "specversion": "1.0",
  "source": "urn:service:tickets",
  "id": "evt_demo_002",
  "type": "entity.status.changed.v1",
  "subject": "tickets/tkt_demo",
  "time": "2026-01-01T12:00:00Z",
  "datacontenttype": "application/json",
  "data": {
    "entityType": "Ticket",
    "entityId": "tkt_demo",
    "revision": 2,
    "before": { "status": "Open" },
    "after": { "status": "Blocked" }
  }
}
```

**Binary**：HTTP body 只有业务负载，信封属性放进 `ce-*` 请求头。`datacontenttype` 对应 HTTP `Content-Type`，不再另写 `ce-datacontenttype`。Binary 模式的负载仍然可以是 JSON。

```http
POST /events HTTP/1.1
Host: receiver.example.org
Content-Type: application/json
Content-Length: 114
ce-specversion: 1.0
ce-source: urn:service:tickets
ce-id: evt_demo_002
ce-type: entity.status.changed.v1
ce-subject: tickets/tkt_demo
ce-time: 2026-01-01T12:00:00Z

{"entityType":"Ticket","entityId":"tkt_demo","revision":2,"before":{"status":"Open"},"after":{"status":"Blocked"}}
```

Structured 更方便原样保存、排队和重放；Binary 适合保留已有业务请求的 body 形状。换表示不改变事件身份。

## 事件身份、投递与演进

- **身份** - 重发同一个事件时沿用 `source` + `id`；同一对象再次变化则产生新事件。多个生产者共用同一个 source 时需要协同分配 ID。`subject` 可用于筛选某个对象，不能用来去重它的所有变化。
- **投递** - 一个事件可以匹配多条订阅。投递记录、重试次数和接收回执归订阅系统，不放进事件本身。[Subscription Schema](../schema/subscription/README.md#投递-payload) 选用 Structured JSON，按订阅和事件身份去重；信封本身不保证送达、顺序或只执行一次。接收端也不能凭信封里的 source 决定授权。
- **演进** - `specversion` 不随业务负载变化。同一 type 尽量保留向后兼容；破坏性变更可以用新的 type（如从 `.v1` 到 `.v2`），若提供 dataschema，也为不兼容的结构使用新的 URI。[CloudEvents Primer](https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/primer.md#versioning-of-cloudevents)

## 采用情况 {#adoption}

CloudEvents 于 2024-01-25 [从 CNCF 毕业](https://www.cncf.io/projects/cloudevents/)，已用于云事件路由、函数触发和 Kubernetes Eventing。

- [Google Eventarc Standard](https://docs.cloud.google.com/eventarc/standard/docs/overview#event_format_and_libraries)
  - 向 HTTP 目标投递时统一使用 Binary 模式：事件属性在 `ce-*` 请求头，业务数据在 body。
- [Azure Event Grid](https://learn.microsoft.com/en-us/azure/event-grid/namespaces-cloud-events#cloudevents-support)
  - Standard 的 namespace topic 原生支持 CloudEvents，Structured JSON 可用于发布和消费。[Basic](https://learn.microsoft.com/en-us/azure/event-grid/cloud-event-schema) 也可配置 CloudEvents 作为输入或输出 schema。
- [阿里云 EventBridge](https://www.alibabacloud.com/help/en/eventbridge/user-guide/event-overview)
  - 把 CloudEvents 1.0 作为统一事件结构，并加上自己的扩展属性。
- [Knative Eventing](https://knative.dev/docs/eventing/)
  - 生产者和消费者之间用 CloudEvents 作为交换契约。
- [Dapr Pub/Sub](https://docs.dapr.io/developing-applications/building-blocks/pubsub/pubsub-cloudevents/)
  - 默认把应用消息包装成 CloudEvents，也可以显式走 raw payload。
- [AWS EventBridge](https://docs.aws.amazon.com/eventbridge/latest/ref/overiew-event-structure.html)
  - 常规事件总线用自己的 `detail-type` / `detail` 格式；投递给 HTTP 目标前可用 [Input Transformer](https://docs.aws.amazon.com/eventbridge/latest/userguide/eb-api-destinations-cloudevents.html) 转成 Structured CloudEvents。
- https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/bindings/nats-protocol-binding.md

上游提供 Go、JavaScript、Java、.NET、Python 等 [SDK](https://github.com/cloudevents/spec#sdks)，以及 HTTP、Kafka、NATS、AMQP、MQTT 等[协议绑定](https://github.com/cloudevents/spec#cloudevents-documents)。有绑定不代表 Broker 默认使用这一格式；即使两边都用 CloudEvents，业务 `type` 和 `data` 仍由各自的契约定义。
