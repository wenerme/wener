---
tags:
  - Awesome
---

# AI Agent Awesome

- TUI Agent/CLI Agent
  - 参考
    - [entropy-research/Devon](https://github.com/entropy-research/Devon)
      - AGPL-3.0, Python
      - 配对编程 Agent，提供终端与 Web 界面；上游安装说明需要 Node.js、pipx 和模型 API key。
  - [claude-code](./claude-code.md)
  - [google-gemini/gemini-cli](https://github.com/google-gemini/gemini-cli)
    - Apache-2.0, TS
    - 官方明确目前不会支持 OpenAI 兼容接口
    - forks
      - https://github.com/vybestack/llxprt-code
  - [charmbracelet/crush](https://github.com/charmbracelet/crush)
    - FSL-1.1-MIT, Golang
  - [opencode](./opencode.md)
    - MIT, TS, Go
  - [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands)
    - MIT, TS
    - 内置 WebUI
    - 提供 AGP 集成
  - [QwenLM/qwen-code](https://github.com/QwenLM/qwen-code)
    - Apache-2.0, TS
    - Gemini CLI fork
  - [openai/codex](https://github.com/openai/codex)
    - Apache-2.0, Rust
- Gateway/Proxy
  - [codex-lb](./codex-lb.md)
    - MIT, Python, FastAPI
    - ChatGPT account load balancer & proxy
- GUI Agent
  - Curosr
  - Antigravity
  - Windsurf
- Extensions Agent
  - Kilocode
  - Cline
  - Continue.dev
  - Github Copilot
- Protocol/Spec
  - MCP
  - Skills
  - AGENTS.md
  - [a2aproject/A2A](https://github.com/a2aproject/A2A)
- Claude Based/WebUI Agent/Manager/Automation/Integration
  - [slopus/happy](https://github.com/slopus/happy)
  - [getpaseo/paseo](https://github.com/getpaseo/paseo)
  - [siteboon/claudecodeui](https://github.com/siteboon/claudecodeui)
    - GPLv3, JS, React
    - 不能 accept/deny 工具
  - [sugyan/claude-code-webui](https://github.com/sugyan/claude-code-webui)
    - MIT, TS, React
  - [rowboatlabs/rowboat](https://github.com/rowboatlabs/rowboat)
    - Apache-2.0, TypeScript
    - AI-powered CLI for background agents
- 编排/Orchestration
  - [eyaltoledano/claude-task-master](https://github.com/eyaltoledano/claude-task-master)
    - MIT, JS, TS
  - [ruvnet/claude-flow](./claude-flow.md)
    - MIT, TypeScript
  - https://github.com/smtg-ai/claude-squad
  - https://github.com/Pimzino/claude-code-spec-workflow
  - https://github.com/SuperClaude-Org/SuperClaude_Framework
- Monitor
  - https://github.com/steipete/CodexBar
    - brew install --cask steipete/tap/codexbar
- sandbox
  - https://github.com/always-further/nono
- 参考
  - [metaskills/experts](https://github.com/metaskills/experts)
    - MIT, JavaScript
    - 基于 OpenAI Assistants API 的多智能体实现，将一个 Assistant 作为另一个 Assistant 的工具；作为旧 API 的集成参考。
  - [langroid/langroid](https://github.com/langroid/langroid)
    - MIT, Python
    - 基于 Actor 模型的多 Agent LLM 应用框架；v0.53.0 引入 MCP 工具支持。
  - [joonspk-research/generative_agents](https://github.com/joonspk-research/generative_agents)
    - Apache-2.0 许可的论文配套生成式 Agent 社会行为模拟及游戏环境；实验代码依赖 OpenAI API，上游测试环境为 Python 3.9.12，最近推送于 2024-08。
  - [langchain-ai/open-swe](https://github.com/langchain-ai/open-swe)
    - MIT, Python
    - 异步编码 Agent，在隔离环境中执行开发任务。
  - [tursodatabase/agentfs](https://github.com/tursodatabase/agentfs)
    - 基于 SQLite 的 Agent 文件系统，提供 TypeScript、Python、Rust SDK，可通过 FUSE 或 NFS 挂载。
- Accessbility
  - https://github.com/googleworkspace/cli
- [microsoft/autogen](https://github.com/microsoft/autogen)
- [DavidZWZ/Awesome-Deep-Research](https://github.com/DavidZWZ/Awesome-Deep-Research)
- learning
  - https://openai.com/index/unrolling-the-codex-agent-loop/
- Agent OS / Workspace
  - [RightNow-AI/openfang](https://github.com/RightNow-AI/openfang)
    - 开源 Agent 操作系统。
  - [gastownhall/gastown](https://github.com/gastownhall/gastown)
    - 面向多 Agent 的 workspace manager。
  - [desplega-ai/agent-swarm](https://github.com/desplega-ai/agent-swarm)
    - 面向 AI coding agents 的 Agent Swarm 框架。
  - [chaterm/Chaterm](https://github.com/chaterm/Chaterm)
    - 面向云和基础设施管理的开源 AI Terminal，可用自然语言部署、排障和自动化服务。
  - [AstrBotDevs/AstrBot](https://github.com/AstrBotDevs/AstrBot)
    - 集成 IM 平台、LLM、插件和 AI 能力的 Agent Assistant 与开发框架。
  - [nextlevelbuilder/goclaw](https://github.com/nextlevelbuilder/goclaw)
    - 用 Go 重构的 OpenClaw，支持多租户隔离、安全层和原生并发。
  - [microsoft/agent-framework](https://github.com/microsoft/agent-framework)
    - 用于构建、编排和部署 AI Agent / multi-agent workflow 的框架。
  - [pewdiepie-archdaemon/odysseus](https://github.com/pewdiepie-archdaemon/odysseus)
    - 自托管 AI workspace。
  - [jnMetaCode/agency-orchestrator](https://github.com/jnMetaCode/agency-orchestrator)
    - 一句话调度多个 AI 角色协作并生成完整方案的编排工具。
  - [iannuttall/ralph](https://github.com/iannuttall/ralph)
    - 极简、基于文件的 autonomous coding agent loop。
  - [jmfederico/pi-web](https://github.com/jmfederico/pi-web)
    - Pi Coding Agent 的 Web UI，可让 sessions 在真实 workspace 中持续运行。
  - [BlackBeltTechnology/pi-agent-dashboard](https://github.com/BlackBeltTechnology/pi-agent-dashboard)
    - Pi coding-agent sessions 的实时 Web dashboard，支持多 session、终端、diff 和远程控制。
  - [alibaba/page-agent](https://github.com/alibaba/page-agent)
    - 运行在页面内的 JavaScript GUI Agent，可用自然语言控制 Web UI。
  - [firecrawl/web-agent](https://github.com/firecrawl/web-agent)
    - 面向结构化 Web research 的开源 Web data agent。
  - [firecrawl/open-lovable](https://github.com/firecrawl/open-lovable)
    - 把任意网站克隆/重建成现代 React 应用的工具。
  - [iFurySt/open-codex-computer-use](https://github.com/iFurySt/open-codex-computer-use)
    - Codex Computer Use 的开源替代实现。

- Pi / Codex Tools
  - [ericc-ch/copilot-api](https://github.com/ericc-ch/copilot-api)
    - 将 GitHub Copilot 转成 OpenAI/Anthropic API 兼容服务，可配合 Claude Code 使用。
  - [RielJ/pi-git-worktrees](https://github.com/RielJ/pi-git-worktrees)
    - 面向 Pi coding agent 的 git worktrees 辅助工具。
  - [san-tian/pi-codex-remote-compaction](https://github.com/san-tian/pi-codex-remote-compaction)
    - Pi/Codex 远程 compaction 相关工具。
  - [BA-CalderonMorales/codex-cheat-sheet](https://github.com/BA-CalderonMorales/codex-cheat-sheet)
    - Codex CLI tips、技巧和 workflow 速查集合。

- LLM Ops / Gateway
  - [tensorzero/tensorzero](https://github.com/tensorzero/tensorzero)
    - 开源 LLMOps 平台，统一 LLM gateway、observability、evaluation、optimization 和 experimentation。
  - [funstory-ai/aifw](https://github.com/funstory-ai/aifw)
    - 轻量 LLM firewall，可进行 PII mask、路由和无痕处理。
  - [MukundaKatta/llm-bench-cli](https://github.com/MukundaKatta/llm-bench-cli)
    - 本地 LLM benchmark CLI，用于比较速度、吞吐和质量。
  - [higress-group/higress](https://github.com/higress-group/higress)
    - AI Gateway / AI Native API Gateway。

## configuration

- https://code.claude.com/docs/en/settings
- https://claudelog.com/claude-code-changelog/

## Browser

- chrome-devtools mcp
  - 走协议
- agent-browser
  - 依赖 playwright
  - cli
- chrome-mcp
  - 使用 extension 的方式
- [theredsix/agent-browser-protocol](https://github.com/theredsix/agent-browser-protocol)

```bash
npm add -g agent-browser
npx skills add vercel-labs/agent-browser
```

## Claw

- [openclaw](https://github.com/openclaw/openclaw)
- [picoclaw](./picoclaw.md)
- claw like
- IM as UI
- 特点
  - 不关心过程，只关心结果
  - 对话额外最后的总结性输出，而不是包含中间思考过程、工具调用 这样的输出
  - 更像是一个 Agent/助手，而不是一个 Coding Assistant

## Computer Use

- https://ai.google.dev/gemini-api/docs/computer-use
  - click_at
  - hover_at
  - type_text_at - x, y, text, press_enter, clear_before_typing
  - key_combination - keys
  - scroll_document - direction: ("up", "down", "left", "right")
  - scroll_at - x, y, direction, magnitude
  - drag_and_drop - x, y, destination_x, destination_y
  - search
  - wait
  - go_back / go_forward
- https://huggingface.co/collections/johannhartmann/computer-use-models
- https://huggingface.co/microsoft/Phi-Ground
  - Text-First
  - box_2d `[ymin, xmin, ymax, xmax]` scale 1000
  - $1008 \times 672$ 像素（即代码中的 336 &times; 3 宽，336 &times; 2 高）
- https://huggingface.co/microsoft/Fara-7B
  - visit_url - url
  - web_search - query
  - mouse_move - `[x,y]`
  - left_click - `[x,y]`
  - type - coordinate`[x,y]`, text
  - key - keys
  - scroll - pixels
  - history_back
  - wait - time
  - pause_and_memorize_fact - fact
  - terminate - status
- https://huggingface.co/Hcompany/Holo2-30B-A3B
  - Qwen3-VL-30B-A3B-Thinking
- UI-Venus
  - Qwen3-VL
  - UI-Venus-Navi
  - UI-Venus-Ground
  - https://huggingface.co/inclusionAI/UI-Venus-1.5-2B
  - https://huggingface.co/collections/inclusionAI/ui-venus
- benchmark
  - ScreenSpot-Pro
  - Screenspot-V2
  - GroundUI-Web
  - Showdown
  - WebClick
  - OSWorld-G
  - UI-Vision
- 参考
  - https://github.com/omxyz/zoom-consistency-routing
