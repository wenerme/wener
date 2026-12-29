---
title: NPL Awesome
tags:
  - Awesome
---

# NPL Awesome

## Learn

- https://lena-voita.github.io/nlp_course.html
  - [HN](https://news.ycombinator.com/item?id=29826233)
- [Latent semantic analysis](https://en.wikipedia.org/wiki/Latent_semantic_analysis)
- https://github.com/thunlp/WantWords
  - 反向词典
- https://stanfordnlp.github.io/stanza/

## Projects

- 命名实体识别
  - 参考
    - [LeeSureman/Batch_Parallel_LatticeLSTM](https://github.com/LeeSureman/Batch_Parallel_LatticeLSTM)
      - 中文 NER 的批并行 Lattice LSTM 论文复现；需要 PyTorch、fastNLP，以及单独准备词向量和数据集。
- 文本分类
  - 参考
    - [bazingagin/npc_gzip](https://github.com/bazingagin/npc_gzip)
      - MIT, Python
      - 用 gzip 估计文本间的归一化压缩距离，再用 k 近邻分类；可作为不训练语言模型的低资源文本分类基线。
      - [ACL 2023 论文](https://aclanthology.org/2023.findings-acl.426/)
- 语言检测
  - 参考
    - [pemistahl/lingua-go](https://github.com/pemistahl/lingua-go)
      - Apache-2.0, Go
      - 离线自然语言检测库，支持短文本和混合语言文本；检测质量以速度和内存为代价。
- 机器翻译
  - 参考
    - [argosopentech/argos-translate](https://github.com/argosopentech/argos-translate)
      - MIT, Python, OpenNMT
      - 安装所需语种的模型包后可以离线翻译，本地可通过 Python API、命令行或图形界面使用。
    - [LibreTranslate/LibreTranslate](https://github.com/LibreTranslate/LibreTranslate)
      - AGPL-3.0, Python, Argos Translate
      - 可自托管的机器翻译 HTTP API 和 Web 应用，使用 Argos Translate 作为翻译引擎；Argos 则可作为离线 Python 组件使用。
- [flairNLP/flair](https://github.com/flairNLP/flair)
  - [flairNLP/fundus](https://github.com/flairNLP/fundus)
    - news crawler
- [jdkato/prose](https://github.com/jdkato/prose)
  - MIT, Golang
  - tokenization, part-of-speech tagging, named-entity extraction
  - 只支持英语
- [PaddlePaddle/ERNIE](https://github.com/PaddlePaddle/ERNIE)
- [google-research/bert](https://github.com/google-research/bert)
- [botpress/botpress](https://github.com/botpress/botpress)
- [sebastianruder/NLP-progress](https://github.com/sebastianruder/NLP-progress)
- https://nlp.stanford.edu/projects/chinese-nlp.shtml
- https://nlp.stanford.edu/software/segmenter.shtml
- https://news.ycombinator.com/item?id=28614699
- https://analyticsindiamag.com/top-resources-to-learn-nlp-for-free/
- [booknlp/booknlp](https://github.com/booknlp/booknlp)
