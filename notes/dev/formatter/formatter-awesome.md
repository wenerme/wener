---
title: Formatter Awesome
tags:
  - Formatter
  - Awesome
---

# Formatter Awesome


- [dprint/dprint](https://github.com/dprint/dprint)
  - MIT, Rust
  - 可插拔的跨语言格式化平台，通过 Wasm 沙箱插件与进程插件统一管理多语言格式化，见 [dprint](./dprint.md)
  - 常用社区 Wasm 插件：
    - [g-plane/pretty_yaml](https://github.com/g-plane/pretty_yaml)（MIT, Rust — YAML，支持 `indentBlockSequenceInMap: false`）
    - [g-plane/malva](https://github.com/g-plane/malva)（MIT, Rust — CSS / SCSS / Sass / Less）
    - [g-plane/markup_fmt](https://github.com/g-plane/markup_fmt)（MIT, Rust — HTML / Vue / Svelte / Astro）
- [prettier/prettier](https://github.com/prettier/prettier)
  - MIT, JavaScript
  - Opinionated 多格式代码格式化工具（JS/TS/CSS/HTML/JSON/YAML/Markdown/GraphQL 及丰富插件生态），见 [prettier](./prettier.md)
- [topiary/topiary](https://github.com/topiary/topiary)
  - MIT, Rust
  - 基于 Tree-sitter 的通用代码格式化引擎，通过声明式规则适配多语言
- [biomejs/biome](https://github.com/biomejs/biome)
  - Apache-2.0, Rust
  - 面向 Web 生态的高性能一体化 Formatter + Linter（JS/TS/JSX/JSON/CSS/GraphQL），见 [Biome](../../web/dev/biome.md)
- [oxc-project/oxc](https://github.com/oxc-project/oxc)
  - MIT, Rust
  - 高性能 Rust Web 工具链（包含 Oxfmt 格式化器与 Oxlint 检查器）

## 多工具统一调度与 Git Hooks

用于大型多语言仓库，把不同语言的原生格式化器收口到统一命令与提交前检查：

- [numtide/treefmt](https://github.com/numtide/treefmt)
  - MIT, Go
  - 单一 CLI 统一调度仓库内所有语言格式化器，支持增量缓存与并行执行
- [diffplug/spotless](https://github.com/diffplug/spotless)
  - Apache-2.0, Java
  - 面向 Gradle / Maven 的多语言构建期格式化插件（Java、Kotlin、SQL、JSON、Markdown、Prettier 等）
- [evilmartians/lefthook](https://github.com/evilmartians/lefthook)
  - MIT, Go
  - 高速跨语言 Git Hooks 管理器，单二进制零运行时依赖
- [pre-commit/pre-commit](https://github.com/pre-commit/pre-commit)
  - MIT, Python
  - 多语言 Git Hook 管理框架，插件生态广泛
- [EditorConfig](https://editorconfig.org/)
  - 跨编辑器、跨语言的基础格式约定（`indent_style`、`indent_size`、`end_of_line`、`insert_final_newline`）

## 按语言常见工具参考

- **Go**：`gofmt`（内置）、[mvdan/gofumpt](https://github.com/mvdan/gofumpt)（BSD-3-Clause, Go，更严格的 `gofmt` 超集）
- **Python**：[astral-sh/ruff](https://github.com/astral-sh/ruff)（MIT, Rust，`ruff format`）
- **Rust**：`rustfmt`（官方工具链内置）
- **C / C++ / ObjC / Protobuf**：`clang-format`
- **Shell**：[mvdan/sh](https://github.com/mvdan/sh)（BSD-3-Clause, Go，包含 `shfmt`）
- **YAML / TOML / SQL / Lua**：
  - [google/yamlfmt](https://github.com/google/yamlfmt)（Apache-2.0, Go — 可配置 YAML 格式化器）
  - [tamasfe/taplo](https://github.com/tamasfe/taplo)（MIT, Rust — TOML Formatter / LSP / Validator）
  - [sqlfluff/sqlfluff](https://github.com/sqlfluff/sqlfluff)（MIT, Python — 多方言 SQL Formatter / Linter）
  - [JohnnyMorganz/StyLua](https://github.com/JohnnyMorganz/StyLua)（MPL-2.0, Rust — Lua / Luau 格式化器）
