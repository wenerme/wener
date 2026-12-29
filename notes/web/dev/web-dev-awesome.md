---
tags:
  - Awesome
---

# Web Dev Awesome

- 参考
  - [liriliri/eruda](https://github.com/liriliri/eruda)
    - MIT, JavaScript, Debug
    - Eruda 是嵌入页面的移动浏览器调试控制台。
  - [pahen/madge](https://github.com/pahen/madge)
    - MIT, JavaScript
    - 生成模块依赖图并查找循环依赖；可通过 TypeScript 或 Webpack 配置解析别名。
  - [depcheck/depcheck](https://github.com/depcheck/depcheck)
    - MIT, JavaScript
    - 检查未使用和缺失的依赖；上游提示对现代工具链支持可能不足，推荐使用 Knip。
  - [GoogleChromeLabs/critters](https://github.com/GoogleChromeLabs/critters)
    - Apache-2.0, JavaScript
    - 内联关键 CSS 并延迟加载其余样式；不使用浏览器渲染，因此不区分首屏与页面其他区域。
- bundle size
  - [bundlejs](https://bundlejs.com/)
  - [Bundlephobia](https://bundlephobia.com/)
    - [pastelsky/bundlephobia](https://github.com/pastelsky/bundlephobia)
- [privatenumber/minification-benchmarks](https://github.com/privatenumber/minification-benchmarks)
- [JamieMason/syncpack](https://github.com/JamieMason/syncpack)
  - Consistent dependency versions in large JavaScript Monorepos.
- [vercel/nft](https://github.com/vercel/nft)
  - Node.js dependency tracing utility
- bundle
  - [unjs/unbuild](https://github.com/unjs/unbuild)
    - unified javascript build system
    - rollup
  - tsup
- [tclindner/npm-package-json-lint](https://github.com/tclindner/npm-package-json-lint)
- [webpro/knip](https://github.com/webpro/knip)
  - Find unused files, dependencies and exports
- [facebook/memlab](https://github.com/facebook/memlab)
  - 内存泄露检测
- .browserslistrc
  - [browserslist](https://github.com/browserslist/browserslist)
- [antfu/node-modules-inspector](https://github.com/antfu/node-modules-inspector)

```bash
npx typesync          # 同步 @types/ 依赖
npx depcheck          # 检测缺少和无用依赖
npx sort-package-json # 对 package.json 排序 - prettier 也可以

# 格式化所有 package.json
npm exec --workspaces sort-package-json@latest
npm exec --workspaces -- prettier -w package.json

# 查看 native 模块
# npx native-modules
find node_modules -type f -name "*.node" 2> /dev/null | grep -v "obj\.target"
find node_modules -type f -name "*.node" 2> /dev/null | grep -v "obj\.target" | xargs ldd

# 依赖分析
pnpx node-modules-inspector
```

- Agent / Clone
  - [alibaba/page-agent](https://github.com/alibaba/page-agent)
    - 运行在页面内的 JavaScript GUI Agent，可用自然语言控制 Web UI。
  - [firecrawl/open-lovable](https://github.com/firecrawl/open-lovable)
    - 把任意网站克隆/重建成现代 React 应用的工具。
