---
title: Entity Schema
tags:
  - Design
---

# Entity Schema

`entity/` 提供**跨业务域复用的通用实体辅助能力**，通过 `(entity_type, entity_id)` 多态关联挂载到任意主表，避免每个模块重复造标签、评论、备注、关联与历史版本表。

## 设计思路

- **多态挂载 + 可选条件外键**：所有 `entity_*` 表统一以 `(entity_type, entity_id)`（`entity_type` 用 `PascalCase`）指向目标实体；热点核心实体可在具体项目中按需追加 PostgreSQL 生成列条件外键，详见 [Schema Pattern - 通用跨实体挂载](../pattern/README.md#通用跨实体挂载模式entity_)。
- **系统分类 `label` vs 自由 `tags`**：预定义、带颜色/层级/可管理的标签走 `label` + `entity_label`；自由文本标签直接在实体表上用 `tags text[]`。
- **内部协作与社区内容解耦**：`entity_comment`（实体讨论回复）、`entity_note`（实体备注或独立笔记）、`entity_link`（双向实体关联或外部引用）服务于内部业务工作流，与社区广场向的 [`../hub/`](../hub/README.md) 分离。
- **稀疏排序与变更快照**：`entity_display_order_seq` 配合大步长分配拖拽排序号；`entity_revision` 沉淀实体版本历史快照。

## 表清单

| 表 | 职责 |
| --- | --- |
| `label` | 预定义标签字典（名称、颜色、分类、归属与状态） |
| `entity_label` | 标签与任意实体的多对多挂载 |
| `entity_link` | 通用有角色实体双向关联（`from_entity_*` ↔ `to_entity_*`）及外部 `target_ref` 引用 |
| `entity_comment` | 内部实体评论与线程回复（同表 `parent_id`） |
| `entity_note` | 挂载到实体或独立存在的通用笔记/备注（支持 `visibility` 与 `owner`） |
| `entity_revision` | 实体变更历史快照与版本号追溯 |
| `entity_display_order_seq` | 按实体维度分配稀疏 `display_order` 的序列表 |
