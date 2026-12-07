---
title: KB Awesome
tags:
  - Awesome
---

# KB Awesome

- 个人 PKM / Wiki 更多见 [Wiki](../wiki/README.md)
- RAG 组件、解析、向量存储与评测见 [RAG](../../ai/dev/rag/README.md)
- Agent 记忆产品与 Benchmark 见 [Agent Memory](../../ai/agent/agent-memory.md)

## 组织 KB / 团队知识库

- [outline/outline](https://github.com/outline/outline)
  - BSL-1.1, TypeScript
  - 现代团队知识库与协作文档，支持 Markdown、SSO、全文搜索与 API
- [BookStackApp/BookStack](https://github.com/BookStackApp/BookStack)
  - MIT, PHP
  - 按书架 / 书 / 章 / 页组织的开源知识库与文档系统
- [docmost/docmost](https://github.com/docmost/docmost)
  - AGPL-3.0, TypeScript
  - 开源实时协作 Wiki 与知识库，支持空间、权限与画板
- [siyuan-note/siyuan](https://github.com/siyuan-note/siyuan)
  - AGPL-3.0, TypeScript
  - 本地优先的块级知识库与个人/团队笔记系统
- 商业
  - Confluence
  - Notion
  - 语雀
  - 飞书知识库

## 企业搜索与 RAG 知识库

- [onyx-dot-app/onyx](https://github.com/onyx-dot-app/onyx)
  - MIT (核心) / Onyx Enterprise License (`ee/`), Python
  - 开源企业搜索与 AI 知识库平台（原 Danswer），支持多数据源连接器与权限感知检索
- [infiniflow/ragflow](https://github.com/infiniflow/ragflow)
  - Apache-2.0, Go
  - 面向复杂文档深度理解的开源 RAG 知识库引擎
- Glean
  - 商业企业搜索与 Work AI 知识平台

## Context Platform / Context Database

面向 Agent 的知识与上下文供给层，一端连接数据目录与业务语义治理，另一端连接 Agent 记忆与分层加载。

- [volcengine/OpenViking](https://github.com/volcengine/OpenViking)
  - AGPL-3.0, Python
  - 面向 AI Agent 的开源 Context Database，通过虚拟文件系统（`viking://`）统一管理 Resource、Memory 与 Skill，支持 L0/L1/L2 分层加载
  - [OpenViking 的内容存储与向量索引](./openviking.md)
- [datahub-project/datahub](https://github.com/datahub-project/datahub)
  - Apache-2.0, Python
  - 元数据与数据目录平台，衍生出面向 AI Agent 的 DataHub Context Platform 与 Context Hub
- [getzep/graphiti](https://github.com/getzep/graphiti)
  - Apache-2.0, Python
  - 面向 AI Agent 的时序知识图谱引擎（Zep Context Lake 底层），按时间线追踪实体与事实变更
- [supermemoryai/supermemory](https://github.com/supermemoryai/supermemory)
  - MIT, TypeScript
  - 面向个人与 Agent 的知识库与记忆层
- 商业 / 云平台
  - [Atlan AI Context Platform](https://atlan.com/ai-context-platform/)
  - [AWS Context](https://aws.amazon.com/data/context/)
  - [Neo4j Context Engine](https://neo4j.com/product/context-engine/)
  - [Microsoft IQ](https://www.microsoft.com/en-us/ai/microsoft-iq)
  - [ServiceNow Context Engine](https://www.servicenow.com/products/context-engine.html)
