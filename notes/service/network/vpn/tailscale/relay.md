---
title: Tailscale Peer Relay
---

# Tailscale Peer Relay

- 用 tailnet 内的一台 Tailscale 节点转发其他节点的加密流量。同一个 tailnet 内，**直连优先；无法直连时尝试 Peer Relay；没有可达的 Peer Relay 时用 [DERP](./derp.md)**。
- DERP 仍用于协商连接和兜底，所以 `tailscale ping` 开头几次走 DERP，不代表后续业务流量一直走 DERP。
- [Headscale](../headscale/README.md) 是控制面，只协调节点和下发策略；不必把 Peer Relay 跑在 Headscale 主机上。Peer Relay 也不是 Exit Node，不负责代理默认互联网流量。
- 参考：[Peer Relays](https://tailscale.com/docs/features/peer-relay) · [GA 公告（2026-02-18）](https://tailscale.com/blog/peer-relays-ga) · [Headscale v0.29.0](https://github.com/juanfont/headscale/releases/tag/v0.29.0)（开始支持 Peer Relay 所需的 Grants）

## 配置

1. 选一台两端都能通过实际网络访问的常在线设备，例如有公网 UDP 端口的 VPS。中继节点需要 Tailscale 1.86+；iOS、Android、Apple TV 可以使用中继，但不能充当中继。
2. 将该设备加入同一个 tailnet，开放从两端到中继的 `40000/udp`；在 NAT 后部署时，必要的话做 UDP 端口映射。这里开放的是实际网络上的 UDP 端口，不是给 Tailscale IP 加一条业务 ACL。
3. 在中继节点上启用监听：

   ```bash
   sudo tailscale set --relay-server-port=40000
   # 停用中继监听
   sudo tailscale set --relay-server-port=''
   ```

4. 在 tailnet 策略里定义并分配 `tag:site-client`、`tag:site-server` 和 `tag:site-relay`，再把以下规则合并到已有 `grants`。使用 Headscale 时改的是 Headscale 的策略文件：

   ```json
   {
     "grants": [
       {
         "src": ["tag:site-server"],
         "dst": ["tag:site-relay"],
         "app": { "tailscale.com/cap/relay": [] }
       },
       {
         "src": ["tag:site-client"],
         "dst": ["tag:site-server"],
         "ip": ["tcp:443"]
       }
     ]
   }
   ```

   - `cap/relay` 规则的 `src` 是**希望经中继访问的设备**，例子里是 NAT 后的 `site-server`；`dst` 才是中继。只给确实需要的节点开这项能力。
   - 另一条规则决定客户端能访问服务端的哪些端口。中继授权不等于放行业务流量。

## 怎么确认走了哪条路径？

在客户端用 `tailscale ping <对端设备名或 Tailscale IP>` 看后续几次探测，并在有实际流量时用 `tailscale status` 确认：

| `tailscale status` | 路径 |
| --- | --- |
| `direct` | 两端直连，不占用中继带宽。 |
| `peer-relay` | 走自建的 Tailscale 节点，显示该节点的 UDP 地址。 |
| `relay` | 走 DERP，显示 DERP 区域。 |

- 一直走 DERP，先查两端到中继 UDP 端口的可达性、`cap/relay` 规则以及节点标签是否匹配。若做了端口映射但客户端发现不到外部地址，可用 `--relay-server-static-endpoints` 额外发布可达的 `IP:端口`；它不负责开放防火墙或创建端口映射。
- 中继节点可监控 `tailscaled_peer_relay_forwarded_bytes_total`。例如单向持续转发 `10 Mbps` 一小时，约 **4.5 GB 入站 + 4.5 GB 出站**，不含协议开销；实际计费看服务商是只算出站还是双向都算。这部分流量发生在中继机器上，不计入独立部署的 Headscale。
