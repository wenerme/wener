---
title: Entity Schema
tags:
  - Design
---

# Entity Schema

- Resource / Entity
- 跨业务域复用的通用实体辅助能力
- 多态关系
  - entity_type, entity_id
- 条件 FK
  - generated case when
- 内部生态
  - tags, label, links, activity, comment, note, display order, revision

| table                      | for                                                                                |
| -------------------------- | ---------------------------------------------------------------------------------- |
| `label`                    | 预定义标签字典（名称、颜色、分类、归属与状态）                                     |
| `entity_label`             | 标签与任意实体的多对多挂载                                                         |
| `entity_link`              | 通用有角色实体双向关联（`from_entity_*` ↔ `to_entity_*`）及外部 `target_ref` 引用 |
| [`entity_comment`](./entity_comment.pg.sql) | 实体评论与同一对象下的线程回复；目前允许 `HubItem` |
| `entity_attribute`         | 挂在实体上的分命名空间属性/运行时状态（`value jsonb` + 派生 `text_value`/`number_value`、`type`/`format`/`json_schema`、`visibility`、`revision`、`expires_at`） |
| `note`                     | 可独立存在或挂载到实体的通用笔记/备注（支持 `visibility`、`owner` 与外部 `cid`/`rid` 同步，复用至 CRM `activity`） |
| `entity_revision`          | 实体变更历史快照与版本号追溯                                                       |
| `entity_display_order_seq` | 按实体维度分配稀疏 `display_order` 的序列表                                        |

- `entity_comment`：删除 Hub 条目会级联删除该条目下的整组评论和回复。只删除单条评论时优先改 `state`，保留回复结构。
- `entity_attribute`：默认的 `verify_json_schema` 是兼容占位函数，不校验 `value` 是否匹配 `json_schema`。部署真实校验器后，需重建并重新验证该 `CHECK`，才能覆盖存量数据。
