---
title: Hub Schema
tags:
  - Design
---

# Hub Schema

- 广场 / 社区式内容发布、合集策展与社交互动（Agent / Prompt / Skill / 模板市场）
- 聚焦公开消费与社区治理，与内部业务协作表（[`../entity/`](../entity/README.md)）保持独立边界

| subject         | for                                             |
| --------------- | ----------------------------------------------- |
| **内容与策展**  |                                                 |
| item            | 广场发布条目（通过 `entity_type/id` 关联源对象） |
| collection      | 策展合集 / 专题                                 |
| collection_item | 合集条目关联与排序（`display_order`）           |
| **社交互动**    |                                                 |
| item_comment    | 条目评论与嵌套回复（`parent_id` + 审核态）      |
| star            | 点赞 / 收藏星标                                 |
| follow          | 关注关系                                        |
| reaction        | 快捷表态（`kind`：`like` / `useful` / ...）     |
| **动态流**      |                                                 |
| activity        | append-only 社区动态事件流（构建 Feed）         |

| field                 | for                            |
| --------------------- | ------------------------------ |
| `entity_type` / `_id` | 多态挂载目标实体               |
| `entity_revision`     | 发布时绑定的源对象版本号       |
| `visibility`          | 可见范围（`Private`/`Internal`/`Public`） |
| `idempotency_key`     | 动态流写入幂等键               |
