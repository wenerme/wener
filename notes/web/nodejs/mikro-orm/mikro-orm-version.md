---
tags:
  - Version
---

# MikroORM Version

## MikroORM v7

- 稳定版 [v7.2.13](https://github.com/mikro-orm/mikro-orm/releases/tag/v7.2.13)（2026-11-27）
- 原生 ESM，要求 Node.js 22.17+ 和 TypeScript 5.8+。CommonJS 项目通过 `require(esm)` 使用。
- 迁移时改用支持 ESM 的 TypeScript 模块配置，例如 `module: nodenext`，并将 `mikro-orm-esm` 命令改为 `mikro-orm`。
- `MikroORM.init` 现在要求传入 options。默认事务传播改为 `REQUIRED`，依赖嵌套事务的代码应显式指定原行为。[v6 → v7 迁移指南](https://mikro-orm.io/docs/upgrading-v6-to-v7)
- decorator
  - `@mikro-orm/decorators/legacy` - experimentalDecorators: true, reflect-metadata
  - `@mikro-orm/decorators/es` - Stage 3 decorators

## MikroORM v6

- 类型
  - populate 类型安全
  - Opt 类型 - 解决之前需要 OptionalProps 的问题，不好扩展
  - Hidden 类型 - 序列化后字段不存在
  - BaseEntity 不再需要类型参数，通过 PrimaryKeyProp 定义
  - `[Config]?: DefineConfig<{ forceObject: true }>;`
    - 序列化后类型为 object
- 查询
  - populate 支持 `*` - 所有，之前的 true
  - populate 支持 `$infer` - 基于查询
  - Collection 接口功能完善 - 类似 数组
  - findByCursor - 基于游标分页
  - 关联子查询 $some, $none, $every
- helper
  - rel
  - ref
- [dataloader](https://mikro-orm.io/docs/dataloaders)
- Logging
  - 支持 label、context
  - 可以按需关闭
- 可以扩展 EntityManager
- 解决默认 require 插件依赖问题
- `MikroORM.initSync`
- 元数据生成 adapter
  - GeneratedCacheAdapter
  - `npx mikro-orm cache:generate --combined`
  - 可以避免 reflect-metadata 、 @mikro-orm/reflection
- 参考
  - [v6.2.5](https://github.com/mikro-orm/mikro-orm/releases/tag/v6.2.5)：修复 joined 策略加载含自定义类型的关联对象，并允许显式指定 `runtimeType`。
  - [v6.1.2](https://github.com/mikro-orm/mikro-orm/releases/tag/v6.1.2)：进程中已设置的环境变量优先于 `.env`；entity generator 可选用自定义或框架的基础实体。
  - [v6.0.6](https://github.com/mikro-orm/mikro-orm/releases/tag/v6.0.6)：修复 `em.insertMany` 只有一个输入时未返回主键数组的问题。

```ts
MikroORM.init({
  metadataCache: {
    enabled: true,
    adapter: GeneratedCacheAdapter,
    options: { data: require('./temp/metadata.json') },
  },
});

//
MikroORM.init({
  dataloader: Dataloader.ALL,
});
```
