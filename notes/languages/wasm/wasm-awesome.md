---
title: WASM Awesome
tags:
  - Awesome
---

# WASM Awesome

:::tip

- 推荐 rust, c, c++, zig
- 推荐 js 加嵌入类型的 engine - duktape, quickjs
- emscripten 可以将 llvm 支持的任意语言编译为 wasm
- 几种场景
  - for WASM
    - 语言层面 AssemblyScript
  - port to WASM
    - 编译为 wasm
    - ir -> wasm
  - WASM to Native - JIT

:::

- WebAssembly
  - [WebAssembly/wasi-nn](https://github.com/WebAssembly/wasi-nn)
    - https://github.com/WasmEdge/WasmEdge/tree/master/plugins/wasi_nn/thirdparty/ggml
  - [roadmap](https://webassembly.org/roadmap/)
- Language
  - [AssemblyScript](./assemblyscript.md)
    - 直接输出 wasm
    - 类 TypeScript 语法
  - [Rust & Wasm](https://rustwasm.github.io/book/introduction.html)
- Runtime
  - [wasmerio/wasmer](https://github.com/wasmerio/wasmer)
    - MIT, Rust
    - supporting WASIX, WASI and Emscripten
    - [wasmerio/wasmer-go](https://github.com/wasmerio/wasmer-go)
      runtime for Go
  - [wasm3/wasm3](https://github.com/wasm3/wasm3)
    - MIT, C
    - interpreter
  - [WasmEdge/WasmEdge](https://github.com/WasmEdge/WasmEdge)
    - Apache-2.0, C++
    - WebAssembly runtime for cloud native, edge, and decentralized applications
    - [second-state/dapr-wasm](https://github.com/second-state/dapr-wasm)
      - [WasmEdge Runtime for Dapr](https://www.infoq.com/articles/webassembly-dapr-wasmedge/)
  - [wazero/wazero](https://github.com/wazero/wazero)
    - Apache-2.0, Go
    - 不依赖 CGO
- Toolchain
  - [hectorm/chafa-wasm](https://github.com/hectorm/chafa-wasm)
    - Chafa 的 WebAssembly 模块，可把图像转换为文本/终端图形。
  - [bytecodealliance/javy](https://github.com/bytecodealliance/javy)
    - Apache-2.0, Rust
    - JavaScript to Webassembly toolchain
  - [bytecodealliance/ComponentizeJS](https://github.com/bytecodealliance/ComponentizeJS)
    - Apache-2.0, Rust
    - JS -> WebAssembly Component
  - [CanadaHonk/porffor](https://github.com/CanadaHonk/porffor)
    - MIT, JS, TS
    - AOT JS engine
  - [tc39/test262](https://github.com/tc39/test262)
    - ECMAScript Conformance Test Suite
    - 测试 JS 兼容性
- Javascript
  - [bytecodealliance/StarlingMonkey](https://github.com/bytecodealliance/StarlingMonkey)
    - Apache-2.0, C, C++
    - SpiderMonkey based
- bytecodealliance
  - [bytecodealliance/lucet](https://github.com/bytecodealliance/lucet)
    Sandboxing WebAssembly Compiler.
    - Apache-2.0, Rust
  - [bytecodealliance/wasmtime](https://github.com/bytecodealliance/wasmtime)
    JIT-style runtime for WebAssembly
    - Apache-2.0, Rust
  - [bytecodealliance/wasm-micro-runtime](https://github.com/bytecodealliance/wasm-micro-runtime)
    wasm Micro Runtime
    - Apache-2.0, C
  - [bytecodealliance/wizer](https://github.com/bytecodealliance/wizer)
    - Apache-2.0, Rust
    - WebAssembly Pre-Initializer
    - 空间换时间
  - [bytecodealliance/wit-bindgen](https://github.com/bytecodealliance/wit-bindgen)
- [spinframework/spin](https://github.com/spinframework/spin)
  - Apache-2.0, Rust
  - building and running serverless applications powered by WebAssembly
  - 支持 JS, Rust, Go, Python, Zig
- [aduros/wasm4](https://github.com/aduros/wasm4)
  - Build retro games using WebAssembly
- [suborbital/sat](https://github.com/suborbital/sat)
  - Apache-2.0, Go
  - Tiny, blazing fast WebAssembly compute
  - [HN](https://news.ycombinator.com/item?id=28788303)
    - 包含作者选型原因
- https://webvm.io/
  - https://github.com/leaningtech/webvm
  - https://github.com/leaningtech/cheerpx
- [zandaqo/iswasmfast](https://github.com/zandaqo/iswasmfast)
- [wasmx/fizzy](https://github.com/wasmx/fizzy)
- [WAVM/WAVM](https://github.com/WAVM/WAVM)
  - BSD-3, C++
  - WebAssembly Virtual Machine
- [ewasm/design](https://github.com/ewasm/design)
  - Ethereum flavored WebAssembly
- [suborbital/atmo](https://github.com/suborbital/atmo)
  - framework for cloud native WebAssembly
- [lunatic-solutions/lunatic](https://github.com/lunatic-solutions/lunatic)
  - Erlang-inspired runtime for WebAssembly
- [wasmCloud/wasmCloud](https://github.com/wasmCloud/wasmCloud)
- [deislabs/hippo](https://github.com/deislabs/hippo)
  - WebAssembly PaaS
- [WebAssembly/component-model](https://github.com/WebAssembly/component-model)
- https://wapm.io/
- [CosmWasm/cosmwasm](https://github.com/CosmWasm/cosmwasm)
  - building smart contracts in Wasm for the Cosmos SDK
- [EOSIO/eos-vm](https://github.com/EOSIO/eos-vm)
  - WebAssembly Backend Library
- https://krustlet.dev/
  - [krustlet/krustlet](https://github.com/krustlet/krustlet)
  - Run WebAssembly workloads in Kubernetes
- https://v8.dev/blog/emscripten-standalone-wasm
- [fermyon/spin](https://github.com/fermyon/spin)
  - Apache-2, Rust
  - developer tool for building and running serverless applications
- [renderlet/wander](https://github.com/renderlet/wander)
  - MIT, C
  - 可嵌入的 GPU 渲染框架，运行包含图形数据和代码的 Wasm renderlet，不是通用 Wasm 应用平台。
- Applications
  - https://github.com/Vanilagy/turbores
    - fast WASM Apple ProRes video decoder
  - pglite

## JS

- duktape
- [jerryscript-project/jerryscript](https://github.com/jerryscript-project/jerryscript)
- quickjs
  - ES2020
  - wasm 1MB 左右
  - [justjake/quickjs-emscripten](https://github.com/justjake/quickjs-emscripten)
  - [second-state/wasmedge-quickjs](https://github.com/second-state/wasmedge-quickjs)
- ~~[mbbill/JSC.js](https://github.com/mbbill/JSC.js)~~
- [maple3142/wasm-jseval](https://github.com/maple3142/wasm-jseval)
- `<iframe sandbox="allow-scripts"/>`
- 参考
  - [How to build a plugin system on the web and also sleep well at night](https://www.figma.com/blog/how-we-built-the-figma-plugin-system/)
  - [An update on plugin security](https://www.figma.com/blog/an-update-on-plugin-security/)
  - [Making JavaScript run fast on WebAssembly](https://bytecodealliance.org/articles/making-javascript-run-fast-on-webassembly)
    - [HN](https://news.ycombinator.com/item?id=27370138)
    - 使用 wizer 预初始化
    - [cretz/go-wasm-bake](https://github.com/cretz/go-wasm-bake)
      - 对 Go 的 Wasm 就行预初始化
    - [facebook/prepack](https://github.com/facebook/prepack)
      - 类似的对 js bundle 就行预初始化
      - [repl](https://prepack.io/repl.html)

## Web

- [slipHQ/run-wasm](https://github.com/slipHQ/run-wasm)

## Misc

- [turbolent/w2c2](https://github.com/turbolent/w2c2)
  - wasm to c

## 参考

- [pithings/unkernel](https://github.com/pithings/unkernel)
  - GPL-2.0, TypeScript, WebAssembly
  - 将 Linux 内核编译为 Wasm，在浏览器里启动带 shell 和持久磁盘的 Linux 环境。
- YT [WebAssemblySummit](https://www.youtube.com/c/WebAssemblySummit)
- [modfy/modfy.video](https://github.com/modfy/modfy.video)
- [Introduction to WebAssembly components](https://radu-matei.com/blog/intro-wasm-components/)
- [grain-lang](https://grain-lang.org/)


## Learn

- https://wiki.polkadot.network/docs/learn-wasm

## emscripten

- [emscripten-core/emscripten](https://github.com/emscripten-core/emscripten)
  - LLVM-to-WebAssembly Compiler
- [WebAssembly/binaryen](https://github.com/WebAssembly/binaryen)
  - Optimizer and compiler/toolchain library for WebAssembly

## tool chain

- wasm-tools
- wasm-objdump
- wasm2wat

## TBD

https://github.com/petersalomonsen/wasm-git/blob/master/README.md
https://github.com/mbasso/awesome-wasm
https://nodejs.org/api/wasi.html
