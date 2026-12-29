---
tags:
  - FAQ
---

# MikroORM FAQ

## Wildcard schema 的 lazy load

- 参考
  - [mikro-orm/mikro-orm#3270](https://github.com/mikro-orm/mikro-orm/issues/3270)
    - 5.2.1 的报告中，两个实体使用 `schema: '*'`，从指定 schema 加载 owner 后调用 collection 的 `loadItems()` 却查询了 `public`；维护者确认复现。
    - 当时可在查询 owner 时 `populate: ['flows']`，或调用 `em.populate(integration, ['flows'], { schema })`；具体修复版本未确认。
    - [多 schema 文档](https://mikro-orm.io/docs/multiple-schemas)说明 wildcard schema 在运行时由查询、EntityManager 或 ORM 配置的 schema 替换。

## LockMode

```
OPTIMISTIC
PESSIMISTIC_READ
PESSIMISTIC_WRITE
PESSIMISTIC_PARTIAL_WRITE
PESSIMISTIC_WRITE_OR_FAIL
PESSIMISTIC_PARTIAL_READ
```

- PESSIMISTIC_WRITE_OR_FAIL
  - FOR UPDATE NOWAIT

## Transaction query already complete

## toPOJO vs toObject

- toObject
  - 正常使用，会遵循 hidden
  - `toObject<Ignored extends EntityKey<Entity> = never>(ignoreFields?: Ignored[]): Omit<EntityDTO<Entity>, Ignored>`
    - `EntityTransformer.toObject(this.entity, ignoreFields)`
- toPOJO - 内部机制
  - 主要用于缓存
  - `toPOJO(): EntityDTO<Entity>`
    - `EntityTransformer.toObject(this.entity, [], true) as EntityDTO<Entity>`
- toJSON - 业务逻辑、展示
  - hidden, 遵循 serializedName, serializer
  - `toJSON(...args: any[]): EntityDictionary<Entity>`
    - `(entity as Dictionary).toJSON(...args)`
- toReference
  - `toReference(): Ref<Entity> & LoadedReference<Loaded<Entity, AddEager<Entity>>>`
