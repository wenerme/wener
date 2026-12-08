---
title: uGFX
---

# uGFX

- uGFX（µGFX）是面向嵌入式显示的 C 图形与 GUI 库。显示和输入通过驱动接入，OS 适配由 GOS 提供；库本身不替代 RTOS 或板级驱动。
- [官网](https://ugfx.io/) · [入门文档](https://wiki.ugfx.io/index.php/Getting_Started) · [GFX License](https://ugfx.io/license.html)。集成到产品前按实际用途核对许可条款。

## 模块

| 模块     | 用途                                                                            |
| -------- | ------------------------------------------------------------------------------- |
| [GOS]    | OS 抽象，提供线程、同步和计时等接口。                                           |
| [GDISP]  | 显示驱动与 2D 绘制，提供颜色填充、线条、位图和文字等操作。                      |
| [GINPUT] | 输入驱动与抽象，例如触摸屏、鼠标和按键。                                        |
| [GWIN]   | 窗口、容器和控件，如按钮、滑块。做交互界面时不必在 GDISP 上手写控件和触摸处理。 |
| [GEVENT] | 在模块之间分发事件，例如将输入事件交给控件。                                    |

[GOS]: https://wiki.ugfx.io/index.php/GOS
[GDISP]: https://wiki.ugfx.io/index.php/GDISP
[GINPUT]: https://wiki.ugfx.io/index.php/GINPUT
[GWIN]: https://wiki.ugfx.io/index.php/GWIN
[GEVENT]: https://wiki.ugfx.io/index.php/GEVENT

## 集成

1. 按目标板卡选择 OS 适配、显示驱动和输入驱动。先让 GDISP 在屏幕上画出内容，再加触摸和 GWIN 控件，便于区分驱动和界面问题。
2. 从源码中的 `gfxconf.example.h` 创建 `gfxconf.h`，按需启用模块。应用调用 `gfxInit()` 初始化已启用的模块。
3. 使用上游 Makefile 时，让 `GFXLIB` 指向 uGFX 源码根目录。试跑控件 demo 可包含 `$(GFXLIB)/demos/modules/gwin/widgets/demo.mk`；目标板的配置仍需单独选择。

- [模块架构](https://wiki.ugfx.io/index.php/Architecture) · [`gfxconf.h` 配置](https://wiki.ugfx.io/index.php/Configuration)

## macOS SDL2 构建记录

以下命令来自旧版 macOS 10.12 SDK 环境。`OPT_CPU=x64` 是当时为匹配本机 SDL2 而选用的 x86_64 目标，不是当前 macOS 或 Apple Silicon 的通用构建参数。

```bash
# 所有的 SDK 版本
xcodebuild -sdk -version
# 当前版本信息
sw_vers

# OPT_CPU=x64 编译 x86_64 的, 因为安装的 SDL2 没有 i386 的
make GFXLIB=$HOME/gits/ugfx OSX_SDK=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX10.12.sdk OSX_ARCH=-mmacosx-version-min=10.12 OPT_CPU=x64
```
