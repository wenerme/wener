---
title: Pi Roam
---

# Pi Roam

- [Pi Roam](https://github.com/earendil-works/pi/tree/main/apps/roam)
  - MIT, TypeScript, Chord, Pi Durable
- 底层：[Chord](../chord/README.md) 管跨进程对象和状态传递；[Pi Durable](../pi-durable.md) 管 Agent 执行与恢复。
- References
  - [Installation](https://github.com/earendil-works/pi/blob/main/apps/roam/docs/install.md)
  - [Model providers](https://github.com/earendil-works/pi/blob/main/apps/roam/plugins/providers/README.md)

```bash
pi-roam status # 运行状态
pi-roam paths  # 所有路径
pi-roam config check

pi-roam plugin list
pi-roam plugin off pi.radius # 一般不需要 radius
pi-roam plugin on pi.debug # 开启可以看到 debug 的session 信息
```

| item    | path                                          |
| ------- | --------------------------------------------- |
| config  | ~/.config/pi/server/default                   |
| plugins | ~/.config/pi/server/default/plugins           |
| plugins | ~/.config/pi/plugins                          |
| data    | ~/.local/share/pi/pis/default                 |
| state   | ~/.local/state/pi/pis/default                 |
| cache   | ~/.cache/pi/pis/default                       |
| log     | ~/.local/state/pi/pis/default/logs/server.log |
| sources | ~/.local/share/pi/pis/default/plugin-sources  |
| copies  | ~/.local/share/pi/pis/default/plugin-copies   |

## Insight

```
<plugin>.<short>
```

- thing
  - kind

| plugin                | kind                                                                                         |
| --------------------- | -------------------------------------------------------------------------------------------- |
| pi.markdown-documents | document                                                                                     |
| pi.canvas             | board                                                                                        |
| pi.html-widgets       | widget                                                                                       |
| pi.sessions           | agent、defaults                                                                              |
| pi.prompt             | instructions、agents-files、skills、templates                                                |
| pi.harness            | codemode、places、tools                                                                      |
| pi.mcp                | files、server                                                                                |
| pi.providers          | compatible（+ 每个内置 provider 一个 kind：anthropic、openai、openai-codex、google… 共 30+） |
| pi.radius             | account、machine、models                                                                     |
| pi.secrets            | settings、file、macos-keychain                                                               |
| pi.backup             | backup                                                                                       |
| pi.ssh                | host                                                                                         |
| pi.ports              | forwards                                                                                     |
| pi.environments       | this-device                                                                                  |
| pi.public-address     | address                                                                                      |
| pi.agent-to-agent     | messages                                                                                     |

- pi.tools / pi.model-tools / pi.subagents / pi.context / pi.control / pi.docs / pi.terminals / pi.vcs
