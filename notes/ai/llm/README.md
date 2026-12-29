---
title: LLM
---

# LLM

| Model       | Size           | Date    | Note                         |
| ----------- | -------------- | ------- | ---------------------------- |
| PaLM 2      | 1.1T?          | 2023-05 | Gecko, Otter, Bison, Unicorn |
| ChatGPT 4   | 175B           | 2023-05 |
| LLaMA       | 7B,13B,30B,65B | 2023    |
| PaLM        | 520B           | 2022-04 |
| ChatGPT 3.5 | 17B            | 2022-03 |

- https://github.com/continuedev/what-llm-to-use
- LLM - Large Language Model - 大型语言模型
- PaLM - Pathways Language Model
- Google Flamingo
- Hugging Face Bloom
- EleutherAI GPT-J
- Meta [LLaMA](./llama.md)
- https://github.com/CLUEbenchmark/SuperCLUE
- 基于补全
- 基于指令
- BiomedGPT
- SQL-PaLM
- CodeTF
- [Open LLM Leaderboard](https://huggingface.co/spaces/HuggingFaceH4/open_llm_leaderboard)
- [openlm-research/open_llama](https://github.com/openlm-research/open_llama)
  - Apache-2.0
  - 早期 LLaMA 开源复现，提供 3B、7B、13B 预训练权重及评估；仓库最后推送于 2023 年。
- Thought Cloning
- Let's Verify Step by Step
- Bytes Are All You Need

## Fine Tune

- 参考[微调专题](../training/README.md#fine-tuning)。

## 参考

- [google-deepmind/recurrentgemma](https://github.com/google-deepmind/recurrentgemma)
  - Apache-2.0, Python
  - 基于 Griffin 的开放权重语言模型实现，结合局部注意力和线性循环；Flax 实现经过优化，PyTorch 实现供参考。
- [jzhang38/TinyLlama](https://github.com/jzhang38/TinyLlama)
  - Apache-2.0, Python
  - 预训练 1.1B 参数语言模型，采用 Llama 2 架构和 tokenizer；提供训练中间 checkpoint。
- [EleutherAI/pythia](https://github.com/EleutherAI/pythia)
  - Apache-2.0, Jupyter Notebook
  - 用于研究语言模型训练动态与可解释性的模型系列；各模型在相同顺序的数据上训练并保存 154 个训练 checkpoint。
- [artidoro/qlora](https://github.com/artidoro/qlora)
  - MIT, Jupyter Notebook
  - 量化语言模型微调：冻结 4-bit 基座并训练低秩适配器；Guanaco 模型另受 LLaMA 基座许可和访问条件约束。
- [simonw/llm](https://github.com/simonw/llm)
  - Apache-2.0, Python
  - 通过 CLI 或 Python 调用远程及本地模型，支持将提示和回复记录到 SQLite、生成 embeddings。
