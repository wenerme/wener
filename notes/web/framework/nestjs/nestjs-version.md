---
tags:
  - Version
---

# NestJS Version

## NestJS 12

- 稳定版 [12.6.3](https://github.com/nestjs/nest/releases/tag/v12.6.3) - 2026-11-26。
- 框架包改为 ESM-only，CommonJS 应用依赖 Node.js 的 `require(esm)`。运行应用与使用 CLI 生成器的 Node.js 要求不同，后者需要 22.22.3+、24.15+ 或 26+ 的对应版本系列。
- `nest upgrade` 会对齐受支持的 `@nestjs/*` 依赖并迁移到 TypeScript 6。v12 也新增基于 Standard Schema 的校验和序列化。见 [Migration Guide](https://docs.nestjs.com/migration-guide)。

## NestJS 11

- 依赖升级
  - Node v20+
  - express v5
  - fastify v5
- 增加 JsonLooger
- 优化默认 Logger
- microservices 支持 nats

## NestJS 10

- Node v16+
- target ES2021, 之前 es6
- TypeScript 4.8+
- CacheModule @nestjs/common -> @nestjs/cache-manager
- @Search
  - https://github.com/nestjs/nest/issues/10420
- @HostParams 支持返回 Controller 里通过 regex 匹配的 host，取 regex group 名字
- https://docs.nestjs.com/migration-guide
