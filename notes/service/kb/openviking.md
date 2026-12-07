---
title: OpenViking
---

# OpenViking

- [volcengine/OpenViking](https://github.com/volcengine/OpenViking)
  - AGPL-3.0（服务端）, Apache-2.0（SDK、CLI）, Python, Rust, C++
  - 面向 Agent 的 Context Database，通过 `viking://` URI 访问参考资料（Resource）、记忆（Memory）和技能（Skill）。
- Agent 可以先读目录摘要（L0）判断相关性，再读概览（L1）选择文件，最后按需读取完整内容（L2）。例如 `viking://resources/` 下的手册既可以按路径浏览，也可以按含义检索。

```bash
# 已连接 OpenViking 服务的 CLI
ov ls viking://resources/
ov find "如何申请退款"
```

## 使用什么数据库？

- [OpenViking SQL Schema](../../dev/design/schema/reference/openviking/README.md)

默认单机部署把数据保存在 `storage.workspace`（默认 `./data`）。正文用本地文件，向量检索用内嵌存储，队列和新工作区的任务记录用 SQLite。单机即可运行这些存储组件。

| 数据                 | 默认存储                                                                                                                           | 可选后端                                               |
| -------------------- | ---------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------ |
| 正文、附件、目录摘要 | `storage.agfs.backend=local`，由 AGFS（Rust 实现名为 RAGFS）读写文件                                                               | `s3` 对象存储、`memory` 内存后端                       |
| 检索记录与索引       | `storage.vectordb.backend=local`，默认集合在 `vectordb/context/`。`store/` 用 LevelDB 保存记录，`index/` 下另存索引快照            | PostgreSQL + pgvector、VikingDB 等                     |
| 后台队列与任务状态   | QueueFS 默认用 SQLite。未指定 `storage.task_store.provider` 时，新工作区用 `task_store/tasks.db`，已有文件式任务库的工作区沿用旧库 | 任务记录可显式选 `file`、`sqlite`、`mysql`、`postgres` |

`find()` 查向量索引，返回匹配的 URI、元数据和摘要。`read(uri)` 通过 VikingFS 从 AGFS 读取正文。记忆记录还会把正文写入索引的 `abstract` 字段（上限 50,000 字节），因此向量库的备份也可能包含可读原文。把正文后端切到 S3 时，向量库仍按 `storage.vectordb` 单独配置。

- **AGFS（Aggregated File System）** 是底层文件系统抽象，当前用进程内的 Rust 实现 RAGFS。上层 VikingFS 处理 `viking://` URI 和访问权限，再把正文、附件、摘要等文件的读写交给 RAGFS。
- **QueueFS** 是挂在 RAGFS 里的消息队列插件。默认挂载在 `/queue`，通过 `enqueue` 投递工作、`dequeue` 领取、`ack` 确认或 `retry` 重试，这些是虚拟控制文件。默认把消息保存到工作区的 `_system/queue/queue.db`。队列回答「还有什么工作待处理」，任务状态和结果在独立的 Task Store 里查。

## NOTES

1. **数据怎么来**
   - Resource：用 `add_resource` 导入文件、网页或代码仓库；需要跟踪外部来源时，用 Watch 定期刷新。
   - Memory：会话提交（`commit`）后，可按策略从消息里抽取事实、偏好或经验，写回记忆。
   - Skill：用 `add_skill` 导入操作说明和配套文件，供 Agent 按需读取和使用。
2. **内部怎么处理**
   - 正常导入：解析 → 按 `viking://` URI 保存文件 → 生成目录摘要和概览 → 计算 embedding → 更新 `context` 检索集合。索引处理可以异步进行，文件已经写入不代表马上能搜到。
   - L0/L1 是目录级文件（`.abstract.md`、`.overview.md`），两层各自可被检索。L2 对应具体文件；普通文本默认用解析后的正文做 embedding，受输入长度限制，也可以配置为优先用摘要。索引行同时记录 URI、层级、账号和权限字段。
   - **Compile 产出知识，建索引让知识可查。** 例如用一个 Skill 把发布手册和故障复盘整理成一篇 FAQ。FAQ 写入目标目录后，仍靠正常的索引流程进入检索。已有文件只需补建向量时，用 `reindex(mode="vectors_only")`，不会重写目录摘要和概览。
3. **数据怎么查**
   - 已知位置就用 `ls()` 浏览或 `read(uri)` 读取。只知道要找什么时，用 `find()` 把问题转成向量，在账号、URI 范围和适用的 ACL 条件内召回。返回 URI、摘要和分数，需要细节再读取正文。
   - L0/L1/L2 是内容与索引的粒度，不是搜索步骤。在允许范围内可以直接命中 L2 文件。`search()` 还可结合会话改写查询，并在配置了 reranker 时重排候选。

### Index Item

`context` 集合的一条记录对应「一个 URI 的一个层级」。以下是核心逻辑字段，省略了时间、计数和后端内部列：

```ts
interface ContextIndexItem {
  id: string;
  uri: string;
  context_type: 'resource' | 'memory' | 'skill';
  level: 0 | 1 | 2;

  /** 当前层级的预览和重排文本，L1 可以直接保存概览。 */
  abstract?: string;
  /** 部分后端保留的检索正文副本，本地向量后端不存。 */
  content?: string;
  vector?: number[];
  sparse_vector?: Record<string, number>;

  account_id: string;
  owner_user_id?: string;
  search_tags?: string[];
  acl_mode?: 'none' | 'inherit' | 'restricted';
  acl_direct_grants?: string[];
  acl_inherited_grants?: string[];

  /** 已保存文件的字节指纹，用于跳过未变内容。 */
  md5?: string;
}
```

- 同一个目录的 L0 和 L1 可以共用 `uri`，但有不同的 `id`。新记录的主键用 `md5(account_id + ":" + seed_uri)`；L0/L1 的 `seed_uri` 带 `.abstract.md` / `.overview.md` 后缀，L2 则用具体文件的 URI。这个主键与记录里的内容指纹 `md5` 用途不同。
- 走 Embedding 队列时，`EmbeddingMsg` 带待计算的输入和记录字段；计算出的稠密或稀疏向量才写进索引记录。查询结果里的 `score` 在召回或重排时计算，不是索引字段。
- 对照：[集合字段](https://github.com/volcengine/OpenViking/blob/1c6953648ab33a9011742fe0aa89b99f2918af2b/openviking/storage/collection_schemas.py#L75) · [ID 生成](https://github.com/volcengine/OpenViking/blob/1c6953648ab33a9011742fe0aa89b99f2918af2b/openviking/storage/vector_ids.py) · [PostgreSQL 表结构](../../dev/design/schema/reference/openviking/context.pg.sql)
