---
title: Linter
tags:
  - Linter
  - Static Analysis
---

# Linter

跨语言、通用静态代码检查、AST 规则匹配、安全扫描与文档/拼写规范索引。代码格式化平台见 [Formatter](../formatter/README.md)。

- [Linter Awesome](./linter-awesome.md) - 跨语言通用检查引擎、安全/凭据/文本检查工具与各语言常见 Linter 索引

## 通用 Linter 分类

| 维度 | 关注点 | 典型工具 |
| --- | --- | --- |
| 结构化 AST 规则 | 基于 Tree-sitter / 语法树自定义跨语言规则与批量重写 | `ast-grep` |
| 安全与语义分析 | 漏洞模式、污点追踪、跨语言安全基线（SAST） | Semgrep |
| 凭据与敏感信息 | 防止 API Key、Token、私钥提交进仓库 | Gitleaks |
| 文本、拼写与链接 | 源码标识符拼写、文档风格、死链检测 | `typos`、`cspell`、Vale、`lychee` |
| 多语言聚合与 Hook | 在 Monorepo / CI 中统一调度多语言检查器 | MegaLinter、Super-Linter、lefthook、`pre-commit` |
