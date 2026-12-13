---
tags:
  - Design
  - Interface
---

# Design Service Interface

业务调用的是模型能力，例如生成、向量化或排序；供应商协议是接入方式。业务不应为切换接入方式重新构造请求，也不能因为接口统一就假定每个模型支持同样的约束。

:::tip

- 资源方法使用「动词 + 单数资源名」，例如 `listModel`、`getModel`。是列表还是单个结果由动词和返回类型表达，便于搜索和生成。
- 能力方法按语义命名，例如 `generateMessage`、`countTokens`，不受资源名规则约束。

:::

## 接口约定

- Model Service 表达调用意图；[Model Router](./model-router.md) 在约束内选 Provider、Account 和端点；Adapter 处理上游鉴权与编码。选择了协议也不代表所需能力可用；入口校验实际输入，不能保真映射的要求应明确拒绝，不静默丢掉约束。
- 请求内容和调用控制分开。同一种生成可以等待完整结果，也可以逐段消费；共用请求，用不同方法承诺不同的返回方式，不用布尔选项隐式改变返回类型。取消信号应传到上游请求和流读取，但停止等待不表示上游操作已经撤销。

## Model Service

- [`IModelService.d.ts`](./IModelService.d.ts) 定义模型调用、Provider Registry 和 `ModelFunctionConf`。调用的请求与结果复用 `@wener/common/ai/model` 的 DTO。
- 模型目录说明接入点提供的能力与限制，用来回答「这个操作能不能做」。同一模型名可能对应多个接入点，不能从供应商的目录字段就推断每个端点都支持相同协议、上下文和参数。
- OpenAI 的 [Model 对象](https://developers.openai.com/api/reference/python/resources/models/methods/list) 提供 `id`、`created`、`owned_by` 等基础字段；端点支持看模型文档，不在该对象里。
- OpenRouter 的[模型目录](https://openrouter.ai/docs/api/api-reference/models/list-all-models-and-their-properties) 用 `endpoints` 列出请求路径，另有 `architecture.input_modalities` / `output_modalities`、`context_length` 和 `supported_parameters`。[模型端点详情](https://openrouter.ai/docs/api/api-reference/endpoints/list-all-endpoints-for-a-model) 则按具体供应商端点展开。
- [New API](https://github.com/QuantumNous/new-api/blob/main/controller/model.go) 在 OpenAI 风格的模型目录里扩展了 `supported_endpoint_types`。接入时由 Adapter 将端点类型或请求路径映射成 `apis`。

## ModelProviderRegistry

- Registry 回答「配置了哪些 Provider 和模型，怎么定位它绑定的服务或模型句柄」。能查到一条模型记录，不等于调用方获得账号授权或此刻有可用额度；选路时仍要检查。
- 对外目录只提供描述和能力。包含凭据和接入配置的 `ModelProviderConf` 留在内部，不放进 `ModelProviderInfo`。

## ModelFunction

- ModelFunction 是业务中一个可配置的模型使用点，例如工单分类。业务定义输入、预期结果和语义；配置决定使用哪个模型、提示词和参数。换模型不需要改业务入口，但仍要满足这个使用点的能力约束。
- `systemPromptTemplate` 是模板正文，不是 [`ai_prompt_template`](../schema/ai/prompt/README.md) 的 ID。业务侧用当次输入和运行上下文渲染，把生成的指令传给 Model Service。

# FAQ

## message vs content

- Message 有角色和消息边界，是生成结果的语义单位；正文可以包含文本、音频等内容。
- Content 是负载，独立于会话角色。向量化输入不需要为了统一接口而包装成一条聊天消息。
