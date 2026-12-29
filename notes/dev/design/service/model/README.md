---
tags:
  - Design
  - Interface
---

# Design Service Interface

业务调用的是模型能力，例如生成、向量化或排序；供应商协议是接入方式。业务不应为切换接入方式重新构造请求，也不能因为接口统一就假定每个模型支持同样的约束。

## 调用边界 {#接口约定}

- Model Service 表达调用意图；[Model Router](./model-router.md) 在约束内选 Provider、Account 和端点；Adapter 处理上游鉴权与编码。选择了协议也不代表所需能力可用；入口校验实际输入，不能保真映射的要求应明确拒绝，不静默丢掉约束。
- 请求内容和交付方式分开。同一种生成可以等待完整结果，也可以逐段消费；两者的完成时点和失败边界不同。停止等待不表示上游已撤销工作，不能据此认定没有副作用或用量。

## Model Service

- 模型目录说明接入点提供的能力与限制，用来回答「这个操作能不能做」。同一模型名可能对应多个接入点，不能从供应商的目录字段就推断每个端点都支持相同协议、上下文和参数。
- OpenAI 的[模型列表](https://developers.openai.com/api/reference/python/resources/models/methods/list) 偏向身份元数据；OpenRouter 则分别维护[模型目录](https://openrouter.ai/docs/api/api-reference/models/list-all-models-and-their-properties)和[供应商端点详情](https://openrouter.ai/docs/api/api-reference/endpoints/list-all-endpoints-for-a-model)。[New API](https://github.com/QuantumNous/new-api/blob/main/controller/model.go) 在 OpenAI 风格目录上扩展了端点类型。Adapter 负责归一这些形态，不能用某一家目录字段当成所有供应商的能力模型。

## ModelProviderRegistry

- Registry 回答「配置了哪些 Provider 和模型，怎么定位它绑定的服务或模型句柄」。能查到一条模型记录，不等于调用方获得账号授权或此刻有可用额度；选路时仍要检查。
- 对外目录提供描述和能力，凭据与接入配置留在内部。调用方需要知道能做什么，不需要知道使用哪个账号或怎么注入凭据。

## ModelFunction

- ModelFunction 是业务中一个可配置的模型使用点，例如工单分类。业务定义输入、预期结果和语义；配置决定使用哪个模型、提示词和参数。换模型不需要改业务入口，但仍要满足这个使用点的能力约束。
- 提示词是业务行为的一部分，由拥有当次输入和上下文的业务侧渲染；Model Service 不必知道提示词来自本地配置还是[模板库](../../schema/ai/prompt/README.md)。

# FAQ

## message vs content

- Message 有角色和消息边界，是生成结果的语义单位；正文可以包含文本、音频等内容。
- Content 是负载，独立于会话角色。向量化输入不需要为了统一接口而包装成一条聊天消息。
