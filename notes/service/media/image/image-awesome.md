---
tags:
  - Awesome
---

# Image Awesome

- [ImageOptim](https://github.com/ImageOptim/ImageOptim)
  - GPLv2
  - macOS 图像优化 GUI 工具
  - Zopfli, PNGOUT, OxiPNG, AdvPNG, PNGCrush, JPEGOptim, Jpegtran, Guetzli, Gifsicle, SVGO, svgcleaner, MozJPEG
  - 无损 PNG: 40%~50%
  - 有损 PNG 75%: ~75%
  - https://imageoptim.com/
  - [ImageOptim/libimagequant](https://github.com/ImageOptim/libimagequant)
  - [JamieMason/ImageOptim-CLI](https://github.com/JamieMason/ImageOptim-CLI)
    - 不支持 Apple Silicon [JamieMason/ImageOptim-CLI#208](https://github.com/JamieMason/ImageOptim-CLI/issues/208)
      - 可以安装 ImageOptim 然后 `npm install -g imageoptim-cli`
  - https://foldleft.io/image-tools

```bash
# npm install -g imageoptim-cli
brew install imageoptim-cli
imageoptim ./src/assets/*.jpg
```

- AI Based
  - https://cloudinary.com/blog/jpeg-xl-and-automatic-image-quality
- Optimization/Apple silicon/GPU
  - https://github.com/shssoichiro/oxipng/issues/561
  - https://github.com/ImageOptim/ImageOptim/issues/334

## 图像信息

- 参考
  - [sindresorhus/image-dimensions](https://github.com/sindresorhus/image-dimensions)
    - MIT, JavaScript
    - 从字节数组或 Web ReadableStream 读取图片宽、高和格式；对于不支持的格式或无效数据返回 `undefined`。

## 背景移除

- 参考
  - [OPHoperHPO/image-background-remove-tool](https://github.com/OPHoperHPO/image-background-remove-tool)
    - Apache-2.0, Python
    - CarveKit 使用神经网络移除图像背景；README 列出的测试环境为 Python 3.9 至 3.11.7。
  - [imgly/background-removal-js](https://github.com/imgly/background-removal-js)
    - AGPL-3.0, TypeScript, ONNX
    - 在浏览器或 Node.js 环境中移除图像背景；浏览器端在本地处理图像。
    - 浏览器版首次运行按需下载 ONNX 模型和 WASM，默认由 IMG.LY 托管，也可自行托管；部署需考虑资源下载和跨域策略。
  - [kevmo314/magic-copy](https://github.com/kevmo314/magic-copy)
    - MIT, TypeScript, Segment Anything
    - 浏览器扩展，从图片提取前景对象并复制到剪贴板；默认使用第三方服务生成图像 embedding，也可配置自托管服务。

## 图像修复

- 参考
  - [lxfater/inpaint-web](https://github.com/lxfater/inpaint-web)
    - GPL-3.0, TypeScript, WebGPU, WASM
    - 在浏览器中进行图像修复和放大。

## HTML 渲染

- 参考
  - [frinyvonnick/node-html-to-image](https://github.com/frinyvonnick/node-html-to-image)
    - Apache-2.0, TypeScript, Puppeteer
    - 用无头浏览器把 HTML 渲染成 PNG 或 JPEG，可用 Handlebars 模板填入数据。

## JPG

- [mozilla/mozjpeg](https://github.com/mozilla/mozjpeg)

## SVG

- [svgo](./svgo.md)
  - MIT, JS
  - 支持有损
- [RazrFalcon/svgcleaner](https://github.com/RazrFalcon/svgcleaner)
  - GPL-2.0, Rust
- scour
  - Apache-2.0, Python

## PNG

- 参考
  - [randy408/libspng](https://github.com/randy408/libspng)
    - BSD-2-Clause, C
    - 读写 PNG 的通用库。可替代 libpng 的用途，但不是兼容其 API 的直接替换。
  - [richgel999/fpng](https://github.com/richgel999/fpng)
    - 为 24/32 位 PNG 提供 C++ 快速编码。内置的快速解码器只读 fpng 自己生成的文件，其他 PNG 需回退到通用解码器。
- [chrissimpkins/Crunch](https://github.com/chrissimpkins/Crunch)
  - MIT,Python
  - pngquant, GPL
- [shssoichiro/oxipng](https://github.com/shssoichiro/oxipng)
  - MIT, Rust
  - ~30%+
- [kornelski/pngquant](https://github.com/kornelski/pngquant)
  - GPLv3
  - 允许损失质量
- [google/zopfli](https://github.com/google/zopfli)
- [Yuriy-Svetlov/compress-images](https://github.com/Yuriy-Svetlov/compress-images)
  - MIT, C, JS
- [imagemin](https://github.com/imagemin/imagemin)
- https://tinypng.com/
  - ~75%

```bash
brew install oxipng # install by macOS brew

# install by download binary
curl -LO https://github.com/shssoichiro/oxipng/releases/download/v9.0.0/oxipng-9.0.0-x86_64-apple-darwin.tar.gz
tar zxvf oxipng-9.0.0-x86_64-apple-darwin.tar.gz

oxipng -o max -i 0 --strip safe *.png
```
