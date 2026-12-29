---
tags:
  - FAQ
  - Vite
---

# Remix FAQ

## Uncaught SyntaxError: Identifier 'RefreshRuntime' has already been declared

避免 vite 同时开启 react 插件

## Could not resolve `pg-native`

- Remix 1.3.5 的 Classic Compiler 使用 `serverDependenciesToBundle` 打包全部服务端依赖时，`pg` 的可选原生依赖可能无法解析：[remix-run/remix#2737](https://github.com/remix-run/remix/issues/2737)。不要将此历史问题直接视为 Vite 的行为。
- `remix.config.js` 只适用于 Classic Compiler；Remix Vite 的配置应放在 Vite 插件中：[配置文档](https://remix.run/docs/en/main/file-conventions/remix-config)。
