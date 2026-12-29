---
tags:
  - Version
---

# Gitea Version

| version    | date       |
| ---------- | ---------- |
| [Gitea 28.0](#gitea-28) | 2026-09-29 |
| [Gitea 1.27](#gitea-127) | 2026-07-13 |
| [Gitea 1.26](#gitea-126) | 2026-04-18 |
| [Gitea 1.25](#gitea-125) | 2025-10-29 |
| [Gitea 1.24](#gitea-124) | 2025-06-10 |
| Gitea 1.23 | 2025-01-09 |
| Gitea 1.22 | 2024-05-04 |
| Gitea 1.21 | 2023-11-12 |
| Gitea 1.20 | 2023-07-16 |
| Gitea 1.19 | 2023-03-20 |
| Gitea 1.18 | 2022-10-29 |

:::tip

- 支持 GITEA_TOKEN 登录 docker - [#23642](https://github.com/go-gitea/gitea/issues/23642)

```yaml
- name: Log in to the Container registry
  uses: docker/login-action@v2
  with:
    registry: my.gitea.domain
    username: ${{ github.repository_owner }}
    password: ${{ secrets.GITEA_TOKEN }}
```

- Package Registry TODO [#19270](https://github.com/go-gitea/gitea/issues/19270)
- Audit Log
  - https://github.com/go-gitea/gitea/issues/8
  - https://github.com/go-gitea/gitea/pull/24257

:::

## Gitea 28

- 28.0 起去掉 `1.` 版本前缀。升级前备份，确认 Git 至少为 2.25，并核对迁移与镜像的 `EGRESS_MODE` 和主机白名单。
- Actions 加严 workflow 校验。通知等实时事件改用 `/-/ws`，反向代理需支持 WebSocket upgrade。[发布说明](https://blog.gitea.com/release-of-28.0.0/)

## Gitea 1.27

- Actions 可复用 workflow 现在作为独立 job 调用。升级前复测依赖可复用 workflow 的流水线。表中为 GitHub Release 日期 7 月 13 日，博客公告标为 7 月 12 日。[GitHub Release](https://github.com/go-gitea/gitea/releases/tag/v1.27.0) · [官方公告](https://blog.gitea.com/release-of-1.27.0/)

## Gitea 1.26

- `PUBLIC_URL_DETECTION` 默认改为 `auto`。反向代理后的实例应复测生成的公开 URL。[GitHub Release](https://github.com/go-gitea/gitea/releases/tag/v1.26.0) · [官方公告](https://blog.gitea.com/release-of-1.26.0/)

## Gitea 1.25

- 移除已弃用的认证源。升级前检查实例的登录方式及相关认证配置。[GitHub Release](https://github.com/go-gitea/gitea/releases/tag/v1.25.0) · [官方公告](https://blog.gitea.com/release-of-1.25.0/)

## Gitea 1.24

- Gitea 改用内部 Git 配置并忽略 `/etc/gitconfig`。升级前检查对系统级 Git 配置的依赖。表中为 GitHub Release 日期 6 月 10 日，博客公告标为 6 月 4 日。[GitHub Release](https://github.com/go-gitea/gitea/releases/tag/v1.24.0) · [官方公告](https://blog.gitea.com/release-of-1.24.0/)

## Gitea 1.23

- SSH RSA signing 移除 SHA1
- API `/admin` -> `/-/admin`
- 支持禁用密码登陆
- 支持 Passkey 登陆
- Repository
  - 支持 License 显示
  - 支持 "merge upstream branch" (Sync fork)
  - 支持 Tag 搜索
  - 支持 pure SSH LFS
- Actions
  - 默认删除 1年前的 action 日志
  - 现在默认会压缩 action 日志
  - 支持 workflow dispatch event - 手动触发
- Packages
  - 支持 Arch 包

## Gitea 1.22

- 参考
  - [go-gitea/gitea#29176](https://github.com/go-gitea/gitea/pull/29176)：提供 `/.well-known/passkey-endpoints`，向密码管理器声明 WebAuthn 注册和管理入口；这与 1.23 的 Passkey 登录功能不同。
  - [go-gitea/gitea#29123](https://github.com/go-gitea/gitea/pull/29123)：粘贴 PNG 时可依据 pHYs 元数据缩小显示尺寸，以匹配截图像素密度。[1.21 回移尝试](https://github.com/go-gitea/gitea/pull/29304)未合并。
- 不需要配置缓存也能搜索
- 支持 SHA256 仓库
- 支持 组织 profile 页面
  - 使用 `.profile` 仓库
- Actions
  - 提供 actions 的 runner-image
    - https://gitea.com/gitea/runner-images
  - Artifacts v4 backend
  - 支持 `[skip ci]`
  - 支持全局变量
- 管理
  - 可以禁用用户功能 - `[admin]USER_DISABLED_FEATURES=` - deletion,manage_ssh_keys,manage_gpg_keys
- OFFLINE_MODE=false
  - 之前默认 true
- LOGIN_REMEMBER_DAYS=30
  - 记住登录保留 30 天
  - 之前默认 7 天
- 依赖变化
  - MySQL 5.7 → MySQL 8.0
  - PostgreSQL 10 → PostgreSQL 12
  - MSSQL 2008 → MSSQL 2012
- Markdown Callout/Alter 语法变化
  - `> **Note** My note` -> `> [!NOTE]\n> My note`
  - https://github.com/go-gitea/gitea/pull/29121

## Gitea 1.21

- gitea action
  - 支持 cron [#26655](https://github.com/go-gitea/gitea/pull/26655)
  - variables - 不隐藏，`${{vars.XYZ}}`
  - auto-cancellation of concurrent jobs if the event is push
- 支持 `.git-blame-ignore-revs`
- direct serving of package content
- package cleanup from admin page
- codeowners
  - `./CODEOWNERS`
  - `./docs/CODEOWNERS`
  - `./.gitea/CODEOWNERS`
  - `<regexp rule> <@user or @org/team> [@user or @org/team]...`
  - regex 可以以 `!` 开头，表示排除
  - https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners
  - https://docs.gitlab.com/ee/user/project/codeowners/

## Gitea 1.20

- package
  - Alpine
  - CRAN
  - Debian
  - Go
  - RPM
  - Swift
- actions
  - 支持 needs, outputs
- User webhooks
- https://blog.gitea.com/release-of-1.20.0/

## Gitea 1.19

- PTA scope
- 个人设置/仓库设置 - 支持配置清理逻辑,容量限制
- 新增仓库 Cargo, Chef, Conda
- 用户名
  - `[-._a-zA-Z0-9]`
  - 不能以 `-._` 开头和结尾
  - 不能连续出现 `-._`
- Gitea Actions
  - `.gitea/workflows/<workflow name>.yaml`
  - `.github/workflows/<workflow name>.yaml`
  - 新增 Secrets
- LFS GC
- Reply by email

## Gitea 1.18

- 新增仓库
  - Chocolatey/NuGet v2 API (.NET)
  - Vagrant
  - npm unpublish (JS/TS)
  - Pub packages (Dart)
- Issue forms and PR forms
- User/organization code search
- system_setting 配置表

## Gitea 1.17

- 支持 package
  - Composer, Conan, Generic, Helm, Maven, npm, NuGet, OCI Containers (Docker), PyPI and RubyGems
  - https://docs.gitea.io/en-us/packages/overview/
