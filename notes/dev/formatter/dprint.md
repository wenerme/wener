---
title: dprint
tags:
  - Formatter
  - Rust
  - Wasm
---

# dprint

- [dprint/dprint](https://github.com/dprint/dprint)
  - MIT, Rust
  - 可插拔、可配置的统一代码格式化平台，通过 Wasm 插件（沙箱运行）和进程插件统一调度多语言格式化器
- 参考
  - [官网与文档](https://dprint.dev/)
  - [Plugins](https://dprint.dev/plugins/)
  - [Configuration](https://dprint.dev/config/)
  - [CLI](https://dprint.dev/cli/)

## 安装与常用命令

```bash
brew install dprint # macOS Brew
# npm / mise / curl
npm install -D dprint
mise use dprint
curl -fsSL https://dprint.dev/install.sh | sh

# 初始化配置与插件管理
dprint init
dprint add typescript json markdown
dprint add g-plane/pretty_yaml
dprint add g-plane/malva
dprint add g-plane/markup_fmt
dprint config update

# 格式化与检查
dprint fmt
dprint check

# 仅格式化 git 暂存区（>= 0.47）或工作区改动文件（>= 0.55）
dprint fmt --staged
dprint fmt --dirty

# 查看插件解析结果 / 升级 CLI
dprint output-resolved-config
dprint upgrade
```

## dprint.json

`plugins` 数组顺序决定同一扩展名的匹配优先级，支持 `npm:` specifier、URL 或本地 `.wasm` 路径。

```jsonc title="dprint.json"
{
  "lineWidth": 120,
  "indentWidth": 2,
  "typescript": {
    "quoteStyle": "preferSingle",
    "semiColons": "prefer",
  },
  "json": {
    "indentWidth": 2,
  },
  "markdown": {
    "textWrap": "maintain",
  },
  "yaml": {
    "indentBlockSequenceInMap": false,
  },
  "excludes": ["**/node_modules", "**/*-lock.json", "**/pnpm-lock.yaml"],
  "plugins": [
    "npm:@dprint/typescript@0.101.0",
    "npm:@dprint/json@0.26.0",
    "npm:@dprint/markdown@0.29.1",
    "https://plugins.dprint.dev/g-plane/pretty_yaml-v0.6.0.wasm",
  ],
}
```

## 常用插件

| 类型         | 插件                                                                                    | 覆盖格式                                      | 说明                                                                                 |
| ------------ | --------------------------------------------------------------------------------------- | --------------------------------------------- | ------------------------------------------------------------------------------------ |
| 官方 Wasm    | `typescript` / `json` / `markdown` / `toml` / `dockerfile` / `sql` / `jupyter`          | TS/JS、JSON、MD、TOML、Dockerfile、SQL、ipynb | `dprint add <name>` 直接添加                                                         |
| 社区 Wasm    | `g-plane/pretty_yaml`                                                                   | YAML                                          | 支持 `indentBlockSequenceInMap: false`（解决 Prettier 无法关闭 sequence 缩进的问题） |
| 社区 Wasm    | `g-plane/malva`                                                                         | CSS / SCSS / Sass / Less                      | 样式表格式化                                                                         |
| 社区 Wasm    | `g-plane/markup_fmt`                                                                    | HTML / Vue / Svelte / Astro                   | 模板与标记语言格式化                                                                 |
| 社区 Wasm    | `g-plane/pretty_graphql`                                                                | GraphQL                                       | GraphQL SDL / Query                                                                  |
| Wrapper Wasm | `biome` / `oxc` / `ruff` / `gofumpt` / `shfmt` / `stylua` / `clang-format` / `prettier` | 多语言桥接                                    | 将现有生态格式化器统一到 `dprint fmt`                                                |

- 默认添加 Wasm 插件不强制写 checksum（Process 插件强制带 checksum），需要锁定时加 `dprint add --checksum`。
- 需要对特定路径覆盖插件映射时，可在插件配置段中使用 `associations`。
