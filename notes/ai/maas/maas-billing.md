---
title: MaaS Usage & Billing
tags:
  - Billing
  - MaaS
---

# MaaS Usage & Billing

## 为什么 MaaS 计费不同于通用 SaaS

通用按量计费通常是「单边事件 → 单一计量项 → 乘以单价」。MaaS 在此基础上增加了五类复杂度：

1. **双边主体并存**：同一笔请求同时对应客户侧收入（Customer Rating）与上游供应侧成本（Provider Rating），两者共享原始用量事实，但协议、价格表、折扣、抵扣与异常规则可以不同。
2. **多桶与多模态**：一次推理不是单一 `total_tokens`，而是由普通输入、输出、推理（reasoning）、缓存读写（含不同 TTL）、多模态（图/音/视）以及非 token 因子（张数、秒数、字符、分辨率）共同组成。
3. **费率由请求与响应共同决定**：请求中的服务档位、区域、上下文长度、批处理等参数影响单价，但最终按哪档生效必须以响应字段为准。
4. **单次逻辑请求可能包含多步与非标准用量**：服务端工具（web search、web fetch、code execution）、托管容器运行时、多轮工具循环和失败重试都会产生额外成本，且往往不在传统 token `usage` 字段内。
5. **流式断连与不完整观测**：客户端提前取消（499）、中途超时或断流时，可能拿不到上游最终 usage，需要明确区分「精确观测」「部分观测」与「估算兜底」。

## 核心术语与端到端链路

| 术语                        | 中文               | 回答的问题                                                                        |
| --------------------------- | ------------------ | --------------------------------------------------------------------------------- |
| **Upstream Usage**          | 上游原始用量       | 上游 Provider 实际返回了什么用量与费率相关字段                                    |
| **Client Usage**            | 客户端收到用量     | 平台最终返回给调用方的用量（跨协议转换或截断后可能不同）                          |
| **Unified Usage**           | 统一用量           | 按协议 profile 归一化后的标准用量视图，用于跨模型统计与核对                       |
| **Meter / Bucket**          | 原子计量项         | 计价引擎消费的最小可计量单元（如 `cache_write_5m_tokens`、`web_search_requests`） |
| **Product / SKU / Price**   | 产品规格与定价规则 | 商业规则定义：什么规格、在什么维度/时间段下按什么单价计费                         |
| **Rating**                  | 计价 / 费率计算    | 规则执行：`Metered Quantity + Pricing Policy → Charge`                            |
| **Billing / Ledger**        | 出账与账务流水     | 抵扣（资源包/券/额度/余额）、聚合出账、开票（Invoice）与收款（Payment）           |
| **Replay / Rerate / Recon** | 重放 / 重算 / 对账 | 用历史事实复现计费、按新规则重算差额、与上游账单交叉核验                          |

```text
Model Request (Client <-> Gateway <-> Upstream Provider)
      │
      ▼
[1. Raw Usage]        留存 Client & Upstream 两侧原始 usage、请求/响应费率维度、工具与生命周期
      │
      ▼
[2. Normalization]    按 Provider + API + Model profile 解析字段包含关系，输出 Unified Usage
      │
      ▼
[3. Metering]         拆分原子 Meter / Bucket 与生成因子，绑定 SKU 与 Rollup 维度 → UsageEvent
      │
      ├─────────────────────────────────────────┐
      ▼                                         ▼
[4a. Customer Rating]                    [4b. Provider Rating]
  Sell Price / 客户折扣 / 阶梯             Buy Price / 供应商目录价 / 采购折扣
      │                                         │
      ▼                                         ▼
  Revenue Charge                           Cost Fact
      │                                         │
      ▼                                         ▼
[5a. Billing / Ledger]                   [5b. Recon / Assurance]
  抵扣 → Bill → Invoice → Payment          与供应商账单交叉核验、归因、调账
```

## 原始用量采集

Raw Usage 是整个计费和对账链路的权威起点，设计上需守住六条原则：

1. 原始信息优先, 后续任何归并、重算和对账都以这个作为依据
2. 协议可枚举
3. 双侧同时留存, 后续能极大的简化内部利润信息的追逐分析
4. 采集费率相关元数据
5. 部分费率影响需要判断响应
6. 包含服务用量

