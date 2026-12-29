---
title: 安全行为速查
---

# 安全行为速查

按机制记录可观察的事实：**输出什么、不输出什么、取决于什么、谁能取得输出**。机制本身的行为与部署中的可达性、授权和实际风险分别判断，后者见[威胁建模](./security-threat.md)。

## Go pprof

| 接口或产物 | 会输出什么 | 不能据此推出什么 |
| --- | --- | --- |
| `/debug/pprof/cmdline` | 运行中进程的命令行参数，以 NUL 分隔。作为启动参数传入的敏感值也可能出现在响应里。 | 不是环境变量列表；这不等于命令行响应不含凭据。 |
| `/debug/pprof/heap` | 堆分配采样，包含分配位置与大小等统计。 | 不是原始堆内存转储；函数名、源码路径等仍可能是敏感信息。 |
| Go runtime 的 heap dump | 堆及堆中对象的描述，是与 heap profile 不同的诊断产物。 | 不是完整进程内存的同义词；也不能当成仅有采样统计的 profile 分享。 |

做 Go 或 Host 审计时，分开记录端点是否注册、实际监听与网络可达范围、访问授权以及采集产物的保存范围。只核对了输出格式，不等于核对了生产环境的访问控制。

- **攻击面收缩**：生产环境不注册 pprof，会移除这组诊断入口；只监听 loopback，则缩小网络可达范围。后者不区分同一网络命名空间内的调用者，不能当作本地主体之间的权限边界。
- **安全边界**：如果要求只有授权的运维主体能读取 profile，就要有执行该策略的授权机制，并验证所有可达路径都经过它。减少入口和强制授权可以同时做；只做到前者，不能声称已经实现后者。

## Memory Credential Discovery {#memory-credential-discovery}

- **Memory Credential Discovery - 内存中的凭据发现**：这里指防御性调查中，判断已经合法取得的内存诊断产物是否含有密码、Token、密钥等秘密材料。可以理解为**对已有内存转储做 Secret Scanning**；这是描述性叫法，不是统一的标准分类。
- **Memory Dump - 内存转储** 是诊断产物；**Credential Dumping - 凭据转储** 描述获取凭据的行为；**Secret Scanning - 秘密扫描** 是检查既有产物中是否有敏感值。生成诊断产物、发现敏感值、证实凭据被使用，是三件不同的事。
- 审计记录只写产物类型、来源与范围、是否发现敏感材料、受影响凭据类别和处置状态，不回显凭据原值。发现疑似有效凭据时，限制产物访问并按事件流程核实、吊销或轮换；扫描无发现只说明在这份产物和检测范围内未见，不等于进程未持有凭据。

## 参考

- [Go `net/http/pprof`](https://pkg.go.dev/net/http/pprof) - HTTP 诊断接口与 `Cmdline` 行为
- [Go `runtime/pprof`](https://pkg.go.dev/runtime/pprof#hdr-Heap_profile) - 堆分配采样的含义
- [Go `runtime/debug`](https://pkg.go.dev/runtime/debug#WriteHeapDump) - heap dump 的内容范围
- [OWASP - Attack Surface Analysis](https://cheatsheetseries.owasp.org/cheatsheets/Attack_Surface_Analysis_Cheat_Sheet.html) - 识别入口、主体与可收缩的暴露范围
