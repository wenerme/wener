---
title: Headscale
---

# Headscale

- [juanfont/headscale](https://github.com/juanfont/headscale)
  - BSD-3-Clause, Go
  - [Tailscale](../tailscale/README.md) 的自托管控制面，负责节点注册、密钥和地址交换、网络地图与策略下发。
- [Headplane](./headplane.md) - 可选的管理 UI，通过 Headscale API 管理节点、策略和 DNS。

## 架构与依赖

- **控制面** - `tailscaled` 通过 `/ts2021` 建立 Noise 会话获取 netmap。部署通常只需一个 Headscale 进程、持久化 SQLite 和客户端可达的 HTTPS 地址；OIDC 可选。PostgreSQL 为旧部署保留，参见[版本对应配置](https://github.com/juanfont/headscale/blob/v0.29.8/config-example.yaml)。
- **数据面** - 业务流量在 Tailscale 节点之间走 WireGuard，直连失败时可走 [Peer Relay](../tailscale/relay.md) 或 [DERP](../tailscale/derp.md)。只有把中继部署在同一台主机时，中继业务流量才经过 Headscale 主机。
- **管理面** - 本机 CLI 可走 Unix socket，Headplane 调 REST API。反代除了转发普通 HTTP，还要支持客户端的 [`Upgrade: tailscale-control-protocol`](https://headscale.net/stable/ref/integration/reverse-proxy/)；管理 API 可用不代表客户端就能连上。
- **HA** - 截至 v0.29.8，[不支持多个 Headscale 实例同时服务同一个 tailnet](https://github.com/juanfont/headscale/issues/2695#issuecomment-3106637622)。共享数据库不会同步客户端长连接和运行状态。用固定域名、单实例和可恢复的数据库、配置、策略、Noise 私钥做故障恢复；中继冗余单独处理。

## 旧版记录

- endpoint（历史记录，不用于配置当前版本的反向代理白名单）
  - /api/v1
  - /swagger
  - /windows
  - /windows/tailscale.reg
  - /apple
  - /apple/ios
  - /apple/macos
  - /metrics
  - /machine/:id/map
  - /register
  - /key
  - /derp
  - /bootstrap-dns
  - 暂时无法关闭 - [#503](https://github.com/juanfont/headscale/issues/503)

:::caution

- Namespace -> User

:::

- macOS、iOS 和 Android 可配置自建协调服务器，见 [Tailscale FAQ](../tailscale/tailscale-faq.md#macosiosandroid-能连接自建控制服务吗)。
- 以下 v0.14.0 示例只用于在隔离环境复现旧版。它先查 `/etc/headscale/` 和 `~/.headscale/`，再查当前目录；不要让已有配置覆盖本例。启动前把 `server_url` 改成客户端能访问的地址。部署新版本时按[上游安装指引](https://headscale.net/stable/setup/install/official/)选择对应版本的配置，不直接套用旧字段。

```bash title="启动 control 服务"
curl -fLo config.yaml https://raw.githubusercontent.com/juanfont/headscale/v0.14.0/config-example.yaml
curl -fLo headscale https://github.com/juanfont/headscale/releases/download/v0.14.0/headscale_0.14.0_linux_amd64
chmod +x headscale
mkdir -p /var/lib/headscale
./headscale serve
```

```bash title="在另一终端创建 namespace"
# 在服务启动后，从同一工作目录运行。
./headscale namespaces create myns
```

```bash title="客户端 加入"
# AlpineLinux tailscale
apk add tailscale
service tailscale start
# macOS tailscale
brew install tailscale

# HEADSCALE_URL 与示例环境的 server_url 一致。
tailscale up --login-server "$HEADSCALE_URL"
```

```bash title="control 同意加入"
# @Server 同意
./headscale -n myns nodes register --key "$MACHINE_KEY"
```

```bash title="客户端状态"
tailscale ip
tailscale status
```

---

```bash title="预生成 authkey 减少同意环节"
# 服务端生成短期、一次性的预授权密钥。
./headscale --namespace myns preauthkeys create --expiration 1h

# 用权限受限的文件保存密钥；这里沿用历史客户端的 --authkey 写法。
tailscale up --login-server "$HEADSCALE_URL" --authkey "file:$TS_AUTH_KEY_FILE"
```

```bash
headscale nodes list              # 节点列表
# headscale nodes share -i 1 -n ns2 # 不再支持，使用 ACL 控制 - 将节点 1 共享给 ns2 租户

headscale nodes routes list -i 1  # 查看节点申请的 subnet routes
headscale routes enable -i 1 -r 192.168.1.0/24 # 允许 routes
```

```bash
# Docker
# 8080 http
# 9090 metrics
# https://github.com/juanfont/headscale/blob/main/docs/running-headscale-container.md
docker run --rm -it \
  -v $PWD/headscale/etc:/etc/headscale/ \
  -v $PWD/headscale/var:/var/lib/headscale/ \
  -p 127.0.0.1:8080:8080 \
  -p 127.0.0.1:9090:9090 \
  --name headscale headscale/headscale:0-alpine \
  headscale serve
```

## conf

- 示例配置：[v0.14.0](https://github.com/juanfont/headscale/blob/v0.14.0/config-example.yaml) · [v0.29.8](https://github.com/juanfont/headscale/blob/v0.29.8/config-example.yaml)。下方片段保留旧字段，新版本以对应配置为准。
- config.yaml,config.json
  - /etc/headscale
  - ~/.headscale
  - ./

```yaml
# 客户端连接使用的地址
server_url: http://127.0.0.1:8080

# 服务端监听
listen_addr: 0.0.0.0:8080

# /metrics
metrics_listen_addr: 127.0.0.1:9090

# gRPC API - 通过 cert 认证
grpc_listen_addr: 0.0.0.0:50443
grpc_allow_insecure: false

# 不存在会生成
private_key_path: /var/lib/headscale/private.key

# IP 段
ip_prefixes:
  - fd7a:115c:a1e0::/48
  - 100.64.0.0/10

# DERP - 中继
# https://tailscale.com/blog/how-tailscale-works/#encrypted-tcp-relays-derp
derp:
  server:
    # 运行内置的 DERP - HTTPS
    enabled: false
    # 内置 DERP 的 Region ID
    region_id: 999

    # Region 信息
    region_code: 'headscale'
    region_name: 'Headscale Embedded DERP'

    # 监听辅助 NAT
    # https://tailscale.com/blog/how-tailscale-works/
    stun:
      enabled: false
      listen_addr: '0.0.0.0:3478'

  # 外部 DERP
  urls:
    - https://controlplane.tailscale.com/derpmap/default

  # 本地 DERP 配置文件 - YAML - 用于 selfhost DERP
  # https://tailscale.com/kb/1118/custom-derp-servers/
  paths: []

  # 刷新 derpmap
  auto_update_enabled: true
  update_frequency: 24h

disable_check_updates: true
ephemeral_node_inactivity_timeout: 30m

db_type: sqlite3
db_path: /var/lib/headscale/db.sqlite

# # Postgres config
# db_type: postgres
# db_host: localhost
# db_port: 5432
# db_name: headscale
# db_user: foo
# db_pass: bar

### TLS configuration
#
## Let's encrypt / ACME
#
# headscale supports automatically requesting and setting up
# TLS for a domain with Let's Encrypt.
#
# URL to ACME directory
acme_url: https://acme-v02.api.letsencrypt.org/directory

# Email to register with ACME provider
acme_email: ''

# Domain name to request a TLS certificate for:
tls_letsencrypt_hostname: ''

# Client (Tailscale/Browser) authentication mode (mTLS)
# Acceptable values:
# - disabled: client authentication disabled
# - relaxed: client certificate is required but not verified
# - enforced: client certificate is required and verified
tls_client_auth_mode: relaxed

# Path to store certificates and metadata needed by
# letsencrypt
tls_letsencrypt_cache_dir: /var/lib/headscale/cache

tls_letsencrypt_challenge_type: HTTP-01
tls_letsencrypt_listen: ':http'

tls_cert_path: ''
tls_key_path: ''

log_level: info

# ACL - YAML or HUJSON
# https://tailscale.com/kb/1018/acls/
# https://github.com/juanfont/headscale/blob/main/docs/acls.md
acl_policy_path: ''

## DNS
#
# headscale supports Tailscale's DNS configuration and MagicDNS.
# Please have a look to their KB to better understand the concepts:
#
# - https://tailscale.com/kb/1054/dns/
# - https://tailscale.com/kb/1081/magicdns/
# - https://tailscale.com/blog/2021-09-private-dns-with-magicdns/
#
dns_config:
  # List of DNS servers to expose to clients.
  nameservers:
    - 1.1.1.1

  # Split DNS (see https://tailscale.com/kb/1054/dns/),
  # list of search domains and the DNS to query for each one.
  #
  # restricted_nameservers:
  #   foo.bar.com:
  #     - 1.1.1.1
  #   darp.headscale.net:
  #     - 1.1.1.1
  #     - 8.8.8.8

  # Search domains to inject.
  domains: []

  # Whether to use [MagicDNS](https://tailscale.com/kb/1081/magicdns/).
  # Only works if there is at least a nameserver defined.
  magic_dns: true

  # Defines the base domain to create the hostnames for MagicDNS.
  # `base_domain` must be a FQDNs, without the trailing dot.
  # The FQDN of the hosts will be
  # `hostname.namespace.base_domain` (e.g., _myhost.mynamespace.example.com_).
  base_domain: example.com

# Unix socket used for the CLI to connect without authentication
# Note: for local development, you probably want to change this to:
# unix_socket: ./headscale.sock
unix_socket: /var/run/headscale.sock
unix_socket_permission: '0770'
#
# headscale supports experimental OpenID connect support,
# it is still being tested and might have some bugs, please
# help us test it.
# OpenID Connect
# oidc:
#   issuer: "https://your-oidc.issuer.com/path"
#   client_id: "your-oidc-client-id"
#   client_secret: "your-oidc-client-secret"
#
#   If `strip_email_domain` is set to `true`, the domain part of the username email address will be removed.
#   This will transform `first-name.last-name@example.com` to the namespace `first-name.last-name`
#   If `strip_email_domain` is set to `false` the domain part will NOT be removed resulting to the following
#   namespace: `first-name.last-name.example.com`
#
#   strip_email_domain: true
```

```yaml title="acls.yaml"
Groups:
  # group user
  group:wener: [ wener ]
TagOwners:
  # who can adertise tag
  tag:internal: [ group:wener ]
  tag:public: [ group:wener ]
  tag:derp: [ group:wener ]
ACLs:
- { Action: accept, Users: [ wener ], Ports: [ "*:*" ] }
- { Action: accept, Users: [ tag:derp ], Ports: [ "*:*" ] }
- { Action: accept, Users: [ "*" ], Ports: [ tag:public:* ] }
```

```yaml title="derp.yaml"
regions:
  999:
    regionid: 999
    regioncode: sha
    regionname: Shanghai
    nodes:
      - name: 999a
        regionid: 999
        hostname: derp.example.com
        ipv4: 1.1.1.1
        stunport: 3478
        stunonly: false
        derpport: 443
```

## Notes

- /var/lib/headscale/
  - private.key
  - db.sqlite
    - api_keys
    - kvs
    - machines
    - namespaces
    - pre_auth_keys
    - shared_machines

## Offcial Client/IPN

- 下载 https://tailscale.com/download/
- macOS GUI - 从 `http://<headscale>/apple/macos` 下载安装 mobileconfig
<!-- - iOS 从 `http://<headscale>/apple/ios` 下载安装 mobileconfig -->
- windows 从 `http://<headscale>/windows/tailscale.reg` 下载执行注册表
- 启动客户端即可

```bash
# macOS 也可以直接修改 ControlURL
defaults write io.tailscale.ipn.macos ControlURL https://127.0.0.1:8080

# GUI 版 cli 位置
/Applications/Tailscale.app/Contents/MacOS/Tailscale --help

# /Library/LaunchDaemons/com.tailscale.tailscaled.plist
# 命令行版本配置 开机启动
sudo tailscaled install-system-daemon
# 卸载
sudo tailscaled uninstall-system-daemon
```

```bat
: Windows 也可以直接修改
REG ADD "HKLM\Software\Tailscale IPN" /v UnattendedMode /t REG_SZ /d always
REG ADD "HKLM\Software\Tailscale IPN" /v LoginURL /t REG_SZ /d "https://127.0.0.1:8080"
```

- Windows 状态目录
  - `%LocalAppData%\Tailscale`
  - `C:\WINDOWS\system32\config\systemprofile\AppData\Local\Tailscale`
- macOS GUI
  - 状态使用 keychain
    - tailscale-daemon
    - tailscale-logdata
    - tailscale-machinekey
    - tailscale-preferences
  - 使用 Apple Network Extension API - tailscaled 使用 utun
    - 用户空间，VPN 的形式
- macOS tailscaled
  - 状态目录
    - root /Library/Tailscale/tailscaled.state
    - user $HOME/.local/share/tailscale/tailscaled.state

## headscale now requires a new `noise.private_key_path` field in the config file for the Tailscale v2 protocol

## register request: Post "https://host/machine/register": all connection attempts failed (HTTP: unexpected HTTP response: 301 Moved Permanently, HTTPS: unexpected HTTP response: 404 Not Found)

- 不能 cloudflare 反向代理
- https://github.com/juanfont/headscale/issues/775
