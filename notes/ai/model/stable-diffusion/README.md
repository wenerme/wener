---
title: Stable Diffusion
---

# Stable Diffusion

- [stabilityai/stable-diffusion-3-medium](https://huggingface.co/spaces/stabilityai/stable-diffusion-3-medium)
- [Stability-AI/generative-models](https://github.com/Stability-AI/generative-models)
  - MIT
  - Generative Models by Stability AI
- [stabilityai/stable-diffusion-2-1](https://huggingface.co/stabilityai/stable-diffusion-2-1)
- [Stability-AI/stablediffusion](https://github.com/Stability-AI/stablediffusion)
- SD Turbo
- [stabilityai/stable-video-diffusion-img2vid-xt](https://huggingface.co/stabilityai/stable-video-diffusion-img2vid-xt)
  - Image-to-Video
- [vladmandic/automatic](https://github.com/vladmandic/automatic)
  - AGPLv3, Python
  - SD.Next: Advanced Implementation of Stable Diffusion and other Diffusion-based generative image models
- [ChenWu98/cycle-diffusion](https://github.com/ChenWu98/cycle-diffusion)
- studio/webui
  - ComfyUI
  - AUTOMATIC1111/stable-diffusion-webui
  - [modelscope/DiffSynth-Studio](https://github.com/modelscope/DiffSynth-Studio)
  - [mcmonkeyprojects/SwarmUI](https://github.com/mcmonkeyprojects/SwarmUI)
    - MIT, C#
    - ComfyUI backend
- models
  - https://huggingface.co/cagliostrolab/animagine-xl-3.1
- 参考
  - https://stable-diffusion-art.com/
  - [victorchall/EveryDream-trainer](https://github.com/victorchall/EveryDream-trainer)
    - MIT, Jupyter Notebook
    - Stable Diffusion 通用微调训练器，使用逐图 caption；这是旧版仓库，上游另有 EveryDream 2。
  - [TheLastBen/fast-stable-diffusion](https://github.com/TheLastBen/fast-stable-diffusion)
    - 提供 Colab 笔记本，用于运行 ComfyUI、AUTOMATIC1111 和 DreamBooth。
  - [harubaru/waifu-diffusion](https://github.com/harubaru/waifu-diffusion)
    - AGPL-3.0, Python
    - 使用动漫风格图像微调 Stable Diffusion；训练代码和模型权重分别采用 AGPL-3.0 与 CreativeML Open RAIL-M。
  - [JoePenna/Dreambooth-Stable-Diffusion](https://github.com/JoePenna/Dreambooth-Stable-Diffusion)
    - MIT, Jupyter Notebook
    - 面向人物、物体和风格训练的 Stable Diffusion DreamBooth 实现；仓库示例属于早期 Stable Diffusion 训练流程。
  - [HelixNGC7293/DeforumStableDiffusionLocal](https://github.com/HelixNGC7293/DeforumStableDiffusionLocal)
    - MIT, Python, Deforum
    - Deforum Stable Diffusion V0.7 的历史本地版本，通过文本设置生成图像和动画帧；不是原生视频生成模型。上游示例基于旧版 Windows 环境。
    - 上游笔记本：https://github.com/deforum-art/deforum-stable-diffusion/blob/main/Deforum_Stable_Diffusion.ipynb
  - [sharonzhou/long_stable_diffusion](https://github.com/sharonzhou/long_stable_diffusion)
    - 历史故事插画流水线：用 GPT-3 为长文本生成插画提示词，再用 Stable Diffusion 生成图片并导出 DOCX；不是视频生成。
    - 参考示例：https://storiesby.ai/p/never-hire-a-herd-of-goats-to-mow

---

- [stabilityai/sv3d](https://huggingface.co/stabilityai/sv3d)
  - 2024-03-18
  - Stable Video 3D
- [stabilityai/sd-turbo](https://huggingface.co/stabilityai/sd-turbo)
  - 2023-11-30
  - Stable Diffusion 2.1 的蒸馏模型
- [stabilityai/sdxl-turbo](https://huggingface.co/stabilityai/sdxl-turbo)
  - 2023-11-28
  - 非商业
- [stabilityai/stable-diffusion-xl-base-1.0](https://huggingface.co/stabilityai/stable-diffusion-xl-base-1.0)
  - 2023-07-26
- [stabilityai/stable-diffusion-xl-refiner-1.0](https://huggingface.co/stabilityai/stable-diffusion-xl-refiner-1.0)
  - 2023-07-26

## img2img

图生图模式

# FAQ

## Negative Prompt

1. 过滤不希望的内容：如果你不想让某些元素出现在生成的图像中，可以使用 negative prompt 来明确指出这些元素，如“无广告牌”、“无动物”等。
1. 提高生成质量：通过指定不希望出现的风格或元素，可以帮助模型更准确地理解并遵循正面提示的要求，从而提高生成图像的相关性和质量。
1. 避免敏感或不适内容：在处理可能生成不适当内容的情况下，negative prompt 可以作为一种安全措施，防止不希望或不适宜的内容被生成。
