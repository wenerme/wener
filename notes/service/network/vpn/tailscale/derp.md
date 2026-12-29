---
title: DERP
---

# DERP

- zouyq/derper
- 80, 443, 3478
  - HTTPS + STUN
- `--verify-clients` 通过同机 `tailscaled` 限制访问。按[上游部署说明](https://github.com/tailscale/tailscale/blob/v1.106.5/cmd/derper/README.md)，两者使用同一 Git 修订。
- [Custom DERP Servers](https://tailscale.com/kb/1118/custom-derp-servers/)

```bash
# 默认 DERP
curl -s https://controlplane.tailscale.com/derpmap/default | jq

# 安装（以下示例按 v1.106.5）
go install tailscale.com/cmd/derper@v1.106.5
# macOS 交叉编译
# GOOS=linux go build -trimpath -o bin/derper ./cmd/derper
# GOOS=linux go build -trimpath -o bin/tailscale ./cmd/tailscale
# GOOS=linux go build -trimpath -o bin/tailscaled ./cmd/tailscaled

# derper 直接终止 TLS，通过本地 tailscaled 验证客户端。
sudo derper --hostname=derper.example.com --verify-clients
```

- 按 [v1.106.5 源码](https://github.com/tailscale/tailscale/blob/v1.106.5/cmd/derper/derper.go)，`-a` 的端口为 443 或指定 `-certmode=manual` 时，derper 自身才提供 TLS；否则在 `-a` 地址上提供 HTTP，不另开 `-http-port`。
- 上游不建议在 `derper` 前放 HTTP 反代：转发普通 HTTPS 请求不够，还要支持 DERP 的 HTTP Upgrade 及之后的双向流。这里采用 `derper` 直接终止 TLS。验证中继用官方 `derpprobe`，不能只看 HTTP 响应。

| flag                        | default                             | for                                                                                                   |
| --------------------------- | ----------------------------------- | ----------------------------------------------------------------------------------------------------- |
| -a `[ip]:port`              | :443                                | 主 HTTP / HTTPS 监听地址                                                                              |
| -accept-connection-burst    | 9223372036854775807                 | burst limit for accepting new connection                                                              |
| -accept-connection-limit    | +Inf                                | rate limit for accepting new connection                                                               |
| -bootstrap-dns-names string |                                     | optional comma-separated list of hostnames to make available at /bootstrap-dns                        |
| -c string                   |                                     | 配置文件路径                                                                                          |
| -certdir string             | $HOME/.cache/tailscale/derper-certs | letsencrypt 证书目录                                                                                  |
| -certmode string            | letsencrypt                         | manual, letsencrypt                                                                                   |
| -dev                        |                                     | 开发模式                                                                                              |
| -hostname string            | derp.tailscale.com                  | LetsEncrypt host name                                                                                 |
| -http-port int              | 80                                  | derper 自身启用 TLS 时额外监听 HTTP；-1 禁用                                                          |
| -logcollection string       |                                     | logtail collection to log to                                                                          |
| -mesh-psk-file string       |                                     | mesh pre-shared key file - hex string                                                                 |
| -mesh-with string           |                                     | optional comma-separated list of hostnames to mesh with; the server's own hostname can be in the list |
| -stun                       | true                                | 运行 STUN server                                                                                      |
| -stun-port int              | 3478                                | STUN UDP 端口，与 -a 使用同一监听 IP                                                                  |
| -verify-clients             | false                               | 通过本地 tailscaled 验证客户端                                                                        |

:::caution verify-clients

- 确认需要使用此中继的客户端在同机 `tailscaled` 的策略可见范围内；不用为此授予全网访问权限。用 `derpprobe` 验证时，它也需要同机的 `tailscaled`，并使用 `--derp-map=local`。
- hostname 为访问 derp 的 域名 而不是 login-server 域名
- 客户端连接到错误的 TLS 端口时，见 [FAQ](./tailscale-faq.md#derphttpclientrecv-connect-to-region-999-tls-first-record-does-not-look-like-a-tls-handshake)。

:::

## OpenRC

```bash
#!/sbin/openrc-run
supervisor=supervise-daemon

name="Tailscale Derper"
description="Derper relay."

command=/usr/local/bin/derper
# config
command_args="--hostname derp.example.com --verify-clients -a :443 -http-port 8080"

DERPER_LOGFILE="${DERPER_LOGFILE:-/var/log/${RC_SVCNAME}.log}"
output_log=${DERPER_LOGFILE}
error_log=${DERPER_LOGFILE}

depend() {
  use logger dns tailscale
  need net
}
```
