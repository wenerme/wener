---
title: Qt
---

# Qt

- Qt 是跨平台应用框架。除了 GUI，也提供事件循环、网络、文件和线程等 API。
- [Qt 6 文档](https://doc.qt.io/qt-6/) · [下载](https://download.qt.io/) · [许可](https://doc.qt.io/qt-6/licensing.html)

## GUI 选型

| 模块         | 界面写法                                             | 适用场景                                                    |
| ------------ | ---------------------------------------------------- | ----------------------------------------------------------- |
| [Qt Widgets] | C++ `QWidget`、layout，也可用 Qt Designer 编辑 `.ui` | 传统桌面应用，如窗口、菜单、对话框和表格。                  |
| [Qt Quick]   | QML 声明式组件，可用 C++ 扩展                        | 自定义界面、动画和触控；QML 是语言，Qt Quick 提供视觉组件。 |

[Qt Widgets]: https://doc.qt.io/qt-6/qtwidgets-index.html
[Qt Quick]: https://doc.qt.io/qt-6/qtquick-index.html

- [Signals & Slots](https://doc.qt.io/qt-6/signalsandslots.html) - 用 `QObject::connect()` 把事件连接到响应逻辑，例如按钮的 `clicked` 信号。
- Python：[PySide6](https://doc.qt.io/qtforpython-6/) 是 Qt 官方绑定。Go：[therecipe/qt](https://github.com/therecipe/qt) 是第三方绑定，不能直接假定支持 Qt 6。
- Qt 提供商业许可和开源许可；有些模块在开源方案下仅提供 GPL，发布前按实际依赖核对。

## 最小 Qt Widgets 程序

```bash
brew install qtbase cmake
cmake -S . -B build -DCMAKE_PREFIX_PATH="$(brew --prefix qtbase)"
cmake --build build
./build/qt-demo
```

```cmake title="CMakeLists.txt"
cmake_minimum_required(VERSION 3.21)
project(qt_demo LANGUAGES CXX)

find_package(Qt6 REQUIRED COMPONENTS Widgets)
qt_add_executable(qt-demo main.cpp)
target_link_libraries(qt-demo PRIVATE Qt6::Widgets)
```

```cpp title="main.cpp"
#include <QApplication>
#include <QPushButton>

int main(int argc, char **argv) {
    QApplication app(argc, argv);

    QPushButton button("Close");
    QObject::connect(&button, &QPushButton::clicked, &app, &QApplication::quit);
    button.resize(240, 80);
    button.show();

    return app.exec();
}
```

- `app.exec()` 启动 GUI 事件循环；按钮的 `clicked` 信号触发 `quit()`。
- [Qt 6 CMake 入门](https://doc.qt.io/qt-6/cmake-get-started.html)
