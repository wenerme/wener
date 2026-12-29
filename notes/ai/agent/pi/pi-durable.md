---
title: Pi Durable
---

# Pi Durable

- [earendil-works/pi](https://github.com/earendil-works/pi)
  - MIT, TypeScript, Chord
  - `@earendil-works/pi-durable` 是可嵌入的 Agent Harness：用 pi-ai 调模型，用 [Chord](./chord/README.md) 表示文档状态变更，把会话、工具调用和任务检查点保存在同一套存储里。
- [v1.11.0 README][durable-readme] · [规格][durable-spec] · [示例][durable-examples]。上游标为 Experimental，API 可能随版本变化。

## 执行模型

| 对象 | 用途 |
| --- | --- |
| Harness / Session | Harness 管理一次存储打开与执行；底层 Session 串行受理变更，原子提交记录和文档。一个存储只由一个写入者驱动。 |
| Conversation / Entry | Conversation 是对话范围；Entry 是不可变的历史记录，例如 `pi.user`、`pi.assistant`、`pi.tool-result`。模型上下文只是历史的一种视图。 |
| Submission | 输入的持久受理记录。`submit()` 返回可等待的回执，不代表回答已经生成；`wait()` 得到 `done` 或 `unanswered`。 |
| Run / Turn | Run 从输入开始，可能经过多轮；一轮包含一次模型响应和它发起的工具调用。 |
| Task | 带检查点的状态机。`pi.generation` 调模型，并拥有这一轮的 `pi.tool` 任务；等工具结束后再进入下一轮。 |
| Document | 可更新的 JSON 状态，与历史和任务一起提交。`pi.agent` 保存模型与扩展选择，`pi.inbox` 保存待处理输入，`pi.live` 保存执行进度。 |

```text
submit(input) → 持久受理 → pi.generation → pi.assistant
                                  ↑             ↓ 有工具调用
                                  └── pi.tool-result ← pi.tool × n

生成最终回答 → Submission.done
```

- 忙碌时，普通输入默认排到下一个 Run；`whenBusy: "steer"` 可在当前工具轮之后插入，`"reject"` 则不受理。当前 Run 已回答但还在等 after-run 任务时，Conversation 仍算忙碌：此时 `steer` 会排到下一 Run，即使同时设置了 `whenIdle: "reject"`。后者只拒绝空闲时的提交；两个选项都不绑定 Run ID，不能保证输入只在当前 Run 生效。
- `watch()` 先给当前窗口，再给 Chord 增量；断线后从当前视图接入，缺失的较早记录另行分页读取。正式 Entry 和任务状态先持久化再发布；流式文本、工具输出可走 deferred commit，界面看到的最后一小段可能尚未落盘。

## 恢复与副作用

- 打开同一个存储后用 `resume()` 继续未完成的任务；`submit()` 和 `wait()` 也会启动调度。恢复需要宿主重新提供模型、扩展和工具定义，存储里不会保存这些可执行代码。取消 `wait()` 只结束等待，不会中止 Run。
- 同一 Conversation 内，同一个 `requestId` 找回原 Submission，不会再次提交；该 ID 应对应一个逻辑请求，不能用来替换原输入。已有回执 ID 时可用 `harness.submission(id)` 找回句柄。
- **外部副作用不在 Session 事务内**：先存意图，再执行，最后存结果。进程可能恰好在执行之后、结果提交之前退出。工具只有声明 `replay: "safe"` 才会在这种中断后重跑；其他工具返回中断结果。写外部系统时，用稳定的幂等键或可查询的远端回执做恢复，不能把本地检查点当成端到端 exactly-once。
- 任务可以持久等待时间或类型化 Signal，例如等审批结果。等待不占用正在执行的阶段；若宿主可被驱逐，宿主须负责唤醒并调用 `resume()`。Signal 的发送权限也由宿主校验。

## 存储

| 后端 | 边界 |
| --- | --- |
| MemoryStorage | 适合测试或临时运行，退出后不可恢复。 |
| Node SQLite | `openNodeSqliteStorage()`；默认 WAL、`synchronous = NORMAL`。可恢复进程中断，不保证断电前最后一批提交都在。 |
| Node JSONL | `openNodeJsonlStorage()`；追加写入并在内存保留历史，长会话优先考虑 SQLite。旁路查看时，Storage 和 Harness 都打开为只读。 |
| IndexedDB | 浏览器存储，宿主需保证同一数据库只有一个所有者，例如用 Web Lock。 |
| Cloudflare Durable Objects | 有 SQLite 存储适配器；Alarm 和唤醒策略由宿主实现。 |
| Chord StoreStorage | 在宿主的 Chord Store 中存 Durable 记录，可与应用自己的表共用存储。 |

## 最小例子：SQLite + Faux 模型

示例用 Node.js 22.19.0+，不调用真实模型，也不需要 API Key。再次运行并使用同一个 SQLite 文件，会取回同一条 Submission，而不是再写一条用户消息。

```bash
npm i @earendil-works/pi-durable@1.11.0 @earendil-works/pi-ai@1.11.0 @earendil-works/chord@1.11.0
node demo.mjs
```

```js title="demo.mjs"
import { BACKGROUND_CONTEXT as ctx } from '@earendil-works/chord/context';
import { createModels } from '@earendil-works/pi-ai/models';
import { fauxAssistantMessage, fauxProvider } from '@earendil-works/pi-ai/providers/faux';
import { AssistantEntry, Harness, createRegistry } from '@earendil-works/pi-durable';
import { openNodeSqliteStorage } from '@earendil-works/pi-durable/storage/sqlite/node';

const faux = fauxProvider();
faux.setResponses([fauxAssistantMessage('Hello from Faux.')]);
const models = createModels();
models.setProvider(faux.provider);

const db = await openNodeSqliteStorage(process.env.DURABLE_DB ?? './demo.sqlite');
const harness = await Harness.open(db, { models, registry: createRegistry() }, ctx);
try {
  const root = await harness.root(ctx, { agent: { model: { provider: 'faux', modelId: 'faux-1' } } });
  const submission = await root.submit({ type: 'input', content: 'Say hello.', requestId: 'hello-1' }, ctx);
  const result = await submission.wait(ctx);
  if (result.status === 'done' && result.type === 'input') {
    const entry = await root.commit(tx => tx.entry(AssistantEntry, result.answer), ctx);
    const message = entry?.model?.[0];
    if (message?.role === 'assistant') console.log(submission.id, message.content);
  } else {
    console.log(submission.id, result.status);
  }
} finally {
  await harness.close(ctx);
}
```

## 与 Pi 应用的关系

- **Pi CLI** 的会话历史与 Durable 的 Task 检查点不是同一层；不能把普通 Pi CLI 的 JSONL 当作 Durable 的 JSONL 存储打开。
- **[Pi Roam](./roam/README.md)** 和 **[P2][p2-worker]** 在会话 worker 内打开 Harness，用 Chord Store 保存执行记录。应用负责认证、管理 worker、提供模型及工具环境；Durable 负责接收输入、推进 Run、恢复检查点。
- **[Workflow Design](../../../dev/design/workflow/README.md)** - 二者都需要把外部副作用与状态提交分开。Pi Durable 的内建执行模型围绕 Agent Conversation 和 Task，不要求采用特定工作流产品或部署拓扑。

[durable-readme]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/durable/README.md
[durable-spec]: https://github.com/earendil-works/pi/blob/v1.11.0/packages/durable/docs/spec.md
[durable-examples]: https://github.com/earendil-works/pi/tree/v1.11.0/packages/durable/test/examples
[p2-worker]: https://github.com/earendil-works/pi/blob/v1.11.0/apps/p2/src/runtime/worker.ts
