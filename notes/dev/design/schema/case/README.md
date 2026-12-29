---
title: Case Schema
tags:
  - Design
---

# Case

[业务 Case](../../design-faq.md#case) 跟踪一件需要持续处理、有明确结束条件的事。一次对账差异可以经历多轮核查、审批和补款。审批通过只改变处理阶段，核对到账后才能按约定结案。一次 [Task](../task/README.md) 或 [Workflow](../workflow/README.md) 执行成功也不能替代这个判断。

| 表 | 保存什么 | 典型读取 |
| --- | --- | --- |
| [cases](./cases.pg.sql) | 当前结论、责任、等待对象、复查时间、结案依据 | 我负责的未结事项、项目下待复查事项 |
| [case_definition](./case_definition.pg.sql) | 按版本保存的字段规则和表单布局 | 这张单当时使用哪一版表单 |
| [entity_attachment](../entity/entity_attachment.pg.sql) | 附件与证据的挂接 | 结案依据是哪份验收单 |
| [entity_activity](../entity/entity_activity.pg.sql) | 只追加的处理记录、变更和操作回执 | 上次为什么关闭，后来谁重开了 |
| [entity_comment](../entity/entity_comment.pg.sql) | 围绕当前 Case 的讨论和回复 | 谁补充了信息，回复了哪条评论 |
| [entity_link](../entity/entity_link.pg.sql) | 由当前 Case 声明的依赖、重复、关联和外部引用 | 被哪些事项阻塞，关联哪些工单 |

## Todo、Work Item 与 Case

对账差异是一件 Case。「下载账单」可以只是清单里的一条 Todo。若财务负责核对金额、供应商负责确认补款，两边各有责任人、期限和验收结果，就是两个可独立跟踪的 [Work Item](../../agent/context/work-tracking.md)。两项都做完，仍要根据到账凭证判断能否结案。

- Todo 是最轻量的待办。只有一步待办时，用 `next_action`；一次性清单可写在正文里。
- Work Item 表达一份可独立交付的承诺。简单 Case 自己就能承担这份承诺，不必再建一条同名工作项。只有子事项也需要独立调查、保存证据并结案时，才拆子 Case。
- 这里保存可直接增删改查的业务事实。改表单、指派或勾选待办本身不调度执行，也不保存执行重试、租约或恢复点。

## Case Definition

[case_definition](./case_definition.pg.sql) 是表单定义，`cases.attributes` 是这一单填写的值。标题、责任人、项目和结案状态等通用字段仍在主表。`type` 表示业务类型，同一类型可有不同的表单。

例如 `definition_key = 'reconciliation'`、`type = 'supplier'`、`attributes_schema_version = 'v1'`：

```json
{
  "attributes_schema": {
    "type": "object",
    "properties": {
      "period": { "type": "string" },
      "difference_cents": { "type": "integer" }
    },
    "required": ["period"]
  },
  "form_config": { "order": ["period", "difference_cents"] }
}
```

- 不用表单时，`definition_key` 和 `attributes_schema_version` 一起留空。使用时按租户、定义 key、类型、版本精确绑定。`form_config` 只控制展示，隐藏字段不等于禁止写入。
- 一行是一版。服务发布后不原地改规则，新增必填字段就发 `v2`。`retired_at` 停止新绑定，旧单仍按 `v1` 查看、编辑；升级时显式转换并校验数据，在同一事务更新绑定和属性、推进 Case 的 `revision` 并记录变更活动。
- 写入端按绑定版本校验 `attributes` 和字段权限。数据库只检查 JSON 对象与版本引用；仓库的 `verify_json_schema` 默认是占位实现。审批等有独立状态和凭证的业务另行建模。

## 归属与责任

- `Case` 是可独立创建、授权和结案的一等业务对象。主表用 `cases` 避开 PostgreSQL 保留字 `CASE`，关联字段用 `case_id`。
- `id` 是内部引用；`key` 是租户内稳定编号，如 `SRE-20261026-003`。跨项目移动、改标题、软删除都不回收编号。单一旧系统编号用 `eid`。
- [Project](../project/README.md) 可选。`project_id` 决定在哪个项目下汇总；`parent_id` 表示拆分自哪个 Case。两者独立，均用复合外键限制在同一租户。移入项目不自动修改子项、归属主体或原有处理记录。
- `owner` 是归属主体，`reporter_id` 是提出问题的人或服务，`assignee_id` 是当前经办主体，`actor_id` 是本次操作的实际主体。经办人可以换，处理记录不跟着换。服务从可信上下文取操作者，并校验主体的租户资格。
- 移动项目前同时校验原 Case 的移出权限和目标项目的接入权限。父子、依赖和引用不传递授权；读取反向关系时按来源 Case 的可见性过滤。历史记录按当前 Case 权限读取，转交前要考虑旧记录是否允许向新范围披露。

## 当前状态与处理过程

- `Open` / `Closed` 只回答事项是否已结束。等待回复时填 `waiting_on` 和 `review_at`，延期时记录 `start_when`。`next_action` 是接下来做什么，`exit_criteria` 是满足什么才算完成。
- 关闭必须写原因、结论和时间。`Completed`、`Duplicate`、`Cancelled` 都是关闭，但只有第一种表示完成。服务按类型检查 `evidence`，对 `Duplicate` 检查有效的 `DuplicateOf` 目标。重开时清空本轮关闭字段，原结论和证据保留在关闭记录里。软删除不代表结案。
- `opened_at`、`occurred_at` 是业务时间，`created_at` 是入库时间。`last_activity_at` 取已有值与本次活动时间的较大者，补录旧记录不使其倒退。`progress_at` 和 `progress_ref` 只在取得实质进展时更新，自动提醒不算进展。

## 写入与重试

1. 新建时在同一事务写主表和 `Created` 活动，版本从 1 开始。编辑正文、转交、移动项目、改关系、关闭或重开，都按预期 `revision` 条件更新。同次操作合并为一条 `entity_type = 'Case'` 的活动，`entity_id` 指向事项，`entity_revision` 记录新版本，`data` 保存变更前后值或不可变引用。每个 Case 版本最多一条变更活动，不要求另存快照。
2. 处理备注用 `Note`，正文写 `body`，更正时追加新记录。讨论写评论表，需要在时间线上展示时用 `Commented` 引用 `comment_id`。两者的 `entity_revision` 均为空，不推进主表版本，只更新活动时间。若还要修改 `next_action`，该字段仍需版本校验。
3. [幂等键](../pattern/idempotency.md) 按租户和操作者去重。无编号建单和可重试追加必须带键。请求指纹包含操作、目标和业务参数，不包含服务生成的编号。重试重新鉴权，先核对已有回执再检查预期版本；相同请求返回原 Case ID、Activity ID 和原操作版本，不同请求报冲突。
4. 带键请求遇到幂等键冲突或版本条件更新零行时，回滚本次尝试，在新事务中重新鉴权并按原键重读回执。找到回执仍按指纹判断；未找到才按实际原因处理，不能把同一请求的成功误报为版本冲突。

例如两个相同请求都读到版本 7，首次查询都没有回执。第一个提交版本 8 和活动后，第二个更新零行，不会触发活动表的唯一键检查。重读应返回第一次的版本 8 回执，不新增活动。若抢先提交的是另一个键的结案请求，旧版本编辑则必须失败。单独追加备注不推进版本，不阻止版本 7 的编辑。

## 关系与同步

- 父级只存在 `parent_id`。数据库阻止自指；服务改父级时需串行化同租户的父链变更并检查祖先，避免并发写出 A → B → A。子项结案不自动关闭父项。
- `Blocks` 和 `BlockedBy` 保留声明方向。A 声明阻塞 B，只写 `Case:A → Blocks → Case:B`；B 的入边从查询推导，不补写镜像。Case MD 的 `Ref` 只接受外部引用，其余 `links` 只接受同租户 Case。服务校验关系类型和目标权限，[条件外键](../entity/entity_case.fk.pg.sql) 约束标为 `Case` 的两端和活动目标。
- [Case MD](../../agent/context/case.md) 的 `project`、`parent` 分别按租户解析为项目和 Case ID；`definition` 对应 `definition_key`，正文对应 `description`，追加备注对应 `Note`。协议枚举用小写下划线，存储用 PascalCase，如 `wont_fix` → `WontFix`。标签复用 [Entity Label](../entity/entity_label.pg.sql)，同步基线 `base` 留在客户端。
