---
title: Billing Glossary
tags:
  - Glossary
---

# Billing Glossary

- [Billing](./README.md)
- [FAQ](./billing-faq.md)

## 缩写

| abbr.  | stand for                   | means               | desc                                                                         |
| ------ | --------------------------- | ------------------- | ---------------------------------------------------------------------------- |
| M2C    | Meter-to-Cash               | 从计量到现金        | 指从收集资源使用量到最终生成账单并完成收款的完整闭环流程                     |
| O2C    | Order-to-Cash               | 从订单到现金        | 指从接收客户订单到最终完成收款和财务记账的端到端流程                         |
| RevOps | Revenue Operations          | 营收运营            | 打破销售、市场和客户成功等部门壁垒，通过流程和数据优化实现收入增长最大化     |
| MRR    | Monthly Recurring Revenue   | 月度经常性收入      | 在订阅制 SaaS 模式下，每个月稳定且可预期的持续性收入指标                     |
| NRR    | Net Retention Rate          | 净收入留存率        | 衡量现有客户群体在特定周期内产生的经常性收入留存情况，包括续约、增购和流失   |
| ARR    | Annual Recurring Revenue    | 年度经常性收入      | 在订阅制 SaaS 模式下，每个公司一年内稳定且可预期的持续性收入指标             |
| CAC    | Customer Acquisition Cost   | 客户获取成本        | 获取一个新客户所需的总成本（市场营销费用 + 销售费用）                        |
| LTV    | Lifetime Value              | 客户生命周期总价值  | 一个客户在整个生命周期内为企业带来的总收入或利润                             |
| DSO    | Days Sales Outstanding      | 应收账款天数        | 企业从确认销售收入到最终收到现金的平均时间                                   |
| CRO    | Chief Revenue Officer       | 首席营收官          | 负责公司整体营收增长的高管                                                   |
| ARPU   | Average Revenue Per User    | 平均每用户收入      | 在特定周期内，平均每个用户或客户为企业贡献的收入金额（通常用于衡量用户价值） |
| ARPA   | Average Revenue Per Account | 平均每客户收入      | 在特定周期内，平均每个客户为企业贡献的收入金额（通常用于衡量客户价值）       |
| CUR    | Cost and Usage Report       | 成本和用量报告      | 企业对成本和用量进行详细分析的报告，用于监控和优化资源使用效率               |
| SKU    | Stock Keeping Unit          | 库存单位 / 商品规格 | 用于唯一标识可售卖、可计费或可库存管理的产品规格、服务项或计费项             |

## 计费与价格

