---
tags:
  - Awesome
---

# DevOps Awesome

- [1Panel-dev/1Panel](https://github.com/1Panel-dev/1Panel)
  - GPLv3, Golang, Vue
- [GoogleCloudPlatform/iap-desktop](https://github.com/GoogleCloudPlatform/iap-desktop)
  - IAP - TCP-over-HTTPS
  - [HN](https://news.ycombinator.com/item?id=28441104)
- [ockam-network/ockam](https://github.com/ockam-network/ockam)
  - Apache-2.0, Rust, Elixir
  - End-to-end encryption and mutual authentication for distributed applications
- [ghostunnel/ghostunnel](https://github.com/ghostunnel/ghostunnel)
  - Apache-2.0, Go
  - SSL/TLS proxy with mTLS for securing non-TLS backend applications.
- [mistio/mist-ce](https://github.com/mistio/mist-ce)
  - Apache-2.0, Python
  - multicloud management platform
- [zhihu/cmdb](https://github.com/zhihu/cmdb)
- [ixrjog/opscloud4](https://github.com/ixrjog/opscloud4)
- [Normation/rudder](https://github.com/Normation/rudder)
  - GPLv3, Scala
  - configuration and security automation platform
- WebUI
  - https://www.webmin.com
  - http://phpdhcpadmin.sourceforge.net/
- 参考
  - [habitat-sh/habitat](https://github.com/habitat-sh/habitat)
    - Apache-2.0, Rust
    - 构建平台无关的应用制品，并将运行、更新和故障处理等自动化行为与应用打包。
  - [webmin/webmin](https://github.com/webmin/webmin)
    - BSD-3-Clause, HTML
    - 基于 Web 的系统管理面板，用于管理自有类 Unix 服务器和服务。
- 配置/模板
  - [hairyhenderson/gomplate](https://github.com/hairyhenderson/gomplate) - 支持数据源的命令行模板
    - 来源支持 JSON, EJSON, YAML, AWS EC2 metadata, Consul, Vault
    - binary 约 80MB
    - slim - UPX - https://github.com/hairyhenderson/gomplate/issues/326
  - [gliderlabs/sigil](https://github.com/gliderlabs/sigil)
    - BSD-3, Go
    - binary 约 7MB
    - text/template
  - [hashicorp/consul-template](https://github.com/hashicorp/consul-template)
    - MPLv2, Go
    - 使用 consul, vault, nomad 信息生成
- env/环境变量
  - [hashicorp/envconsul](https://github.com/hashicorp/envconsul)
    - MPLv2, Golang
    - 动态修改启动进程的环境变量
    - 支持 consul 和 vault 输入
  - [sorah/envchain](https://github.com/sorah/envchain)
    - MIT, C
    - env from macOS Keychain / gnome-keyring
- Automation/Agent/Configuration Management Tools/配置管理/自动化运维
  - Ansible
  - Ansible Pull
  - Terraform
  - Tofu
  - [puppetlabs/puppet](https://github.com/puppetlabs/puppet)
    - Apache-2.0, Ruby
  - [chef/chef](https://github.com/chef/chef)
    - Apache-2.0, Ruby
  - [saltstack/salt](https://github.com/saltstack/salt)
    - Apache-2.0, Python
  - Chef
  - [cfengine/core](https://github.com/cfengine/core)
    - GPLv3, C
  - Fleet
  - Consul Agent
  - HashiCorp Nomad
  - Zabbix Agent
  - RunDeck
- https://12factor.net/

## Reading

- https://www.opsschool.org/

## CMDB

- [allegro/ralph](https://github.com/allegro/ralph)
  - Apache-2.0, Python
- https://github.com/topics/cmdb

## SRE

- https://sre.google/sre-book/table-of-contents/
  - https://sre.google/sre-book/monitoring-distributed-systems/
    - The Four Golden Signals
      - Latency - 延迟
      - Traffic - 流量
      - Errors - 错误率
      - Saturation - 饱和度

## 远程控制

- [rustdesk/rustdesk](https://github.com/rustdesk/rustdesk)
- [quasar/Quasar](https://github.com/quasar/Quasar)
  - MIT, C#
  - for Windows
- TTY
  - [zhaojh329/rtty](https://github.com/zhaojh329/rtty)
    - MIT, C
- [rev1si0n/lamda](https://github.com/rev1si0n/lamda)
  - Android
  - RE
