---
title: RAG
tags:
  - Awesome
---

# RAG

:::tips

- chunk 一般选择 512, 256, 192
- overlap 25-128

:::

- RAG - Retrieval-Augmented Generation - 检索增强生成
- 检索优化 (Advanced Retrieval) - “如何找得更准？”
  - 混合搜索 (Hybrid Search)
    - Embeding + BM25, Keyword
  - 重排 (Reranking)
    - 对文档进行二次打分和排序
  - 查询转换 (Query Transformations)
    - 先用 LLM 对问题本身进行“加工”
    - 查询重写 (Query Rewriting)：将口语化的、模糊的问题，改写成更适合检索的、包含关键词的精准问题。
    - 子问题生成 (Sub-Query Generation)：将一个复杂问题分解成多个独立的子问题，分别进行检索，然后汇总结果。
    - 假设性文档嵌入 (HyDE)：让 LLM 先“幻想”出一个最可能回答这个问题的“理想文档”，然后用这个幻想出的文档的向量去做检索。
- 索引与数据处理 (Advanced Indexing & Chunking) - “如何存得更好？”
  - 智能分块 (Intelligent Chunking)
    - 语义分块 (Semantic Chunking)
  - 多向量检索 (Multi-Vector Retrieval)
    - 生成多个不同角度的向量
  - 层级式索引 (Hierarchical Indices)
    - 摘要 -> 全文
- 生成阶段增强 (Augmented Generation) - “如何答得更好？”
  - 上下文压缩 (Context Compression)
    - 解决 LLM 长上下文“中间遗忘 (lost in the middle)”的问题
  - 自我修正/反思循环 (Self-Correction / Reflection Loops)
    - 智能体工作流 (Agentic Workflow)
    - 提升 事实准确性 (Faithfulness) 和可靠性
- 评估与可观测性 (Evaluation & Observability) - “如何知道好不好？”
  - 自动化评估框架
    - Faithfulness (忠实度)：答案是否完全基于所提供的上下文。
    - Answer Relevancy (答案相关性)：答案是否直接回应了用户的问题。
    - Context Precision / Recall (上下文精确率/召回率)：检索到的上下文是否相关？是否包含了所有必要的答案信息？
  - LLM-as-a-Judge
- 评估框架
  - RAGAs, ARES, TruLens
- On-Device RAG - 端侧 RAG

## Awesome

- Dify
- FastGPT
- Haystack
  - 显式 pipeline contract
- LlamaIndex
  - 数据、索引和查询策略
- LangChain
  - provider/agent 生态
- Onyx
- Flowise
- DSPy
  - 优化层
- Pathway
- 参考
  - [weaviate/Verba](https://github.com/weaviate/Verba)
    - BSD-3-Clause, Python
    - 基于 Weaviate 的 RAG 问答应用；上游已终止项目并归档，代码可作实现参考。
  - [towhee-io/towhee](https://github.com/towhee-io/towhee)
    - Apache-2.0, Python
    - 用 operator 和 pipeline 处理文本、图像、视频等非结构化数据，可生成 embedding 并构建跨模态检索流程。
    - 上游示例依赖模型和外部 operator；仓库最近推送于 2024 年，使用前需核对依赖兼容性及所选模型许可。
- [chonkie-inc/chonkie](https://github.com/chonkie-inc/chonkie)
  - MIT, Python
  - RAG chunking library
- [yichuan-w/LEANN](https://github.com/yichuan-w/LEANN)
  - MIT, Python
  - vector database, graph-based selective recomputation, high-degree preserving pruning, CSR/Compressed Sparse Row
  - 内置了对 PDF, Markdown, 微信/iMessage 聊天记录、浏览器历史的解析
- GraphRAG
  - lexical + dense + RRF + rerank baseline
- LightRAG
- Graphiti
- KAG
- Parsing/解析
  - Docling
  - PaddleOCR
  - MinerU
  - Marker
- 存储
  - PostgreSQL
  - Qdrant
  - Milvus
  - Vespa
    - 复杂 ranking
- 评测/离线评测
  - Ragas
  - DeepEval
- Benchmark
  - BEIR - 检索
  - MTEB - 检索
  - RAGTruth - hallucination
  - RAGBench - evaluator
  - KILT - provenance
- Trace/在线跟踪/实验
  - Langfuse
  - Opik
  - Phoenix
- Promptfoo

```
Docling / PaddleOCR
-> structured document + page/region provenance
-> PostgreSQL FTS + pgvector / Qdrant
-> lexical + dense + RRF
-> BGE / Qwen3 candidate + reranker
-> thin Haystack / LlamaIndex pipeline
-> Ragas / DeepEval + Langfuse / Opik / Phoenix + Promptfoo
```

## Code RAG

- Code Intelligence RAG
- CodeGraph
- 参考
  - [cocoindex-io/cocoindex](https://github.com/cocoindex-io/cocoindex)
    - Apache-2.0, Rust
    - 增量维护索引；源文件变化时只重新计算受影响的记录，不必重跑整个语料库。

```
repo / commit / worktree
-> syntax
-> symbol identity
-> definition / reference / implementation
-> call / import / type / dependency graph
-> lexical / structural / semantic retrieval
-> freshness-aware context assembly
-> repo@revision:path:span evidence
-> agent reasoning / edit / test
```

## Datasource

- iMessage - ~/Library/Messages/chat.db
  - TCC, Transparency, Consent, and Control
  - 系统设置 -> 隐私与安全性 -> 完全磁盘访问权限
- 微信
  - `~/Library/Containers/com.tencent.xinWeChat/Data/Library/Application Support/com.tencent.xinWeChat/[UserHash]/Message/msg_[Hash].db`
  - SQLCipher3
  - 内存提取 frida/pymem/lldb
  - 工具导出

## Chunk

- https://github.com/philnash/chunkers
  - https://chunkers.vercel.app/
