---
title: CRM Schema
tags:
  - Design
---

# CRM Schema

- 销售漏斗与客户履约：`lead` → `account` / `contact` → `opportunity` → `order` / `service_order`

| subject            | for                                          |
| ------------------ | -------------------------------------------- |
| **客户与基础资料** |                                              |
| crm_account        | 企业 / 组织客户                              |
| crm_contact        | 个人联系人                                   |
| crm_address        | 地址薄                                       |
| crm_subject        | 业务科目 / 产品服务分类树                    |
| crm_price          | 价格表 / 报价条目                            |
| **销售漏斗与履约** |                                              |
| crm_lead           | 线索（待转化客资）                           |
| crm_opportunity    | 商机                                         |
| crm_order          | 订单（加前缀后回归单数）                     |
| crm_order_product  | 订单明细行                                   |
| crm_service_order  | 交付 / 服务工单                              |
| **通用协作**       |                                              |
| activity           | 关联业务实体的跟进活动                       |
| note               | 自由笔记 / 备注（定义在 [`entity/note.pg.sql`](../entity/note.pg.sql)） |
| **电话与通讯录**   |                                              |
| phone_number_info  | 共享号码显示名、运营商、归属地和查验时间 |
| user_phone_number  | 个人通讯录的号码条目：用户手写的名称、标签与备注 |
| phone_call_record  | 不可变通话记录（快照 + `raw`，可空外键关联） |

- 用标准化的 E.164 号码做匹配，无法可靠归一的号码留在原始渠道记录。个人条目不要求已有查验结果。
- 显示优先级：个人名称 → 共享显示名 → 号码。个人名称不回填共享表。
- 同一个用户重复收录同一个号码时复用原条目，渠道导入不覆盖手写标记。联系历史从有权读取的记录汇总，不按号码自动合并 CRM 联系人。

| field                           | for                                                         |
| ------------------------------- | ----------------------------------------------------------- |
| `customer_type` / `customer_id` | 多态客户关联，展开 `account_id`/`contact_id` 生成列外键     |
| `owner_type` / `owner_id`       | 可转移归属，展开 `owner_user_id`/`owner_team_id`/`owner_service_account_id` 生成列外键 |
| `eid` / `cid` + `rid`           | 旧系统迁移对账 ID 与外部多渠道唯一映射                      |
| `state` / `status`              | 系统生命周期与销售/履约业务阶段                             |
