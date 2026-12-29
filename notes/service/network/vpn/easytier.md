---
title: EasyTier
---

# EasyTier

- [EasyTier/EasyTier](https://github.com/EasyTier/EasyTier)
  - LGPL-3.0, Rust, Tokio
  - 去中心化 Mesh VPN。节点通过已有 peer 发现彼此，能打洞就直连，不能直连时可经其他节点中继。不要求部署独立的控制服务器。
  - mihomo 内置支持 - wasm
- `easytier-core` - 运行节点；`easytier-cli` - 查询本地节点、peer 和路由；`easytier-gui` - 图形客户端。
- [官方文档](https://easytier.cn/) · [Releases](https://github.com/EasyTier/EasyTier/releases) · [Web 控制台](https://easytier.cn/guide/network/web-console.html)（可选，用于集中下发配置和查看状态）

## 两台机器组网

从 Releases 下载对应平台的 `easytier-core` 和 `easytier-cli`。例子按 v2.6.4：A 有 B 能访问的地址（同一 LAN 的地址、公网 IP 或端口映射均可），放行 A 的 `11010/udp`。`192.0.2.10` 换成 A 的实际地址；两端用相同的网络名和长随机密钥，虚拟 IP 要不同且不与现有网段重叠。创建 TUN 通常需要管理员权限。

```bash
# A：作为 B 的初始 peer，只监听 UDP。
sudo easytier-core -i 10.144.144.1 --listeners udp:11010 \
  --network-name demo-mesh --network-secret '<same-random-secret>' \
  --secure-mode --private-mode true

# B：连接 A 的实际地址，不是 A 的虚拟 IP。
sudo easytier-core -i 10.144.144.2 --listeners udp:11010 \
  --network-name demo-mesh --network-secret '<same-random-secret>' \
  --secure-mode --private-mode true -p udp://192.0.2.10:11010

# 在 B 的另一个终端检查。
easytier-cli peer
easytier-cli route
ping -c 3 10.144.144.1
```

- `-i` 指定虚拟 IP；也可用 `-d` 自动分配。`-p` 是加入网络时的初始 peer，可配置多个，不代表流量必须经过它们。
- 常驻时可用 `easytier-core -c ./config.toml`，再交给[系统服务](https://easytier.cn/guide/network/oneclick-install-as-service.html)管理。限制配置文件权限，不把真实密钥写进命令历史或 Git。参考[配置文件](https://easytier.cn/guide/network/config-file.html)。

## Mihomo

```yaml
dns:
  nameserver-policy:
    '+.et.net':
      - et://mihomo-mesh
proxies:
  - name: mihomo-mesh
    type: easytier
    network-name: mesh
    network-secret: '{{env.EASYTIER_SECRET}}'
    hostname: macbook
    ipv4: 10.144.0.1/24
    peers:
      - tcp://mesh.example.com:11010
      - udp://mesh.example.com:11010
    secure-mode: true
    udp: true
    latency-first: true
rules:
  - DOMAIN-SUFFIX,et.net,mihomo-mesh
  - IP-CIDR,10.144.0.0/24,mihomo-mesh,no-resolve
```

## FAQ

### 两端都没有公网 IP？

- 先连到一个两端都可达的[共享节点](https://easytier.cn/guide/network/host-public-server.html)，它可以帮助发现、打洞，也可在直连失败时中继。用 `easytier-cli peer` 区分直连和多跳；中继的带宽、延迟取决于实际路径。
- 公网节点只给自己的网络用，设置 `--private-mode true`。只指定 `--network-name` 和 `--network-secret` 不会自动禁止给其他网络中继。
- 使用第三方中继时，按 [Secure Mode](https://easytier.cn/guide/network/secure-mode.html) 配置 `peer_public_key` 固定其公钥；只开 `--secure-mode` 不等于验证了共享节点身份。

### 怎么访问另一端的 LAN？

- 在能到达目标 LAN 的 EasyTier 节点上追加 `-n 192.168.50.0/24`，发布该网段的路由。其他节点用 `easytier-cli route` 看 `proxy_cidrs`。两端 LAN 地址重叠时，可以用 `-n '192.168.50.0/24->10.145.50.0/24'` 映射到不冲突、前缀长度相同的网段。
- 这是[子网代理](https://easytier.cn/guide/network/point-to-networking.html)，LAN 里的设备不必逐台安装 EasyTier。

### 能直接用 WireGuard 客户端接入吗？

可以。给一个 EasyTier 节点配置 [`--vpn-portal`](https://easytier.cn/guide/network/use-easytier-with-wireguard-client.html)，再用 `easytier-cli vpn-portal` 获取 WireGuard 客户端配置。普通 WireGuard 客户端经这个网关进入 EasyTier 网络，不会作为 EasyTier mesh peer 参与发现和路由。
