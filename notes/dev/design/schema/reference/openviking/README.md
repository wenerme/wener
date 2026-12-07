---
title: OpenViking Schema
tags:
  - Reference
---

# OpenViking Schema

- [volcengine/OpenViking](https://github.com/volcengine/OpenViking) 的 PostgreSQL 建模参考：账号与权限、知识检索、导入与编译、文件版本。每表一份 SQL，不是全量部署脚本。
- `context` 对应可选的 pgvector 后端。默认单机的正文、本地索引和任务库见 [OpenViking 存储笔记](../../../../../service/kb/openviking.md)。
- 不收登录凭证、OAuth、QueueFS、协调锁、审计、Gateway / Bot 和适配器元数据。它们会参与运行，但不决定知识的归属、检索和版本关系。

## Tables

| table | for |
| --- | --- |
| [`ov_accounts`](./ov_accounts.pg.sql) | 账号（租户） |
| [`ov_accounts_users`](./ov_accounts_users.pg.sql) | 账号内的用户与角色 |
| [`ov_accounts_groups`](./ov_accounts_groups.pg.sql) | 账号内的权限组 |
| [`ov_accounts_group_members`](./ov_accounts_group_members.pg.sql) | 用户与组的多对多关系 |
| [`context`](./context.pg.sql) | URI、L0/L1/L2、摘要、向量与 ACL |
| [`ov_watch_tasks`](./ov_watch_tasks.pg.sql) | 来源、刷新计划与同步检查点 |
| [`ov_tasks`](./ov_tasks.pg.sql) | 任务当前状态与活跃任务去重 |
| [`ov_tasks_works`](./ov_tasks_works.pg.sql) | 可独立排队、执行和重试的工作项 |
| [`ov_tasks_execution_events`](./ov_tasks_execution_events.pg.sql) | 按任务内序号排列的有界执行历史 |
| [`ov_compile_configs`](./ov_compile_configs.pg.sql) | 编译输入、目标、Skill、计划与增量基线 |
| [`ov_compile_runs`](./ov_compile_runs.pg.sql) | 单次运行的输入快照、状态与结果 |
| [`snapshot_log`](./snapshot_log.pg.sql) | 按路径查文件在哪次提交中变更 |
| [`snapshot_commit`](./snapshot_commit.pg.sql) | 按分支保存快照提交链 |

## 账号、组与权限

- `service_name` 区分共用数据库的部署；`account_id` 在该部署内标识租户。用户与组都属于一个 Account，用户角色存在用户记录上。Membership 的复合外键保证用户和组在同一账号内。组没有 `parent_id`，也没有部门树或上下级关系。
- `context.account_id` / `owner_user_id` 使用业务标识，不引用账号库的 `account_pk` / `user_pk`。账户目录与向量库可以独立部署。
- 共享资料 `viking://resources/` 的 ACL 按账号启用，默认关闭。启用后可对本账号的用户或组授予 `read`、`write`、`manage`。根目录默认全员 `manage`。`restricted` 节点只采用直接授权，账号管理员仍有隐式 `manage`。
- 组成员变化在下一次请求解析 `group_ids` 时生效，无需改资料的 ACL。修改资料 ACL 会更新 `context` 中的直接授权与受影响节点的继承授权；`restricted` 节点也保持继承列更新，切回继承模式即可使用。

## 操作流程

1. **导入或刷新**：`add_resource` 的异步路径先创建 Task，再登记 Work 入队；解析后的内容进入 AGFS，按配置生成摘要和向量，更新 `context`。一个 Task 可有多个 Work，Event 只保留有界历史。Watch 到期触发一次刷新；Git 来源版本和指令未变时可跳过重复导入。
2. **查找和阅读**：`find()` 按账号、URI 范围和适用的 ACL 条件过滤检索候选，返回 URI 和摘要。Agent 可从 L0 摘要、L1 概览进入 L2 原文；`read(uri)` 自身检查访问权限后读 AGFS，不把检索命中当作授权。
3. **编译**：命名的 Compile 配置可手动或定时触发；Watch 刷新与 Compile 调度各自独立。Run 冻结输入，持续更新状态与结果。增量执行对照 `base_snapshot` 与 `start_snapshot`，产物记录 `finish_snapshot`；成功推进基线时，配置的 `progress.source_commit` 记下本次 `start_snapshot`。
4. **删除**：`rm()` 协调索引清理和文件删除，原文缺失时也可清理孤儿索引。文件与索引是两份存储，不能当作一次 SQL 事务。

## 核心索引

- 权限：Membership 的主键支持按组查成员；`(service_name, account_pk, user_pk)` 反查用户所属组。检索记录用 `account_id`、`owner_user_id` 和 ACL 字段限定可见范围，不沿组织关系做逐条联表。
- 检索：pgvector 适配器按配置为 `uri`、`account_id`、`context_type`、`level` 等字段建单列 B-tree。稠密检索默认 `flat` 精确排序，可选 HNSW。启用稀疏检索时，适配器维护 `term → (id, weight)` 倒排，按 `(term, id)` 找候选；不单独保留这张派生表的 SQL。
- 调度和去重：Watch 用 `(service_name, enabled, next_run_at)` 查到期项。需要去重的 Task 在活跃期写入 `active_business_key`，由 `(service_name, active_business_key)` 保证唯一，到终态置空后可发起下一次任务。执行事件按 `(service_name, task_id, seq)` 回看。
- 历史：Compile Run 用 `(config_id, created_at, task_id)` 分页；文件用 `(service_name, account, branch, path, id DESC)` 查该路径的变更记录。

## JSON Payload

只列与检索、刷新和增量编译有关的字段。任务的 `meta` / `result` 随 `task_type` 变化；`auth` 属于私有执行上下文。

```ts
/** context.sparse_vector：词项到非负权重。 */
type SparseVector = Record<string, number>

/** ov_watch_tasks.payload：以 Git 来源为例。 */
interface WatchPayload {
  path: string
  to_uri?: string | null
  source_checkpoint?: { kind: 'git'; head_sha: string; instruction: string } | null
}

/** ov_compile_configs.progress：下一次增量编译的基线。 */
interface CompileProgress {
  source_commit?: string
  processed_roots?: string[]
}

/** ov_compile_runs.params：本次运行冻结的公开输入。 */
interface CompileRunParams {
  from: string[]
  to: string
  skill: string
  instruction: string | null
  args: Record<string, unknown>
}

/** ov_compile_runs.result：常见产物变更计数。 */
interface CompileResult {
  created?: number
  updated?: number
  deleted?: number
}
```

- 参考：[Accounts](https://docs.openviking.ai/en/getting-started/18-accounts) · [ACL](https://docs.openviking.ai/en/concepts/15-acl) · [Watch](https://docs.openviking.ai/en/api/15-watches) · [Tasks](https://docs.openviking.ai/en/api/17-tasks) · [Compile](https://docs.openviking.ai/en/getting-started/13-compile) · [pgvector](https://docs.openviking.ai/en/guides/25-pgvector)
