---
title: Declarative Graphics
---

# Declarative Graphics

- JSON 可以保存场景树、动画时间轴或绘制指令。格式相同，不代表数据模型相同。

## 实现对比

| 项目                | Pattern             | 表示形式                                 | 渲染 / 输出          | 设计参考                                                         |
| ------------------- | ------------------- | ---------------------------------------- | -------------------- | ---------------------------------------------------------------- |
| [LeaferJS]          | Scene / Object Tree | JSON 节点树                              | Canvas 2D            | 用统一节点结构表达分组、属性和子节点                             |
| [Konva]             | Scene / Object Tree | Stage / Layer / Shape 的 JSON 树         | Canvas 2D            | 把图层和图形节点分开；事件处理函数和图像资源另行恢复             |
| [Fabric.js]         | Scene / Object Tree | Canvas 对象和分组的 JSON                 | Canvas 2D            | 保存和恢复可编辑图形对象，见 `toJSON()`、`loadFromJSON()`        |
| [vega-scenegraph]   | Mark Tree           | 求值后的 mark / item 树，可序列化为 JSON | Canvas、SVG          | 同一棵树交给多个 renderer；Vega spec 不在这一层                  |
| [React Native Skia] | Component Tree      | JSX 绘图组件树                           | Skia                 | 用组件组合绘图；JSX API 不定义 JSON 交换格式                     |
| [Satori]            | Component Tree      | JSX 或普通元素对象                       | SVG 字符串           | 计算布局后输出静态 SVG；元素对象是 API 输入，不是通用场景格式    |
| [Lottie / Skottie]  | Animation Model     | Lottie JSON：图层、关键帧、时间轴        | Skottie → Skia       | 保存动画模型，播放器按时间求值；Skottie 是播放器，不是另一种格式 |
| [rrweb Canvas]      | Event Log           | 带时间信息的 Canvas 变更事件             | Canvas 回放          | 随会话时间线回放绘制过程                                         |
| [SkPicture]         | Display List        | 可序列化为二进制的绘制命令               | 在 `SkCanvas` 上回放 | 重放一组命令，不需要重新遍历原场景树                             |

[LeaferJS]: https://www.leaferjs.com/ui/reference/display/Leafer.html
[vega-scenegraph]: https://github.com/vega/vega/tree/main/packages/vega-scenegraph
[React Native Skia]: https://github.com/wcandillon/react-native-skia
[Satori]: https://github.com/vercel/satori
[Konva]: https://konvajs.org/docs/data_and_serialization/Serialize_a_Stage.html
[Fabric.js]: https://fabricjs.com/api/classes/staticcanvas/
[Lottie / Skottie]: https://skia.org/docs/user/modules/skottie/
[rrweb Canvas]: https://github.com/rrweb-io/rrweb/blob/main/docs/recipes/canvas.md
[SkPicture]: https://api.skia.org/classSkPicture.html

## 表示层

- Vega spec 声明数据、变换和视觉编码；[vega-scenegraph] 表示求值后的 mark 和 item。导出 mark tree 不会恢复出原来的 Vega spec。
- 可编辑文档优先考虑 Scene / Object Tree：为对象保留 ID、父子关系、几何属性和资源引用。布局结果或绘制指令可以由文档生成，不必作为编辑源数据。
- rrweb 记录的是随时间发生的绘制变更；SkPicture 记录的是可重放到画布的绘制操作。两者都不保证能从记录反推出原来的图层、业务对象或编辑关系。
