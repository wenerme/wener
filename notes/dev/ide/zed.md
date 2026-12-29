---
title: zed
---

# zed


:::caution

- 目前不支持 project name https://github.com/zed-industries/zed/discussions/50832

:::

- inline_completion_provider

## 自定义代码折叠

- `custom-code-folding` 扩展通过 LSP `textDocument/foldingRange` 提供注释标记和正则匹配的折叠区间，支持嵌套区域。
- 设置 `"document_folding_ranges": "on"` 启用 LSP 提供的折叠区间，自定义正则放在该语言服务的 `initialization_options`。
- 参考
  - [tomchor/zed-custom-code-folding](https://github.com/tomchor/zed-custom-code-folding)
    - MIT, Rust
    - Zed 的自定义折叠扩展及语言服务。
  - [zed-industries/extensions#6719](https://github.com/zed-industries/extensions/pull/6719)
