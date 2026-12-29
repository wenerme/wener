---
title: PostgreSQL as Queue
---

# PostgreSQL as Queue

## Resources

- [PGCon 2016: Queues](https://www.pgcon.org/2016/schedule/attachments/414_queues-pgcon-2016.pdf)
- [Hacker News Discussion](https://news.ycombinator.com/item?id=21536698)
- [Postgres Queues (Brandur)](https://brandur.org/postgres-queues)
- [Boring Technology Club](http://boringtechnology.club/)
- 参考
  - [Muhammad-Magdi/pgmq-js](https://github.com/Muhammad-Magdi/pgmq-js)
    - Apache-2.0, TypeScript
    - PGMQ 的 JavaScript 客户端，用于发送、读取和归档自有 PostgreSQL 队列中的消息；数据库端仍需安装 PGMQ。
  - [message-db/message-db](https://github.com/message-db/message-db)
    - MIT, Shell
    - 基于 PostgreSQL 的事件和消息存储，提供服务端函数供 Pub/Sub、Event Sourcing 使用；仓库最近一次推送为 2024 年 4 月，采用前需评估维护情况。

## Implementations

- [QueueClassic/queue_classic](https://github.com/QueueClassic/queue_classic)
- [que-rb/que](https://github.com/que-rb/que)
  - Uses advisory locks for speed and reliability.
