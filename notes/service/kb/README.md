---
title: KB
---

# Knowledge Base

- KB - Knowledge Base - 知识库
- [Awesome](./kb-awesome.md)
- [FAQ](./kb-faq.md)
- [OpenViking](./openviking.md) - Agent 知识库的内容存储与检索
- 相关
  - [Wiki / PKM](../wiki/README.md)
  - [EDMS / 档案管理](../edms/README.md)
  - [Document](../document/README.md)
  - [RAG](../../ai/dev/rag/README.md)
  - [Agent Memory](../../ai/agent/agent-memory.md)
  - [AGENTS.md](../../ai/dev/memory.md)

## 演进与分类

KB 按服务对象（个人 / 组织 / Agent）与载体形态，可以拆成四层：

| 形态                                | 典型对象    | 主要特征                                                                                                               | 代表                                                                                |
| ----------------------------------- | ----------- | ---------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| 个人 KB（PKM）                      | 个人        | 文件优先、双链、本地离线、个人笔记与剪藏                                                                               | Obsidian、SilverBullet、SiYuan、Logseq                                              |
| 组织 KB / Wiki                      | 团队 / 客户 | 权限、审批、目录树、协作编辑、帮助中心、SOP                                                                            | Confluence、Outline、BookStack、Docmost、Wiki.js、语雀、飞书知识库                  |
| RAG 知识库平台                      | 人 + LLM    | 文档解析、分块、向量/混合检索、多源连接器、权限过滤问答                                                                | Onyx、RAGFlow、Dify、FastGPT                                                        |
| Context Platform / Context Database | Agent 为主  | 统一管理知识（Resource）、记忆（Memory）、技能（Skill）或业务语义/本体，支持分层加载、时序更新、MCP/API 供给与反馈回流 | OpenViking、Zep、DataHub Context Platform、Atlan、AWS Context、Neo4j Context Engine |

## 核心链路

```text
上游内容源（Wiki / EDMS / 代码库 / 业务库 / 工单 / 对话）
  ↓
采集与治理（权限 / 版本 / 所有权 / 去重 / 语义建模）
  ↓
知识与上下文存储（文档库 / 索引 / 知识图谱 / Context Database）
  ↓
检索与装配（Search / RAG / Rerank / 分层加载 L0→L1→L2 / Context Engineering）
  ↓
消费与回流（人查阅 / Agent MCP & Tool 调用 → 纠偏与新经验写回）
```

## 主要问题

- 时效性
- 怎么产出
- 谁来维护
- 价值判断
- 可信度：结论来自原始资料、实际验证，还是个人推测？两份文档说法冲突时，以哪份为准？
- 适用范围：这条经验适用于哪个版本、团队或场景？人或 Agent 单独引用一段时，还能看到前提和例外吗？
- 可发现性：只知道遇到的问题，不知道内部术语或文档标题，能找到答案吗？
- 知识缺口：哪些问题被反复问到却一直没有记录？怎么区分「库里没有」和「有但没找到」？
- 访问权限：谁能看到原文？原文撤权后，搜索结果、摘要和 Agent 回答是否也遵守新权限？
- 纠错：使用者发现答案有误，怎样改到源头，并让引用它的 FAQ、索引和摘要同步更新？
