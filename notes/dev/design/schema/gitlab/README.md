---
title: GitLab 来源镜像
tags:
  - Design
---

# GitLab 来源镜像

[GitLab Schema](./main.sql) 按实例保留项目、Issue、合并请求和评论。离线导入和在线读取使用同一套标识，见 [Data Mirror](../pattern/data-mirror.md)。

| 表 | REST 读取路径（相对 `/api/v4`） | 标识与归属 |
| --- | --- | --- |
| [gitlab_project](./gitlab_project.pg.sql) | `/projects/:project_id` | `rid` ← `id`。`path_with_namespace` 和 URL 可变，不参与身份匹配。 |
| [gitlab_issue](./gitlab_issue.pg.sql) | `/projects/:project_id/issues/:issue_iid` | `rid` ← `id`，`project_rid` ← `project_id`。`iid` 在归属项目内定位 issue。 |
| [gitlab_merge_request](./gitlab_merge_request.pg.sql) | `/projects/:target_project_id/merge_requests/:merge_request_iid` | `rid` ← `id`，`target_project_rid` ← `target_project_id`，`source_project_rid` ← `source_project_id`。`iid` 在目标项目内定位 MR。 |
| [gitlab_note](./gitlab_note.pg.sql) | Issue 或 MR 路径下的 `/notes/:note_id` | `rid` ← note `id`。保留 `noteable_type`、`noteable_rid` ← `noteable_id`，以及用于 REST 定位的 `project_rid`、`noteable_iid`。 |

## Instance 与远端引用

- [gitlab_instance](./gitlab_instance.pg.sql) 表示本租户对一个 GitLab 部署的授权视角。`instance_key` 稳定标识部署，迁移域名只改 `base_url`。不同部署可有同号项目；从备份克隆出的独立实例应换键。离线数据可由导入方分配稳定键，不要求联网。
- `view_key` 区分授权主体和可见范围，不含凭据。等权轮换密钥不换键。权限收窄时先停止旧视角的读取，在新视角重新确认字段，不能把私有项目和内部评论合并给低权限用户。
- 每张对象表按 `(tid, gitlab_instance_id, rid)` 唯一。`id` 是本地主键，`rid` 是 GitLab 数字 `id` 的十进制文本；`iid` 只用于展示和项目内 API 路由，不作为 upsert 键，也不填入 `*_rid`。
- `*_rid` 在同一 `(tid, gitlab_instance_id)` 下解析，不要求被引用行先到。拿到 note 但父对象尚未导入时，可先保存 note；只知道父对象的 `iid` 时，保留项目和 `iid`，等远端 `id` 得到确认再填 `noteable_rid`。确定不了对象自身 `rid` 或 note 类型的载荷不写当前表。
- 例如 fork 项目 `20` 向上游 `10` 提 MR `!7`：记录 `source_project_rid = '20'` 和 `target_project_rid = '10'`，MR 及其 notes 走 `/projects/10/merge_requests/7`。项目 `20` 未镜像不阻止写入，也不能把项目 `20` 自己的 `!7` 并入这条记录。

## 对象与事件

- 对象表是当前已知投影，不是 REST 列表的完整副本。`raw` 保留此次用于投影的原始 JSON（REST 对象或 webhook body），不保存凭据或请求头；`observed_at` 是本地观测时间，不是 GitLab 对象变更时间或事件排序键。`source_*_at` 保留上游时间，例如 MR 的 `source_merged_at`。部分载荷缺字段不代表字段被清空。
- Work item / issue、Merge request、Comment hooks 是变更观测，不是对象本身。只投影能确认属于 issue / MR / 对应 note 的载荷；从 `object_attributes.id` 取对象 ID，用嵌套 `issue` 或 `merge_request` 补 note 的父对象定位，不把投递项目当成 fork 来源项目。MR hook 可在 `changes` 为空时发出；重复、迟到或不完整的投递不能覆盖已知较新的字段。
- 接入 webhook 时可用 `webhook-id` / `Idempotency-Key` 识别同一投递的重试，不拿它们当对象 `rid`。同一对象可以有多次事件，一次变更也可能由不同 hook 观测到。需要重放时另存原始投递，仅凭当前对象无法还原投递历史。
- 明确确认删除（如可定位项目的 `project_destroy`）时置 `source_deleted = true`，来源未提供删除时间则 `source_deleted_at` 留空。关闭 Issue、合并 MR、归档项目、待删除、分页未见、权限变化或单次 `404` 都不能当删除；也不级联推断下游对象已删除。仅有删除证据时，可用对象 `rid` 和原始证据登记删除标记；note 还须确认类型。`gitlab_instance.deleted_at` 只表示本地接入记录软删除。

## 覆盖限制

- 只镜像 project、issue、merge request 与挂在 issue / MR 上的 note。Notes API 返回的 system note 可保存；另由 Resource Events API 提供的记录（例如 label、milestone、state 事件）不合并成 note。Commit / snippet / epic note、discussion thread / diff position 结构、历史版本及其他对象不建表。
- REST 受实例版本、凭据、可见性和分页限制；hooks 受版本与配置限制。机密 issue / note 和内部 note 不因被镜像而变为可公开数据。Comment hooks 覆盖新增和编辑，不提供完整的 note 删除流；也不把通用 hooks 当作完整的 issue / MR 删除日志。Group project hooks 和 System hooks 的项目事件按实例支持和配置使用。
- 不建 Channel、内部 Case 或同步服务；不定义抓取、回放、游标、鉴权或权限投影实现。

## 官方参考

- [REST API：`id` vs `iid`](https://docs.gitlab.com/api/rest/#id-vs-iid)
- REST：[Projects](https://docs.gitlab.com/api/projects/)、[Issues](https://docs.gitlab.com/api/issues/)、[Merge requests](https://docs.gitlab.com/api/merge_requests/)、[Notes](https://docs.gitlab.com/api/notes/)
- Webhooks：[配置与投递头](https://docs.gitlab.com/user/project/integrations/webhooks/)、[事件与载荷](https://docs.gitlab.com/user/project/integrations/webhook_events/)、[System hooks](https://docs.gitlab.com/administration/system_hooks/)
