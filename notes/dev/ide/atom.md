---
title: Atom
tags:
  - Legacy
---

# Atom

:::tip

- 已经停止维护 2022-12-15
- Electron 来源于 Atom

:::

- 轻量级
- 跨平台
- 特性完善
- 插件丰富
- 可用于替代一下编辑器作为日常使用
  - vim
  - Emacs
  - Notepad++
  - UltraEdit
- 前往 [官网](https://atom.io/) 下载
- 参考
  - [atom-archive/xray](https://github.com/atom-archive/xray)
    - 基于 Electron 的实验性编辑器，探索 Atom 的后续设计；仓库已归档，GitHub 不再计划推进项目。

## script

可直接执行代码的插件

| Command                    | Mac OS X                            | Linux/Windows               | Notes                                                                         |
| :------------------------- | :---------------------------------- | :-------------------------- | :---------------------------------------------------------------------------- |
| Script: Run                | <kbd>cmd-i</kbd>                    | <kbd>shift-ctrl-b</kbd>     | If text is selected a "Selection Based" is used instead of a "File Based" run |
| Script: Run by Line Number | <kbd>shift-cmd-j</kbd>              | <kbd>shift-ctrl-j</kbd>     | If text is selected the line number will be the last                          |
| Script: Run Options        | <kbd>shift-cmd-i</kbd>              | <kbd>shift-ctrl-alt-o</kbd> | Runs the selection or whole file with the given options                       |
| Script: Run with profile   | <kbd>shift-cmd-k</kbd>              | <kbd>shift-ctrl-alt-b</kbd> | Runs the selection or whole file with the specified profile                   |
| Script: Close View         | <kbd>esc</kbd> or <kbd>ctrl-w</kbd> | <kbd>esc</kbd>              | Closes the script view window                                                 |
| Script: Kill Process       | <kbd>ctrl-c</kbd>                   | <kbd>ctrl-q</kbd>           | Kills the current script process                                              |
