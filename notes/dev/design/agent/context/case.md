---
title: Case MD
tags:
  - Design
  - Agent
  - Context
---

# Case MD

- 用**声明式、半结构化 Markdown** 表述与维护一个 Case
- 本地以文件为单一事实源
- 脚本可直接交互
- 接入后端系统后可直接同步和索引

---

- 适用范围：SRE 异常与事故跟踪、供应商对账差异、研发/运营长周期事项、Agent 协作交接档案
- 相关：[Case Schema](../../schema/case/README.md) · [Agent Context Design](./README.md) · [Agent Work Tracking](./work-tracking.md) · [Agent Workflow Modeling](./workflow-modeling.md) · [Case Management & Process Mining](../../../theory/case-management/README.md)

## 设计考量

- 目标原则
  - 单一事实
  - 文件优先, 半结构化交互 - 可以做系统同步、分析
  - 现状与流水分离 - 结构化作为跟踪, 内容流水作为维护补充
  - 声明式

```bash
woctl case --help
woctl case push case.md    # 创建, 回填字段
woctl case push case.md    # 更新远程
woctl case pull case.md    # 更新本地
woctl case diff case.md    # 线上对比
woctl case history case.md # 历史变化
woctl case info case.md    # 信息查看
woctl case verify case.md  # 校验
woctl case scan $PWD       # 目录扫描
```

## 布局

- `case/<KEY>.md`
- `case/YYYY-MM-DD-<slug>/README.md`
- `case/<KEY>/<KEY>.md`

## 结构

```ts
interface ICaseRecord {
  id;
  key;
  title;
  summary;
  description;
  content;
}
```

## 文档结构契约

一个标准 Case MD 由四部分组成：**YAML Frontmatter（可编辑区 + 只读系统区）**、**一级标题 + 当前现状正文**、**末尾可写追加区（可选）**、**尾部只读记录快照（可选）**。

```markdown
---
# === 声明式可编辑字段 ===
key: SRE-20261026-003
project: null # 可选，当前租户内的项目 key
title: 网关层 promxy OOMKilled
type: reliability
status: open # open | closed（可选局部扩展 triage / deferred）
close_reason: null # completed | duplicate | not_needed | invalid | wont_fix | cancelled
close_summary: null
priority: medium # urgent | high | medium | low | none（兼容 p0–p3 / 0–4）
assignee: user:alice
labels: [env:prod, promxy]
summary: promxy 10-26 11:00–13:00 OOMKilled 1 次，已自动重启，影响面待核。
next_action: 核查高基数查询并确认是否调整内存限额
exit_criteria: 连续 24h 无 OOM 且内存峰值低于限额 75%
waiting_on: null # 写具体可催对象与交付物
review_at: 2026-10-27T02:00:00Z # 下次复查时间（兼容 next_check）
start_when: null # 延期 / known-issue 必填重开条件
progress_at: 2026-10-26T05:30:00Z
progress_ref: mr:!601 # 实质进展的外部事实指针
evidence: null # 关闭时支持完成条件的证据指针
parent: null
links:
  related: [SRE-20261027-001]
  blocks: []
  blocked_by: []
refs:
  - linear:ENG-1024
  - lark-msg:om_xxx
attributes: # 领域自定义单层属性（按 type schema 校验）
  env: prod
  service: promxy
  reopen_count: 0

# === 以下由系统 / 同步工具维护，手改在 push 时拒绝 ===
id: case_01j...
definition: sre # 未绑定表单时与 attributes_schema_version 一起留空
attributes_schema_version: v1
owner: team:sre # 归属主体，通过独立 transfer 变更
opened_at: 2026-10-26T03:15:00Z
last_activity_at: 2026-10-26T05:30:00Z
revision: 7
base:
  title: 网关层 promxy OOMKilled
  priority: medium
  next_action: 核查高基数查询
---

# 网关层 promxy OOMKilled

## 现象与影响

……

## 根因与当前结论

……

## 追加备注

2026-10-27 02:00 复查：0 次重启，大查询限流规则已合入（!601）。

## 处理记录

<!-- readonly: pulled snapshot -->

- 2026-10-26 13:30 @alice：确认 11:00–13:00 OOM 1 次，关联 ENG-1024
```

### 字段分组与语义

