---
title: CRM Schema
tags:
  - Design
---

# CRM Schema

- 销售漏斗与客户履约：`lead` → `account` / `contact` → `opportunity` → `order` / `service_order`
- 遵循 `table prefix over schema`：核心 CRM 对象统一加 `crm_` 前缀，通用协作（`activity` / `note`）与通信域（`phone_*`）保留原名

| subject           | for                                        |
| ----------------- | ------------------------------------------ |
| **客户与基础资料** |                                            |
| crm_account       | 企业 / 组织客户                            |
| crm_contact       | 个人联系人                                 |
| crm_address       | 地址薄                                     |
| crm_subject       | 业务科目 / 产品服务分类树                  |
| crm_price         | 价格表 / 报价条目                          |
| **销售漏斗与履约** |                                            |
| crm_lead          | 线索（待转化客资）                         |
| crm_opportunity   | 商机                                       |
| crm_order         | 订单（加前缀后回归单数）                   |
| crm_order_product | 订单明细行                                 |
| crm_service_order | 交付 / 服务工单                            |
| **通用协作**      |                                            |
| activity          | 关联业务实体的跟进活动                     |
| note              | 自由笔记 / 备注                            |
| **通信事实**      |                                            |
| phone_number_info | 号码归属地 / 画像                          |
| phone_call_record | 不可变通话记录（快照 + `raw`，可空外键关联） |

| field                            | for                                          |
| -------------------------------- | -------------------------------------------- |
| `customer_type` / `customer_id`  | 多态客户关联，展开 `account_id`/`contact_id` 生成列外键 |
| `owner_type` / `owner_id`        | 可转移归属，展开 `owner_user_id`/`owner_team_id` 生成列外键 |
| `eid` / `cid` + `rid`            | 旧系统迁移对账 ID 与外部多渠道唯一映射       |
| `state` / `status`               | 系统生命周期与销售/履约业务阶段              |
