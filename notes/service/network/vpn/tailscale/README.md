---
title: tailscale
---

# tailscale

- [tailscale/tailscale](https://github.com/tailscale/tailscale)
  - BSD-3, Go
  - taildrop
    - 类似 Airdrop 能力
- 可使用 [Headscale](../headscale/README.md) 提供控制服务
- 参考
  - [WireGuard vs. Tailscale](https://tailscale.com/kb/1086/tailscale-vs-wireguard)
  - [Tailscale CLI](https://tailscale.com/kb/1080/cli)
  - [价格](https://tailscale.com/pricing/#comparison)
    - Free - 1 User, 1 Admin, 1 ACL, 20 Devices, 1 Subnet routers
    - Team - 60$/User/Year - 5/Devices/User, 5 Subnet routers, 2 Admin, 5 Users in ACL
  - [k8s](https://github.com/tailscale/tailscale/tree/main/docs/k8s)
  - [tailscale-ssh](https://tailscale.com/blog/tailscale-ssh/)
- DNS 100.100.100.100

```bash
# macOS
brew install tailscale
# Golang
go install tailscale.com/cmd/tailscale{,d}@latest
# AlpineLinux
apk add tailscale

# Binary https://pkgs.tailscale.com/stable/#static
# 内置 systemd service, 没有 openrc
curl -O https://pkgs.tailscale.com/stable/tailscale_1.38.1_amd64.tgz
tar zxvf tailscale_*.tgz

tailscale up --login-server http://192.168.1.2:8080

tailscale down

tailscale ip
# 下次 up 需要重新授权
tailscale logout
# 网络状况
tailscale netcheck

tailscale ping host
tailscale status
tailscale web
```

| tailscale up              | default | note                            |
| ------------------------- | ------- | ------------------------------- |
| --accept-dns              | true    | 修改本地 DNS 为 100.100.100.100 |
| --accept-routes           | false   | 接受服务端配置的路由            |
| --advertise-exit-node     |
| `--advertise-routes <ip>` |         | 申请路由到该节点                |
| `--advertise-tags <tags>` |
| `--authkey <key>`         |
| `--exit-node <ip>`        |         | 指定出口节点                    |
| --force-reauth            |
| --host-routes             |
| `--hostname <name>`       |
| `--operator <user>`       |
| --qr                      |
| --reset                   |
| --shields-up              |

## tailscaled

```bash
go install tailscale.com/cmd/tailscale{,d}@latest
# macOS
sudo tailscaled install-system-daemon
```

| flag                                    | default                       | for                                                                |
| --------------------------------------- | ----------------------------- | ------------------------------------------------------------------ |
| -bird-socket string                     |                               | path of the bird unix socket                                       |
| -debug `[ip]:port`                      |                               | listen debug server                                                |
| -outbound-http-proxy-listen `[ip]:port` |                               | outbound HTTP proxy                                                |
| -cleanup                                |                               | clean up system state and exit                                     |
| -port value                             | 0                             | UDP port for WireGuard and peer-to-peer traffic - 0 auto           |
| -socket string                          | /var/run/tailscaled.socket    | path of the service unix socket                                    |
| -socks5-server `[ip]:port`              |                               | SOCK5 server                                                       |
| -state string                           | `<statedir>/tailscaled.state` | state file                                                         |
| -statedir string                        |                               | path of config state, TLS certs, temporary incoming Taildrop files |
| -tun string                             | utun                          | userspace-networking 用户空间                                      |
| -verbose int                            | 0                             |

- -state - $HOME/.local/share/tailscale/tailscaled.state
  - `kube:<secret-name>`
  - `arn:aws:ssm:...` - AWS SSM
  - `mem:`
- -debug
  - /debug/metrics
- -port 41641

## debug

| debug             | for                                     |
| ----------------- | --------------------------------------- |
| derp-map          | DERP 列表                               |
| daemon-goroutines | goroutines                              |
| metrics           | metrics                                 |
| env               | cmd/tailscale environment               |
| hostinfo          | hostinfo                                |
| local-creds       | print how to access Tailscale local API |
| restun            | force a magicsock restun                |
| rebind            | force a magicsock rebind                |
| prefs             | print prefs                             |
| watch-ipn         | subscribe to IPN message bus            |

```bash
tailscale version

tailscale netcheck
tailscale status
tailscale derp-map
```

## Notes

- 记录的 JSON 状态
  - /var/lib/tailscale/tailscaled.state
    - `_daemon`
    - `_machinekey`
- DNS
  - 修改 /etc/resolv.conf
  - 备份之前配置 /etc/resolv.pre-tailscale-backup.conf
- DERP - Encrypted TCP relays

```bash
sudo jq -r ._daemon /var/lib/tailscale/tailscaled.state | base64 -d | jq
```

```json title="tailscaled.state"
{
  "ControlURL": "",
  "RouteAll": false,
  "AllowSingleHosts": true,
  "ExitNodeID": "",
  "ExitNodeIP": "",
  "ExitNodeAllowLANAccess": false,
  "CorpDNS": false,
  "WantRunning": true,
  "LoggedOut": false,
  "ShieldsUp": false,
  "AdvertiseTags": ["tag:linux"],
  "Hostname": "",
  "NotepadURLs": false,
  "AdvertiseRoutes": ["192.168.1.0/22"],
  "NoSNAT": false,
  "NetfilterMode": 2,
  "Config": {
    "PrivateMachineKey": "privkey:",
    "PrivateNodeKey": "privkey:",
    "OldPrivateNodeKey": "privkey:",
    "Provider": "",
    "LoginName": "truth"
  }
}
```

**AdvertiseRoutes**

```
-A POSTROUTING -j ts-postrouting
-A INPUT -j ts-input
-A FORWARD -j ts-forward

-A ts-postrouting -m mark --mark 0x40000 -j MASQUERADE

-A ts-forward -i tailscale0 -j MARK --set-xmark 0x40000/0xffffffff
-A ts-forward -m mark --mark 0x40000 -j ACCEPT
# 不 forward 内部
-A ts-forward -s 100.64.0.0/10 -o tailscale0 -j DROP
-A ts-forward -o tailscale0 -j ACCEPT
# 当前节点
-A ts-input -s 100.64.0.8/32 -i lo -j ACCEPT
-A ts-input -s 100.115.92.0/23 ! -i tailscale0 -j RETURN
-A ts-input -s 100.64.0.0/10 ! -i tailscale0 -j DROP
```

## DERP

- [DERP](./derp.md) - 自建 `derper`、启动参数和 OpenRC 服务配置。
- [Peer Relay](./relay.md) - 用 tailnet 内的节点做 UDP 中继，适用于无法直连、又需要较高吞吐的连接。

## Taildrop

```bash
# 发送
# tailscale file cp <files> <name-or-ip>:
# 接收
tailscale file get .
```

## NAT

- https://tailscale.com/blog/how-nat-traversal-works/
  - [HN](https://news.ycombinator.com/item?id=24241105)

# Glossary

- Exit Node
  - 路由所有流量 - 类似传统 VPN 方式 - 0.0.0.0/0
  - `tailscale up --advertise-exit-node` 允许节点作为 Exit Node
  - 会添加 tag - 通过 `is:exit-node` 过滤
  - `tailscale up --exit-node=<exit-node-ip>` 客户端选择 Exit Node
- MagicDNS
  - 可以使用 hostname 访问设备
  - 还会添加 search domain 通过 网址域名访问
  - 可通过 `--accept-dns=false` 关闭
- Subnet Route
  - 作为网关桥接不同网络
  - --advertise-routes
  - ACL 控制 `{ "action": "accept", "users": ["*"], "ports": ["172.20.10.0/24:*",] }`

```bash
echo 'net.ipv4.ip_forward = 1' | sudo tee -a /etc/sysctl.conf
echo 'net.ipv6.conf.all.forwarding = 1' | sudo tee -a /etc/sysctl.conf
sudo sysctl -p /etc/sysctl.conf
```

- IPN - Identified Private Network
- 用户空间网络
  - 使用 socks5 或 http 代理 访问网络
  - `tailscaled --tun=userspace-networking --socks5-server=localhost:1055`
  - 主要用于 serverless、容器、权限不足、不支持 tun 设备 等场景
  - [Userspace networking mode](https://tailscale.com/kb/1112/userspace-networking/)

## FAQ

- [Tailscale FAQ](./tailscale-faq.md) - 历史限制、Headscale 接入、DERP 和登录排错。
