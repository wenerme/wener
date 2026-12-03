---
title: Linter Awesome
tags:
  - Linter
  - Static Analysis
  - Awesome
---

# Linter Awesome

跨语言通用静态检查引擎、安全/文档检查工具及各语言常见 Linter 索引。

## 跨语言通用规则与静态分析

- [ast-grep/ast-grep](https://github.com/ast-grep/ast-grep)
  - MIT, Rust
  - 基于 Tree-sitter 的跨语言 AST 搜索、自定义 YAML Lint 规则与自动化重构引擎
- [semgrep/semgrep](https://github.com/semgrep/semgrep)
  - LGPL-2.1, C
  - 跨语言轻量级静态分析与安全规则引擎（SAST），支持类源码语法编写自定义规则

## 凭据、拼写、文档与链接检查

- [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks)
  - MIT, Go
  - Git 历史与暂存区敏感凭据 / Secret 扫描工具
- [crate-ci/typos](https://github.com/crate-ci/typos)
  - Apache-2.0, Rust
  - 面向代码库的低误报高速拼写检查器
- [streetsidesoftware/cspell](https://github.com/streetsidesoftware/cspell)
  - MIT, TypeScript
  - 支持自定义词典与多文件类型的代码拼写检查工具
- [vale-cli/vale](https://github.com/vale-cli/vale)
  - MIT, Go
  - 可编程的散文与技术文档风格 Linter（Markdown / AsciiDoc / reST / HTML）
- [lycheeverse/lychee](https://github.com/lycheeverse/lychee)
  - Apache-2.0, Rust
  - 异步并发链接检查器，支持 Markdown / HTML / 纯文本中的本地与外部链接
- [DavidAnson/markdownlint](https://github.com/DavidAnson/markdownlint)
  - MIT, JavaScript
  - Markdown 语法与风格规范检查器
- [rvben/rumdl](https://github.com/rvben/rumdl)
  - Rust 编写的高速 Markdown Linter 与 Formatter

## 多语言聚合运行器与 Git Hooks

- [oxsecurity/megalinter](https://github.com/oxsecurity/megalinter)
  - AGPL-3.0, Python
  - 聚合数十种语言与格式 Linter 的 CI 一体化检查容器
- [super-linter/super-linter](https://github.com/super-linter/super-linter)
  - MIT, Shell
  - GitHub 官方维护的多语言 Linter 组合运行器
- [evilmartians/lefthook](https://github.com/evilmartians/lefthook)
  - MIT, Go
  - 高速跨语言 Git Hooks 调度器，适合本地并行跑 Lint 与格式化检查
- [pre-commit/pre-commit](https://github.com/pre-commit/pre-commit)
  - MIT, Python
  - 跨语言提交前检查 Hook 框架

## 按语言常见工具参考

- **JS / TS / CSS**：
  - [oxc-project/oxc](https://github.com/oxc-project/oxc)（MIT, Rust — Oxlint）
  - [biomejs/biome](https://github.com/biomejs/biome)（Apache-2.0, Rust，见 [Biome](../../web/dev/biome.md)）
  - [eslint/eslint](https://github.com/eslint/eslint)（MIT, JavaScript，见 [ESLint](../../web/dev/eslint.md)）
  - [stylelint/stylelint](https://github.com/stylelint/stylelint)（MIT, JavaScript）
- **Python**：[astral-sh/ruff](https://github.com/astral-sh/ruff)（MIT, Rust）
- **Go**：`go vet`、[golangci/golangci-lint](https://github.com/golangci/golangci-lint)（GPL-3.0, Go，见 [golangci-lint](../../languages/go/golangci-lint.md) / [Go Lint](../../languages/go/go-lint.md)）
- **Rust**：`clippy`
- **Shell / Dockerfile / CI / SQL / Protobuf / YAML**：
  - [koalaman/shellcheck](https://github.com/koalaman/shellcheck)（GPL-3.0, Haskell）
  - [hadolint/hadolint](https://github.com/hadolint/hadolint)（GPL-3.0, Haskell）
  - [rhysd/actionlint](https://github.com/rhysd/actionlint)（MIT, Go — GitHub Actions）
  - [sqlfluff/sqlfluff](https://github.com/sqlfluff/sqlfluff)（MIT, Python）
  - [bufbuild/buf](https://github.com/bufbuild/buf)（Apache-2.0, Go — Protobuf）
  - [adrienverge/yamllint](https://github.com/adrienverge/yamllint)（GPL-3.0, Python）
