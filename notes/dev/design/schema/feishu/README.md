---
title: 飞书 / Lark Schema
tags:
  - Design
---

# 飞书 / Lark Schema

[飞书 / Lark](./main.sql) 按平台原生对象保留每个授权视角下的当前已知状态。通用建模原则见 [Data Mirror](../pattern/data-mirror.md)；发送消息和接收入站事件另见 [Channel](../channel/README.md)。

## 安装与授权视角

- [feishu_installation](./feishu_installation.pg.sql) 在本地租户 `tid` 下用 `(platform, app_id, tenant_key, view_key)` 标识一个安装和授权视角。`platform` 区分 `Feishu` 与 `Lark`，`tenant_key` 是远端安装租户，不是本地 `tid`，也不能代替外部发送者的 `tenant_key`。
- `view_key` 是稳定、非敏感的视角标识。同一应用在同一安装租户下以不同主体或独立授权读取时分别建行。等权轮换凭据不换行；权限收窄时隔离旧视角，在新视角重新确认可见内容。
- 离线导入只需建立对应的安装记录，不要求有效凭据或运行中的连接。表不存凭据，也不依赖公共观测日志、覆盖范围版本或采集器。

## 对象与 ID

| 表 | `rid` | 覆盖 |
| --- | --- | --- |
| [feishu_user](./feishu_user.pg.sql) | `open_id` | 可见用户的名称与 ID 别名 |
| [feishu_chat](./feishu_chat.pg.sql) | `chat_id` | 群聊和单聊，包括 `chat_mode = 'p2p'` |
| [feishu_message](./feishu_message.pg.sql) | `message_id` | 消息内容、发送者、会话、话题与回复引用、编辑与撤回标记 |
| [feishu_message_resource](./feishu_message_resource.pg.sql) | 从消息 ID、下载类型、资源 Key 派生 | 消息内的图片、文件、音频和视频资源引用，不保存二进制 |

- `id` 是本地主键。每表用 `(tid, feishu_installation_id, rid)` 定位对象行；组合外键 `(tid, feishu_installation_id)` 只允许引用同一 `tid` 下的安装记录。同一远端对象在不同安装或授权视角下分别存储，不跨视角去重。
- `open_id` 作用于应用，`user_id` 作用于飞书租户，`union_id` 作用于应用开发商。后二者只是可空的远端别名，不加唯一约束，也不是本地 FK。`chat_id`、`message_id` 按原值保留，不预设跨视角的等价关系。
- 关联保留 `*_rid`，不建对象间 FK；即使没有对应的群、发送者、根消息或父消息，也能保留观测。解析关联时必须带 `tid`、`feishu_installation_id`。消息仅在 `sender_type = 'user'` 且 `sender_id_type = 'open_id'` 时可用 `sender_rid` 匹配用户行；应用的 `app_id` 不是用户 ID。`thread_rid` 对应 `thread_id`，不拿它匹配消息；`upper_message_rid` 指向合并转发消息，而不是回复父节点。

## 观测、编辑与撤回

- `raw` 保留所接受观测的飞书对象或事件片段，不用投影列重建；`observed_at` 是收到这次观测的时间，不是飞书的创建或修改时间。资源的 `raw` 保存消息内容中带 Key 的片段，不是下载响应。`raw` 可能含消息正文和个人信息，访问范围不得因入库而扩大。
- 消息内容保留飞书返回的 JSON 字符串。API 的 `create_time` / `update_time` 从毫秒时间戳转成 `source_created_at` / `source_updated_at`；`source_updated` 保留 `updated` 标记。编辑覆盖同一 `message_id` 的已知正文，不新增消息行；较旧或缺字段的观测不应覆盖较新的已知值。接收时间不等于来源版本；没有足够版本证据时，不假装能恢复顺序或每一次编辑。
- `im.message.recalled_v1` 可以先于消息详情到达，此时按 `message_id` 建撤回行，置 `source_deleted = true`。有 `recall_time` 才填 `source_deleted_at`。消息 API 返回 `deleted = true` 也可确认撤回，但不能用 `update_time` 或 `observed_at` 推断撤回时间。旧快照不能清除撤回标记，也不能让旧正文重新可见。
- 查询没命中、权限变化、机器人退群、资源下载失败和未收到事件都不代表删除。消息撤回不自动确认对应资源已删除，不向资源行级联写入删除标记。

## 资源

- 只有 `message_rid` 和 `resource_key` 都含非空白字符才写资源行。缺失、全空白或无法解析的资源片段留在消息 `raw`，不拼占位 ID；合法 Key 按原值编码，不裁剪。

- 下载定位使用 `(message_rid, resource_type, resource_key)`：`resource_type` 为接口的 `image` 或 `file`，分别使用正文中的 `image_key` 或 `file_key`。音频、视频使用 `file`，不是独立的下载类型。同一个 Key 出现在不同消息中时分行；同一消息中重复引用同一类型和 Key 时合并为一行。
- 资源 `rid` 不是飞书单独发放的 ID，采用 `<消息 ID 字符数>:<消息 ID>:<下载类型>:<资源 Key>`，在表内检查编码。资源可以先于消息行到达；若需要确认某资源是否还属于当前正文，以最新已知正文为准。编辑后不再引用只表示关系变化，不证明飞书已删除二进制。
- 资源行不表示下载成功。群可见性、接口权限、消息类型及大小仍限制下载：表情包、文件夹、合并转发子消息的资源不能按普通附件处理；不能投影的 Key 保留在消息 `raw`。下载接口对 `file` 和 `image` 的大小与 Range 规则不同，见下方接口文档。

## 覆盖限制

- 用户只覆盖通讯录可见范围及授予的字段权限；群详情可能只返回名称、头像、成员数和状态。群成员、群权限和通讯录部门关系不在 v1。
- 历史读取和事件订阅都受凭据、会话成员关系与权限限制；订阅 `@` 机器人事件不等于能观测群内所有消息。本地记录不承诺完整历史、完整编辑序列、撤回前正文或原始卡片内容。话题、转发关系和提及不是独立表。

## 官方参考

- 用户：[用户资源介绍与 ID 作用域](https://open.feishu.cn/document/server-docs/contact-v3/user/field-overview)、[获取单个用户信息](https://open.feishu.cn/document/server-docs/contact-v3/user/get)
- 会话：[群 ID 说明](https://open.feishu.cn/document/server-docs/group/chat/chat-id-description)、[获取群信息](https://open.feishu.cn/document/server-docs/group/chat/get-2)
- 消息：[消息管理概述](https://open.feishu.cn/document/server-docs/im-v1/message/intro)、[获取会话历史消息](https://open.feishu.cn/document/server-docs/im-v1/message/list)、[获取指定消息](https://open.feishu.cn/document/server-docs/im-v1/message/get)、[接收消息事件](https://open.feishu.cn/document/server-docs/im-v1/message/events/receive)
- 变更：[编辑消息](https://open.feishu.cn/document/server-docs/im-v1/message/update)、[撤回消息事件](https://open.feishu.cn/document/server-docs/im-v1/message/events/recalled)
- 资源：[接收消息内容结构](https://open.feishu.cn/document/server-docs/im-v1/message-content-description/message_content)、[获取消息中的资源文件](https://open.feishu.cn/document/server-docs/im-v1/message/get-2)
