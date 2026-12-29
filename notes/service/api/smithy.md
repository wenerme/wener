---
title: smithy
---

# smithy

- Smithy 是什么
  - 服务定义 DSL
  - DSL 支持 JSON 模式 - 对生成友好
  - 注重元数据 - 协议无关 - 主要用于代码生成
    - 这一点直接区别于 gql, grpc, openapi
  - 表达能力较强 - 支持扩展、限制、自定义类型、Annotation
  - 实现基于 Java - 使用起来相对麻烦
- 参考
  - [smithy-lang/smithy](https://github.com/smithy-lang/smithy)
    - Apache-2.0, Java
    - 用协议无关的 IDL 定义服务和数据类型，再由生成器产出客户端、服务端代码及文档；旧地址 `awslabs/smithy` 会转到这里。
  - [smithy 1.0 spec](https://awslabs.github.io/smithy/1.0/spec/index.html)
