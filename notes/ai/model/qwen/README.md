---
title: Qwen
tags:
  - Model
  - LLM
  - Qwen
---

# Qwen

- 通义千问（QwenLM）
- [Qwen Image](./qwen-image.md) - 图像生成与编辑模型（Qwen-Image / Qwen-Image-2.1 / Layered）
- [QwenLM GitHub](https://github.com/QwenLM) / [Hugging Face](https://huggingface.co/Qwen) / [ModelScope](https://www.modelscope.cn/organization/Qwen)
- 常见子系列命名：`Qwen`（通用大模型）、`QwQ`（推理问答）、`QvQ`（视觉推理）、`Qwen-VL`（视觉语言）、`Qwen-Omni`（全模态语音交互）

| date             | model      | id                                                                                   | context              | notes                                                                              |
| ---------------- | ---------- | ------------------------------------------------------------------------------------ | -------------------- | ---------------------------------------------------------------------------------- |
| 2026-08          | [Qwen 3.8] | `Qwen3.8-2.4T-A95B`、`Qwen3.8-27B`                                                   | 262K                 | 首次开源 Qwen-Max 级别超大规模 MoE；支持 `reasoning_effort` 与 `preserve_thinking` |
| 2026-04          | [Qwen 3.6] | `Qwen3.6-35B-A3B`、`Qwen3.6-27B`                                                     | 262K                 | 强化 Agentic Coding、仓库级推理与跨轮思考保留（Thinking Preservation）             |
| 2026-02～2026-03 | [Qwen 3.5] | `397B-A17B`、`122B-A10B`、`35B-A3B`、`27B`、`9B/4B/2B/0.8B`                          | 262K（商业版 1M+）   | 门控线性注意力（Gated Delta Networks）+ MoE、Early Fusion 多模态、201 语种         |
| 2025-04～2025-09 | [Qwen 3]   | `0.6B`～`235B-A22B`、`Qwen3-Next-80B-A3B`、VL / Coder / Omni / Embedding / TTS / ASR | 40K～256K（Yarn 1M） | 混合 Thinking / Non-Thinking 推理、大规模 MoE 与完整多模态专项家族                 |
| 2024-09～2025-03 | [Qwen 2.5] | `0.5B`～`72B`、`Qwen2.5-VL`（3B～72B）、`Qwen2.5-Omni`（3B/7B）                      | 32K～1M              | 动态分辨率 ViT、mRoPE、原生端到端全模态语音交互                                    |
| 2024-06          | [Qwen 2]   | `0.5B`、`1.5B`、`7B`、`57B-A14B`、`72B`、`Qwen2-VL`、`Qwen2-Audio`                   | 32K～128K            | 训练语料扩至 7T、引入 MoE 与扩展词表                                               |
| 2024-02          | [Qwen 1.5] | `0.5B`～`110B`                                                                       | 32K                  | 1.5 多尺寸全系列开源扩展                                                           |
| 2023-08          | [Qwen 1.0] | `Qwen-7B`～`72B`                                                                     | 8K～32K              | 初代通义千问开源系列                                                               |

## Qwen 3.8

- [QwenLM/Qwen3.8](https://github.com/QwenLM/Qwen3.8)（Apache-2.0，汇总 Qwen3.5 / 3.6 / 3.8）
- [HF Collection](https://huggingface.co/collections/Qwen/qwen38) / [ModelScope](https://www.modelscope.cn/collections/Qwen/Qwen38)
- 首次将 **Qwen-Max 级别** 模型开源，沿用 Qwen3.5 混合架构基础，重点提升编码、研究与长程 Agent 端到端完成能力：
  - `2026-08-12`：`Qwen3.8-2.4T-A95B`（2.4T 总参数，95B 激活）
  - `2026-08-14`：`Qwen3.8-27B`（稠密）
- 支持通过 `reasoning_effort` 调节推理深度，并通过 `preserve_thinking` 在多轮历史消息中保留思考上下文。

## Qwen 3.6

- [HF Collection](https://huggingface.co/collections/Qwen/qwen36) / [ModelScope](https://www.modelscope.cn/collections/Qwen/Qwen36)
- 基于 Qwen3.5 架构迭代，聚焦实际开发稳定性、Agentic Coding（前端与仓库级推理）与跨轮 **Thinking Preservation**：
  - `2026-04-16`：`Qwen3.6-35B-A3B`
  - `2026-04-22`：`Qwen3.6-27B`

## Qwen 3.5

2026 年 2～3 月陆续发布，主打 **Gated Delta Networks + 稀疏 MoE 混合架构** 与从零开始的 **Early Fusion 统一视觉-语言训练**（Apache-2.0 许可）。

- [HF Collection](https://huggingface.co/collections/Qwen/qwen35)
- 发布批次：`2026-02-16`（`397B-A17B`）、`2026-02-24`（`122B-A10B`、`35B-A3B`、`27B`）、`2026-03-02`（`9B`、`4B`、`2B`、`0.8B`）。

| date       | id                  | context | notes                                  |
| ---------- | ------------------- | ------- | -------------------------------------- |
| 2026-02-16 | `Qwen3.5-397B-A17B` | 262K    | 旗舰开源 MoE，兼顾性能与推理效率       |
| 2026-02-24 | `Qwen3.5-122B-A10B` | 262K    | 中大体量 MoE，平衡性能与资源开销       |
| 2026-02-24 | `Qwen3.5-35B-A3B`   | 262K    | 高性价比轻量 MoE，适合边缘或轻量级部署 |
| 2026-02-24 | `Qwen3.5-27B`       | 262K    | 基础稠密模型                           |
| 2026-03-02 | `Qwen3.5-9B`        | 262K    | 轻量端侧稠密模型                       |
| 2026-03-02 | `Qwen3.5-4B`        | 262K    | 轻量端侧稠密模型                       |
| 2026-03-02 | `Qwen3.5-2B`        | 262K    | 超轻量端侧模型                         |
| 2026-03-02 | `Qwen3.5-0.8B`      | 262K    | 极小端侧模型                           |

**采样参数建议：**

| 模式                  | Temperature | TopP | TopK | MinP | Presence Penalty | Repetition Penalty |
| :-------------------- | :---------- | :--- | :--- | :--- | :--------------- | :----------------- |
| Thinking mode general | 1.0         | 0.95 | 20   | 0.0  | 1.5              | 1.0                |
| Thinking mode coding  | 0.6         | 0.95 | 20   | 0.0  | 0.0              | 1.0                |
| Instruct general      | 0.7         | 0.8  | 20   | 0.0  | 1.5              | 1.0                |
| Instruct reasoning    | 1.0         | 0.95 | 20   | 0.0  | 1.5              | 1.0                |

**架构与特性进化：**

- Self-Speculative Decoding（自参考推测解码）
- **原生超长上下文**：开源模型原生支持 262K（262,144）tokens，商业版（Qwen3.5-Plus 等）可扩展至 1M+ tokens。
- **高效混合架构**：门控线性注意力（Gated Delta Networks）+ MoE（60 层、512 专家、动态路由约 10 专家）。
- **统一视觉-语言基础**：从零开始文本/图像/视频多模态联合训练（Early Fusion）。
- **面向 Agent**：强化编程推理、多智能体协同与大规模仿真环境 RL；覆盖约 201 种语言和方言。

## Qwen 3

- [QwenLM/Qwen3](https://github.com/QwenLM/Qwen3)
- Qwen3 Technical Report: https://arxiv.org/abs/2505.09388
- Dense & MoE：`0.6B`、`1.7B`、`4B`、`8B`、`14B`、`30B-A3B`、`32B`、`235B-A22B`，支持 100+ 语言和方言与 Reasoning。
  - `30B-A3B`：MoE，单 token 计算仅激活 3B 参数，速度快（常用量化 `UD-Q4_K_XL`）。
  - `Qwen3-Next-80B-A3B`（2025-09-11）：超稀疏 MoE + 混合注意力架构，为 Qwen3.5 架构先声。
- 推荐采样参数：
  - Instruct：`Temperature=0.7, TopP=0.8, TopK=20, MinP=0`
  - Thinking：`Temperature=0.6, TopP=0.95, TopK=20, MinP=0`

### Qwen 3 专项家族

- **Qwen3-VL**：[QwenLM/Qwen3-VL](https://github.com/QwenLM/Qwen3-VL)
  - 用回了绝对坐标（[QwenLM/Qwen3-VL#1623](https://github.com/QwenLM/Qwen3-VL/issues/1623)）
- **Qwen3-Embedding / Reranker**：[QwenLM/Qwen3-Embedding](https://github.com/QwenLM/Qwen3-Embedding)、[QwenLM/Qwen3-VL-Embedding](https://github.com/QwenLM/Qwen3-VL-Embedding)
- **Qwen3-Coder**：[QwenLM/Qwen3-Coder](https://github.com/QwenLM/Qwen3-Coder)
- **Qwen3-Omni / ASR / TTS**：[QwenLM/Qwen3-Omni](https://github.com/QwenLM/Qwen3-Omni)、[QwenLM/Qwen3-ASR](https://github.com/QwenLM/Qwen3-ASR)、[QwenLM/Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS)
- **工具与 Agent 生态**：[QwenLM/qwen-code](https://github.com/QwenLM/qwen-code)、[QwenLM/Qwen-Agent](https://github.com/QwenLM/Qwen-Agent)、[QwenLM/Qwen-Live-Harness](https://github.com/QwenLM/Qwen-Live-Harness)

## Qwen 2.5

- Qwen2.5 Technical Report: https://arxiv.org/abs/2412.15115
- vs Qwen 2：引入 MoE、上下文扩展。
- vs Qwen 2 VL：动态分辨率 Vision Tower、mRoPE。
- [Tongyi-Zhiwen/QwenLong-L1](https://github.com/Tongyi-Zhiwen/QwenLong-L1)
  - Reasoning、长上下文推理、DocQA
  - base：`R1-Distill-Qwen-14B`、`R1-Distill-Qwen-32B`，SFT + RL，渐进式上下文扩展（progressive context scaling）
  - 数据集：[DocQA-RL-1.6K](https://huggingface.co/datasets/Tongyi-Zhiwen/DocQA-RL-1.6K)

### Qwen2.5-Omni

- [QwenLM/Qwen2.5-Omni](https://github.com/QwenLM/Qwen2.5-Omni)（Technical Report: https://arxiv.org/abs/2503.20215）
- HF: [Qwen2.5-Omni](https://huggingface.co/collections/Qwen/qwen25-omni-67de1e5f0f9464dc6314b36e) / 商业文档: https://help.aliyun.com/zh/model-studio/qwen-omni
- 规格：`3B`、`7B`；`32K`（30K input + 2K output）；支持 text、audio、image、video 与自然语音交互。
- Audio：
  - `1s / 25 token`，单次输入最长 3 分钟，输出普通话/英语
  - 音色：Ethan、Chelsie（商业版额外支持 Cherry、Serena）
- Image：`28×28 / token`，最少 4 token，最大 1280 token。

### Qwen 2.5 VL

- [QwenLM/Qwen2.5-VL](https://github.com/QwenLM/Qwen2.5-VL) / https://arxiv.org/abs/2502.13923
- Collection：[Qwen2.5-VL](https://huggingface.co/collections/Qwen/qwen25-vl-6795ffac22b334a837c0f9a5)（`3B`、`7B`、`32B`、`72B`）
- 架构要点：
  - Language：1D RoPE → Multimodal Rotary Position Embedding Aligned to Absolute Time（mRoPE）
  - Vision：2D-RoPE、window attention、14×14 patch size
  - MLP-based Vision-Language Merger（多层感知机）
- 衍生模型与生态：
  - [Alibaba-NLP/VRAG](https://github.com/Alibaba-NLP/VRAG)（[autumncc/Qwen2.5-VL-7B-VRAG](https://huggingface.co/autumncc/Qwen2.5-VL-7B-VRAG)、https://arxiv.org/pdf/2505.22019）
  - [reducto/RolmOCR](https://huggingface.co/reducto/RolmOCR)：基于 Qwen2.5-VL-7B，在 `allenai/olmOCR-mix-0225` 微调，专注文档 OCR
  - [Fancy-MLLM/R1-Onevision-7B](https://huggingface.co/Fancy-MLLM/R1-Onevision-7B)：含 3B/7B/32B，图像 518 px，CoT（数据集 [Fancy-MLLM/R1-Onevision](https://huggingface.co/datasets/Fancy-MLLM/R1-Onevision)）

| Configuration                  | Qwen2.5-VL-3B   | Qwen2.5-VL-7B   | Qwen2.5-VL-72B  |
| :----------------------------- | :-------------- | :-------------- | :-------------- |
| **Vision Transformer (ViT)**   |                 |                 |                 |
| Hidden Size                    | 1280            | 1280            | 1280            |
| # Layers                       | 32              | 32              | 32              |
| # Num Heads                    | 16              | 16              | 16              |
| Intermediate Size              | 3456            | 3456            | 3456            |
| Patch Size                     | 14              | 14              | 14              |
| Window Size                    | 112             | 112             | 112             |
| Full Attention Block Indexes   | {7, 15, 23, 31} | {7, 15, 23, 31} | {7, 15, 23, 31} |
| **Vision-Language Merger**     |                 |                 |                 |
| In Channel                     | 1280            | 1280            | 1280            |
| Out Channel                    | 2048            | 3584            | 8192            |
| **Large Language Model (LLM)** |                 |                 |                 |
| Hidden Size                    | 2048            | 3584            | 8192            |
| # Layers                       | 36              | 28              | 80              |
| # KV Heads                     | 2               | 4               | 8               |
| Head Size                      | 128             | 128             | 128             |
| Intermediate Size              | 4864            | 18944           | 29568           |
| Embedding Tying                | ✓               | ✗               | ✗               |
| Vocabulary Size                | 151646          | 151646          | 151646          |
| # Trained Tokens               | 4.1T            | 4.1T            | 4.1T            |

:::caution

- 输出重复问题：https://github.com/QwenLM/Qwen2.5-VL/issues/575
- 实际使用下来，A4 300DPI 的识别很容易出现重复内容问题，72DPI 的识别效果更好（例如「办公室」识别为「办公办公室」）。
  - 参考：https://huggingface.co/Qwen/Qwen2.5-VL-7B-Instruct/discussions/35

:::

- 像素与 Token 换算：
  - 每个 `28×28` 像素对应 1 个 token
  - 最小 4 tokens（`4 * 28 * 28`，最小正方形 `56×56`）；最大 16384 tokens（`16384 * 28 * 28`，最大正方形 `3584×3584`）
  - `MAX_RATIO`：图像宽高比最大 200
  - 常用参数：`min_pixels = 256*28*28`，`max_pixels = 1280*28*28`
- 采样建议：
  - 通用：`temperature=0.6, top_p=1.0, top_k=50`
  - OCR 推荐（控制准确度和一致性）：`temperature=0, top_p=1.0, top_k=0` 或 `temperature=0.001, top_p=0.9, top_k=5`
- 坐标与特殊标记：`<box></box>`、`<|box_start|>`、`<|box_end|>`、`<|object_ref_start|><|object_ref_end|>`

```py
# 可以参考 smart_resize
# https://github.com/QwenLM/Qwen2.5-VL/blob/main/qwen-vl-utils/src/qwen_vl_utils/vision_process.py
IMAGE_FACTOR = 28
MIN_PIXELS = 4 * 28 * 28
MAX_PIXELS = 16384 * 28 * 28
MAX_RATIO = 200

VIDEO_MIN_PIXELS = 128 * 28 * 28
VIDEO_MAX_PIXELS = 768 * 28 * 28
FRAME_FACTOR = 2
FPS = 2.0
FPS_MIN_FRAMES = 4
FPS_MAX_FRAMES = 768

# Set the maximum number of video token inputs.
# Here, 128K represents the maximum number of input tokens for the VLLM model.
# Remember to adjust it according to your own configuration.
VIDEO_TOTAL_PIXELS = int(float(os.environ.get('VIDEO_MAX_PIXELS', 128000 * 28 * 28 * 0.9)))
```

```bash
# 300DPI -> 72DPI
convert a.jpg -resize 25% -resize 'x28<' a.output.jpg
```

- FineTune 与 Grounding 参考：
  - https://huggingface.co/Alibaba-NLP/gme-Qwen2-VL-2B-Instruct
  - https://huggingface.co/prithivMLmods/Qwen2-VL-OCR-2B-Instruct
  - https://github.com/2U1/Qwen2-VL-Finetune
  - https://huggingface.co/learn/cookbook/en/fine_tuning_vlm_trl
  - Grounding Bias After Fine-Tuning [QwenLM/Qwen2.5-VL#721](https://github.com/QwenLM/Qwen2.5-VL/issues/721)
  - visual grounding poor performance after fine-tuning [QwenLM/Qwen2.5-VL#584](https://github.com/QwenLM/Qwen2.5-VL/issues/584)
  - https://github.com/OpenGVLab/InternVL/blob/main/internvl_chat/eval/refcoco/evaluate_grounding.py
  - [daniel3303/StoryReasoning](https://github.com/daniel3303/StoryReasoning)（跨图片跟踪识别，[QwenStoryteller](https://huggingface.co/daniel3303/QwenStoryteller)、https://arxiv.org/abs/2505.10292、https://www.reddit.com/r/LocalLLaMA/comments/1kw310h）

## Qwen 2

- Qwen2 Technical Report: https://arxiv.org/abs/2407.10671
- 规格：`0.5B`、`1.5B`、`4B`、`7B`、`14B`、`57B`（MoE）、`72B`
- 专项：`Qwen2-VL`、[QwenLM/Qwen2-Audio](https://github.com/QwenLM/Qwen2-Audio)
- vs Qwen 1.5：训练数据 `3T -> 7T`、引入 `57B` MoE、Tokenizer 扩展。

## Qwen 1.5

- 2024 年 2 月发布，扩展至 `0.5B`、`1.8B`、`4B`、`7B`、`14B`、`32B`、`72B`、`110B` 多档尺寸，全系支持 32K 上下文。

## Qwen 1.0

- `2023-08-03`：首发 `Qwen-7B`、`Qwen-7B-Chat`（[QwenLM/Qwen](https://github.com/QwenLM/Qwen)，https://arxiv.org/abs/2309.16609）
- [QwenLM/Qwen-VL](https://github.com/QwenLM/Qwen-VL)、[QwenLM/Qwen-Audio](https://github.com/QwenLM/Qwen-Audio)

## FAQ

### macOS MPS Dimension out of range

```py
model_path = "Qwen/Qwen2.5-VL-3B-Instruct"
model = Qwen2_5_VLForConditionalGeneration.from_pretrained(
    model_path,
    torch_dtype=torch.bfloat16,
    attn_implementation="eager",  # 修改这个
    device_map="mps",
)

min_pixels = 256 * 28 * 28
max_pixels = 1280 * 28 * 28
processor = AutoProcessor.from_pretrained(
    "Qwen/Qwen2.5-VL-3B-Instruct",
    min_pixels=min_pixels,
    max_pixels=max_pixels,
)
```

- https://github.com/QwenLM/Qwen2.5-VL/issues/760
