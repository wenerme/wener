---
title: Nodejs Awesome
tags:
  - Awesome
---

# Nodejs Awesome

:::tip

- 最好选择 TypeScript 开发的或支持 TypeScript 的
- TypeScript 的 decorator 比 Java 的 Annotation 弱得多
  - 不支持获取字段实际类型信息 - 因为不存在这样的信息

:::

:::caution Nodejs 后端开发不太活跃

最近一两年 (2020-2021)，可能是因为 Go 和 Rust 的盛行，导致 Nodejs 的后端开发弱化了，很多项目开发都不太活跃。

:::

## 系统信息

- 参考
  - [sebhildebrandt/systeminformation](https://github.com/sebhildebrandt/systeminformation)
    - MIT, TypeScript, Node.js
    - 获取 CPU、内存、系统和硬件等信息；仅用于服务端，v6 要求 Node.js 20 或更高版本。

## DB

- 参考
  - [javascriptdata/danfojs](https://github.com/javascriptdata/danfojs)
    - MIT, TypeScript, TensorFlow.js
    - 面向结构化数据的 DataFrame 库，支持 Node.js 和浏览器，可与 TensorFlow.js 张量互转。
  - [SoftwareBrothers/adminjs](https://github.com/SoftwareBrothers/adminjs)
    - MIT, TypeScript, Node.js
    - 用应用已有的数据模型生成后台管理界面；部署时需接入应用自己的认证和权限检查。

| driver pkg     | db                   | notes    |
| -------------- | -------------------- | -------- |
| [pg] pg-hstore | PostgreSQL           |
| mysql2         | MySQL                |
| mariadb        | MariaDB              |
| sqlite3        | SQLite               |
| better-sqlite3 | SQLite               | 同步接口 |
| tedious        | Microsoft SQL Server |
| ibm_db         | DB2                  |

[pg]: https://github.com/brianc/node-postgres

- better-sqlite3
  - 支持自定义函数
  - 支持迭代 cursor
  - 支持 int64
  - Convince me to use better-sqlite3 [#262](https://github.com/WiseLibs/better-sqlite3/issues/262)
  - 参考
    - [WiseLibs/better-sqlite3#889](https://github.com/WiseLibs/better-sqlite3/issues/889)
      - 2022 年维护者说明不支持直接使用外部 SQLite 库；[编译文档](https://github.com/WiseLibs/better-sqlite3/blob/master/docs/compilation.md)提供使用自定义 `sqlite3.c` 和 `sqlite3.h` 源码编译的方式，不等同链接现成的 `.so` 或 `.a`。
    - [WiseLibs/better-sqlite3#480](https://github.com/WiseLibs/better-sqlite3/issues/480)
      - `Could not locate the bindings file` 可能是安装脚本被禁用，也可能是打包后原生模块查找路径不对；先检查安装日志、Node 版本和目标平台。
      - Electron 还需按[安装排障文档](https://github.com/WiseLibs/better-sqlite3/blob/master/docs/troubleshooting.md)重建原生模块，并在使用 asar 时解包原生库。
    - [m4heshd/better-sqlite3-multiple-ciphers](https://github.com/m4heshd/better-sqlite3-multiple-ciphers)
      - MIT, JavaScript, SQLite3MultipleCiphers
      - 加入 SQLite3MultipleCiphers 的 `better-sqlite3` fork，为数据库文件提供多个可选加密格式。
- ORM
  - [sequelize/sequelize](./sequelize.md)
    - Postgres, MySQL, MariaDB, SQLite, Microsoft SQL Server.
    - 因为需要支持很多 DB 类型，丢失一定的特性
    - [Use better-sqlite3 #11400](https://github.com/sequelize/sequelize/issues/11400)
  - prisma
  - [mikro-orm/mikro-orm](https://github.com/mikro-orm/mikro-orm)
    - MIT, Typescript
    - Data Mapper, Unit of Work, Identity Map
    - 使用注解定义模型
    - 基于 knex
    - 不支持多态关联 [mikro-orm#706](https://github.com/mikro-orm/mikro-orm/issues/706)
  - [drizzle-team/drizzle-orm](https://github.com/drizzle-team/drizzle-orm)
    - Apache-2.0, TypeScript
    - TypeScript ORM that feels like writing SQL.
  - [typeorm/typeorm](./typeorm.md)
    - Future of TypeORM [typeorm#3267](https://github.com/typeorm/typeorm/issues/3267)
    - 基于 typescript decoration 的 ORM
    - 🚧 开发缓慢
  - [bookshelf/bookshelf](https://github.com/bookshelf/bookshelf)
    - 基于 knex 的 ORM
    - 🚧 开发停止
  - [stephenh/joist-ts](https://github.com/stephenh/joist-ts)
    - TypeScript ORM for Postgres
- SQL Builder/Typed Schema/Query
  - [kysely-org/kysely](https://github.com/kysely-org/kysely)
    - type-safe typescript SQL query builder
    - 替代 knex
  - [knex/knex](https://github.com/knex/knex)
    - SQL Builder
    - Composite - 解耦构建最终 query 的过程
    - 对于基础的访问模式提供跨库支持
    - Postgres, MSSQL, MySQL, MariaDB, SQLite3, Oracle, Amazon Redshift
    - 🚧 开发缓慢
  - [gajus/slonik](https://github.com/gajus/slonik)
    - PostgreSQL client with strict types
    - string tag
  - [adelsz/pgtyped](https://github.com/adelsz/pgtyped)
  - [RobinBlomberg/kysely-codegen](https://github.com/RobinBlomberg/kysely-codegen)
    - schema -> ts
- [aerotoad/neboa](https://github.com/aerotoad/neboa)
  - AGPL-3.0, TS
  - Type-safe NoSQL with Node & SQLite
- [Vincit/objection.js](https://github.com/Vincit/objection.js)
  - The future of Objection.js [Vincit/objection.js#2335](https://github.com/Vincit/objection.js/issues/2335)
  - 🚧 开发停滞
  - SQL-friendly ORM
  - 基于 knex
- [balderdashy/waterline](https://github.com/balderdashy/waterline)
  - 🚧 开发停止 - 2021
- [dmfay/massive-js](https://gitlab.com/dmfay/massive-js)
  - data mapper for Node.js and PostgreSQL
- MongoDB
  - [Automattic/mongoose](https://github.com/Automattic/mongoose)
    - object modeling
- 有趣
  - [tndrle/node-sqlite3-wasm](https://github.com/tndrle/node-sqlite3-wasm)
    - MIT, JavaScript, WebAssembly
    - 面向 Node.js 的 SQLite WebAssembly 移植，支持文件系统访问。
  - [oguimbal/pg-mem](https://github.com/oguimbal/pg-mem)
  - [oguimbal/pgsql-ast-parser](https://github.com/oguimbal/pgsql-ast-parser)
  - [share/sharedb](https://github.com/share/sharedb)
    - MIT, JS
    - Realtime database backend based on Operational Transformation (OT)
  - [derbyjs/derby](https://github.com/derbyjs/derby)
    - MIT, JS
    - MVC framework making it easy to write realtime, collaborative applications that run in both Node.js and browsers

```ts
// PostgreSQL
// 支持的环境变量 https://www.postgresql.org/docs/current/libpq-envars.html
// PGHOST PGPORT PGUSER PGPASSWORD PGDATABASE PGSSLMODE PGOPTIONS
// 修改 search_path PGOPTIONS=-csearch_path=public
const { Client } = require('pg');
const client = new Client();
await client.connect();
const res = await client.query('SELECT $1::text as message', ['Hello world!']);
console.log(res.rows[0].message); // Hello world!
await client.end();
```

## Env

- [nvm](./nvm.md)
  - 独立 shell 脚本
  - [nvm-sh/nvm#1102 (comment)](https://github.com/nvm-sh/nvm/issues/1102#issuecomment-683291852)
- [n](https://github.com/tj/n)
  - node module
  - 👍 推荐
- pnpm setup
  - Could not infer shell type.
    - `SHELL=bash pnpm setup`
    - `export PNPM_HOME="/root/.local/share/pnpm"`
  - `curl -fsSL https://get.pnpm.io/install.sh | bash -`
  - `pnpm env use --global 16`
  - 不支持 MUSL
- [FNM](https://github.com/Schniz/fnm) Fast Node Manager
  - GPLv3, Rust
- [volta](https://github.com/volta-cli/volta)
  - BSD-2, Rust
- [asdf-vm/asdf](https://github.com/asdf-vm/asdf)
  - MIT, Shell
  - Elixir、Erlang、Node.js、Ruby

```bash
# n on alpine
apk add bash curl ca-certificates libstdc++ libgcc
curl -L https://raw.githubusercontent.com/tj/n/master/bin/n -o n
chmod u+x n
install -t /usr/local/bin n

# 官方镜像
# N_NODE_MIRROR=https://unofficial-builds.nodejs.org/download/release ./n --arch x64-musl lts
# 国内镜像
N_NODE_MIRROR=https://npmmirror.com/mirrors/node-unofficial-builds ./n --arch x64-musl lts

# 非 ROOT
export PATH=$HOME/n/bin:$PATH
export N_PREFIX=$HOME/n
```

- N_PREFIX=/usr/local
  - 缓存 n/versions
  - bin, include, lib, share
- 非 root 可以考虑 $HOME/n
- [Node Unofficial Builds Mirror](https://npmmirror.com/mirrors/node-unofficial-builds/)
- [NPM Mirror Binary](https://registry.npmmirror.com/binary.html?path=node-unofficial-builds/)

## Library

- job/cron/task/queue
  - bull
  - node-schedule
    - time-based scheduling, not interval-based scheduling
  - node-cron
  - cron
  - [graphile-worker](./graphile-worker.md)
    - MIT, TS
    - PostgreSQL LISTEN/NOTIFY
  - [timgit/pg-boss](./pg-boss.md)
    - MIT, JS
    - PostgreSQL SKIP LOCKED
    - Queueing jobs in Node.js using PostgreSQL like a boss
  - [breejs/bree](https://github.com/breejs/bree)
    - MIT, JS
    - scheduler with worker threads
  - ~~[agenda/agenda](https://github.com/agenda/agenda)~~
    - mongodb
    - 独立服务
    - Lightweight job scheduling
  - [kibertoad/toad-scheduler](https://github.com/kibertoad/toad-scheduler)
    - MIT, TS
    - In-memory Node.js and browser job scheduler
  - ~~[SGrondin/bottleneck](https://github.com/SGrondin/bottleneck)~~
- migration
  - @mikro-orm/migrations
  - knex/kysely
  - [sequelize/umzug](https://github.com/sequelize/umzug)
    - MIT, SQL/DSL
    - used by
      - sequelize
      - [MikroORM Migrations](https://mikro-orm.io/docs/migrations)
  - [salsita/node-pg-migrate](https://github.com/salsita/node-pg-migrate)
    - MIT, DSL
  - [graphile/migrate](https://github.com/graphile/migrate)
    - MIT, SQL
    - 支持 current 概念
  - [tj/node-migrate](https://github.com/tj/node-migrate)
    - MIT, Code
- WebSocket
  - [ws](https://github.com/websockets/ws)
    - JS 实现
    - isomorphic-ws 可用于 web
  - 参考
    - [uNetworking/uWebSockets.js](https://github.com/uNetworking/uWebSockets.js)
      - Apache-2.0, C++, Node.js
      - 基于 uWebSockets / uSockets 的 Node.js 原生 HTTP 和 WebSocket 服务端；上游示例从 GitHub tag 安装，而不是 npm registry。
- KV/Cache
  - [jaredwray/keyv](https://github.com/jaredwray/keyv)
- 资源池
  - 参考
    - [coopernurse/node-pool](https://github.com/coopernurse/node-pool)
      - npm `generic-pool`，用 Promise API 限制并发借用并复用连接等资源；资源的创建与销毁由调用方提供。
- Performance
  - [zertosh/v8-compile-cache](https://github.com/zertosh/v8-compile-cache)
    - cjs
- [runk/node-chardet](https://github.com/runk/node-chardet)
  - Character encoding detection
- Concurret/Thread/Worker/async
  - [piscinajs/piscina](https://github.com/piscinajs/piscina)
    - MIT, TS
    - Worker Thread Pool
  - [parallel-js/parallel.js](https://github.com/parallel-js/parallel.js)
    - multi-core processing utilities for Node
  - [greenlet](https://github.com/developit/greenlet)
    - Move an async function into its own thread
  - [andywer/threads.js](https://github.com/andywer/threads.js)
- Game Server/Server
  - [colyseus/colyseus](https://github.com/colyseus/colyseus)
    - MIT, TS
    - Multiplayer Framework for Node.js
- RPC/Network
  - grpc
  - buf
  - [SocketCluster/socketcluster](https://github.com/SocketCluster/socketcluster)
  - [moleculerjs/moleculer](https://github.com/moleculerjs/moleculer)
    - MIT, JS
    - Progressive microservices framework for Node.js

## Web

- [hono](https://github.com/honojs/hono)
- [fastify](./fastify.md)
  - 🌟 推荐
- [@whatwg-node/server](https://github.com/ardatan/whatwg-node)
  - adapter
- express
- koa
  - 🚧 开发停滞

## Framework

- [nestjs](../framework/nestjs.md)
  - trpc -> nestjs
    - [trpc-nestjs-adapter](https://github.com/macstr1k3r/trpc-nestjs-adapter/tree/master/src/lib)
    - 只支持 express
- TypeScript
  - [ts-rest](https://github.com/ts-rest/ts-rest)
  - trpc
  - [ecyrbe/zodios](https://github.com/ecyrbe/zodios)
    - zod, axio, nextjs, express
- [t3-oss/create-t3-app](https://github.com/t3-oss/create-t3-app)

## Network

- node-fetch - NodeJS v18 后内置 fetch
- https-proxy-agent
- socks-proxy-agent
- proxy-from-env
- websocket
- [ws](https://github.com/websockets/ws)
- [µWebSockets.js]
  - [uWebSockets](https://github.com/uNetworking/uWebSockets)

## Server

- 日志
  - [pinojs/pino](https://github.com/pinojs/pino)
- Runtime
  - [bytenode/bytenode](https://github.com/bytenode/bytenode)
    - bytecode compiler for Node.js
    - V8 bytecode
- Scraper/爬虫
  - [apify/crawlee](https://github.com/apify/crawlee)
  - [x-crawl](https://github.com/coder-hxl/x-crawl)
  - [WebScrapingAPI](https://www.webscrapingapi.com/)
  - [node-osmosis](https://github.com/rchipka/node-osmosis)
- JQuery/DOM
  - [jsdom/jsdom](https://github.com/jsdom/jsdom)
  - [cheeriojs/cheerio](https://github.com/cheeriojs/cheerio)
- CUI/Command Line/CLI/Arguement Parser
  - [minimistjs/minimist](https://github.com/minimistjs/minimist)
  - [sindresorhus/meow](https://github.com/sindresorhus/meow)
  - [vercel/arg](https://github.com/vercel/arg)
    - MIT, JavaScript
    - 简单的命令行参数解析器。
- CLI Builder
  - 参考
    - [infinitered/gluegun](https://github.com/infinitered/gluegun)
      - MIT, TypeScript
      - 构建 Node.js 命令行应用的工具包，支持 TypeScript 和 JavaScript。
  - [tj/commander.js](https://github.com/tj/commander.js)
    - MIT, JS
  - [privatenumber/cleye](https://github.com/privatenumber/cleye)
  - [yargs](https://github.com/yargs/yargs)
    - MIT, JS
  - [oclif](https://github.com/oclif/oclif)
    - MIT, TS
    - by Salesforce
    - 生成
    - used by
      - built out of [heroku/cli](https://github.com/heroku/cli)
      - [salesforcecli/cli](https://github.com/salesforcecli/cli)
      - [Shopify CLI Tools](https://shopify.dev/docs/apps/tools/cli)
      - [Twilio CLI](https://www.twilio.com/docs/twilio-cli)
- Terminal Text Color
  - [chalk](https://github.com/chalk/chalk)
  - picocolors
  - [sindresorhus/yoctocolors](https://github.com/sindresorhus/yoctocolors)
  - [jorgebucaran/colorette](https://github.com/jorgebucaran/colorette)
  - [lukeed/kleur](https://github.com/lukeed/kleur)
- CLI Helper/terminal ui/tui/prompt
  - [colors](https://github.com/Marak/colors.js)
    - Color manipulation
  - [larswaechter/voici.js](https://github.com/larswaechter/voici.js)
    - Print table
  - execa
  - winston
    - logging
  - [sindresorhus/get-stdin](https://github.com/sindresorhus/get-stdin)
  - [sindresorhus/conf](https://github.com/sindresorhus/conf)
  - [SBoudrias/Inquirer.js](https://github.com/SBoudrias/Inquirer.js)
    - collection of common interactive command line user interfaces
- shell/script
  - [sindresorhus/execa](https://github.com/sindresorhus/execa)
    - MIT, JS+TS
  - [shelljs/shelljs](https://github.com/shelljs/shelljs)
    - BSD-3, JS
    - Portable Unix shell commands for Node.js
  - [google/zx](https://github.com/google/zx)
    - Apache-2.0, JavaScript
    - 使用 JavaScript 编写和执行 shell 脚本。
- [sindresorhus/awesome-nodejs](https://github.com/sindresorhus/awesome-nodejs)

## FFI

- node-ffi
  - ffi-napi
- ref-napi
- sbffi
- napi-addon
- napi-addon-sb
- bun:ffi
  - 🌟 最佳选择 - 使用简单，性能好，使用 tinycc jit，但是需要 bun
  - bun 只能在 glibc os 运行 - 不支持 musl
- ~~[bitair-org/linker.js](https://github.com/bitair-org/linker.js)~~
  - Access Python & C-shared from Node.js
  - `@bitair/linker.js`
- [dyncall](https://dyncall.org/)

## Sandbox/VM

- vm
- [justjake/quickjs-emscripten](https://github.com/justjake/quickjs-emscripten)
- v8 Isolate
  - 参考
    - [laverdet/isolated-vm](https://github.com/laverdet/isolated-vm)
      - ISC, C++
      - Node.js 的 V8 Isolate 接口；Node.js 20 及以上需使用 `--no-node-snapshot`，版本需与 Node.js 对应。
  - ~~[patriksimek/vm2](https://github.com/patriksimek/vm2)~~
- [google/nsjail](https://github.com/google/nsjail)
  - light-weight process isolation tool
  - [windmill-labs/windmill](https://github.com/windmill-labs/windmill)