| en                     | cn                         | desc                                                                       |
| ---------------------- | -------------------------- | -------------------------------------------------------------------------- |
| Usage                  | 用量 / 使用量              | 客户实际使用服务或资源的数量指标记录                                       |
| Metering               | 计量                       | 收集、验证、聚合 Usage 数据的过程                                          |
| SKU                    | 库存单位/商品规格          | 可销售或可计费的最小规格单元，用于连接产品目录、价格、用量和账单           |
| Product                | 产品                       | 面向客户销售的产品或服务，通常可包含多个 SKU / Price                       |
| Product Code           | 产品编码                   | 产品或服务在产品目录、ERP、CRM 中的业务编码，不一定直接等同 SKU            |
| Part Number            | 料号 / 物料号              | 制造、采购、库存系统中的物料或零件编码，偏供应链和库存管理                 |
| Offer                  | 报价 / 售卖方案            | 面向客户可购买的一组产品、权益、价格、折扣或合同条件                       |
| Plan                   | 套餐 / 计划                | 订阅或服务的客户可选档位，例如 Free、Pro、Enterprise                       |
| Price                  | 价格 / 定价                | 为特定服务或产品设定的单价及计价规则                                       |
| Rate                   | 费率                       | 按单位资源、时间、请求、Token 等维度收取的价格                             |
| Rate Card              | 费率表 / 价目表            | 按版本与生效期维护 SKU、Meter、维度与对应 Rate、阶梯和乘数规则的集合，供 Rating 查价使用 |
| Rating Dimension       | 计价维度                   | 决定命中哪条 Rate、阶梯档位或倍率的属性（如区域、服务档位、上下文档位、峰谷时段） |
| Rate Multiplier        | 费率乘数 / 系数            | 在 Rating 中作用于指定 Meter 基础金额的倍率修饰器，按作用域而非整单盲乘    |
| Unit Price             | 单价                       | 某个计费单位对应的价格，例如每 GB、每分钟、每 1K Token                     |
| List Price             | 目录价 / 标价              | 公开价目表或产品目录中的标准价格，通常是折扣前的基准价格                   |
| Catalog Price          | 目录价                     | Catalog / Price Book 中维护的标准价格，可作为报价和折扣基准                |
| Standard Price         | 标准价                     | 默认定价策略下的标准价格，通常不含客户级折扣                               |
| Original Price         | 原价                       | 折扣、促销、优惠前展示或计算用的基准价格                                   |
| Base Price             | 基础价 / 基准价            | 复杂定价中作为起点的价格，可叠加阶梯、用量、区域、套餐等规则               |
| MSRP                   | 建议零售价                 | Manufacturer's Suggested Retail Price，厂商建议零售价格                    |
| Retail Price           | 零售价                     | 面向最终用户的销售价格，可能不同于目录价或合同价                           |
| Sale Price             | 促销价 / 售价              | 当前对客户展示或销售的价格，可能已经包含促销折扣                           |
| Discounted Price       | 折扣价                     | 按折扣规则从目录价、原价或合同价扣减后的价格                               |
| Contract Price         | 合同价 / 协议价            | 合同、框架协议或客户等级约定的价格，优先级通常高于目录价                   |
| Negotiated Price       | 议定价 / 谈判价            | 销售与客户谈判后确定的价格，常落入 quote / contract                        |
| Net Price              | 净价                       | 扣除折扣、优惠、返利、抵扣后的实际计费价格                                 |
| Gross Price            | 毛价 / 含税前总价          | 折扣或税费处理前的价格口径，需结合上下文确认是否含税                       |
| Effective Price        | 有效价 / 实际单价          | 把折扣、返利、赠送额度、阶梯价摊销后得到的真实单价                         |
| Billing Price          | 计费价                     | 计费引擎最终用于生成 charge / invoice line 的价格                          |
| Line Item              | 明细行 / 账单行            | 订单、报价、账单或发票中的一行明细，通常关联 Product / SKU / Price / Usage |
| Charge Amount          | 计费金额                   | 单条计费项按用量和价格计算出的金额                                         |
| Invoice Amount         | 发票金额                   | 进入账单或发票的金额，通常包含多个 charge 并可能含税费                     |
| Payable Amount         | 应付金额                   | 客户最终需要支付的金额，通常等于发票金额扣除抵扣和已付款                   |
| Cost                   | 成本 / 费用                | 基于 Usage 和 Price 计算得出的金额                                         |
| Billing                | 计费 / 出账                | 根据计算的费用周期性生成账单（Invoice）并向客户收取款项的过程              |
| Revenue Infrastructure | 营收基础设施               | 支撑 revenue lifecycle 的技术、数据、流程和团队等基础架构                  |
| Churn Rate             | 流失率                     | 在特定时期内，流失的客户占总客户数的比例                                   |
| Rating                 | 计价 / 资费计算 / 费率计算 | 执行定价规则，将 Usage 与 Pricing Policy 转换为 Charge                     |
| Replay                 | 重放                       | 使用历史发生当时的计量事实、规则版本与价格快照，复现并验证当时算出的金额   |
| Rerate                 | 重算                       | 保持历史计量事实不变，改用新规则、新价格或新折扣重新计算金额并产出调账差额 |

## 价格名词关系

- Product 是面向客户的产品或服务；Product Code 是业务编码；SKU 是可售卖/可计费规格；Part Number 更偏库存、采购、物料管理。
- Offer / Plan 是客户可购买的商业包装，可能组合多个 Product / SKU，并附带价格、权益、折扣和合同条件。
- Price 通常挂在 Product / SKU / Plan 上；Usage 需要能映射到对应 SKU / Price，才能生成 Charge / Line Item。
- 目录价 / 标价 / 标准价通常是 price book 或 catalog 里的公开基准价。
- 原价通常用于展示“优惠前价格”，不一定等于目录价；促销场景里可能只是对比口径。
- 合同价 / 协议价 / 议定价是客户级覆盖价，通常优先级高于目录价。
- 折扣价是应用折扣后的价格；净价是扣除折扣、优惠、返利、抵扣后的实际计费口径。
- 有效价适合分析真实成交单价，常用于把阶梯价、赠送额度、返利摊回每个单位。
- 计费价是 billing engine 最终落到 charge / invoice line 的价格，应明确是否含税、是否已折扣、币种和精度。

## 参考

- [What are AWS Cost and Usage Reports?](https://docs.aws.amazon.com/cur/latest/userguide/what-is-cur.html)
