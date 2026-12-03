---
title: Formatter
tags:
  - Formatter
---

# Formatter

跨语言与通用代码格式化平台及规范索引。静态检查工具见 [Linter](../linter/README.md)。

- [Formatter Awesome](./formatter-awesome.md) - 跨语言格式化平台、多工具调度器与各语言常见格式化器索引
- [dprint](./dprint.md) - 基于 Rust + Wasm 插件的跨语言代码格式化平台
- [prettier](./prettier.md) - Web / Markdown / JSON / YAML 等多格式通用格式化工具

## 跨语言格式化架构模式

| 模式                 | 代表工具                                 | 特点                                                    |
| -------------------- | ---------------------------------------- | ------------------------------------------------------- |
| Wasm 插件统一引擎    | dprint                                   | 单一二进制并发调度，沙箱化 Wasm 插件，启动与运行极快    |
| 多格式单一实现       | Prettier、Biome、Oxfmt                   | 围绕前端及常见数据/文档格式内置解析与打印引擎           |
| Tree-sitter 通用引擎 | Topiary                                  | 基于 Tree-sitter 语法树与声明式格式化查询适配任意语言   |
| 多格式化器调度器     | treefmt、Spotless、pre-commit / lefthook | 不替代各语言原生格式化器，提供统一配置、缓存与 CLI 入口 |
| 基础空白规范         | EditorConfig (`.editorconfig`)           | 编辑器原生支持的跨语言缩进、换行与字符集基线            |
