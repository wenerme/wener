---
title: SDL3
---

# SDL3

- [libsdl-org/SDL](https://github.com/libsdl-org/SDL)
  - Zlib, C
  - 跨平台多媒体库，提供窗口、输入、音频、2D 渲染和 GPU API。
- 参考
  - [SDL3 API](https://wiki.libsdl.org/SDL3/FrontPage)
  - [SDL2 → SDL3 Migration Guide](https://wiki.libsdl.org/SDL3/README-migration)
  - [SDL3 CMake](https://wiki.libsdl.org/SDL3/README-cmake)

## 渲染 API

| API                                                         | for                                                                                                               |
| ----------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| [SDL_Renderer](https://wiki.libsdl.org/SDL3/CategoryRender) | 2D 绘制：纹理、矩形、线段等。不需要自己管理 GPU pipeline。                                                        |
| [SDL_GPU](https://wiki.libsdl.org/SDL3/CategoryGPU)         | 现代 3D 图形与 compute；管理 pipeline、buffer、texture 和 command buffer，后端包括 Vulkan、Metal 和 Direct3D 12。 |
| OpenGL / Vulkan / Metal                                     | SDL 可以负责窗口和输入，应用直接调用对应的图形 API。                                                              |

## 最小 2D 示例

```bash
brew install sdl3 pkgconf
cc -std=c11 main.c -o sdl-demo $(pkg-config --cflags --libs sdl3)
./sdl-demo
```

```c title="main.c"
#include <SDL3/SDL.h>
#include <SDL3/SDL_main.h>

int main(int argc, char **argv) {
    (void)argc;
    (void)argv;

    if (!SDL_Init(SDL_INIT_VIDEO)) {
        SDL_Log("SDL_Init: %s", SDL_GetError());
        return 1;
    }

    SDL_Window *window = NULL;
    SDL_Renderer *renderer = NULL;
    if (!SDL_CreateWindowAndRenderer("SDL3", 640, 480, SDL_WINDOW_RESIZABLE,
                                     &window, &renderer)) {
        SDL_Log("SDL_CreateWindowAndRenderer: %s", SDL_GetError());
        SDL_Quit();
        return 1;
    }

    const SDL_FRect rect = {80, 80, 160, 100};
    bool running = true;
    while (running) {
        SDL_Event event;
        while (SDL_PollEvent(&event)) {
            if (event.type == SDL_EVENT_QUIT) {
                running = false;
            }
        }
        if (!running) break;

        SDL_SetRenderDrawColor(renderer, 24, 24, 28, 255);
        SDL_RenderClear(renderer);
        SDL_SetRenderDrawColor(renderer, 70, 160, 240, 255);
        SDL_RenderFillRect(renderer, &rect);
        SDL_RenderPresent(renderer);
        SDL_Delay(16);
    }

    SDL_DestroyRenderer(renderer);
    SDL_DestroyWindow(window);
    SDL_Quit();
    return 0;
}
```

# FAQ

## SDL2 → SDL3

- 头文件从 `SDL.h` 改为 `<SDL3/SDL.h>`；包含 `main()` 的源文件还需要显式引入 `<SDL3/SDL_main.h>`。
- 许多原先返回整数错误码的函数改为返回 `bool`。例如 `SDL_Init()` 在 SDL3 中返回 `true` 表示成功，不能沿用 SDL2 的返回值检查。
- 事件常量改用 `SDL_EVENT_*`，如 `SDL_QUIT` → `SDL_EVENT_QUIT`。`SDL_RenderFillRect()` 接收 `SDL_FRect`，不是 `SDL_Rect`。
- HiDPI 窗口的尺寸和实际像素尺寸可能不同。处理像素尺寸时用 `SDL_GetWindowSizeInPixels()`，不要拿 `SDL_GetWindowSize()` 的结果当像素数。
