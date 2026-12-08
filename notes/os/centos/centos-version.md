---
tags:
  - Version
---

# CentOS 版本

## CentOS Stream

- Stream 10 维护至 2030-05-31，Stream 9 维护至 2027-05-31。[官方生命周期](https://www.centos.org/download/)
- Stream 持续交付同代 RHEL 后续更新的上游内容。CentOS Linux 是 RHEL 的下游重建版，8 已于 2021-12-31 EOL，7 已于 2024-06-30 EOL。[发行模式与 EOL](https://www.centos.org/cl-vs-cs/)

## CentOS 8

- 内核 4.18+
- RHEL 8/Fedora 28
- nftable 替代 iptable
- firewalld 默认使用 nftable
- qemu 2.2
  - virt 仓库下 4.2
- 仓库
  - update 仓库没有了 - BaseOS/os + AppStream 取代
  - BaseOS/kickstart 停留在发布点状态
- 包
  - 新增 Cockpit

## CentOS 7

- 网卡名字会使用 eth 格式了而不是 bios 名字
- 移除 net-tools 包 - 没有了 ifconfig, netstat - 使用 iproute2