| 分组               | 字段                                                                                 | 核心约束与语义                                                                                                                                                               |
| ------------------ | ------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **身份与分类**     | `key`、`title`、`type`、`definition`、`priority`、`labels`                           | `key` 稳定不变；`title` 与正文首个 `# H1` 保持一致；枚举输出统一小写下划线                                                                                                   |
| **状态与收敛**     | `status`、`close_reason`、`close_summary`、`summary`、`next_action`、`exit_criteria` | 基础状态保持极简（`open` / `closed`）；关闭必写 `close_reason` 与 `close_summary`；接手者先读 `summary` 与 `next_action`                                                     |
| **责任与等待**     | `owner`、`assignee`、`waiting_on`、`review_at`、`start_when`                         | `owner` 是归属主体（人或团队，决定可见性与权限）；`assignee` 是当前执行人；等待用 `waiting_on` + `review_at` 表达；延期 / `known-issue` 必填可判定的 `start_when` 重开条件   |
| **时间与实质进展** | `opened_at`、`last_activity_at`、`progress_at`、`progress_ref`、`evidence`           | 区分**业务开单时间**（`opened_at`）与入库时间；区分**任意活动**（`last_activity_at`）与**实质进展**（`progress_at` 绑定外部事实指针 `progress_ref`），防止机械刷新时间戳     |
| **图关系与引用**   | `parent`、`links`、`refs`                                                            | `links` 只声明本 Case 的出向关系（`related` / `blocks` / `blocked_by` / `duplicate_of`），入向 `backlinks` 由系统生成；`refs` 挂载外部系统锚点（Linear、MR、工单、消息线程） |
| **领域属性**       | `attributes`                                                                         | 仅允许单层扁平键值（string / number / integer / boolean），受 `type` 的版本化 schema 校验，防止塞入深层不可查询嵌套对象                                                      |
| **系统托管区**     | `id`、`revision`、`base`、`updated_at`、`source_managed`、`idempotency_key`          | 注释线以下为只读托管区，手改即报 `readonly-field-modified`；`base` 存上次同步基线，支撑字段级三路合并；未知第三方字段原样透传                                                |

`project` 指向 [Project](../../schema/project/README.md)，同步时按当前租户和项目 key 解析为 `project_id`。未归项目的 Case 可独立存在；指定的项目不存在或无权关联时拒绝写入，不静默转成未归项目。`parent` 只表示 Case 间的父子关系。

### 三段正文规则

- **正文（Description）**：只维护当前成立的背景、影响、根因与结论。结论被推翻时直接修订正文，不在正文里堆流水账。
- **末尾 `## 追加备注`（Writable Append Hook）**：仅位于正文末尾的同名章节生效（写在正文中间只算普通正文）。`push` 时将其提取追加为一条独立处理记录，成功后清空该节；追加备注**不改变 `revision`**，多人/多 Agent 并发写进展零冲突。
- **尾部 `## 处理记录` / `## 评论`（Read-only Snapshot）**：由 `pull --history N` 生成最近 N 条快照。`push` 时忽略该节，并在写回本地文件时原样保留；需要刷新历史时重新 `pull`。

## 声明式同步协议（Scan / Pull / Diff / Push / Import）

| 命令            | 方向        | 语义与关键能力                                                                                                                                       |
| --------------- | ----------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| `scan` / `lint` | 本地只读    | 扫描目录，校验字段、状态机与重复 `key`，派生索引表、逾期列表与 JSON 视图                                                                             |
| `pull`          | 远端 → 本地 | 按 `key` 刷新已有文件，或按条件批量拉取新建；本地有未推改动且远端也变时默认拒绝覆盖（`exit 3`），支持 `--merge`（字段合并）或 `--force`              |
| `diff`          | 双向只读    | 对比 `base` / `local` / `remote`，输出标量字段变化（`旧 → 新`）、集合增删（`+a -b`）、正文 hunk diff 与追加备注预览                                  |
| `push`          | 本地 → 远端 | 先全量生成计划并走服务端 `--dry-run` 预检，**任一文件校验失败或冲突则整批不写**；写入成功后回写只读系统区（`key`、`revision`、`base`、`updated_at`） |
| `import`        | 源仓 → 远端 | 面向存量 Git 仓库的单向幂等导入；导入托管字段标 `source_managed`，防止在远端误改导致双源分裂                                                         |

