---
title: Sandbox Glossary
tags:
  - Glossary
---

# Sandbox Glossary

## 执行与授权

| 术语                         | 在执行隔离中的含义                                                                        |
| ---------------------------- | ----------------------------------------------------------------------------------------- |
| Workload                     | 交给运行时的代码和输入，例如一次构建或一次 Agent 工具调用；一次执行可包含多个进程。       |
| Workspace                    | 有独立归属和授权的工作内容。它可以跨多次执行保留，不等于每次执行的隔离边界。              |
| Sandbox                      | 限制负载可用能力的执行环境。一次运行使用哪个实例，与数据属于哪个工作区是两个问题。        |
| Runtime                      | 实际装配和执行 Sandbox 的后端，落实策略并报告运行状态。                                   |
| Sandbox Profile              | 一组可复用的执行限制，例如挂载、网络和资源上限。声明策略不等于后端已施加限制。            |
| Trust Boundary               | 身份、权限或信任假设发生变化的位置。如宿主不信任 Guest 的输入，Guest 却依赖宿主执行隔离。 |
| TCB - Trusted Computing Base | 为了使一条安全约束成立，必须可信的组件集合。文件隔离和出站授权可能依赖不同组件。          |
| Egress / Ingress             | 从负载边界向外发起 / 从外部进入负载边界的通信。仅限制直接连接时，还要另查代理代办的动作。 |
| Artifact                     | 经过收集、校验并登记为可交付的输出。临时文件和已发布产物不是同一回事。                    |

## 隔离机制 {#isolation-mechanisms}

| 术语                               | 控制什么 / 不等于什么                                                                                    |
| ---------------------------------- | -------------------------------------------------------------------------------------------------------- |
| [Namespace][namespace]             | Linux 资源视图，例如进程、挂载、网络。每类 namespace 只隔离对应资源，不是完整安全策略。                  |
| [cgroup][cgroup]                   | Linux 进程分组和资源计量、分配与限制。不决定文件可以被谁读取。                                           |
| [seccomp][seccomp]                 | 为进程收窄可调用的系统调用范围。不负责完整的文件或网络授权。                                             |
| [LSM][lsm] - Linux Security Module | 内核中的安全检查框架。具体的访问约束由选用的模块与策略提供。                                             |
| [Application Kernel][gvisor]       | 在用户态实现负载所见的内核接口，例如 gVisor。负载的系统调用由它处理，宿主内核仍在信任范围内。            |
| [MicroVM][firecracker]             | 轻量虚拟机，例如由 Firecracker 管理的实例。虚拟机有自己的 Guest 内核，仍需配置可见设备、文件和网络。     |
| [Wasm Runtime][wasmtime]           | 执行 Wasm 模块并限制其内存访问。文件和网络能力由宿主暴露的接口决定，不能把编译为 Wasm 当成自动禁用 I/O。 |

[namespace]: https://man7.org/linux/man-pages/man7/namespaces.7.html
[cgroup]: https://docs.kernel.org/admin-guide/cgroup-v2.html
[seccomp]: https://docs.kernel.org/userspace-api/seccomp_filter.html
[lsm]: https://docs.kernel.org/admin-guide/LSM/index.html
[gvisor]: https://gvisor.dev/docs/architecture_guide/intro/
[firecracker]: https://github.com/firecracker-microvm/firecracker/blob/main/docs/design.md
[wasmtime]: https://docs.wasmtime.dev/security.html
