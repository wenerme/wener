---
title: Device Schema
tags:
  - Design
---

# Device Schema

参考 MSS、WNS 与 `aichat-console` 的设备与桌面主机实践，用统一抽象覆盖 **IoT 硬件设备**（ESP32 / 网关 / 传感器）与 **受管 OS 主机 / 桌面端节点**（Windows / macOS / Linux），核心同样采用 **Shadow（当前态）+ Command（控制面）+ Event / Telemetry（数据面）** 分离模式。

## 设计思路

- **统一设备身份 + 1:1 运行态状态表 + 可选多实例分离**：
  - `device` 作为稳定的设备身份与期望配置权威源（`config`、`desired_firmware_id`、`association_epoch` 防重绑串台）；
  - `device_state` 作为严格 1:1（`unique (device_id)`）的观测运行态与 Shadow 快照表（`status`、`boot_id`/`booted_at`、`reported`/`snapshot`/`capabilities`、`last_seen_at`），避免高频心跳与上报写放大污染主表 `revision`；
  - 对于一台机器可跑多个客户端/进程会话的 Windows / macOS / Linux 主机，由 `device_instance` 表达受管安装实例、连接态（`connection_state`）、能力就绪度（`capability_state`）与心跳序（`heartbeat_seq`）；简单 IoT 设备则可直接只用 `device` + `device_state`。
- **Command + Event 控制面 / 数据面分离**（对应 [Schema Pattern](../pattern/README.md#cqrs)）：
  - `device_command` 将 **投递生命周期**（`delivery_status`：`Pending` → `Claimed` → `Delivered` / `Failed` / `Expired` / `Cancelled`）与 **设备执行生命周期**（`execution_status`：`Pending` → `Running` → `Succeeded` / `Failed` / `Cancelled`）正交拆分，并内建 `claim_owner` / `claim_token` / `claim_expires_at` 租约与 `(device_id, association_epoch, sequence)` 顺序屏障。
  - `device_event` 是 append-only 的低频事实流（上线、离线、命令回执、告警），支持 `(device_id, source, source_session_id, sequence)` 或 `(device_id, source, source_event_id)` 幂等去重，并可回链 `(device_id, command_id)`。
- **高频遥测独立于事件流**：`device_telemetry_sample` 单独承接高频心跳/健康指标（`uptime_ms`、堆内存、通用 `metrics`），按 `(device_id, boot_generation, request_id)` 去重，避免高频采样冲垮 `device_event` 查询或频繁写放大 `device`。
- **配对与凭证复用 Auth 层**：设备入网配对走 `auth/auth_verification`（challenge）+ `auth/access_token`（`subject_type = 'Device'` / `'ServiceAccount'` 哈希凭证），不在设备主表存明文密钥。

## 表清单

| 表 | 职责 |
| --- | --- |
| `device_firmware` | 固件或桌面 Agent 版本包目录（版本、构建号、升级包与下发配置） |
| `device` | 统一设备注册表与期望配置（`device_type`、`platform`/`os_version`/`arch`、`association_epoch`、`config`） |
| `device_state` | 1:1 观测运行态与 Shadow 快照（`status`、`boot_id`、`reported`/`snapshot`/`capabilities`、`last_seen_at`） |
| `device_instance` | 托管主机/桌面端的安装与连接实例（`install_id`、`connection_id`、`local_session_id`、连接/能力状态与心跳） |
| `device_command` | 控制面命令队列（投递态 + 执行态双状态机、租约认领、幂等键与 epoch 序号） |
| `device_event` | 数据面 append-only 低频事实事件流（含 `raw` 与双重幂等去重） |
| `device_telemetry_sample` | append-only 高频健康/遥测样本（`boot_generation` + `request_id` 幂等去重） |
