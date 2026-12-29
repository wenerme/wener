---
title: 威胁
---

# 威胁

## 威胁建模

基于系统表示，判断哪些安全或隐私问题可能发生、如何处置，以及处置有没有足够证据。[安全模型](./security-model.md)记录系统允许什么和必须保证什么；威胁建模检查在特定环境和对手能力下，这些约束可能怎样失效。

| 问题 | 最小产物 |
| --- | --- |
| 我们在分析什么？ | 部署和范围、资产与不变量、主体、信任边界及主要数据或控制流。 |
| 可能出什么问题？ | 威胁来源、初始能力、可接触的边界、场景、前提和可能影响。 |
| 打算怎么应对？ | 按风险排序；记录已有控制、拟做措施、负责人以及剩余风险。 |
| 怎么知道做得够不够？ | 能反驳或支持安全主张的验证结果、覆盖范围和未确认项。 |

这四个问题可以反复走。新 API、新租户类型、工具权限变化、部署可达性变化、漏洞披露或事件复盘，都可能要求更新场景、风险和证据。

## 攻击者与攻击面

- **Adversary Model** 从初始能力开始：匿名调用者能访问公网入口；普通租户能控制自己的输入和 Workspace；被攻陷的工作负载拥有该工作负载的权限。是否能到达内网、使用本地身份或影响其他主体，要按部署分别确认。
- **Threat Source** 不限于对手。配置错误、操作失误、依赖故障也可能损害可用性或完整性；这些情形不需要虚构攻击者。
- **Attack Surface** 按主体和信任边界清点，不只列端口。HTTP、WebSocket、消息消费者、上传、管理接口、构建依赖、Agent 的 Tool Call 与 Tool Result 都可能跨边界。记数据和命令的入口及出口，以及哪个组件负责授权或验证。
- 用 DFD - Data Flow Diagram 或等效的表格，把主体、进程、存储和跨边界流标出来。**STRIDE** 可用来逐项提问：Spoofing - 伪造、Tampering - 篡改、Repudiation - 抵赖、Information Disclosure - 信息泄露、Denial of Service - 拒绝服务、Elevation of Privilege - 权限提升。它是分类检查，不保证覆盖所有场景。

## 示例：跨租户 Workspace 访问 {#workspace-scenario}

与[安全模型中的 INV-01](./security-model.md#workspace-model)对应。以下是待验证的场景记录，不是漏洞结论。

```yaml
id: THREAT-01
asset: tenant-workspace-data
invariant: INV-01
source: authenticated-tenant
initial_authority: own-workspace-only
surface: workspace-resource-access
precondition: authorization-or-isolation-does-not-enforce-tenant-boundary
impact: cross-tenant-data-disclosure-or-modification
controls:
  - resource-authorization
  - workspace-isolation
verification:
  status: unknown
  expected: authorized-own-tenant-access-succeeds-and-cross-tenant-access-is-denied
```

这里只把跨租户访问列为可能的损害。验证时用隔离环境中的两个测试租户检查授权矩阵和实际隔离配置：既要看到正例通过，也要看到负例被拒绝；生产配置能否复用这份证据另行确认。

## 风险与处置

- 先判断场景是否适用于本系统，再记录资产影响、可达性、前提、现有控制、发生可能性和不确定性。专用服务器、共享开发机和多租户 Agent Host 不应共用同一张优先级表。
- CVSS Base Score 衡量技术严重度，不是部署风险。严格隔离环境中的高分漏洞未必比生产账务中未编号的跨租户授权缺陷更急；具体优先级取决于证据。
- **Finding 是证据入口，Risk 是处置对象**。多个发现可以支持同一风险；可修复、降低、规避、转移或由有权责任人接受剩余风险。不要用「已开工单」代替处置结论。

## 分类和参考体系

| 对象 | 用途 |
| --- | --- |
| STRIDE | 产生威胁场景时用的分类问题。 |
| [CAPEC](https://capec.mitre.org/about/index.html) | 可复用的攻击模式；场景仍要结合本系统。 |
| [CWE](https://cwe.mitre.org/about/index.html)、[CVE](./cve/README.md) | 弱点分类与具体漏洞标识；两者不能互换。 |
| [MITRE ATT&CK](https://attack.mitre.org/) | 基于真实观察的对手战术与技术，可辅助对照检测覆盖。 |
| [OWASP ASVS](https://asvs.owasp.org/) | Web 应用技术安全控制的验证要求，不替代系统自己的不变量。 |
| [FIRST CVSS](https://www.first.org/cvss/v4.0/user-guide)、[NIST SP 800-30 Rev. 1](https://csrc.nist.gov/pubs/sp/800/30/r1/final) | 分别用于描述漏洞严重度、组织实际风险评估。 |

## WEB

- SQL Injection
- XSS - Cross Site Scripting
- CSRF - Cross Site Request Forgery
- IDOR - Insecure Direct Object Reference
  - 缺少对象级授权检查，导致其他主体的资源可被未经授权地访问。
- RCE - Remote Code Execution
- SSRF - Server-Side Request Forgery
- Hash Collision DoS - 哈希碰撞拒绝服务攻击
  - Hashtable DoS
- bcrypt DoS
  - CAPTCHA PoW

## 参考

- [Threat Modeling Manifesto](https://www.threatmodelingmanifesto.org/)
- [OWASP - Threat Modeling in Practice](https://devguide.owasp.org/en/04-design/01-threat-modeling/07-practical-threat-modeling/)
- [OWASP - Threat Modeling Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html)
- [OWASP - Attack Surface Analysis](https://cheatsheetseries.owasp.org/cheatsheets/Attack_Surface_Analysis_Cheat_Sheet.html)
- [Microsoft - STRIDE](https://learn.microsoft.com/en-us/azure/security/develop/threat-modeling-tool-threats)
- [NIST CSRC - Threat Source](https://csrc.nist.gov/glossary/term/threat_source)
- [Threat model](https://en.wikipedia.org/wiki/Threat_model)
  - https://kamus.soluto.io/docs/threatmodeling/threats_controls/
- https://owasp.org/www-community/Threat_Modeling
- https://owasp.org/www-community/Threat_Modeling_Process
- https://www.microsoft.com/en-us/securityengineering/sdl/threatmodeling
