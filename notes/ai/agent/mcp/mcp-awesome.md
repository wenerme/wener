---
tags:
  - Provider
  - Awesome
---

# MCP Providers

:::caution

- 避免 API Wrapper 类型的 MCP - 效率低下、浪费 Token
- 避免启用太多用不到的 MCP - 浪费 Token

:::

<!--
- <分类>
  - [标题](link 如果有)
    - 描述说明
    - <protocol> <link>
    - e.g. sse https://example.com/sse
    - e.g. http https://example.com/mcp
-->

- MCP Clients
  - [punkpeye/awesome-mcp-clients](https://github.com/punkpeye/awesome-mcp-clients)
  - [philschmid/mcp-cli](https://github.com/philschmid/mcp-cli)
    - MIT, TS
    - ./mcp_servers.json
    - ~/.config/mcp/mcp_servers.json
- MCP Servers
  - [punkpeye/awesome-mcp-servers](https://github.com/punkpeye/awesome-mcp-servers)
- Android/iOS/Mobile
  - [minhalvp/android-mcp-server](https://github.com/minhalvp/android-mcp-server)
  - [mobile-next/mobile-mcp](https://github.com/mobile-next/mobile-mcp)
- Prometheus
  - https://github.com/pab1it0/prometheus-mcp-server
  - https://github.com/idanfishman/prometheus-mcp
- Cloud Service/SaaS/Platform
  - [awslabs/mcp](https://github.com/awslabs/mcp)
    - https://awslabs.github.io/mcp/servers/core-mcp-server
  - [github/github-mcp-server](https://github.com/github/github-mcp-server)
    - MIT, Go
    - GitHub's official MCP Server
    - 支持 OAuth 和 PAT
- ~~[Doist/todoist-mcp](https://github.com/Doist/todoist-mcp)~~
- [Doist/todoist-ai](https://github.com/Doist/todoist-ai)
  - TODOIST_API_KEY
  - TODOIST_BASE_URL
  - add-projects, update-projects, delete-object
- search/repo/index/doc/code search/RAG
  - [oraios/serena](https://github.com/oraios/serena)
    - MIT, Python
    - 语义索引
  - https://github.com/idosal/git-mcp
    - Apache-2.0, TS
    - 可以 Selfhost
    - `gitmcp.io/{owner}/{repo}`
    - `{owner}.gitmcp.io/{repo}`
    - `fetch_<repo-name>_documentation`
    - `search_<repo-name>_documentation`
    - `fetch_url_content`
    - `search_<repo-name>_code`
  - https://ref.tools/
  - https://deepwiki.org
    - https://docs.devin.ai/work-with-devin/deepwiki-mcp
      - https://mcp.deepwiki.com/
      - `read_wiki_structure(repoName)`
      - `read_wiki_contents(repoName)`
      - `ask_question(repoName,question)`
  - [Upstash/context7](https://github.com/upstash/context7)
    - MIT, JS, TS
    - Up-to-date code documentation for LLMs and AI code editors
    - `use context7`
    - MCP https://mcp.context7.com/mcp
      - Header CONTEXT7_API_KEY
    - MCP mcp.context7.com/sse
    - API context7.com/api/v1
- Ops/Trace/Debugging
  - https://openobserve.ai/docs/integration/mcp/#available-mcp-tools
- Index/Aggregate
  - https://modelscope.cn/mcp
  - [Dhravya/apple-mcp](https://github.com/Dhravya/apple-mcp)
  - https://www.open-mcp.org/servers
  - https://www.claudemcp.com/servers
  - https://smithery.ai/
- Debug/Dev
  - https://github.com/web-mcp/mcp-inspector-online
    - https://mcp.ziziyi.com/inspector
- [hangwin/mcp-chrome](https://github.com/hangwin/mcp-chrome)
- [0xKoda/WireMCP](https://github.com/0xKoda/WireMCP)
  - MIT, JS
- [geelen/mcp-remote](https://github.com/geelen/mcp-remote)
  - MIT, TS
  - stdio -> HTTP
- [crystaldba/postgres-mcp](https://github.com/crystaldba/postgres-mcp)
  - restricted
  - unrestricted
- PostgreSQL MCP
- Playwright MCP
  - https://github.com/microsoft/playwright-mcp#tools
- Slack MCP
- Google Sheets MCP
- Sentry MCP
- Docker MCP
- AWS MCP
- Weather MCP
- File system MCP
- Calendar MCP
- Health / Medical
  - [HealthVietnam](https://github.com/healthvietnam/healthvietnam.com)
    - CC-BY-4.0，免鉴权只读健康指南、WHO 亚太临床指标计算与医疗岗位检索 MCP（非诊断用途）
    - http https://healthvietnam.com/mcp

---

- Claude
  - ./.mcp.json
  - ~/.claude.json#mcpServers
- Cursor
  - ./.cursor/mcp.json
  - ~/.cursor/mcp.json
- Gemini CLI
  - ./.gemini/mcp_config.json
- Antigravity
  - ./.gemini/antigravity/mcp_config.json
  - ~/.gemini/antigravity/mcp_config.json
- Registry / Server
  - [modelcontextprotocol/registry](https://github.com/modelcontextprotocol/registry)
    - 社区驱动的 Model Context Protocol server registry。
  - [negokaz/excel-mcp-server](https://github.com/negokaz/excel-mcp-server)
    - 可读写 Excel 数据的 MCP server。
  - [nicobailon/pi-mcp-adapter](https://github.com/nicobailon/pi-mcp-adapter)
    - 面向 Pi coding agent 的 token-efficient MCP adapter。
  - [gildas-lormeau/simple-cdp](https://github.com/gildas-lormeau/simple-cdp)
    - 用于通过 Chrome DevTools Protocol 操作 Chromium 浏览器的轻量 JS 库。

- Protocol
  - [device-context-protocol/dcp](https://github.com/device-context-protocol/dcp)
    - Device Context Protocol，用于把 LLM Agent 连接到物理设备，和 MCP 互补。

## Commercial

- 项目管理与文档
  - [Asana](https://mcp.asana.com/sse)
    - 项目管理与协作
    - sse https://mcp.asana.com/sse
  - [Atlassian](https://mcp.atlassian.com/v1/sse)
    - Jira 工单与 Confluence 文档管理
    - sse https://mcp.atlassian.com/v1/sse
  - [ClickUp](https://github.com/hauptsache/clickup-mcp)
    - 任务管理与项目跟踪
    - npx -y @hauptsache.net/clickup-mcp
  - [Intercom](https://mcp.intercom.com/mcp)
    - 客户对话、工单与用户数据
    - http https://mcp.intercom.com/mcp
  - [Linear](https://mcp.linear.app/sse)
    - 问题追踪与项目管理
    - sse https://mcp.linear.app/sse
  - [Notion](https://mcp.notion.com/mcp)
    - 文档、任务管理
    - http https://mcp.notion.com/mcp
  - [Box](https://mcp.box.com/)
    - 企业内容管理与自动化
    - http https://mcp.box.com/
  - [Fireflies](https://api.fireflies.ai/mcp)
    - 会议纪要与摘要
    - http https://api.fireflies.ai/mcp
  - [Monday](https://mcp.monday.com/sse)
    - board 管理、任务分配
    - sse https://mcp.monday.com/sse
- 数据库与数据管理
  - [Airtable](https://github.com/airtable/airtable-mcp-server)
    - 数据库记录管理
    - npx -y airtable-mcp-server
  - [Daloopa](https://mcp.daloopa.com/server/mcp)
    - 金融数据服务
    - http https://mcp.daloopa.com/server/mcp
  - [HubSpot](https://mcp.hubspot.com/anthropic)
    - CRM 数据管理
    - http https://mcp.hubspot.com/anthropic
- 支付与电商
  - [PayPal](https://mcp.paypal.com/mcp)
    - 支付与交易管理
    - http https://mcp.paypal.com/mcp
  - [Plaid](https://api.dashboard.plaid.com/mcp/sse)
    - 银行业务与数据集成
    - sse https://api.dashboard.plaid.com/mcp/sse
  - [Square](https://mcp.squareup.com/sse)
    - 支付、库存、订单管理
    - sse https://mcp.squareup.com/sse
  - [Stripe](https://mcp.stripe.com)
    - 支付与订阅管理
    - http https://mcp.stripe.com
- 设计与媒体
  - [Figma](http://127.0.0.1:3845/mcp)
    - 设计稿访问与导出
    - http http://127.0.0.1:3845/mcp
  - [Cloudinary](https://mcp.cloudinary.com/mcp)
    - 媒体资源管理与分析
    - http https://mcp.cloudinary.com/mcp
  - [invideo](https://mcp.invideo.io/sse)
    - 视频创作
    - sse https://mcp.invideo.io/sse
  - [Canva](https://mcp.canva.com/mcp)
    - 设计生成与管理
    - http https://mcp.canva.com/mcp
- 基础设施与 DevOps
  - [Netlify](https://netlify-mcp.netlify.app/mcp)
    - 网站部署与管理
    - http https://netlify-mcp.netlify.app/mcp
  - [Stytch](http://mcp.stytch.dev/mcp)
    - 认证服务管理
    - http http://mcp.stytch.dev/mcp
  - [Vercel](https://mcp.vercel.com/)
    - 项目与部署管理
    - http https://mcp.vercel.com/
- 自动化与集成
  - [Workato](https://www.workato.com/)
    - 工作流与数据集成
    - 自动生成
  - [Zapier](https://mcp.zapier.com)
    - 自动化平台，连接 8000+ 应用
    - 用户专属 URL https://mcp.zapier.com

**mcp.json**

```json
{
  "mcpServers": {
    "linear": {
      "type": "http",
      "url": "https://mcp.linear.app/mcp",
      "headers": {
        "Authorization": "Bearer ${LINEAR_API_KEY}"
      }
    },
    "github": {
      "type": "http",
      "url": "https://api.githubcopilot.com/mcp",
      "headers": {
        "Authorization": "Bearer ${GITHUB_MCP_PAT}"
      }
    },
    "todoist": {
      "type": "stdio",
      "command": "npx",
      "args": ["@doist/todoist-ai"],
      "env": {
        "TODOIST_API_KEY": "${TODOIST_API_KEY}"
      }
    },
    "context7": {
      "type": "http",
      "url": "https://mcp.context7.com/mcp",
      "headers": {
        "CONTEXT7_API_KEY": "${CONTEXT7_API_KEY}"
      }
    },
    "feishu": {
      "command": "npx",
      "args": [
        "-y",
        "@larksuiteoapi/lark-mcp",
        "mcp",
        "-a",
        "${FEISHU_APP_ID}",
        "-s",
        "${FEISHU_APP_SECRET}",
        "-t",
        "preset.default,im.v1.message,im.v1.message.resource"
      ]
    },
    "playwright": {
      "command": "pnpx",
      "args": ["@playwright/mcp@latest", "--isolated"]
    },
    "gitlab": {
      "command": "pnpx",
      "args": ["@zereight/mcp-gitlab"],
      "env": {
        "GITLAB_PERSONAL_ACCESS_TOKEN": "${GITLAB_PAT}",
        "GITLAB_API_URL": "https://gitlab.com/api/v4",
        "GITLAB_READ_ONLY_MODE": "true",
        "USE_GITLAB_WIKI": "false",
        "USE_MILESTONE": "false",
        "USE_PIPELINE": "true"
      }
    },
    "Linear": {
      "url": "https://mcp.linear.app/sse",
      "headers": {}
    },
    "grafana": {
      "command": "mcp-grafana",
      "args": [],
      "env": {
        "GRAFANA_URL": "http://localhost:3300",
        "GRAFANA_SERVICE_ACCOUNT_TOKEN": "",
        "GRAFANA_ORG_ID": "1"
      }
    },
    "huggingface": {
      "url": "https://huggingface.co/mcp"
    },
    "deepwiki": {
      "url": "https://mcp.deepwiki.com/mcp"
    },
    "chrome-devtools": {
      "command": "bunx",
      "args": ["chrome-devtools-mcp@latest", "--autoConnect", "--channel=canary"]
    }
  }
}
```

```json
{
  "mcpServers": {
    "context7": {
      "type": "http",
      "url": "https://mcp.context7.com/mcp",
      "headers": {
        "CONTEXT7_API_KEY": "${CONTEXT7_API_KEY}"
      }
    },
    "playwright": {
      "command": "pnpx",
      "args": ["@playwright/mcp@latest", "--isolated"]
    },
    "gitlab": {
      "command": "pnpx",
      "args": ["@zereight/mcp-gitlab"],
      "env": {
        "GITLAB_PERSONAL_ACCESS_TOKEN": "your_gitlab_token",
        "GITLAB_API_URL": "your_gitlab_api_url",
        "GITLAB_PROJECT_ID": "your_project_id", // Optional: default project
        "GITLAB_ALLOWED_PROJECT_IDS": "", // Optional: comma-separated list of allowed project IDs
        "GITLAB_READ_ONLY_MODE": "false",
        "USE_GITLAB_WIKI": "false", // use wiki api?
        "USE_MILESTONE": "false", // use milestone api?
        "USE_PIPELINE": "false" // use pipeline api?
      }
    }
  }
}
```

## Postgres

- [crystaldba/postgres-mcp](https://github.com/crystaldba/postgres-mcp)
  - restricted
    - read-only transactions
  - unrestricted

```json
{
  "mcpServers": {
    "postgres": {
      "command": "docker",
      "args": ["run", "-i", "--rm", "-e", "DATABASE_URI", "crystaldba/postgres-mcp", "--access-mode=unrestricted"],
      "env": {
        "DATABASE_URI": "postgresql://username:password@localhost:5432/dbname"
      }
    }
  }
}
```

## Gitlab

- https://github.com/zereight/gitlab-mcp

```yaml
services:
  gitlab-mcp:
    image: iwakitakuma/gitlab-mcp
    container_name: gitlab-mcp
    restart: unless-stopped
    ports:
      - 3002:3002
    # http://localhost:3002/sse
    environment:
      - GITLAB_PERSONAL_ACCESS_TOKEN=${GITLAB_MCP_PAT}
      - GITLAB_API_URL=https://gitlab.com/api/v4
      - GITLAB_READ_ONLY_MODE=true
      - USE_GITLAB_WIKI=false
      - USE_MILESTONE=false
      - USE_PIPELINE=false
      - SSE=true
```

## 公众号

- https://github.com/caol64/wenyan-mcp
  - https://github.com/caol64/wenyan
    - Markdown文章排版美化工具，支持微信公众号、今日头条、知乎等平台。

## Prometheus

- Prometheus
  - https://github.com/pab1it0/prometheus-mcp-server
  - https://github.com/idanfishman/prometheus-mcp

## Chrome DevTool MCP

- https://github.com/ChromeDevTools/chrome-devtools-mcp/
  - 官方
  - --autoConnect/--auto-connect
    - Chrome 145+

- playwright-mcp

```json
{
  "mcpServers": {
    "chrome-devtools": {
      "command": "pnpx",
      "args": ["chrome-devtools-mcp@latest"]
    }
  }
}
```

```
Verify in the browser that your change works as expected.

A few images on localhost:8080 are not loading. What's happening?

Why does submitting the form fail after entering an email address?

The page on localhost:8080 looks strange and off. Check what's happening there.

Localhost:8080 is loading slowly. Make it load faster.

Please check the LCP of web.dev.
```

- Linux / MacOS `$HOME/.cache/chrome-devtools-mcp/chrome-profile-$CHANNEL`
- Windows `%HOMEPATH%/.cache/chrome-devtools-mcp/chrome-profile-$CHANNEL`
- https://github.com/ChromeDevTools/chrome-devtools-mcp#tools
- --connect-url

## gitea-mcp

- https://gitea.com/gitea/gitea-mcp

```bash
# 推荐命令行使用
go install -v gitea.com/gitea/gitea-mcp@latest
```

```json
{
  "mcpServers": {
    "gitea": {
      "command": "gitea-mcp",
      "args": [
        "-t",
        "stdio",
        "--host",
        "https://gitea.com"
        // "--token", "<your personal access token>"
      ],
      "env": {
        // "GITEA_HOST": "https://gitea.com",
        // "GITEA_INSECURE": "true",
        "GITEA_ACCESS_TOKEN": "<your personal access token>"
      }
    }
  }
}
```

## Memory

- https://github.com/modelcontextprotocol/servers/tree/main/src/memory
- [steveyegge/beads](https://github.com/steveyegge/beads)
  - MIT, Go, Python
  - Git-backed issue tracker，专为AI代理设计，持久化结构化记忆系统，支持依赖跟踪、记忆压缩
- [thedotmack/claude-mem](https://github.com/thedotmack/claude-mem)
  - AGPL-3.0, TypeScript
  - Claude Code插件，自动捕获编码会话，AI压缩并注入上下文，支持混合搜索、多语言
  - ~/.claude-mem
  - http://localhost:37777/
- [ossa-ma/double](https://github.com/ossa-ma/double)
  - MIT, Shell, Python
  - AI代理本地记忆系统，基于Markdown和Git的持久上下文管理，避免数据库和MCP服务器

```bash
sqlite3 -header -column ~/.claude-mem/claude-mem.db "SELECT id, project, type, substr(text, 1, 50) as summary, created_at FROM observations ORDER BY created_at DESC LIMIT 10;"

cd ~/.claude/plugins/cache/thedotmack/claude-mem/*/
bun plugin/scripts/worker-service.cjs start
```

## claude-mem

- 项目隔离 `basename(cwd)`
- Lifecycle Hook
  - SessionStart
    - bun start
    - 确保 bun 在 PATH, 非标准 path 的 bun 找不到
  - UserPromptSubmit
    - 初始化绘画
  - Stop
    - summary
- Worker Service
  - :37777
- SQLite
- MCP
- Observation 类型
  - `discovery`: 发现 (探索代码库、学习新知识、理解架构)
  - `change`: 变更 (通用的代码修改记录)
  - `bugfix`: 修复 (明确的 Bug 修复)
  - `feature`: 功能 (新功能的实现)
  - `refactor`: 重构 (代码结构调整)
  - `decision`: 决策 (重要的设计决策或架构选择)
- user_prompts
- session_summaries
