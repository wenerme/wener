---
title: Device Schema
tags:
  - Design
---

# Device Schema

| field                                      | for                                  |
| ------------------------------------------ | ------------------------------------ |
| `load_1m` / `load_5m` / `load_15m`         | OS 上报的 1、5、15 分钟 load average |
| `memory_total_bytes` / `memory_used_bytes` | 物理内存总量与已用量，单位为字节     |
| `swap_total_bytes` / `swap_used_bytes`     | 交换空间总量与已用量，单位为字节     |
| `metrics_sampled_at`                       | 这份整机指标的采样时间               |

| 表                        | 职责                                                                                                      |
| ------------------------- | --------------------------------------------------------------------------------------------------------- |
| `device_firmware`         | 固件或桌面 Agent 版本包目录（版本、构建号、升级包与下发配置）                                             |
| `device`                  | 设备注册、期望配置、运行态快照与整机指标                                                                  |
| `device_instance`         | 托管主机/桌面端的安装与连接实例（`install_id`、`connection_id`、`local_session_id`、连接/能力状态与心跳） |
| `device_command`          | 控制面命令队列（投递态 + 执行态双状态机、租约认领、幂等键与 epoch 序号）                                  |
| `device_event`            | 数据面 append-only 低频事实事件流（含 `raw` 与双重幂等去重）                                              |
| `device_telemetry_sample` | append-only 高频健康/遥测样本（`boot_generation` + `request_id` 幂等去重）                                |
