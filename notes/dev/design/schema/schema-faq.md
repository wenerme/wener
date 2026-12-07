---
title: Schema FAQ
tags:
  - FAQ
  - Design
---

# Schema FAQ

## 核心主体（Subject）对象：User、Team、ServiceAccount 与 Agent

系统内的权限、归属（`owner`）、凭证与审计围绕一组明确的一等主体（Principal / Subject）展开，而不是为每种自动化实体各自发明平行鉴权：

| Subject             | 定义模块                                                        | 定位与职责                                                                                      |
| ------------------- | --------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| `User`              | [`user/`](./user/README.md)                                     | 全局自然人身份；通过 `tenant_member` / `team_member` 加入租户与团队                             |
| `ServiceAccount`    | [`service-account/`](./service-account/README.md)               | **非人类一等身份（NHI）**；承接 AI Agent（`kind = 'Agent'`）、Worker、Bot、CI/CD 与外部集成服务 |
| `Team`              | [`team/`](./team/README.md)                                     | 群体归属与批量授权主体（不直接登录）                                                            |
| `Device` / `Client` | [`device/`](./device/README.md) / [`oauth/`](./oauth/README.md) | 边缘硬件/受管主机与 OAuth 第三方客户端（特定协议边界主体）                                      |
| `Token`             | [`auth/`](./auth/README.md)                                     | 面向单枚凭据的细粒度降权与吊销边界                                                              |

- **Agent 的身份本质是 `ServiceAccount`**：为 Agent 绑定一个 `kind = 'Agent'` 的 `service_account` 后，它可以作为资源所有者（`include(owner, generated)` → `owner_service_account_id`）、直接参与 RBAC 角色绑定（`auth_subject_role`）与实体级授权/审批（`entity_access_control` / `access_request`）、签发受限令牌（`auth/access_token`），并在 `audit_log` 中以 `actor_type = 'ServiceAccount'` 清晰区分实际执行的 Agent 与被代理的人类用户 `user_id`。
- **与 `service/` 的边界**：`service_account/` 描述**发起操作的主体（Who calls）**；[`service/`](./service/README.md) 注册**被调用的受管服务与上游连接（What is called）**，两者职责独立。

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

`chat` 和 `conversation` 都可以指消息归属的会话。表名反映各模块对会话的用途。

- `channel_chat` 用于统一收发，和 `telegram_chat`、`wecom_chat` 的叫法一致。会话标识用 `chat_id` 和 `external_chat_id`，成员和用户状态分别放在 `channel_chat_member`、`channel_chat_user_state`。
- `wechat_conversation` 是按微信账号组织的归档会话索引，包含单聊、群聊、公众号和系统条目。`conversation` 是归档模型的命名。微信 4.x 桌面端参考库中的表名为 `SessionTable`。[微信本地库参考](./reference/wechat/README.md)

## Enum 大小写约定（PascalCase vs lowercase）

内部领域枚举值（`state`、`status`、`visibility`、`direction`、`role`、实体类型 `entity_type` / `owner_type` / `chat_type` 等）统一优先使用 **`PascalCase`**，例如 `Active`、`Pending`、`InProgress`、`DeliveryUnknown`、`Direct`、`Group`、`Inbound`、`User`、`Team`、`ServiceAccount`。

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

