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
| [`entity_link`](./entity_link.pg.sql) | 有向实体关系及外部 `target_ref` 引用，支持反向查询 |
| [`entity_attachment`](./entity_attachment.pg.sql) | 实体与存储对象的挂接、用途、展示名与顺序 |
| [`entity_comment`](./entity_comment.pg.sql) | `HubItem`、`Case`、`Project` 的评论与同一对象下的线程回复 |
| `entity_attribute`         | 挂在实体上的分命名空间属性/运行时状态（`value jsonb` + 派生 `text_value`/`number_value`、`type`/`format`/`json_schema`、`visibility`、`revision`、`expires_at`） |
| `note`                     | 可独立存在或挂载到实体的通用笔记/备注（支持 `visibility`、`owner` 与外部 `cid`/`rid` 同步，复用至 CRM `activity`） |
| `entity_revision`          | 实体变更历史快照与版本号追溯                                                       |
| [entity_activity](./entity_activity.pg.sql) | 实体业务时间线，可关联同一实体的版本与评论 |
| `entity_display_order_seq` | 按实体维度分配稀疏 `display_order` 的序列表                                        |

- `entity_attribute`：默认的 `verify_json_schema` 是兼容占位函数，不校验 `value` 是否匹配 `json_schema`。部署真实校验器后，需重建并重新验证该 `CHECK`，才能覆盖存量数据。

## Entity Attachment

- [object_meta](../system/object_meta.pg.sql) 记录文件名、存储键、大小和摘要。`entity_attachment` 只记这个文件在目标上的用途，例如同一份验收单挂在 Project 上是 `Deliverable`，挂在 Case 上是 `Evidence`。改附件标题不重命名对象。
- 同一目标、对象、用途只保留一个有效挂接。解除挂接只软删除关系，不删除共享文件。作为结案证据时引用不可变对象并保留挂接和摘要；对象回收前检查其他引用与保留要求。
- `object_meta` 没有 `tid`。挂接和下载时由服务检查目标权限、对象授权与租户命名空间，拒绝未处理完成、已删除或已过期的对象。用作长期证据的对象不能有过期时间。数据库外键只保证对象存在。
- Case 和 Project 通过条件外键限制同租户。其他类型由接入服务校验。档案原件和查阅副本仍按 [EDMS 挂接规则](../edms/catalog/README.md) 管理，不重复登记。

## Entity Link

- 来源声明一条有向关系。目标是 `to_entity_type` 和 `to_entity_id`，或单独的 `target_ref`。同租户、来源、关系和目标只允许一条有效记录；软删除后可重新关联。反向查询不需要维护第二条边。
- 关系名和允许的目标由来源领域校验。服务检查两端类型、租户和访问权，链接本身不授予读取目标的权限。根 Schema 通过[条件外键](./entity_case.fk.pg.sql)约束两端的 Case；没有条件外键的目标由服务校验。

## Entity Comment

- `User` 或 `ServiceAccount` 二选一作为作者。回复必须指向同类型、同 ID 的目标。`Case` 和 `Project` 的 `tid` 必填，[条件外键](./entity_comment.fk.pg.sql)校验目标租户；服务另行校验作者资格。
- `HubItem` 是全局目标，评论的 `tid` 留空，删除 Hub 条目会级联删除整组评论。单条评论优先改 `state` 保留回复结构。租户活动不直接引用全局评论。

## Entity Activity

把项目从一个团队转交给另一个团队，`entity_activity` 记录谁在何时做了 `Transferred`，`data` 可记录转交前后的主体 ID。需要还原当时的项目内容时，通过 `entity_revision` 查快照。一次操作改了多个字段，时间线上仍是一条活动。

- `action` 由目标领域定义。活动按业务事实追加，更正也追加新记录。`occurred_at` 是发生时间，`created_at` 是入库时间；按 `(occurred_at, id)` 倒序翻页，补录历史可能落在已读区间。时间线不充当可靠投递队列或安全审计日志。
- `entity_revision` 记录操作后的版本号，无需创建历史记录。另存版本时可填 `revision_id`，复合外键校验实体与版本号。追加处理备注用 `Note` 和 `body`；`Commented` 通过 `comment_id` 引用讨论，不复制正文。物理删除评论只清空引用，隐藏或删除后不从活动里恢复正文。
- 复合外键保证版本和评论指向同一实体。多态目标没有统一外键，写入服务仍需校验目标所属租户，从可信上下文取得 `actor_id`。读取时按当前目标和关联内容的权限过滤，不能凭活动 ID 绕过授权。
- 用作[幂等回执](../pattern/idempotency.md)时，业务变更与活动在同一事务提交。键按租户和操作者去重，指纹包含操作、调用方指定的目标和业务参数。重新鉴权后，同键同请求返回原回执，同键不同请求拒绝。一次操作涉及多个实体时，只在主实体活动上使用该请求键。
- [Case](../case/README.md) 每次推进版本只写一条变更活动，备注和评论不占版本。部分唯一索引只限制 Case，其他领域允许同一版本关联多条活动。
