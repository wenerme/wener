---
tags:
  - Version
---

# Docker Version

- https://docs.docker.com/tags/release-notes/
- Instakk https://docs.docker.com/engine/install/debian/
- AlpineLinux
  - 可直接使用 distro 里的包即可 `apk install docker docker-compose`
  - 版本够新
- debian/ubuntu distro 的包
  - docker.io - 版本相对比较旧
    - https://pkgs.org/search/?q=docker.io
    - 2024 - 目前都停留在 20.10 (2023-04-04)
  - docker-compose
  - docker-doc
  - podman-docker

| version       | date       |
| ------------- | ---------- |
| [docker 29.0.0](#docker-29) | [2025-11-10](https://docs.docker.com/engine/release-notes/29/#2900) |
| [docker 28.0.0](#docker-28) | [2025-02-19](https://docs.docker.com/engine/release-notes/28/#2800) |
| docker 27.0.1 | 2024-06-24 |
| docker 26.0.0 | 2024-03-20 |
| docker 25.0.0 | 2024-01-19 |
| docker 24.0.0 | 2023-05-16 |
| docker 23.0.0 | 2023-02-01 |

## Docker 29

- 全新安装默认使用 containerd image store。已有主机切换存储后，旧存储中的镜像和容器不会出现在新存储的列表里，迁移前确认如何保留数据。
- [Engine 29 Release Notes](https://docs.docker.com/engine/release-notes/29/)

## Docker 28

- bridge 网络的防火墙规则有调整。升级前后复测端口发布、直接路由及自定义 `DOCKER-USER` 规则。
- [Engine 28 Release Notes](https://docs.docker.com/engine/release-notes/28/)

## Docker 27
- `docker image push --platform`
## Docker 26

- 支持挂载 subpath
  - `--mount type=volume,...,volume-subpath=<subpath>`

## Docker 25

- OpenTelemetry tracing
- `dockerd --log-format` text, json
- `docker image ls --filter=until=<timestamp>` 使用时间戳筛选镜像

## Docker 24

- `--host` 支持 `ssh://`
- docker-init 会在 PATH 里

## Docker 23

- BuildKit, buildx 为默认
  - `docker build` -> `docker buildx build`
  - opt out `DOCKER_BUILDKIT=0`
- 支持 `dockerd --validate` 校验配置
