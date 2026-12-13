---
tags:
  - FAQ
---

# OpenBao FAQ

- cubbyhole/
  - 内置 KV
  - 每个 Token 独立
- identity/
- sys/

## OpenBao vs Vault

- 功能和命令基本一一对应，`vault` → `bao`，`VAULT_*` → `BAO_*`
- 许可证：OpenBao 保持 MPL-2.0（开源），Vault 新版本为 BUSL-1.1（受限的源码可见许可）
- 新特性（如 namespace 支持、PKCS#11 集成）在两个项目中可能不同步，升级/迁移前以官方 Changelog 为准

## k8s auth

依赖 Kubernetes 内建的 ServiceAccount 和 [TokenReview API](https://kubernetes.io/docs/reference/kubernetes-api/authentication-resources/token-review-v1/)。Pod 把 ServiceAccount JWT 交给 OpenBao；OpenBao 用 reviewer 的身份调用 kube-apiserver 验证这个 JWT，再按 OpenBao role 和 policy 签发自己的 token。

- 一般不用改 kube-apiserver 的认证参数，也不用装 webhook。Kubernetes 侧需要 ServiceAccount、允许 reviewer 调用 TokenReview 的 RBAC，以及从 OpenBao 到 API Server 的网络和 TLS 信任；OpenBao 侧需要启用 `kubernetes` auth mount、配置 role 和 policy。
- `system:auth-delegator` 是 Kubernetes 内建的 ClusterRole，允许 `create tokenreviews` 和 `create subjectaccessreviews`。基本登录只用前者，也可以单独定义只允许 `create tokenreviews`（`authentication.k8s.io`）的 ClusterRole。TokenReview 是集群级资源，由有权限的部署方用 `ClusterRoleBinding` 绑定给 **reviewer**；不用给 OpenBao `cluster-admin`，也不用给每个业务 Pod 授权。

### OpenBao 和应用在同一集群

- 优先用 OpenBao server Pod 自己的 ServiceAccount 作 reviewer。不填 `token_reviewer_jwt` 和 `kubernetes_ca_cert`，保持 `disable_local_ca_jwt=false`；OpenBao 从 `/var/run/secrets/kubernetes.io/serviceaccount/` 读取 `token` 和 `ca.crt`，会重新读取轮转后的 token。确认没有关闭 server Pod 的 token 挂载。
- 官方 Helm chart 的 [`server.authDelegator.enabled`](https://github.com/openbao/openbao-helm/blob/openbao-0.30.7/charts/openbao/values.yaml) 控制这条 `ClusterRoleBinding`（`0.30.7` 默认开启）。先确认绑定指向实际运行 OpenBao 的 ServiceAccount；chart 不会因此启用 OpenBao 的 auth mount。

```bash
# 示例：OpenBao 使用 openbao 命名空间下的 openbao SA；Helm 已创建绑定则跳过。
kubectl create clusterrolebinding openbao-token-review \
  --clusterrole=system:auth-delegator \
  --serviceaccount=openbao:openbao

# OpenBao 管理端：已启用的 mount 不用重复 enable。
bao auth enable kubernetes
bao write auth/kubernetes/config kubernetes_host=https://kubernetes.default.svc

# apps/demo 是业务 SA；demo-read 是预先定义的 OpenBao policy。
bao write auth/kubernetes/role/demo \
  bound_service_account_names=demo \
  bound_service_account_namespaces=apps \
  token_policies=demo-read \
  token_ttl=15m token_max_ttl=1h
```

- `kubernetes_host` 从 **OpenBao server** 看必须可达，且要匹配 API Server 证书的 SAN。若证书不包含 `kubernetes.default.svc`，用 server Pod 内 `KUBERNETES_SERVICE_HOST` / `KUBERNETES_SERVICE_PORT_HTTPS` 对应的 HTTPS 地址。
- 业务 Pod 设置 `spec.serviceAccountName: demo`，在 `apps` 命名空间运行。配好 `BAO_ADDR`（HTTPS）及其 CA 后，可在该 Pod 中验证登录，只显示 policy 和租期，不打印 token：

  ```bash
  bao write -format=json auth/kubernetes/login role=demo \
    jwt=@/var/run/secrets/kubernetes.io/serviceaccount/token \
    | jq -e '.auth | {policies, lease_duration}'
  ```

- 可给业务 Pod 单独投射短期 token（`serviceAccountToken.audience: openbao`），并在 role 上设置 `audience=openbao`。业务端读这个单独挂载的文件，而 reviewer 仍用能登录 Kubernetes API 的 token；不需要把 `openbao` 加到 API Server 的 audience。

### OpenBao 在集群外，或要接多个集群

- 每个目标集群建独立 mount，配置该集群可达的 `kubernetes_host`、`kubernetes_ca_cert` 和该集群的 reviewer JWT。`token_reviewer_jwt=@reviewer.jwt` 是把文件内容写入配置，不会持续读文件；如果用短期 reviewer token，必须在过期前更新，否则新登录会失败。
- 没有配置 reviewer、也不读本地 token 时，会用业务 JWT 自己调用 TokenReview。这要求每个业务 SA 都有 reviewer 权限，且 JWT 能作为 API Server 的 Bearer token；通常不选这个方案。
- 不便维护 reviewer 时可用 [JWT/OIDC auth](https://openbao.org/docs/auth/jwt/oidc-providers/kubernetes/)，用目标集群签名公钥校验短期 token，并绑定 issuer、audience 和 SA 身份。它不调用 TokenReview，不能感知 Pod/SA 被删导致的提前失效。无论哪种方式，Kubernetes token 失效都不会同步撤销已签发的 OpenBao token。

### 登录失败怎么查

- API Server 超时或 `x509`：先查 OpenBao server 到 `kubernetes_host` 的网络、CA 和证书名。若提示本地 `ca.crt` 不存在，同集群查 server Pod 的投射卷，集群外显式指定目标集群的 CA。
- TokenReview 返回 `401` / `403`：分别检查 reviewer token 是否有效、reviewer 是否有权创建 TokenReview。可用具有 impersonation 权限的账号执行 `kubectl auth can-i create tokenreviews.authentication.k8s.io --as=system:serviceaccount:openbao:openbao`。
- 未签发 OpenBao token：也要查业务 JWT 的有效期和 audience，以及 role 绑定的 SA 名和 namespace。能登录但读不到 secret，再查 OpenBao policy，不是 Kubernetes RBAC。
- 参考：[OpenBao Kubernetes auth](https://openbao.org/docs/auth/kubernetes/) · [配置与 role API](https://openbao.org/docs/api/auth/kubernetes/) · [从 Pod 访问 Kubernetes API](https://kubernetes.io/docs/tasks/run-application/access-api-from-pod/)
