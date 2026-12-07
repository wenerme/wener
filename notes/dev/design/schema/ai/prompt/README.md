---
title: AI Prompt Schema
tags:
  - Design
---

# AI Prompt Schema

- 提示词模板可以复用或编辑；执行记录保存实际使用的模板版本与快照，后续改模板不影响历史执行。

| subject | for |
| --- | --- |
| [`ai_prompt_template`](./ai_prompt_template.pg.sql) | 可复用的提示词定义、输入输出 schema、默认值与配置 |
| [`ai_prompt_run`](./ai_prompt_run.pg.sql) | 一次执行与生成批次；保留模板引用、版本、快照、输入、输出和用量 |