```ts
type ApiType =
  | 'openai-chat-completions'
  | 'openai-responses'
  | 'openai-completions'
  | 'openai-embeddings'
  | 'openai-image-generations'
  | 'openai-image-edits'
  | 'openai-audio-speech'
  | 'openai-audio-transcriptions'
  | 'openai-responses-input-tokens'
  | 'anthropic-messages'
  | 'anthropic-messages-count-tokens'
  | 'google-generative-ai'
  | 'google-vertex'
  | 'google-vertex-anthropic-messages'
  | 'bedrock-converse'
  | 'bedrock-invoke'
  | 'rerank'
  | 'general'; // 兜底透传路径

interface PricingRelevantDetails {
  service_tier?: 'flex' | 'standard' | 'priority' | 'batch' | string;
  inference_geo?: 'global' | 'us' | 'eu' | string;
  speed?: 'standard' | 'fast' | string;
}

interface ModelRequestUsage {
  // 标识与上下文
  request_id: string; // 逻辑请求 ID
  origin_request_id?: string; // 原始请求 ID, 例如一个请求出发了多次内部调用

  // Client 侧（对外口径）
  api: ApiType;
  model: string;
  usage?: Record<string, unknown>;
  usage_details?: Record<string, unknown>;
  request_details?: PricingRelevantDetails;
  response_details?: PricingRelevantDetails;

  // Upstream 侧（对供应口径）
  upstream_request_id?: string; // 上游返回的请求 ID，用于供应商对账
  upstream_provider?: string;
  upstream_account?: string;
  upstream_model?: string;
  upstream_api: ApiType;
  upstream_usage?: Record<string, unknown>;
  upstream_usage_details?: Record<string, unknown>;
  upstream_request_details?: PricingRelevantDetails;
  upstream_response_details?: PricingRelevantDetails;

  // 如 web_search、code_execution、container
  service_usage?: Array<{
    type: string;
    executed_by: 'provider' | 'gateway' | 'client';
    observed_calls?: number;
    billed_units?: number; // 仅在有明确协议依据时填，不从展示条数推算
    unit?: string; // requests | queries | seconds
  }>;

  // 生命周期与质量标记
  status_code?: number;
  finish_reason?: string;
  stream?: boolean;
  completion_status?: string; // 成功、客户端中断、错误请求、部分返回、上游中断
  completion_details?: Record<string, any>; // 可能包含具体的拒绝原因, 可能因为具体的拒绝原因不同而影响是否计费
  chunk_count?: number;
  duration_ms?: number;
  attempts?: number; //  track 第几次尝试
}
```

### 同响应与多请求归并边界

- **单次 HTTP 流式响应内**：先区分增量（delta）与累计快照（cumulative snapshot）。累计快照覆盖同范围旧值，**不能逐帧相加**；同时不要用最后一帧整体覆盖导致仅在首帧（如 `message_start`）出现的输入字段丢失。
- **一次逻辑请求内的多次 HTTP 调用**：如果网关或编排层驱动了多轮工具循环或失败重试，每个上游 HTTP attempt 必须独立落盘 Raw Usage，再按字段语义汇总到逻辑请求，不能只保留最后一轮；若上游在单次响应内已将内部迭代汇总进最终 `usage`，则只入账一次，不再叠加明细迭代。
- **区分 `0` 与缺失**：明确返回 `0` 与字段缺失/未观测是不同语义，结构上应使用可空字段与 `completeness` 标记，避免把未知量静默填成 `0`。

## 2. Normalization（统一用量与包含关系）

跨协议聚合最常见的账务错误，来自把不同 Provider 同名的 `input_tokens` / `output_tokens` 当成同一口径。Token 的包含关系必须绑定 **Provider + API 协议族 + 模型版本 Profile**，不能仅看字段名。

### 两类输入包含口径

| 口径类型                | 典型代表                                              | 原始字段含义                                                                 | 归一化公式                                                 |
| ----------------------- | ----------------------------------------------------- | ---------------------------------------------------------------------------- | ---------------------------------------------------------- |
| **Inclusive（包含式）** | OpenAI Chat / Responses、Gemini、多数 OpenAI 兼容端点 | `input_tokens` / `prompt_tokens` 已包含缓存命中（及部分协议中的缓存写入）    | `uncached_input = input_total - cache_read - cache_write`  |
| **Exclusive（分列式）** | Anthropic Messages、部分兼容 Messages 端点            | `input_tokens` 仅表示未走缓存的新输入，不含 `cache_read` 与 `cache_creation` | `input_total = input_tokens + cache_read + cache_creation` |

### 常见防重加不变量

