---
title: Ansible Version
tags:
  - Version
---

# Ansible Version

- 参考
  - [Thoughts on Restructuring the Ansible Project](https://www.ansible.com/blog/thoughts-on-restructuring-the-ansible-project)
    - 拆分 ansible 和 ansible-base

## 发行时间

- `ansible` 是包含 collections 的社区包，`ansible-core` 是独立发布的执行引擎。版本对应关系见[发布与维护策略](https://docs.ansible.com/ansible/latest/reference_appendices/release_and_maintenance.html)，日期以 PyPI 首个正式制品的上传日（UTC）为准。

### ansible

| ver | date | core |
| --- | --- | --- |
| [15.0.0](#ansible-15) | 2026-11-17 | 2.22 |
| 14.0.0 | 2026-06-02 | 2.21 |
| 13.0.0 | 2025-11-19 | 2.20 |
| 12.0.0 | 2025-09-09 | [2.19](#ansible-core-219) |
| 11.0.0 | 2024-11-19 | 2.18 |
| 10.0.1 | 2024-06-06 | [2.17](#ansible-core-217) |
| 9.0.1 | 2023-11-21 | 2.16 |
| 8.0.0 | 2023-05-30 | 2.15 |
| 7.0.0 | 2022-11-22 | 2.14 |
| 6.0.0 | 2022-06-21 | 2.13 |
| 5.0.1 | 2021-12-02 | 2.12 |
| [4.0.0](#ansible-40) | 2021-05-18 | [2.11](#ansible-core-211) |
| [3.0.0](#ansible-30) | 2021-02-18 | [ansible-base 2.10](#ansible-base-210) |

- [Ansible on PyPI](https://pypi.org/project/ansible/#history) · [社区包 Porting Guides](https://docs.ansible.com/ansible/latest/porting_guides/porting_guides.html)

### ansible-core

| ver | date |
| --- | --- |
| 2.22 | 2026-11-02 |
| 2.21 | 2026-05-18 |
| 2.20 | 2025-11-04 |
| [2.19](#ansible-core-219) | 2025-07-21 |
| 2.18 | 2024-11-04 |
| [2.17](#ansible-core-217) | 2024-05-20 |
| 2.16 | 2023-11-06 |
| 2.15 | 2023-05-15 |
| 2.14 | 2022-11-07 |
| 2.13 | 2022-05-16 |
| 2.12 | 2021-11-08 |
| [2.11](#ansible-core-211) | 2021-04-26 |

- [ansible-core on PyPI](https://pypi.org/project/ansible-core/#history)

## ansible 15

- 基于 ansible-core 2.22。Ansible 15.1 安装包要求控制端 Python 3.13+，升级前检查 CI 和 execution environment 的 Python 版本。
- 自定义 callback 收到的任务结果已遮盖注册过的 secret。依赖旧 `no_log` 占位符或自行过滤结果的插件需要复测。
- [Ansible 15 Porting Guide](https://docs.ansible.com/projects/ansible/latest/porting_guides/porting_guide_15.html) · [Ansible 15.1 on PyPI](https://pypi.org/project/ansible/15.1.0/)

## ansible-core 2.19

- 重写 templating，条件表达式默认要求布尔值，多轮模板求值不再受支持。升级前用真实变量重跑 playbook，检查隐式真值判断和动态生成的表达式。
- [ansible-core 2.19 Porting Guide](https://docs.ansible.com/projects/ansible/latest/porting_guides/porting_guide_core_2.19.html)

## ansible-core 2.17

- 目标节点不再支持 Python 2.7 和 3.6，执行 Python 模块至少需要 3.7。升级到 Ansible 10 或 ansible-core 2.17 时，应先检查被管理节点的解释器版本。[2.17 Porting Guide](https://docs.ansible.com/ansible/latest/porting_guides/porting_guide_core_2.17.html)

## ansible 4.0

- ansible-core 2.11
- 参考
  - [CHANGELOG-v4](https://github.com/ansible-community/ansible-build-data/blob/main/4/CHANGELOG-v4.rst)

```bash
# 获取当前安装版本
python -c 'from ansible_collections.ansible_release import ansible_version; print(ansible_version)'
```

## ansible-core 2.11

- ansible-base 重命名为 ansible-core
- 可从 collection 执行 playbooks
- 可从本地安装 Ansible Collections
- reinstall collection 可升级
- 参考
  - [CHANGELOG-v2.11](https://github.com/ansible/ansible/blob/stable-2.11/changelogs/CHANGELOG-v2.11.rst)

```bash
# 从 collection 执行 playbook
ansible-playbook my_namespace.my_collection.playbook1 -i ./myinventory
```

```yaml
# collection 中的 playbook
- import_playbook: my_namespace.my_collection.playbookX
```

## ansible 3.0

- 基于 ansible-base 2.10（2.11 起改名为 ansible-core）
- all-in-one
  - core+[collections](https://github.com/ansible-community/ansible-build-data/blob/main/3/ansible-3.build)
- 参考
  - [CHANGELOG-v3](https://github.com/ansible-community/ansible-build-data/blob/main/3/CHANGELOG-v3.rst)
  - [Ansible 3.0.0 QA](https://www.ansible.com/blog/ansible-3.0.0-qa)
    - 每 3 周一个小版本
    - ansible-core 发布后会发布大版本 - 一般 6 个月

## ansible-base 2.10

- 将非 base 模块划分为小的 collection，由 galaxy 分发
  - collection 能够包含几乎所有的 ansible 扩展点 - roles, plugins, modules, playbooks
  - 替代之前 galaxy 的 role 分发模式
  - ansible-base 3 MB 安装后 14 MB
  - ansible 44 MB 安装后 334 MB
- 内置 [collection](https://docs.ansible.com/ansible/2.10/collections/index.html) 列表
- 新增 ansible-base 包
- [CHANGELOG-v2.10](https://github.com/ansible/ansible/blob/stable-2.10/changelogs/CHANGELOG-v2.10.rst)
- unvault - 新增 lookup 插件 - 读取加密文件内容
- 废弃 hash_behaviour
- 停止支持 Windows Server 2008
- fact 包含 ansible_processor_nproc

:::note

- 尚且无法执行 collection 中的 playbooks - [#67435](https://github.com/ansible/ansible/pull/67435)

:::

## 2.9

- 新增命令行补全

```bash
# 参数补全
python -m pip install argcomplete

# 启用补全
activate-global-python-argcomplete
# 或
eval $(register-python-argcomplete ansible)
eval $(register-python-argcomplete ansible-config)
eval $(register-python-argcomplete ansible-console)
eval $(register-python-argcomplete ansible-doc)
eval $(register-python-argcomplete ansible-galaxy)
eval $(register-python-argcomplete ansible-inventory)
eval $(register-python-argcomplete ansible-playbook)
eval $(register-python-argcomplete ansible-pull)
eval $(register-python-argcomplete ansible-vault)
```
