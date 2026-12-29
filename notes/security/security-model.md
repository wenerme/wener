---
title: 安全模型
---

# 安全模型

安全结论依赖系统用途、部署、适用假设和对手能力。远程 Shell 在远程开发环境里可以是产品能力；在多租户 Agent 平台里，需要明确它能在哪个 Workspace 运行、能用哪些权限，以及必须与什么隔离。

- **Security Context**：环境、范围和要保护的东西。先区分生产、测试、单租户和共享基础设施；不要把其中一个环境的结论套给另一个。
- **Security Model**：谁可以对什么做什么，哪些约束必须成立，取决于哪些可信组件和假设。这里用的是广义工程描述，不特指 Bell–LaPadula、Biba 一类形式化模型。
- **[Threat Model](./security-threat.md)**：在给定模型下，哪些威胁来源或场景可能使约束失效，以及如何应对。两者可放一份文档；分开描述是为了复用约束，不是规定必须先后交付。

## 从目标到不变量

- **资产**：除数据和设备，也要列能产生影响的权限，如生产部署、数据删除、付款、对外发消息。Agent 没有读取某个凭据的权限，不代表它不能通过受托工具产生高权限效果。
- **目标**：CIA - Confidentiality、Integrity、Availability。按场景补真实性、隔离、可追责性等；不要求每个系统同等优先。例如对账务系统，账务完整性可能比短时可用性更重要。
- **不变量**：把「保护什么」写成可判定的条件，标明主体、资源、适用操作和例外。一个只写「使用 RBAC」的条目是机制，不能替代授权要求。
- **边界和假设**：标明数据、身份、权限在哪些位置被转换，哪些组件需要信任。排除宿主机管理员不等于证明可以抵御宿主机管理员；未验证的假设不能当作已证实事实。
- **信任边界 vs 安全边界**：画出信任域是建模；要声称那里有可依赖的安全边界，还要说明谁被限制、哪些操作被拒绝、由什么机制强制执行，以及证据覆盖哪些入口。

## TCB - 可信计算基 {#tcb}

- **Trust Boundary** 问「信任条件在哪里变化？」；**TCB - Trusted Computing Base** 问「要让这条安全策略成立，哪些硬件、固件和软件机制必须正确执行？」
- 先指定策略，再列依赖。若某个组件失效或被控制就能破坏该约束，且没有独立控制仍能保证约束，就要把它及相关保护机制纳入信任分析。能修改授权决策的管理面也不能漏掉。
- **Trusted 是被依赖，不是已证明可信**。TCB 越小，通常越容易审查和验证；缩小 TCB 要靠实际的权限与隔离，不能只在图上把组件移出去。

## 示例：多租户 Agent Workspace {#workspace-model}

用户可以在自己的 Workspace 执行代码；Workspace 内的代码、Repo、网页和工具返回均按不可信输入处理。平台使用独立的授权执行面和 Credential Broker。

| ID | 不变量 | 验证关注 |
| --- | --- | --- |
| INV-01 | 一个 Workspace 不得未经授权读取或修改另一 Workspace 的数据。 | 查租户与资源归属的授权判定、挂载与隔离配置；在隔离测试中验证两个测试租户的正负授权结果。 |
| INV-02 | Workspace 内部进程不得直接获得平台管理员凭据；Broker 只允许授权的操作范围。 | 核对凭据注入路径、Broker 授权策略及受控环境中的权限边界。 |
| INV-03 | 审批只能授权指定主体对指定目标执行指定操作与参数，在授权有效期及批准次数内生效。 | 审查批准与执行的绑定、有效期和状态变化，覆盖正常执行、过期、参数变化及重复请求的预期结果。 |

对 `INV-01`（租户隔离），TCB 的一部分是宿主机内核、实际执行隔离的运行时和租户授权检查；对 `INV-03`（审批绑定），则要看审批状态和执行前授权检查由哪些组件维护。租户工作负载和模型输出不应成为约束成立所依赖的可信机制。如果宿主机管理员也在防御范围，不能再用管理员可更改的配置单独证明隔离。[对应威胁场景](./security-threat.md#workspace-scenario)。

## 最小记录

| 字段 | 应写清什么 |
| --- | --- |
| System & Scope | 系统、部署、版本或日期、纳入和不纳入的范围。 |
| Assets & Objectives | 有价值的对象、损害后果、优先保护的属性。 |
| Principals & Authority | 主体、有效权限、委托，以及权限在哪里判断。 |
| Trust Boundaries | 主要数据流、控制流、跨信任域的位置和验证责任。 |
| TCB | 按关键不变量列出必须信任的执行机制及其管理权限；记录它们的验证依据。 |
| Invariants | 用稳定 ID 记录必须成立的约束，方便关联场景和证据。 |
| Adversaries & Assumptions | 对手初始能力、明确不考虑的情况、需确认的信任假设；假设附状态和验证来源。 |
| Controls & Evidence | 约束由哪些控制支持，如何验证，结果覆盖到哪；未验证项明确标注。 |

## 验证与保证

- **Claim → Argument → Evidence**：先说明要相信的属性，再说明证据为何能支持它。代码审阅、部署配置、测试结果各覆盖不同范围；单看中间件存在，不能推断所有入口都经过它。
- **证据需绑定范围**：记录环境、版本或提交、覆盖条件和日期。隔离测试通过不自动说明生产部署配置相同。
- **结果状态**：`Verified` - 指定范围内证据支持；`Failed` - 已证实不满足；`Partial` - 仅部分覆盖；`Unknown` - 证据不足；`Not Applicable` - 在明确范围内不适用。扫描没报问题不等于 `Verified`。
- **重新核对条件**：租户或权限模型、Sandbox、工具与执行面、部署拓扑变化时，回查受影响的不变量、信任假设和验证记录；原证据可能失去适用性。

## 参考

- [NIST SP 800-160 Vol. 1 Rev. 1 - Engineering Trustworthy Secure Systems](https://csrc.nist.gov/pubs/sp/800/160/v1/r1/final)
- [NIST CSRC - Assurance Case](https://csrc.nist.gov/glossary/term/assurance_case)
- [NIST CSRC - Trusted Computing Base](https://csrc.nist.gov/glossary/term/trusted_computing_base)
- [Microsoft - Windows Security Servicing Criteria](https://www.microsoft.com/en-us/msrc/windows-security-servicing-criteria) - 区分安全边界与仅用于缓解风险的机制