- **Cache 父子项不重加**：例如 `cache_creation_input_tokens` 与其 TTL 明细（`5m` / `1h`）是总分关系，不能把父项与子项同时计费。
- **Reasoning 不重加**：在 OpenAI Chat/Responses、Anthropic 及多数兼容实现中，`reasoning_tokens` / `thinking_tokens` 通常是输出子量或单独标价桶，需按具体 Profile 确认 `output_tokens` 是否已包含它，避免对 `output` 与 `reasoning` 双重收费。
- **异常值处理分口径**：在 Inclusive 口径下 `cache_read > input_tokens` 属于异常，应保留原值并标记告警；在 Exclusive 口径下 `cache_read > input_tokens` 本身完全合法（缓存命中远大于新增输入），**不能统一做「超过就清零或截断」**。

各家协议字段映射细节见 [MaaS Usage Spec](./spec/usage.md) 与 [Prompt Cache Spec](./spec/cache.md)。

## 3. Metering（原子计量）

Metering 负责把归一化后的用量，按计价需要**拆分并标准化为原子计量项（Meter / Bucket / Factor）**。计价引擎只消费标准化的 Metering 结果，不直接解析各家协议原文。

### 原子 Meter 分类（参考云厂商 SKU 拆桶方式）

| 类别                         | 常见 Meter / Bucket                                                                                                          | 单位                              | 说明                                                                                           |
| ---------------------------- | ---------------------------------------------------------------------------------------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------- |
| **LLM 文本 Token**           | `uncached_input_tokens`、`output_tokens`、`reasoning_tokens`                                                                 | token（常以 1M 报价）             | 若模型对 reasoning 单独定费率，输出拆为 `visible_output` 与 `reasoning`                        |
| **Prompt Cache**             | `cache_read_tokens`、`cache_write_5m_tokens`、`cache_write_30m_tokens`、`cache_write_1h_tokens`、`cache_storage_token_hours` | token / token·hour                | 写入常按 TTL 分桶；显式缓存可能另计存储时长                                                    |
| **LLM 多模态 Token**         | `input_image_tokens`、`input_audio_tokens`、`input_video_tokens`、`output_image_tokens`、`output_audio_tokens`               | token                             | 部分模型对音频/图片/视频 token 单独定价                                                        |
| **Server Tools 与运行时**    | `web_search_requests`、`web_fetch_requests`、`code_execution_seconds`、`sandbox_session_hours`                               | request / query / second / hour   | 按工具实际计费单位计量，区分「工具调用费」与「结果回填产生的输入 token」                       |
| **非 Token 生成因子（Gen）** | `image_count`、`megapixels`、`video_seconds`、`audio_seconds`、`char_count`、`pages`                                         | image / MP / second / char / page | 图像、视频、语音、OCR 等模型按业务因子计量，并需携带明确 `unit` 与维度（分辨率、质量、fps 等） |
| **预留与算力资源**           | `ptu_hours`、`ktpm_months`、`concurrency_slots`、`gpu_hours`                                                                 | unit·hour / slot·month            | 独占实例、吞吐预留、并发槽位等容量型商品                                                       |

### 标准化 `UsageEvent` 契约

参考通用计费体系，一条进入 Rating 之前的标准计量事件应具备清晰的身份、商品绑定、计量数值、维度、质量标记与幂等键：

```ts
interface UsageEvent {
  id: string;
  source: string;
  source_event_id: string; // 幂等键（同一请求/attempt 不重复消费）

  // 归属与时间
  account_id: string; // 客户账号或供应侧账号
  request_id: string;
  event_time: string; // 请求发生时间（决定命中的价格版本与账期）
  received_at: string; // 计量入账时间

  // 商品与规格
  product_id: string;
  sku_id: string;

  // 原子计量值（Billable Quantity 候选）
  quantities: Record<string, number>;
  // 例：{ requests: 1, uncached_input_tokens: 2000, cache_read_tokens: 8000, output_tokens: 1500 }

  // 决定阶梯、费率与 Rollup 的维度
  dimensions: {
    model: string;
    api_type: string;
    service_tier?: string;
    region?: string;
    context_tier?: string;
    peak_window?: string;
    [key: string]: string | undefined;
  };

  // 可审计元数据
  parser_version: string;
  completeness: UsageCompleteness;
  estimated?: boolean;
}
```

> **Meter 决定 Rollup 维度**：在线扣费或出账通常不需要逐条请求写总账，可按 `account_id + sku_id + meter + dimensions + time_window` 聚合；但用于阶梯判档的维度（如单次请求的 `context_tier`、是否 `batch`、是否高峰时段）必须在聚合前完成归档，否则聚合后无法还原单次请求落入哪一档。

## 4. Pricing & Rating（定价规则与双边计价）

Price 是静态规则定义，Rating 是规则执行：

```text
Metered Quantity + Dimensions + Effective Price Version (Contract / Catalog / Discount) → Charge
```

