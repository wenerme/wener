---
title: 复杂度不对称
tags:
  - Theory
---

# 复杂度不对称

- Complexity Asymmetry - 复杂度不对称
  - 系统为了在多变的外部环境中保持外部行为的简洁与稳定，必须将不可消除的复杂度吸收并内化为内部结构、状态空间与计算成本

## Glossary

| abbr. | en | cn | note |
| --- | --- | --- | --- |
| | Complexity Asymmetry | 复杂度不对称 | 外部极简以内部复杂为代价 |
| | Ashby's Law of Requisite Variety | 必要多样性定律 | 控制器多样性须足以吸收外部扰动 |
| | Tesler's Law | 复杂度守恒定律 | 固有复杂度只能转移，不能凭空消失 |
| | Lehman's Laws of Software Evolution | 软件演化定律 | 持续适配现实必导致内部复杂度递增 |
| | One-Way Trapdoor Function | 单向陷门机制 | 验证或维持表象易，内部搜索或求逆难 |

## 四条核心支撑理论

| 理论             | 来源                       | 核心命题                                                                 | 不对称表现                                                                                       |
| ---------------- | -------------------------- | ------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------ |
| 必要多样性定律   | W. Ross Ashby (1956)       | Only variety can absorb variety（只有多样性才能吸收多样性）              | 外部扰动有 $N$ 种状态，内部控制策略至少需要对应等级的区分与响应能力，才能换取外部输出接近 0 误差 |
| 复杂度守恒定律   | Larry Tesler (1984)        | 固有复杂度无法消除，只能在系统与用户之间转移                             | 为了给用户提供「一键化、极简」交互，复杂度必须被转移到系统内部与开发者侧                         |
| 软件演化定律     | Meir M. Lehman (1974–1996) | 面向现实世界的 E-type 系统必须持续演进，除非主动重构，否则复杂度必然递增 | 维持对现实异常、边界条件与物理约束的正确响应，底层条件分支与状态估计持续增长                     |
| 验证与求解不对称 | 信息论 / 计算复杂性        | 验证某个稳态或结果是否正确往往代价低，搜索或优化达到该稳态代价高         | 表面上「输出一个简单决策」，背后是昂贵的搜索、推理与约束求解                                     |

## 必要多样性定律的两种应对路径

由 Ashby 定律可知，要将系统结果的波动压在可接受范围内，只有两条互补路径：

- Variety Amplification - 放大调节器多样性：增强内部模型、状态表示、工具能力与分层委派，让系统能区分并妥善处理不同情境
- Variety Attenuation - 衰减输入扰动多样性：通过准入规则、门控过滤、协议约束与接口标准化，在入口处裁剪掉无需响应的外部变化

## 设计原则

- 主动制造不对称 - 以繁御简：优先把重复、高不确定性的细节吸收到控制器、抽象层或自动化系统内部，对外呈现简单稳定的契约
- Complexity Hiding - 复杂度隔离：内化的复杂度不等于堆成一团；按变化轴封装在清晰模块边界内（见 [Modularity](./modularity/README.md)），防止局部复杂度演化为全局耦合
- 守住维护成本 - 遵守 Lehman 定律的另一半（持续重构与淘汰过时规则），避免内部复杂度增长最终击穿系统自身的可维护性

## 参考

- W. Ross Ashby (1956), [An Introduction to Cybernetics](https://ashby.info/Ashby-Introduction-to-Cybernetics.pdf)
- Meir M. Lehman (1980), Programs, Life Cycles, and Laws of Software Evolution (Proc. IEEE)
- Larry Tesler, [Law of Conservation of Complexity](https://en.wikipedia.org/wiki/Law_of_conservation_of_complexity)
- 相关：[Control Loop](./control/control-loop.md) · [Modularity](./modularity/README.md) · [Bounded Rationality](./bounded-rationality/README.md) · [Organization Information Processing](./org-info-processing/README.md)
