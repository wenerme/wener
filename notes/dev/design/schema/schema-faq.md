---
title: Schema FAQ
tags:
  - FAQ
  - Design
---

# Schema FAQ

## `tenant_id` vs `tid`

在多租户系统中，选 `tid` 还是 `tenant_id` 本质是决定**把租户当成基础设施隔离层，还是普通业务外键**。

| 维度     | `tid`                                                                                                           | `tenant_id`                                                                                         |
| -------- | --------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| 定位     | 系统级隔离原语，与 `id`、`uid`、`eid`、`sid` 同级                                                               | 标准业务外键，与 `user_id`、`team_id`、`order_id` 同级                                              |
| 典型配合 | PostgreSQL RLS（`tid = current_tenant_id()`）、`default current_tenant_id()`、大量 `unique (tid, ...)` 复合约束 | 应用层显式传参过滤、平台管理面表、跨租户操作                                                        |
| 优点     | 短、高频写索引/联合约束噪音小；视觉上把「隔离边界」和「业务关联」一眼分开，不易被业务代码误改                   | 自解释强，对新成员、BI/数仓、ORM 自动外键推导最友好；容易扩展 `from_tenant_id` / `target_tenant_id` |
| 缺点     | 缩写对外部协作者有轻微学习成本；在跨租户引用场景表达力不如完整名                                                | 在全库几十张表、上百个复合索引与 RLS 策略里略冗长                                                   |

### 取舍建议

- **全库多租户 + RLS 架构**：优先全站统一 **`tid`**，把它提升为系统保留列名（和 `id`、`uid`、`created_at` 同等地位）。此时连 `tenant_setting`、`tenant_member`、`system_sequence` 也一起用 `tid`，避免同库一半 `tid` 一半 `tenant_id`。
- **应用层显式多租户 / 仅局部有租户概念**：优先统一 **`tenant_id`**，与 `user_id`、`team_id` 保持一致的 `<entity>_id` 规范。
- **跨租户场景例外**：即使全库采用 `tid`，涉及跨租户的动作/关联列仍用完整名（如 `source_tenant_id`、`target_tenant_id`），保留 `tid` 专指「当前行归属的隔离租户」。

## `conversation` vs `chat`

在消息/渠道模型里，两者表达的是**同一个原子通讯关系**（单聊、群聊或广播频道这类最细粒度的独立消息容器），区别只在命名权衡：

- **`conversation`**：领域语义更精准、边界干净，不易和产品里的其他模块撞名（如 AI Chat、Live Chat、Chat Widget、Chat Completion）。本仓库的 Channel Service 与 `channel_conversation` 采用这一命名。
- **`chat`**：更短（`chat_id` vs `conversation_id`），在 Telegram / 飞书等上游平台和前端 UI 中更常见，但在同时包含 AI 对话、客服聊天、渠道接入的系统里过于泛化，容易产生歧义。

落地约定：后端领域模型和 Schema 统一用 `conversation`；对接上游平台（如 `chat_id`）时由 Adapter 映射为 `external_conversation_id`，不另建第二层实体。

## Enum 大小写约定（PascalCase vs lowercase）

内部领域枚举值（`state`、`status`、`visibility`、`direction`、`role`、实体类型 `entity_type` / `owner_type` / `conversation_type` 等）统一优先使用 **`PascalCase`**，例如 `Active`、`Pending`、`InProgress`、`DeliveryUnknown`、`Direct`、`Group`、`Inbound`、`User`、`Team`。

- **为什么优先 `PascalCase`**：
  - **代码与数据 1:1 对齐**：数据库值、TypeScript/Go 常量与 Enum 成员名（`MessageStatus.DeliveryUnknown`）、GraphQL/ORM 类型名保持完全一致，无需额外大小写映射。
  - **多词枚举可读性更好**：`DeliveryUnknown`、`NoCommittedBudget`、`StreamableHttp` 比全小写或混用下划线更紧凑耐看，同时天然可作为兜底展示文本。
  - **避免同表割裂**：防止同一张表里 `status = 'Sent'` 是 `PascalCase`、而 `type = 'direct'` 是小写的不一致。
