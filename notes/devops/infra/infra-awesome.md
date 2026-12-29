---
title: OPS Awesome
tags:
  - Awesome
---

# OPS Awesome

- 自动化工具
- 配置管理
- 任务执行
- 资源管理
- 应用部署

---

- Ansible
  - RedHat 收购
  - 不需要 Agent
  - Push 为主，Pull 为辅
  - [AWX](./ansible/ansible-awx.md) Web 工具
- CFEngine
- Chef
- Puppet
- saltstack
- 声明式
  - Terraform
  - Pulumi
  - crossplane

## Cloud

- [crossplane/crossplane](https://github.com/crossplane/crossplane)
  - AWS, GCP, Azure, Rook, Alibaba Cloud
- [argoproj-labs/argo-cloudops](https://github.com/argoproj-labs/argo-cloudops)

## Reference

- [gofireflyio/aiac](https://github.com/gofireflyio/aiac)
  - Apache-2.0, Go
  - 使用 OpenAI、Amazon Bedrock 或 Ollama 等模型生成基础设施代码和配置；生成结果应在应用前审查。
- [purpleidea/mgmt](https://github.com/purpleidea/mgmt)
  - GPL-3.0, Go
  - 事件驱动的配置管理工具，持续监听变化并并行协调资源，也支持分布式 agent。
- [Emerging Architectures for Modern Data Infrastructure](https://a16z.com/2020/10/15/the-emerging-architectures-for-modern-data-infrastructure/)
  - [HN](https://news.ycombinator.com/item?id=24814687)

## Access

- [seknox/trasa](https://github.com/seknox/trasa)
  - Zero Trust Service Access
- [hashicorp/boundary](https://github.com/hashicorp/boundary)
