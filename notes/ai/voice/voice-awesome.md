---
tags:
  - Awesome
  - TTS
  - STT
---

# Voice Awesome

- Kokoro
  - TTS
  - https://huggingface.co/spaces/hexgrad/Kokoro-TTS
  - [thewh1teagle/kokoro-onnx](https://github.com/thewh1teagle/kokoro-onnx)
- [FunAudioLLM/CosyVoice](https://github.com/FunAudioLLM/CosyVoice)
  - ASR, TTS
- [wenet-e2e/wenet](https://github.com/wenet-e2e/wenet)
  - STT
- [wenet-e2e/WeTextProcessing](https://github.com/wenet-e2e/WeTextProcessing)
  - Apache-2.0, Python
  - TN, ITN
  - https://www.modelscope.cn/models/thuduj12/fst_itn_zh/files
- [coqui-ai/tts](https://github.com/coqui-ai/tts)
  - https://huggingface.co/spaces/coqui/xtts
- [CSTR-Edinburgh/merlin](https://github.com/CSTR-Edinburgh/merlin)
  - The Neural Network (NN) based Speech Synthesis System
- [marytts/marytts](https://github.com/marytts/marytts)
  - an open-source, multilingual text-to-speech synthesis system written in pure java
- [MycroftAI/mimic](https://github.com/MycroftAI/mimic)
  - Mycroft's TTS engine, based on CMU's Flite (Festival Lite)
- [espeak-ng/espeak-ng](https://github.com/espeak-ng/espeak-ng)
- [hgneng/ekho](https://github.com/hgneng/ekho)
  - Chinese text-to-speech engine
- https://gist.github.com/alotaiba/1728771
  - https://cloud.google.com/speech/docs/languages
- [see2023/Bert-VITS2-ext](https://github.com/see2023/Bert-VITS2-ext)
- 参考
  - [RVC-Boss/GPT-SoVITS](https://github.com/RVC-Boss/GPT-SoVITS)
    - 少样本语音合成和声音克隆工具；支持跨语言推理，训练与推理环境需按上游的 Python、PyTorch 和设备组合选择。
  - [huggingface/speech-to-speech](https://github.com/huggingface/speech-to-speech)
    - Apache-2.0, Python
    - 本地语音对话，VAD、STT、LLM、TTS 可分别替换；服务端通过 WebSocket 或 WebRTC 提供 OpenAI Realtime 协议。

```bash
# Google TTS
# 记得设置代理
curl -vA Mozilla -o output.mp3 "http://translate.google.com/translate_tts?ie=UTF-8&total=1&idx=0&textlen=32&client=tw-ob&q=Test&tl=En-gb"

curl -vA Mozilla -o output.mp3 "http://translate.google.com/translate_tts?ie=UTF-8&total=1&idx=0&textlen=32&client=tw-ob&q=您好&tl=cmn-Hans-CN"
```
