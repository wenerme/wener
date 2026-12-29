---
title: Workflow Design
tags:
  - Design
redirects:
  - /notes/dev/design/design-workflow
---

# Workflow Design

Durable Workflow 是通用基础设施。文件入库后等审批再归档，和 Agent 起草后等审批再发送，都需要跨进程等待、恢复和核对外部结果。Workflow 核心不依赖模型或 Agent Session；单次调用和简单后台任务不必经过 Workflow。

- [Workflow Schema](../schema/workflow/README.md) - 定义、版本、Run 和 Effect。
- [Workflow Service](../service/workflow/README.md) - 创建、发布、触发、观察和取消。
- [Task](../schema/task/README.md) / [Subscription](../service/subscription/README.md) - 定时与事件触发。Run 内部的等待由持久引擎负责。

## 定义与版本

| 对象     | 边界                                                                                                                              |
| -------- | --------------------------------------------------------------------------------------------------------------------------------- |
| Workflow | 跨版本不变的入口，保存 `key`、归属和整体启停。                                                                                    |
| Revision | 冻结源码或定义、可执行产物、输入输出和能力清单。发布新版不改变已有 Run。通用 `entity_revision` 可以记录变更，但不作为可执行版本。 |
| Run      | 一次调用，固定 Revision 和执行身份；输入、输出、业务状态、取消请求和引擎句柄都在这里。                                            |
| Effect   | 外部调用的意图和回执，用于去重、重放和对账。不复制引擎的每条 Step 日志。                                                          |

- **Code**：直接表达分支、循环和等待。内建流程可以随应用发布，无需先登记成用户可编辑的 Workflow。
- **Graph**：节点、端口和连线也能定义同一个流程。`if` 对应条件节点，`await` 等审批可对应 Wait 节点；复杂的数据转换可以留在 Code 节点。参考 [n8n Workflow JSON](https://docs.n8n.io/workflows/export-import/) 和 [Code Node](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.code/)。
- 一个 Revision 只冻结一种可编辑源。需要支持 Graph 时再引入带版本的 `source_format`；可以编译成 bundle，也可以由 runner 解释，不要求任意代码与可编辑图双向转换。两者复用 Run / Effect。
- `workflow_run.pg.sql` 是目标结构，不是升级脚本。已有库应按 `run_as_type` 检查 `run_as_id` 在 `users` 或 `service_account` 中是否存在，再通过迁移添加生成列并验证外键。外键生效后，有历史 Run 引用的主体不能直接硬删除。

## 接入 Durable Engine

首版候选是 [Vercel Workflow SDK](../../../service/workflow/vercel-workflow/README.md) + [Postgres World](https://workflow-sdk.dev/worlds/postgres)，采用一个随 Worker 构建的 runner（`'use workflow'`）。启动时只传业务 Run ID；Step 按 Run 读取冻结的产物。业务库用 `(engine_key, engine_run_id)` 映射 SDK Run，World 维护 Step 历史、重试、定时器和恢复点。

- [受理幂等](../schema/pattern/idempotency.md)：先提交业务 Run，再启动引擎。引擎已接收但回执丢失时，用能核对的稳定引擎 ID 或引擎支持的幂等入口恢复；不能只靠业务表的 `idempotency_key` 防止重复启动。
- [版本兼容](https://workflow-sdk.dev/docs/foundations/versioning)：业务 Revision 固定的是用户产物，Worker 部署固定的是 runner 和 Step 代码。升级时要能继续服务旧 Run，或验证新 Worker 能兼容重放。
- **外部结果未知**：引擎 `completed` 可以对应业务 `Unknown`。发出调用但未收到回执时先对账，不直接重做；引擎的 Step 重试不等于外部副作用只执行一次。

## 待探讨

- **先验证一条非 AI 流程**：文件提交 → 等批准 → 归档。Run 等待时发布新版并重启 Worker，验证原 Run 仍用旧版；再模拟启动回执丢失和归档结果未知。
- **Graph 的最小节点集**：调用、条件、等待、子流程是否够用？有循环或分支汇合时，如何稳定定位一次节点调用，保证重放不会拿到上一轮的回执？
- **表单、审批与信号**：审批表单和决定由领域模块保存。Workflow 只记录或引用决定，接收经授权的信号；待确定信号的幂等键、过期策略和可查询状态。

## 术语与业务流程

### Workflow vs Flow

- `Workflow` 在这里指可发布、可执行、有 Run 的流程。低代码产品也常把整个自动化流程叫 `Flow`；`control flow` / `data flow` 则描述控制或数据如何在节点间传递。
- 业务流程可以偏表单、决策和阶段管理，参考 [BPMN](https://www.omg.org/spec/BPMN/)。流程图和阶段字段本身不提供持久执行。

### Stage vs Step

- `Stage` 是业务或展示分段，例如销售的 Qualify / Develop / Propose / Close，或 CI 的 Build / Test / Deploy。一个 Stage 可关联多个串行或并行的 Step。
- `Step` 是引擎实际调度、记录结果和重试的单位。画布上的 `Node` 是定义单位，可能展开为多个 Step，也可能只处理分支。

### Dynamics 365 Customer Engagement

- [Process / Workflow](https://learn.microsoft.com/en-us/power-apps/developer/data-platform/reference/entities/workflow) 保存定义。`PrimaryEntity` 关联实体类型，`FormId` 可关联表单；`CreateStage` / `UpdateStage` / `DeleteStage` 指实体事件管线的触发阶段，不是业务当前阶段。
- [NewProcess](https://learn.microsoft.com/en-us/dynamics365/customerengagement/on-premises/developer/entities/newprocess?view=op-9-1) 是业务流程实例示例。`ActiveStageId`、`ActiveStageStartedOn`、`CompletedOn` 记录进度；`Active` / `Inactive` 是 state，`Active` / `Finished` / `Aborted` 是 status。
- [ProcessStage](https://learn.microsoft.com/en-us/dynamics365/customerengagement/on-premises/developer/entities/processstage?view=op-9-1) 定义阶段，`StageCategory` 是预设分类，`ClientData` 保存客户端数据。旧版相关实体上的阶段列[已弃用](https://learn.microsoft.com/en-us/power-automate/best-practices-entity-attributes)，读取当前阶段应以流程实例为准。

## 参考

- 持久执行：[Durable Function](../../pattern/durable-function.md)、[Temporal](../../../service/workflow/temporal/README.md)、[Cadence](../../../service/workflow/cadence.md)。
- 自动化：[n8n](../../../service/workflow/n8n.md)、[Node-RED](../../../web/framework/nodered.md)。
- 容器与数据流水线：[Argo Workflows](../../../devops/kubernetes/app/argo/workflow/README.md)、[Kubeflow](../../../devops/kubernetes/app/kubeflow.md)。