| 命名                   | 语义                                                                                                                                      | 示例                                                                               |
| ---------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| `name`                 | 作用域内唯一、稳定、人类可读的标识（类似 [Google AIP-122](https://google.aip.dev/122) 的资源 `name` 或 `key`），用于路由、引用与 CLI 寻址 | `ai_model.name`、`ai_skill.name`、`ai_model_provider.name`、`system_sequence.name` |
| `title`                | 通用标题（文档、会话、团队、商机、订单、标签）                                                                                            | `team.title`、`crm_lead.title`、`hub_item.title`                                   |
| `display_name`         | 面向用户界面优先展示的名称（人物、账号、租户、联系人）                                                                                    | `users.display_name`、`tenant.display_name`、`channel_contact.display_name`        |
| `full_name`            | 完整正式名称（法定公司全称、个人全名）                                                                                                    | `crm_account.full_name`、`crm_contact.full_name`                                   |
| `login` / `login_name` | 登录账号名（区别于展示名）                                                                                                                | `users.login`                                                                      |
| `<role>_name`          | 宽表/冗余快照中带明确主语的名称列                                                                                                         | `sender_name`、`sender_display_name`、`chat_name`、`contact_name`                  |

把「标识性 `name` / `key` / `slug`」和「展示性 `title` / `display_name` / `full_name`」分开后，改展示名不会破坏引用和路由，写代码时也不会反复怀疑 `name` 到底是展示标题还是唯一键。

## `channel` vs `telegram` / `wechat` / `wecom`

这组目录并不是重复造轮子，而是**统一抽象适配层**与**外部系统保真建模层**的职责分离：

| 维度       | `channel/`（统一适配层）                                                                                 | `telegram/`、`wechat/`、`wecom/`（外部系统模型）                                                                                                                                                                                                 |
| ---------- | -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 核心目标   | 为上层提供**单一、一致的交互契约**（例如 `Agent <-> Channel`、`IChannelService`），屏蔽平台差异          | 按外部平台自身概念做**高保真建模、全量存档、合规留痕与深度同步**                                                                                                                                                                                 |
| 角色定位   | 类似 Adapter / Anti-Corruption Layer；同时也可承载**系统内置 IM（Built-in Channel）**，无需外部平台      | 平台原生模型（Provider-native schema），可保存离线导入和在线收发的事实                                                                                                                                                                           |
| 字段特征   | 只提炼跨平台最大公约数：`channel`、`channel_chat`、`channel_message`、`channel_event`、`channel_command` | 忠实保留平台一等原语：Telegram 的 `peer_id`/`access_hash`/`topic`/`pts`/`entities`/`media_group_id`；WeChat 的 `wxid`/`MsgSvrId`/`local_id`/`wx_type`/`xml`；WeCom 的 `corp_id`/`department`/`external_userid`/`MsgAudit sequence`/`sdk_file_id` |
| 典型消费者 | AI Agent 会话路由、统一收发工作流、内置 IM 客户端、多渠道客服工作台                                      | 聊天记录全量归档、企业合规审计、CRM 客户/群同步、跨设备备份检索、离线分析                                                                                                                                                                        |

### 协作方式

- **上层业务（如 Agent、工作流）只对接 `channel/`**：无论底层是 Telegram、WeCom、WeChat iLink 还是系统内置 IM（Built-in），调用方都只面对同一套 `channel_chat` + `channel_message` + `channel_command` 接口，避免每接入一个平台就长出一套耦合代码。
- **需要平台深度能力或全量存档时落到对应外部模块**：外部模块保留平台完整语义与原始报文，既可独立服务于归档/合规/CRM 同步，也可通过 Adapter 投影或桥接到 `channel/` 参与实时互动。

## 渠道运行态放在 `channel`、`channel_state` 还是 KV？

| 存放位置              | 适用条件                                                         | 取舍                                                                                                                        |
| --------------------- | ---------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `channel`（当前设计） | 每个渠道维护一份当前连接状态、租约和游标                         | 一次读取即可取得配置和运行态。接收器与管理端各自更新负责的列。                                                              |
| 独立 `channel_state`  | 高频心跳与配置更新出现行锁竞争时可考虑拆表                       | 用 `unique (channel_id)` 限制每个渠道至多一行。                                                                             |
| 系统 `key_value`      | Adapter 的临时缓存、可重建的探测结果，需要按 key 设置过期时间    | 可用 `namespace = 'channel'`、`user_id is null`、`key = '<channel_id>/…'`。前缀提供命名约定，渠道删除后的清理由使用方负责。 |
| 专用 `channel_data`   | 一个渠道有很多独立更新的键，且要求按渠道列举、外键约束或级联删除 | 可用 `unique (channel_id, key)`；同时多维护一套 KV 接口。                                                                   |

`channel.state` 记录渠道是否启用，`channel.connection_state` 记录接收器观测到的连接状态。接收器把最新账号资料和能力写入 `snapshot`。推进 `cursor` 时应在同一次更新中校验租约持有者和有效期。若日后一个渠道有多个独立消费者，再按消费者拆分检查点。
