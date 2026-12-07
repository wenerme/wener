---
title: Hub Schema
tags:
  - Design
---

# Hub Schema

- 广场 / 社区式内容发布、合集策展与社交互动（Agent / Prompt / Skill / 模板市场）

| subject         | for                                              |
| --------------- | ------------------------------------------------ |
| **内容与策展**  |                                                  |
| item            | 广场发布条目（通过 `entity_type/id` 关联源对象） |
| collection      | 策展合集 / 专题                                  |
| collection_item | 合集条目关联与排序（`display_order`）            |
| **社交互动**    |                                                  |
| [`entity_comment`](../entity/entity_comment.pg.sql) | 条目评论与嵌套回复，`entity_type = 'HubItem'`，`entity_id` 指向发布条目 |
| star            | 点赞 / 收藏星标                                  |
| follow          | 关注关系                                         |
| reaction        | 快捷表态（`kind`：`like` / `useful` / ...）      |
| **动态流**      |                                                  |
| activity        | append-only 社区动态事件流（构建 Feed）          |

| field                 | for                                       |
| --------------------- | ----------------------------------------- |
| `entity_type` / `_id` | 多态挂载目标实体                          |
| `entity_revision`     | 发布时绑定的源对象版本号                  |
| `visibility`          | 可见范围（`Private`/`Internal`/`Public`） |
| `idempotency_key`     | 动态流写入幂等键                          |
