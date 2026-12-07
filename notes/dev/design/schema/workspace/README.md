---
title: Workspace Schema
tags:
  - Design
---

# Workspace Schema

| table                             | for                              |
| --------------------------------- | -------------------------------- |
| [`workspace`](./workspace.pg.sql) | 工作区身份、归属、父级目录、后端绑定与当前可用状态 |

`path` 是相对路径。有 `parent_id` 时，相对父工作区的根目录；没有父级时，相对后端授权根。`NULL` 表示使用该基准目录本身。例如父级 `path = 'projects'`，子级 `path = 'demo'`，子级解析到 `projects/demo`。

子工作区使用父级后端。服务校验同一 owner、后端绑定一致、防止循环，以及实际目录是否仍在授权范围内；`check_path` 只校验格式。

- `Virtual`（默认）：使用虚拟文件系统和命令解释器，例如 S3 + Just Bash；不为工作区启动实际进程环境。
- `Cloud`：平台托管的 sandbox，提供真实文件系统和进程执行。使用云存储本身不算 `Cloud`。
- `Remote`：通过 `host_id` 绑定受管设备（`device.id`），可见性限定为 `Private`。
- `state`、`state_reason`、`last_checked_at` 和 `runtime` 保存系统观测到的工作区可用性。`Ready` 不表示已有进程在运行。主机连接和心跳仍由 `device` / `device_instance` 负责。

文件、版本和 Wiki 内容由 Workspace 文件服务管理。临时工作区的生命周期留给具体实现。