### 先分桶归档，再乘价

把计价拆成两步可以显著降低规则复杂度，并让实时计算与批量回溯共用同一套逻辑：

1. **归档（Classify / Bucketize）**：根据请求/响应维度（如输入长度是否超过 200K、是否命中 Batch、是否高峰时段、服务档位、区域）确定每条记录对应的 SKU、Meter 与价格档位。
2. **乘价（Rate）**：按 `event_time` 定位生效的价格快照（含币种、计价单位、阶梯规则与折扣），计算金额与舍入精度，输出带 `price_version` / `rule_version` 的 Charge。

### Customer Rating 与 Provider Rating 分离

在 MaaS 聚合或转售平台上，同一次请求必须并行产出两套独立视图，**不要把客户实付金额当成供应成本，也不要直接拿供应成本公式套客户定价**：

```text
                       Raw Usage
                           │
             ┌─────────────┴─────────────┐
             ▼                           ▼
      Customer Rating             Provider Rating
   Sell Price / 客户合同价      Buy Price / 供应商目录价
   客户折扣 / 套餐 / 资源包      采购返点 / 账号级折扣
             │                           │
             ▼                           ▼
      Revenue (User Charge)       Cost (Supplier Cost)
             │                           │
             └─────────────┬─────────────┘
                           ▼
                    Gross Margin & Recon
```

| 维度     | Customer Rating（客户收费侧）                       | Provider Rating（供应成本侧）                |
| -------- | --------------------------------------------------- | -------------------------------------------- |
| 计费主体 | 平台客户 / 租户 / 项目                              | 上游供应商 / 渠道账号                        |
| 用量基准 | Client Usage（按平台对外承诺与断连策略）            | Upstream Usage（按供应商实际计费口径）       |
| 价格来源 | 平台目录价、客户合同价、Coding/Token Plan、阶梯折扣 | 供应商目录价、采购协议价、阶梯返点、预留摊销 |
| 典型抵扣 | 免费体验包、代金券、Token 资源包、Credits 订阅      | 供应商赠送额度、承诺消费（Commitment）       |
| 产出物   | Charge → Bill → Invoice → Revenue                   | Cost Fact → 供应商对账 → Payable             |

### 常见 MaaS 定价形态

| 形态                                      | 典型规则                                                               | Rating 注意点                                                               |
| ----------------------------------------- | ---------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| **按量付费（PAYG）**                      | 每百万 token 或每次调用固定单价                                        | 区分各 bucket 独立单价、最小计费精度与币种汇率                              |
| **单请求维度阶梯**                        | 如输入超过 128K / 200K 后，该请求的输入与输出整笔升档                  | 判档基准（是否包含缓存/思维链）必须以对应模型规则为准，且须在请求级完成判档 |
| **周期累计阶梯**                          | 月度用量达标后触发梯度单价（Graduated / Volume）                       | 需要周期级累计状态，常在账期末重算或以返利形式结算                          |
| **时段 / 服务档位**                       | 峰谷价（如闲时半价）、`flex` / `standard` / `priority` / `fast`        | 以响应实际生效档位为准；跨时区必须固定时区基准（如 UTC+8 或 UTC）           |
| **批处理（Batch）**                       | 异步任务，通常按标准按量价打折（如 5 折）                              | 通过 `service_tier=batch` 或独立 SKU 区分，不与在线流量混桶                 |
| **订阅与 Credits（Token / Coding Plan）** | 月费含固定积分池或滚动窗口额度（5 小时 / 周 / 月），按模型权重折算扣减 | 订阅额度消耗与按量费用分开记账，避免把套餐内 0 元实付误判为漏计费           |
| **预留容量（PTU / TPM / 并发槽位）**      | 按时长/槽位收固定费，超额可拒绝或回退按量                              | 固定费用按周期出账，溢出流量切回按量 SKU 单独计价                           |

## 5. Billing、Ledger 与可审计闭环

### 从 Charge 到收款

沿用通用 [Billing FAQ](../../dev/billing/billing-faq.md) 的结算顺序：

```text
Charge
  → 抵扣（免费额度 / 资源包 / Credits / Commitment / 优惠券 / 预付余额）
  → 折扣与调账（Discount / Adjustment / Minimum Spend）
  → Bill（账期汇总明细行 Line Item）
  → Invoice（正式账单 / 含税与应付金额）
  → Payment（收款与核销）
```

> 抵扣后若产生 0 元实付账单，必须保留原价金额（`origin_amount`）与抵扣明细（如资源包扣减量），区分「已抵扣为 0」与「免费/漏计费」。

