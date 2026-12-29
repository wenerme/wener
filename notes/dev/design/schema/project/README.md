---
title: Project Schema
tags:
  - Design
---

# Project

一次档案移交可以有多批扫描件、数次抽取和几十个待核对的 Case。每个 Case 都能独立结案，但移交时要一起查缺件、核对结果、交接责任。用一个 [Project](./project.pg.sql) 标识这次移交，换负责人、换工作目录都不改变项目归属。

## 什么时候需要 Project

- [Tenant](../tenant/README.md) 决定数据隔离范围；[Team](../team/README.md) 组织人；Project 组织围绕同一目标的工作；[Workspace](../workspace/README.md) 定位文件和执行环境。
- [Case](../../agent/context/case.md) 跟踪一件事的进展、证据和结束条件。排查一次复杂故障可以只有一个 Case；若后续拆出扩容、告警治理、压测验收等各自能结案的事项，才考虑建一个可靠性改造项目。
- 判断依据是**多件事是否需要共同管理**。只想按「OCR」筛选，用标签；只有前后依赖，用 Case 关系；要按同一目标分配权限、汇总进度或整批交接时，Project 才有独立价值。

## 项目树

[Project](./project.pg.sql) 是租户内的树节点。`parent_id` 为空表示根节点，一个租户可有多棵树。根和中间节点也能直接挂 Case，不要求把工作全放在叶子上。

```text
档案移交                    直接挂：验收口径确认
├── 第一批                  直接挂：补扫缺页
└── 第二批                  直接挂：目录核对
```

- 查「档案移交」本级只返回验收口径确认；查整棵子树时，先递归取得含自身的节点，再按各 Case 的可见性汇总。子项目不复制父级的成员、ACL 或状态。
- 移动子树只改根节点的 `parent_id`。复合外键限制同租户，`CHECK` 排除自指。服务在租户内串行化改树操作，检查移出、移入权限及目标祖先链，拒绝挂到自己的后代下。移动不重写 Case 的 `project_id`。
- 归档只影响当前节点。软删除前先移走未删除的子项目及直接挂载的事项，避免留下不可达的节点。要整树归档时显式选择范围。

## Project Scope

- `key` 是租户内稳定标识，改标题、归档或软删除都不释放。`owner` 表示归属主体，项目负责人、具体 Case 的执行人可以不同。
- 每个对象最多一个主项目。可独立存在的对象允许 `project_id` 为空；专属项目的对象才用 `NOT NULL`。跨项目引用不改变主归属，也不授予访问权。
- [EDMS](../edms/README.md) 中，档案库决定著录规则，项目可以表示一次加工或移交。若同一份档案反复参加不同批次，把 `project_id` 放到各次加工记录上，不反复改档案主归属。OCR、导入模板等配置留在 EDMS。

以 [Case](../case/README.md) 为例，[cases](../case/cases.pg.sql) 用可空的 `project_id` 和 `(tid, project_id)` 复合外键引用项目，不要求先创建默认项目。

- 复合外键防止串租户。`project_id is null` 只表示未归入项目，仍受原有租户和对象权限约束。查询「全部可见」与「未归项目」要分开。
- Case 从 A 移到 B 时，校验移出和移入权限、目标项目状态，记录变更并重新计算项目授权。Case ID、父子关系和历史执行记录不随之改写。
- `Active` 接受新工作，`Disabled` 暂停接入，`Archived` 保留历史供查阅。服务写入时检查项目状态和软删除标记；外键只保证引用存在。归档不自动关闭 Case，也不取消执行中的任务。

## 成员与授权

- [project_member](./project_member.pg.sql) 记录直接参与项目的 `User`、`Team` 或 `ServiceAccount`。`Lead` 负责协调，`Member` 参与工作，两者都是协作角色。项目归属看 `owner`，具体事项由谁处理看 `assignee_id`。
- `left_at` 为空表示当前参与，退出时填实际退出时间，重新加入另建记录。团队加入只记一行，按需展开当前团队成员；个人又直接加入时，名单展示去重，退出个人身份不移除团队关系。
- 授权复用 [Entity ACL](../rbac/entity_access_control.pg.sql)，目标为 `Project` 和项目 ID。服务校验主体在该租户内有效。入组不自动授权，退组也不能代替撤销独立授权；若产品要求联动，明确处理两种关系。

`project_id` 只表达归属。若要让项目读者读取普通 Case，必须在 Case 的授权策略中明确这条继承规则。受限 Case 可要求单独授权；列表、详情、搜索和统计使用相同的可见范围。只允许读项目概况时，不能从未结案数量推断出隐藏 Case。

## 理论与实践

- [Lundin & Söderholm, A theory of the temporary organization](https://doi.org/10.1016/0956-5221%2895%2900036-U)（1995）用 Time、Task、Team、Transition 描述临时组织。以移交为例，分别对应移交窗口、核对任务、参与人员和从待整理到可接收的变化。一个常设团队可以同时参与多个项目。
- [PMI 对项目的定义](https://www.pmi.org/about/what-is-a-project)强调临时性和独特成果。[Google Cloud 资源层次](https://cloud.google.com/resource-manager/docs/cloud-platform-resource-hierarchy)中的 Project 也可长期组织资源和权限。这里采用后者的资源范围语义，不强制截止日期、里程碑或交付阶段。
- [Case Management / CMMN](../../../theory/case-management/README.md) 解释单个事项如何随证据和事件推进，不要求 Case 必须隶属 Project。可选主项目是这里的建模选择。
- [Casbin RBAC with Domains](https://casbin.org/docs/rbac-with-domains/) 说明同一主体可以在不同范围承担不同角色；[OpenFGA Parent-Child Objects](https://openfga.dev/docs/modeling/parent-child) 说明如何显式定义从父对象到子对象的权限推导。项目内角色与资源继承是两个独立决定。
