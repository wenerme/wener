---
title: 语言
---

# 语言

- [Learn X in Y minutes](https://learnxinyminutes.com/)
- [AST](./ast/README.md) - 语法树的表示层、常见节点结构和实现取舍。
- Ranking
  - [TIOBE Index](http://www.tiobe.com/index.php/content/paperinfo/tpci/index.html)
  - [Interactive: The Top Programming Languages 2017](http://spectrum.ieee.org/static/interactive-the-top-programming-languages-2017)

## EBNF

- [ISO 14977](https://www.iso.org/standard/26153.html)
  - Information technology -- Syntactic metalanguage -- Extended BNF

```
Production  = name "=" [ Expression ] ";" ;
Expression  = Alternative { "|" Alternative } ;
Alternative = Term { Term } ;
Term        = name | TOKEN | Group | Option | Repetition ;
Group       = "(" Expression ")" ;
Option      = "[" Expression "]" ;
Repetition  = "{" Expression "}" ;
```