### Replay、Rerate 与 Adjustment

计费系统不能只保存最终扣款数字，必须支持事后解释和修正：

| 能力                   | 定义                                                   | 依赖的前置留存                                                                  |
| ---------------------- | ------------------------------------------------------ | ------------------------------------------------------------------------------- |
| **Replay（重放）**     | 用历史发生时的规则和价格，完整复现当时算出的金额       | 原始 UsageEvent + 当时的 `price_version` / `discount_snapshot` / `rule_version` |
| **Rerate（重算）**     | 保持同一批计量事实不变，套用修正后的价格或规则重新计算 | 不可变的 Raw Usage / Metering Facts + 目标版本规则                              |
| **Adjustment（调账）** | 针对 Rerate 差额或对账差异生成可审计的补扣/退款记录    | 差额、原因分类、来源单据与审批链路（不直接覆盖历史总账）                        |

### Recon（供应商对账）

Recon 消费 Raw Usage 与 Provider Rating 产出的 Cost Fact，与供应商月账单做交叉核验，将差异拆解为六类可定位原因：

1. **用量差异**：断连 499、超时、重试、流式漏 usage、工具多步归并口径不同。
2. **映射差异**：模型版本别名、SKU、账号归属或环境混用导致串账。
3. **价格与折扣差异**：目录价更新滞后、阶梯判档不一致、折扣生效时间差。
4. **计量分桶差异**：cache TTL、reasoning、长上下文阶梯或工具计次规则未对齐。
5. **账期边界差异**：按请求发起时间 vs 完成时间、UTC vs 本地时区切日。
6. **数据质量差异**：日志丢失、重复消费或降级估算占比过高。

## 6. MaaS 计费高频工程陷阱

| 场景                                | 典型问题                                                                                                                                                                             | 建议处理方式                                                                                                                                          |
| ----------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| **客户端断连 / 取消（499）**        | 网关立即中断上游（`abort`）时拿不到上游最终 usage，但上游可能已按处理进度计费；持续读取（`continue`）或首包后持续读取（`continue_after_first_chunk`）则能拿全 usage 但增加上游消耗。 | 显式定义并记录生效的断连策略；未拿到精确 usage 时才走估算并打 `estimated=true` 标记，同时将客户侧与供应侧的断连口径差异单列，供毛利与对账分析。       |
| **HTTP 200 下的工具失败与部分错误** | 服务端工具失败常在 HTTP 200 的结果块里返回 `error_code`，或流式中途报错但已产生输入/输出 token。                                                                                     | 不以 HTTP 200/非 200 一刀切决定是否计费；保留错误响应中携带的 `usage` 与工具错误码，按具体 Provider 规则判定是否计费。                                |
| **Server Tool 计次失真**            | 把搜索返回结果条数、SSE 状态事件数、或单次 `tool_use` 块数直接当成计费次数；或把工具结果回填产生的输入 token 重复另算。                                                              | 工具调用费只认协议明确定义的计费单位（缺失时标 `unknown` 而非编造）；工具结果进入下一轮 prompt 的 token 已经包含在下一轮模型 input 中，不再重复计价。 |
| **价格与规则未版本化**              | 仅关联当前最新的价格表，改价后历史账单无法 Replay，对账差额无法解释。                                                                                                                | 每次 Rating 必须固化价格快照 ID、折扣快照 ID 与规则版本号，按 `event_time` 绑定生效区间。                                                             |
| **重放与重试重复记账**              | 网关重试或消息队列重复投递导致同一笔调用被扣两次；或按数值去重误删了两次恰好用量相同的正常调用。                                                                                     | 以 `request_id + attempt_id`（或 `source_event_id`）做幂等去重；不同 attempt 独立留存，先判断计费有效性再决定是否对客收费。                           |

## 参考

- 通用计费体系：[Billing](../../dev/billing/README.md)、[Billing Glossary](../../dev/billing/billing-glossary.md)、[Billing FAQ](../../dev/billing/billing-faq.md)
- MaaS 协议计量规范：[MaaS Usage Spec](./spec/usage.md)、[Prompt Cache](./spec/cache.md)、[SSE](./spec/sse.md)、[Tool Call](./spec/tool-call.md)
- 行业参考：[Stripe Meter-to-Cash](https://stripe.com/en-hk/resources/more/meter-to-cash-germany)、[AWS Cost and Usage Reports](https://docs.aws.amazon.com/cur/latest/userguide/what-is-cur.html)、[Google Cloud Vertex AI Pricing / SKU](https://cloud.google.com/vertex-ai/generative-ai/pricing)
