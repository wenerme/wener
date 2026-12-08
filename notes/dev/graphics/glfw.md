---
title: GLFW
---

# GLFW

- [glfw/glfw](https://github.com/glfw/glfw)
  - Zlib, C
  - 提供窗口、输入、事件循环，以及 OpenGL / OpenGL ES context 和 Vulkan surface 的创建接口。GLFW 不负责渲染，也不提供音频或 GUI 控件。
- 只需要窗口和输入时可用 GLFW；还需要音频、相机或内置 2D / GPU API 时，见 [SDL3](./sdl3.md)。

## 渲染接入

| API                | for                                                                                                                                                                                                               |
| ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| OpenGL / OpenGL ES | 创建带 context 的窗口，调用 `glfwMakeContextCurrent()` 在当前线程绑定 context，再由应用绘制并调用 `glfwSwapBuffers()`。                                                                                           |
| Vulkan             | 创建窗口前设置 `GLFW_CLIENT_API` 为 `GLFW_NO_API`。通过 `glfwGetRequiredInstanceExtensions()` 获取创建 surface 所需的 instance 扩展，再用 `glfwCreateWindowSurface()` 创建 surface；设备和 swapchain 由应用管理。 |

## 最小窗口

`GLFW_NO_API` 只创建窗口，不创建 OpenGL context，也不执行绘制。示例等待窗口事件，按 Esc 或关闭窗口退出。连续渲染时通常用 `glfwPollEvents()` 代替阻塞的 `glfwWaitEvents()`。

```bash
brew install glfw pkgconf
cc -std=c11 main.c -o glfw-demo $(pkg-config --cflags --libs glfw3)
./glfw-demo
```

```c title="main.c"
#include <stdio.h>
#define GLFW_INCLUDE_NONE
#include <GLFW/glfw3.h>

static void on_error(int code, const char *message) {
    fprintf(stderr, "GLFW error %d: %s\n", code, message);
}

static void on_key(GLFWwindow *window, int key, int scancode, int action, int mods) {
    (void)scancode;
    (void)mods;
    if (key == GLFW_KEY_ESCAPE && action == GLFW_PRESS) {
        glfwSetWindowShouldClose(window, GLFW_TRUE);
    }
}

int main(void) {
    glfwSetErrorCallback(on_error);
    if (!glfwInit()) return 1;

    glfwWindowHint(GLFW_CLIENT_API, GLFW_NO_API);
    GLFWwindow *window = glfwCreateWindow(640, 480, "GLFW", NULL, NULL);
    if (!window) {
        glfwTerminate();
        return 1;
    }

    glfwSetKeyCallback(window, on_key);
    while (!glfwWindowShouldClose(window)) {
        glfwWaitEvents();
    }

    glfwDestroyWindow(window);
    glfwTerminate();
    return 0;
}
```

## 窗口尺寸与像素

- `glfwGetWindowSize()` 返回窗口坐标单位；`glfwGetFramebufferSize()` 返回实际像素数。HiDPI 下两者可能不同，OpenGL viewport 应使用后者。
- 初始化、窗口创建和事件处理应在主线程调用。

## 参考

- [Quick Guide](https://www.glfw.org/docs/latest/quick_guide.html)
- [Window Guide](https://www.glfw.org/docs/latest/window_guide.html)
- [Vulkan Guide](https://www.glfw.org/docs/latest/vulkan_guide.html)
