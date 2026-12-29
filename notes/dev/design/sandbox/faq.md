---
title: Sandbox FAQ
tags:
  - FAQ
---

# Sandbox FAQ

## Sandbox 怎么给负载使用凭据？ {#credential-modes}

这六种模式可以组合。Workload Identity 解决「以谁的身份取得凭据」，注入、挂载或代理决定「谁拿到凭据、谁代办操作」。表中的应用改动只看 Guest 内的客户端，不含宿主侧接入成本。

| 模式                   | 典型实现                                                                               | 应用改动                            | Guest 能否拿到真实凭据                                                                          |
| ---------------------- | -------------------------------------------------------------------------------------- | ----------------------------------- | ----------------------------------------------------------------------------------------------- |
| Credential Injection   | 环境变量、配置文件                                                                     | 极低，沿用应用原有配置              | 能；能读取变量或文件的进程可取到凭据值。                                                        |
| Secret Mount           | [Docker BuildKit Secret Mount][build-secrets]、[Kubernetes Secret Volume][k8s-secrets] | 低，通常只需指定读取路径            | 能；获准读取挂载的进程可取得凭据。卸载不会让它已保存的副本失效。                                |
| Agent Forwarding       | [SSH Agent][ssh-agent]、[GPG Agent][gpg-agent]                                         | 已支持 Agent 的客户端通常无需改代码 | 通常拿不到私钥，但可请求 SSH Agent 签名认证，或请求 GPG Agent 签名、解密。                      |
| Credential Helper      | [Git Credential Helper][git-credentials]                                               | 低，配置客户端使用的 Helper         | 通常能；Helper 返回给 Guest 内 Git 的密码或 Token 本身就是凭据。                                |
| Transparent Auth Proxy | [Gondolin HTTP 凭据替换][gondolin-secrets]、[SSH 出站代理][gondolin-ssh]               | 通常低，协议和客户端须兼容代理      | 可以不交付真实凭据。HTTP 可只给占位值，由宿主在授权请求中替换；SSH 可由宿主另建上游连接并认证。 |
| Workload Identity      | [AWS IAM Role][aws-temp]、[GCP Workload Identity Federation][gcp-wif]                  | SDK 支持时通常只改配置              | 通常能取得短期访问凭据，不必持有长期密钥。短期不等于不可复制。                                  |

- **应用是否需要拿到值？** 同一个云角色，Guest 自己换取 Token，就能在有效期内使用它；由宿主代理持有 Token，Guest 可以只获准读取指定对象。客户端必须自行认证时，优先发专用、短期、最小权限的凭据。
- **不交付密钥也要限制使用。** Agent Forwarding 和 Auth Proxy 都能让 Guest 使用宿主的权限。代理需按实际目标验权，并避免真实凭据通过响应、错误或日志返回 Guest；仅有域名白名单不等于限制了可执行的操作。

[build-secrets]: https://docs.docker.com/build/building/secrets/#secret-mounts
[k8s-secrets]: https://kubernetes.io/docs/concepts/configuration/secret/#using-secrets-as-files-from-a-pod
[ssh-agent]: https://man.openbsd.org/ssh.1
[gpg-agent]: https://gnupg.org/documentation/manuals/gnupg/Agent-Options.html
[git-credentials]: https://git-scm.com/docs/gitcredentials
[gondolin-secrets]: https://docs.earendil.com/gondolin/latest/secrets
[gondolin-ssh]: https://docs.earendil.com/gondolin/latest/cli
[aws-temp]: https://docs.aws.amazon.com/IAM/latest/UserGuide/id_credentials_temp.html
[gcp-wif]: https://docs.cloud.google.com/iam/docs/workload-identity-federation
