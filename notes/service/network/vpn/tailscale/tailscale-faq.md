---
title: Tailscale FAQ
tags:
  - FAQ
---

# Tailscale FAQ

- [Tailscale](./README.md)

## 历史 Issue 状态

2026-12-14 核对。`Closed` 是 GitHub 工单状态，不代表原请求已经实现。

| Issue | GitHub | 现状 |
| --- | --- | --- |
| [tailscale/tailscale#713] - 多账号切换 | Closed | **已实现**。[Fast user switching] 支持保存多个账号和快速切换；CLI 用 `tailscale login` / `tailscale switch`。 |
| [tailscale/tailscale#183] - 同时连接多个 tailnet | Open | **未实现**。[Fast user switching] 一次只有一个活动账号；同一客户端不能同时在多个 tailnet 收发流量。 |
| [tailscale/tailscale#3264] - 将 `tstun` 移到内核 | Open | **未实现**。Linux 已用内核 TUN 接口收发 IP 包，但这不等于把 `tstun` 的包处理逻辑移入内核。 |
| [tailscale/tailscale#426] - Linux 内核 WireGuard 数据面 | Open | **未正式交付**。常规 Linux 客户端仍用用户态 [wireguard-go]；实验性内核模块 [tailscale/tailscale#22267] 仍是未合并的 Draft PR。 |
| [tailscale/tailscale#1543] - MagicDNS 自定义记录 | Open | **未实现**。MagicDNS 不能添加任意记录；自有域名可通过 [Split DNS] 交给自己的 DNS 服务器解析。 |
| [tailscale/tailscale#498] - 开源协调服务器 | Closed | **原请求未实现**。Tailscale 托管的协调服务仍[闭源](https://tailscale.com/opensource)；[Headscale](../headscale/README.md) 是独立维护、可自托管的开源替代。 |
| [tailscale/tailscale#3157] - 在浏览器运行客户端 | Closed | **部分实现**。[SSH Console] 在浏览器中运行 Tailscale 以建立 SSH 会话，仍是 Beta，不是通用 VPN，也不提供此 issue 提到的 VNC / RDP 接入。`tailscale web` 则是[现有客户端的管理界面](https://tailscale.com/docs/features/client/device-web-interface)。 |

[tailscale/tailscale#713]: https://github.com/tailscale/tailscale/issues/713
[tailscale/tailscale#183]: https://github.com/tailscale/tailscale/issues/183
[tailscale/tailscale#3264]: https://github.com/tailscale/tailscale/issues/3264
[tailscale/tailscale#426]: https://github.com/tailscale/tailscale/issues/426
[tailscale/tailscale#1543]: https://github.com/tailscale/tailscale/issues/1543
[tailscale/tailscale#498]: https://github.com/tailscale/tailscale/issues/498
[tailscale/tailscale#3157]: https://github.com/tailscale/tailscale/issues/3157
[tailscale/tailscale#22267]: https://github.com/tailscale/tailscale/pull/22267
[Fast user switching]: https://tailscale.com/docs/features/client/fast-user-switching
[wireguard-go]: https://tailscale.com/blog/more-throughput
[Split DNS]: https://tailscale.com/docs/reference/dns-in-tailscale
[SSH Console]: https://tailscale.com/docs/features/tailscale-ssh/tailscale-ssh-console

## macOS、iOS、Android 能连接自建控制服务吗？

可以，不再只限 CLI。[Headscale](../headscale/README.md) 的现行指引：

- [macOS](https://headscale.net/stable/usage/connect/apple/#macos) - 按住 Option 点击菜单栏图标，`Debug` → `Custom Login Server` → `Add Account...`。
- [iOS](https://headscale.net/stable/usage/connect/apple/#ios) - 登录界面的选项菜单里选择 `Use custom coordination server`。
- [Android](https://headscale.net/stable/usage/connect/android/) - `Settings` → `Accounts` → `Use an alternate server`。

## Tailscale IP 分配后还能改吗？

在官方托管的 tailnet，设备仍会自动获得稳定 IP，但管理员可以修改已有节点的 IPv4 地址，不必删掉节点重加。默认从 `100.64.0.0/10` 分配；可用 [IP pool](https://tailscale.com/docs/reference/ip-pool) 限定其中的子网段，该功能仍标为 Beta。参考 [How Tailscale assigns IP addresses](https://tailscale.com/docs/concepts/ip-and-dns-addresses)。

## derphttp.Client.Recv connect to region 999: tls: first record does not look like a TLS handshake

客户端预期 TLS，却收到了非 TLS 数据。先核对 DERP map 的 `HostName` / `DERPPort`，确认它们指向 HTTPS 监听端口，而不是 derper 的 HTTP 端口；再查证书名和链。

- [derper](https://github.com/tailscale/tailscale/blob/v1.106.5/cmd/derper/derper.go) 在 `-a` 指定的端口为 `443` 或使用 `-certmode=manual` 时启用自身 TLS。非 443 端口也可以用手工证书提供 HTTPS；此时 DERP map 的 `DERPPort` 要跟着改。
- 若由反向代理终止 TLS，客户端连接的是代理的 HTTPS 端口，代理仍须支持 DERP 用的 HTTP Upgrade；普通 HTTP 健康检查成功不代表 DERP 可用。[Custom DERP servers](https://tailscale.com/kb/1118/custom-derp-servers)

## not connected to home DERP region 999

- 先查客户端是否收到包含该 RegionID 的 DERP map；用 `tailscale netcheck` 看客户端测到的区域延迟。自建 DERP 默认需要 HTTP `80/tcp`、HTTPS `443/tcp` 和 STUN `3478/udp`；自定义 HTTPS 或 STUN 端口时核对 DERP map。
- 启用了 `--verify-clients`，还要检查 derper 能否访问同机的 `tailscaled`，以及后者是否识别该客户端。可用官方 [`derpprobe`](https://tailscale.com/kb/1118/custom-derp-servers#monitor-custom-derp-servers) 按 DERP map 验证中继，不只检查 STUN。

## tsweb.AllowDebugAccess

反向代理带上 `X-Forwarded-For` 时，普通 IP 校验路径会拒绝访问。按 [v1.106.5 源码](https://github.com/tailscale/tailscale/blob/v1.106.5/tsweb/tsweb.go#L102-L144)，没有该标头时，才检查连接来源是否为 Tailscale IP、loopback、`TS_ALLOW_DEBUG_IP` 或 `TS_DEBUG_TRUSTED_CIDRS`；另有独立的 debug key 校验路径。优先从受控网络直接访问调试端点，不要为绕过代理问题把端点暴露到公网。

## not logged in, last login error=fetch control key: 530

这是客户端请求控制服务的 [`/key?v=…`](https://github.com/tailscale/tailscale/blob/v1.106.5/control/controlclient/direct.go#L1543-L1561) 时收到的 HTTP 错误。先查 `--login-server` 指向的域名、反代到源站的配置，以及 Headscale 是否在监听。若响应来自 Cloudflare，看响应正文里的 `1XXX` 子错误；[Cloudflare 530](https://developers.cloudflare.com/support/troubleshooting/http-status-codes/cloudflare-5xx-errors/error-530/) 表示无法解析源站主机名，不足以说明 Headscale 进程挂了。
