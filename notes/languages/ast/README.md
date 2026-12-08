---
title: AST
---

# AST

- Abstract Syntax Tree - 抽象语法树。节点描述声明、语句和表达式之间的结构，不必为每个 token 或每条语法规则保留节点。
- 参见 [Parser](../parser/README.md) · [DSL](../dsl/README.md)。

## 表示层

| 表示              | 保留什么                                                     | 用途                       |
| ----------------- | ------------------------------------------------------------ | -------------------------- |
| Token Stream      | token 类型、原文和位置；空白与注释可作为 trivia 保留         | 词法分析、语法高亮         |
| CST / Syntax Tree | 对应语法规则的结构；是否保留所有空白和注释取决于实现         | IDE、错误恢复、源码编辑    |
| AST               | 表达式、语句、声明及其关系；可省略已由树结构表达的标点和括号 | 分析、lint、解释执行、转换 |
| Typed AST / IR    | Typed AST 补充符号与类型；IR 可进一步改写为指令或控制流      | 类型检查、优化、代码生成   |

解析器可以直接构造 AST，不一定要先生成 CST。做保留原格式的重构时，需要无损语法树，或同时保留原文与 token/trivia；仅靠语义 AST 通常无法还原注释、空白和原始字面量写法。

## 节点设计

| Pattern        | 设计                                                                          | 适用场景                                                       |
| -------------- | ----------------------------------------------------------------------------- | -------------------------------------------------------------- |
| Tagged Union   | 用 `kind` 或 `type` 区分节点；子节点用 `left`、`right`、`args` 等字段表达角色 | 编译器、DSL、JSON 交换；可对节点类型穷尽匹配                   |
| Node Interface | 节点共享接口，再按表达式、语句、声明细分；由方法或 visitor 遍历               | 语言绑定和类型化 API，如 Go `ast.Expr`、`ast.Stmt`             |
| Generic Tree   | 统一的节点类型标记，容器可有 `children`，各节点再扩展自己的字段               | 文档树和跨语法工具链，如 unist / [mdast](../markdown/mdast.md) |

```ts
type Span = { start: number; end: number }; // [start, end)，UTF-16 code unit

type Expr = { span?: Span } & (
  | { kind: 'Name'; name: string }
  | { kind: 'Number'; value: number }
  | { kind: 'Binary'; op: '+' | '*'; left: Expr; right: Expr }
);

// a + b * 2：优先级体现在子树上，不需要在 AST 里保存优先级表。
const expr: Expr = {
  kind: 'Binary',
  op: '+',
  left: { kind: 'Name', name: 'a' },
  right: {
    kind: 'Binary',
    op: '*',
    left: { kind: 'Name', name: 'b' },
    right: { kind: 'Number', value: 2 },
  },
};
```

## 实现取舍

- **位置** - 固定 offset 的单位与区间约定；UTF-8 byte 和 UTF-16 code unit 不能混用。行号、列号可由源码索引换算；插入或生成的节点不一定有原始位置。
- **字面量与注释** - `value` 保存解析值；需要区分 `0x10` 和 `16` 时再保留 `raw` 或原文范围。明确注释跟 token、节点还是独立保存在树外。
- **遍历与改写** - 明确语法子节点和遍历顺序。`parent`、符号引用、类型信息可放在索引或 side table；避免在 JSON 树里形成环，也便于按阶段重算语义信息。
- **错误恢复** - 需要处理编辑中的不完整代码时，可引入 `Missing` / `Error` 节点并另存 diagnostics，让下游仍能遍历其余部分。只接受完整输入的解释器可以直接报错。

## 参考

- [ESTree](https://github.com/estree/estree) - JavaScript AST，节点用 `type` 和具名子字段描述。
- [Go `go/ast`](https://pkg.go.dev/go/ast) - Go AST 的类型接口、位置和遍历 API。
- [Tree-sitter](https://tree-sitter.github.io/tree-sitter/using-parsers/2-basic-parsing.html) - CST 的 named / anonymous nodes。
- [Roslyn Syntax Trees](https://learn.microsoft.com/en-us/dotnet/csharp/roslyn-sdk/work-with-syntax) - 无损的 node、token、trivia 模型，可表示缺失或跳过的 token。