- **不适用 `PascalCase` 的例外（遵循外部标准或标识符规则）**：
  - **系统键、Slug、Scope、Action**：用小写（`check_key` / `check_slug`），如 `team.ops`、`access:manage`、`openai-chat-completions`。
  - **遵循行业标准的协议值**：`currency`（ISO 4217 大写 `USD` / `CNY`）、`locale`（BCP 47 `zh-CN`）、`mime_type`（`application/json`）、HTTP `method`（`GET` / `POST`）。
  - **外部 API 透传的原始值**：原样保存在 `raw` 或外部适配层，入内部领域模型时再归一化为 `PascalCase`。

## `xyz_name` vs `name`

一般**避免裸用 `name` 作为展示名**；只要字段面向界面展示，就使用语义更具体的命名，让裸 `name` 保留给「人类可读的唯一标识 / key」：

| 命名          | 语义                                                                                                               | 示例                                                                         |
| ------------- | ------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------- |
| `name`        | 作用域内唯一、稳定、人类可读的标识（类似 [Google AIP-122](https://google.aip.dev/122) 的资源 `name` 或 `key`），用于路由、引用与 CLI 寻址 | `ai_model.name`、`ai_skill.name`、`ai_model_provider.name`、`system_sequence.name` |
| `title`       | 通用标题（文档、会话、团队、商机、订单、标签）                                                                     | `team.title`、`crm_lead.title`、`hub_item.title`                             |
| `display_name`| 面向用户界面优先展示的名称（人物、账号、租户、联系人）                                                             | `users.display_name`、`tenant.display_name`、`channel_contact.display_name`  |
| `full_name`   | 完整正式名称（法定公司全称、个人全名）                                                                             | `crm_account.full_name`、`crm_contact.full_name`                             |
| `login` / `login_name` | 登录账号名（区别于展示名）                                                                                | `users.login`                                                                |
| `<role>_name` | 宽表/冗余快照中带明确主语的名称列                                                                                  | `sender_name`、`sender_display_name`、`conversation_name`、`contact_name`    |

把「标识性 `name` / `key` / `slug`」和「展示性 `title` / `display_name` / `full_name`」分开后，改展示名不会破坏引用和路由，写代码时也不会反复怀疑 `name` 到底是展示标题还是唯一键。

## `channel` vs `telegram` / `wechat` / `wecom`

这组目录并不是重复造轮子，而是**统一抽象适配层**与**外部系统保真建模层**的职责分离：

| 维度 | `channel/`（统一适配层） | `telegram/`、`wechat/`、`wecom/`（外部系统模型） |
| --- | --- | --- |
| 核心目标 | 为上层提供**单一、一致的交互契约**（例如 `Agent <-> Channel`、`IChannelService`），屏蔽平台差异 | 按外部平台自身概念做**高保真建模、全量存档、合规留痕与深度同步** |
| 角色定位 | 类似 Adapter / Anti-Corruption Layer；同时也可承载**系统内置 IM（Built-in Channel）**，无需外部平台 | 外部平台影子库 / 事实档案（Provider-native schema） |
| 字段特征 | 只提炼跨平台最大公约数：`channel`、`channel_conversation`、`channel_message`、`channel_event`、`channel_command` | 忠实保留平台一等原语：Telegram 的 `peer_id`/`access_hash`/`topic`/`pts`/`entities`/`media_group_id`；WeChat 的 `wxid`/`MsgSvrId`/`local_id`/`wx_type`/`xml`；WeCom 的 `corp_id`/`department`/`external_userid`/`MsgAudit sequence`/`sdk_file_id` |
| 典型消费者 | AI Agent 会话路由、统一收发工作流、内置 IM 客户端、多渠道客服工作台 | 聊天记录全量归档、企业合规审计、CRM 客户/群同步、跨设备备份检索、离线分析 |

### 协作方式

- **上层业务（如 Agent、工作流）只对接 `channel/`**：无论底层是 Telegram、WeCom、WeChat iLink 还是系统内置 IM（Built-in），调用方都只面对同一套 `channel_conversation` + `channel_message` + `channel_command` 接口，避免每接入一个平台就长出一套耦合代码。
- **需要平台深度能力或全量存档时落到对应外部模块**：外部模块保留平台完整语义与原始报文，既可独立服务于归档/合规/CRM 同步，也可通过 Adapter 投影或桥接到 `channel/` 参与实时互动。
