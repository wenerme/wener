---
title: NPM Version
tags:
  - Version
---

# NPM Version

- 2026-12-07 `npm@latest` 为 12.2.3。[npm Registry dist-tags](https://registry.npmjs.org/-/package/npm/dist-tags)

| version           | date |
| ----------------- | ---- |
| [NPM v12](#npm-v12) | 2026-07-08 |
| [NPM v11](#npm-v11) | 2024-12-16 |
| [NPM v10](#npm-v10) | 2023-08-31 |
| [NPM v9](#npm-v9) | 2022-10-19 |
| [NPM v8](#npm-v8) | |
| [NPM v7](#npm-v7) | |

## NPM v12

- 12.2.3 要求 Node.js `^22.22.2 || ^24.15.0 || >=26.0.0`。升级前检查 CI 镜像中的 Node.js 小版本。[package.json](https://github.com/npm/cli/blob/v12.2.3/package.json)
- `npm view --json` 始终返回数组。升级前检查 CI 中解析单个对象或标量的脚本。
- CycloneDX SBOM 采用 `package.json` 中的包名，根组件和别名依赖的 `name`、`bom-ref`、`purl` 可能变化。[v12.0.0](https://github.com/npm/cli/releases/tag/v12.0.0)

## NPM v11

- 发布预发布版本时需显式指定 dist-tag，例如 `npm publish --tag next`。
- `--ignore-scripts` 覆盖所有生命周期脚本，包括 `prepare`。依赖 `prepare` 生成产物的发布流程需单独安排构建。[v11.0.0](https://github.com/npm/cli/releases/tag/v11.0.0)

## NPM v10

- 10.0.0 要求 Node.js `^18.17.0 || >=20.5.0`。升级前检查 CI 镜像的 Node.js 版本。[package.json](https://github.com/npm/cli/blob/v10.0.0/package.json)

## NPM v9

- 9.0.0 要求 Node.js `^14.17.0 || ^16.13.0 || >=18.0.0`。从 npm 8 升级时需先迁出 Node.js 12。[package.json](https://github.com/npm/cli/blob/v9.0.0/package.json)

## NPM v8

- Node.js 16 默认
- Node.js 12+
- 不支持 Node.js 10

## NPM v7

- 问题
  - [npm/cli#2800](https://github.com/npm/cli/issues/2800)
    - npm outdated 不支持 `tailwindcss@npm:@tailwindcss/postcss7-compat`
- workspace
- 自动安装 peer 依赖
  - 解析版本会有冲突 - 之前不安装无影响
- package-lock v2 - 支持 yarn.lock
- `npx -y` 自动安装 - 不询问
- npx 基于 `npm exec`

```bash
# 只显示顶级依赖
npm ls
# 之前行为
npm ls --all

# why -> explain
npm why node_modules/react/

# 进入到 workspace 环境 - shell
npm exec -w @wener/reaction
# -w 指定空间 -c 运行 shell
# -w 可多次指定
npm exec -w @wener/reaction -c 'pwd'
# -ws 所有空间运行
npm exec -ws -c 'pwd'

# 运行 foo bar --package=@npmcli/foo
npx foo@latest bar --package=@npmcli/foo
# 运行 foo@latest bar
npm exec foo@latest bar --package=@npmcli/foo
# 建议使用 -- 分割命令
npm exec -- foo@latest bar --package=@npmcli/foo
```
