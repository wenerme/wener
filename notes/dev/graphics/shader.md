---
tags:
  - DSL
---

# Shader

## 阶段

| stage                   | for                                                                                                                                  |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Vertex Shader           | 处理每个顶点，输出裁剪空间位置，以及供后续插值的 UV、颜色等数据。                                                                    |
| Fragment / Pixel Shader | 光栅化后处理片段，例如采样纹理、计算光照并输出颜色。Direct3D 称 Pixel Shader；片段不等于最终屏幕像素，之后还可能经过深度测试和混合。 |
| Compute Shader          | 按 workgroup 执行通用 GPU 计算，不经过光栅化，可读写 buffer 或 storage texture。                                                     |

纹理是 shader 可读写的资源，PBR 是材质与光照的建模方法，两者都不是 shader 阶段。

## 源码语言

| language | for                                                                                                              |
| -------- | ---------------------------------------------------------------------------------------------------------------- |
| [GLSL]   | OpenGL 的着色语言；面向 Vulkan 时，通过 glslang 等工具编译为 SPIR-V。`.vert`、`.frag` 是按阶段命名的常见扩展名。 |
| [HLSL]   | Direct3D 的着色语言；DXC 可生成 Direct3D 12 使用的 DXIL，也可生成 SPIR-V。                                       |
| [MSL]    | Apple Metal 的着色语言，基于 C++，通常用 `.metal` 文件。                                                         |
| [WGSL]   | WebGPU 直接接受的着色语言，使用 `@vertex`、`@fragment`、`@compute` 标记入口阶段。                                |
| [Slang]  | 基于 HLSL 语法的着色语言，面向多种编译目标，包括 SPIR-V、DXIL、MSL、WGSL。                                       |

[GLSL]: https://www.khronos.org/opengl/wiki/Core_Language_(GLSL)
[HLSL]: https://learn.microsoft.com/en-us/windows/win32/direct3dhlsl/dx-graphics-hlsl
[MSL]: https://developer.apple.com/metal/resources/
[WGSL]: https://www.w3.org/TR/WGSL/
[Slang]: https://shader-slang.org/

## 编译产物

- [SPIR-V](https://docs.vulkan.org/guide/latest/what_is_spirv.html) - 二进制中间表示。Vulkan 接收 SPIR-V，而不是 GLSL 或 HLSL 源码。
- [DXIL](https://github.com/microsoft/DirectXShaderCompiler/blob/main/docs/DXIL.rst) - DirectX Intermediate Language，通常由 DXC 从 HLSL 编译生成，供 Direct3D 12 使用。
- `metallib` - Metal shader library；可在构建时从 MSL 编译得到。见 [Metal 工具与文档](https://developer.apple.com/metal/resources/)。

编译目标由渲染后端决定。例如 [SDL_GPU](./sdl3.md#渲染-api) 用同一套 API 管理 GPU 资源，但 Vulkan、Direct3D 12 和 Metal 后端仍需要各自支持的 shader 格式。