### 字段级三路合并（3-Way Merge）

`push` 时对每个字段独立比较 `base`（上次拉取快照）、`local`（当前文件）、`remote`（服务端最新值）：

| 比较结果                           | 处理                                                                                                          |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| 仅本地修改                         | 推送本地值                                                                                                    |
| 仅远端修改                         | 不推送，下次 `pull` 获取                                                                                      |
| 本地与远端改了**不同字段**         | 自动 rebase 到远端最新 `revision` 并推送本地字段（标记 `rebased`）                                            |
| 本地与远端把同一字段改成**相同值** | 视为无变化，不报冲突                                                                                          |
| 本地与远端把同一字段改成**不同值** | 报冲突（退出码 3），列出每个冲突字段的 `local` / `remote` 值；需先 `pull --merge` 或显式 `--override <field>` |
| 远端已关闭或重开，同时本地有改动   | 强制报冲突，防止覆盖终态决策                                                                                  |

### 工程安全护栏

- **草稿建单幂等**：新建草稿（无 `key`）必须带 `idempotency_key`（或在同目录保留恢复锁记录），网络超时重试复用原键，杜绝重复建单。
- **写回前并发核验**：`push` 成功后写回本地文件前，核对原文件摘要/修改时间；若推送期间被其他进程改动，不静默覆盖，改为输出 warning 提示重新 `pull --merge`。
- **单文档体积上限**：完整 Markdown 设硬上限（如 2 MiB），超限拒绝截断，逼迫大日志、原始抓包留在 `evidence/` 或 `local/`。
- **稳定退出码契约**：面向 Agent 与脚本统一退出码（`0` 成功/无变更、`1` 权限/不存在/中途失败、`2` 格式或只读字段非法、`3` 冲突需重读、`75` 临时不可用可重试），所有命令提供 `-o json` 结构化输出。

## 领域适配与演进路径

同一套 Case MD 契约通过 `type + attributes` 适配不同工作族，共享一套扫描与同步工具：

| 领域实践            | 布局偏好                                     | 核心 `attributes` 示例                                      | 典型生命周期与校验重点                                                                        |
| ------------------- | -------------------------------------------- | ----------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| **SRE 异常跟踪**    | 目录型 `case/YYYY-MM-DD-<slug>/README.md`    | `env`、`models`、`providers`、`reopen_count`、`watch_until` | 区分 `mitigated` / 留观 `watching` / `known-issue`（必带 `start_when`）；生产验收回执才能闭环 |
| **供应商对账**      | 目录型（附 `evidence/`、`scripts/`、`sql/`） | `supplier`、`period`、`diff_amount`、`currency`、`stage`    | 区分分析完成、已交商务与争议结清；历史 Case 冻结口径，不自动继承新账期规则                    |
| **内容运营 / 研发** | 单文件型或轻量目录型                         | `platform` / `repo`、`publish_url` / `mr_url`               | `progress_ref` 绑定外部链接或 commit；防「审过未发 / 合并未上线」假闭环                       |

### 四步渐进落地（不急着造重系统）

1. **Phase 1 · 纯本地声明式化**：先统一 frontmatter 契约与 `scan / lint`，废除手写索引表与镜像 backlog，所有状态只存 Case MD 一处。
2. **Phase 2 · 派生视图与确定性提醒**：基于 `scan -o json` 自动生成 `--waiting`、`--review-due`、跨 Context 的「等我拍板」汇总视图，供 Meta 与人类直接消费。
3. **Phase 3 · 接入后端同步（`import` / `pull / diff / push`）**：当需要多人协同、Web 检索或跨团队可见时，接入中心化 Case 服务，本地文件平滑升级为声明式工作副本。
4. **Phase 4 · 事件回执与受控执行**：把外部通知线程、审批卡片回执、受控执行审计自动写回 `## 处理记录` 与 `refs` / `attributes`，形成完整闭环。

## 参考

- [Agent Context Design](./README.md) · [Agent Work Tracking](./work-tracking.md) · [Agent Workflow Modeling](./workflow-modeling.md) · [Meta Agent](./meta-agent.md)
- [Design FAQ - Case 的几种含义](../../design-faq.md#case)
- [AI Context Schema](../../schema/ai/context/README.md)
- [Case Management & Process Mining](../../../theory/case-management/README.md)
