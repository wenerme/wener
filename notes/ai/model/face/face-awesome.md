---
title: Face Awesome
tags:
  - Model
  - Face
  - CV
  - Awesome
---

# Face Awesome

人脸检测、对齐、识别、活体、修复与身份保持生成开源项目及模型索引。

## 综合框架

- [deepinsight/insightface](https://github.com/deepinsight/insightface)
  - Python / ONNX Runtime 人脸分析生态（RetinaFace、SCRFD、ArcFace、2d106/3d68、Liveness、PersonAnalysis）；Python 库代码为 MIT，官方预训练模型权重仅限非商用研究，详见 [InsightFace](./insightface.md)
- [serengil/deepface](https://github.com/serengil/deepface)
  - MIT, Python
  - 轻量级人脸识别与属性分析统一封装，支持切换 ArcFace、Facenet512、VGG-Face、SFace、GhostFaceNet 等识别后端及 RetinaFace、YuNet、MediaPipe、YOLOv8 等检测器
- [google-ai-edge/mediapipe](https://github.com/google-ai-edge/mediapipe)
  - Apache-2.0, C++
  - 跨平台端侧视觉方案（Android / iOS / Web / Python），包含 BlazeFace 人脸检测与 478 点 Face Landmarker（含 blendshapes 表情系数）
- [opencv/opencv_zoo](https://github.com/opencv/opencv_zoo)
  - Apache-2.0, Python
  - OpenCV DNN 官方模型库，内置商业许可清晰的 YuNet 人脸检测（MIT）与 SFace 人脸识别（Apache-2.0）ONNX 模型
- [vladmandic/human](https://github.com/vladmandic/human)
  - MIT, TypeScript / JavaScript
  - 面向浏览器与 Node.js 的人脸检测、识别、3D 姿态、年龄性别情绪与活体/防伪分析库
- [ageitgey/face_recognition](https://github.com/ageitgey/face_recognition)
  - MIT, Python
  - 基于 dlib 的极简人脸检测与识别封装，上手成本低但精度与速度已落后于现代 ONNX/SCRFD+ArcFace 方案
- [SeetaFace6Open/index](https://github.com/SeetaFace6Open/index)
  - 中科视拓开源 C++ 人脸识别引擎（含检测、关键点、识别、活体、质量评估）

## 人脸检测（Detection）

| 模型           | 特点                                                  | 常见来源                        |
| -------------- | ----------------------------------------------------- | ------------------------------- |
| **SCRFD**      | 精度与速度平衡好（500MF～10GF 多档位），支持 5 关键点 | InsightFace                     |
| **RetinaFace** | 经典高精度单阶段检测器，小人脸与密集场景表现强        | InsightFace                     |
| **YuNet**      | 毫秒级超轻量（约数百 KB），带 5 关键点，MIT 许可      | OpenCV Zoo / `libfacedetection` |
| **BlazeFace**  | 移动端与浏览器实时检测，极低延迟                      | MediaPipe                       |
| **MTCNN**      | 早期三阶段级联检测器，保留在旧项目中                  | `facenet-pytorch`               |

- [ShiqiYu/libfacedetection](https://github.com/ShiqiYu/libfacedetection)
  - 高速无依赖 C++ 人脸检测库（YuNet 上游训练与推理项目）

## 人脸识别与向量提取（Recognition / Embedding）

| 模型 / 方法 | 核心思想                             | 典型输出 | 说明                                                     |
| ----------- | ------------------------------------ | -------- | -------------------------------------------------------- |
| **ArcFace** | Additive Angular Margin Loss         | 512-d    | 工业界最常用的开源基准路线，InsightFace 默认采用         |
| **AdaFace** | 按特征范数自适应调整 margin          | 512-d    | 对低画质、模糊、小图人脸更鲁棒                           |
| **SFace**   | Sigmoid-Constrained Hypersphere Loss | 128-d    | 轻量 MobileFaceNet ONNX，OpenCV Zoo 提供 Apache-2.0 权重 |
| **FaceNet** | Triplet Loss（InceptionResnet）      | 512-d    | 经典嵌入范式，`facenet-pytorch` 常用                     |

- [mk-minchul/AdaFace](https://github.com/mk-minchul/AdaFace)
  - MIT, Python
  - 面向低质量图像的质量自适应 margin 人脸识别方法（CVPR 2022）
- [timesler/facenet-pytorch](https://github.com/timesler/facenet-pytorch)
  - MIT, Python
  - PyTorch 预训练 MTCNN 检测与 InceptionResnetV1（FaceNet）识别库

## 关键点与 3D 对齐（Alignment）

- [1adrianb/face-alignment](https://github.com/1adrianb/face-alignment)
  - BSD-3-Clause, Python
  - PyTorch 2D / 3D 人脸关键点检测（FAN）

## 活体检测（Anti-Spoofing / Liveness）

- [minivision-ai/Silent-Face-Anti-Spoofing](https://github.com/minivision-ai/Silent-Face-Anti-Spoofing)
  - Apache-2.0, Python
  - 轻量级单目静默活体检测（MiniFASNet），支持区分打印照片与屏幕翻拍
- InsightFace Liveness addon：InsightFace 2.x 提供 `FaceAnalysis(addons=["liveness"])` 可选 RGB 活体模块，可在识别前自动门控

## 人脸修复增强（Restoration）

- [TencentARC/GFPGAN](https://github.com/TencentARC/GFPGAN)
  - 利用预训练 StyleGAN2 先验进行真实场景盲人脸修复（代码与权重遵循其自定义 Apache-2.0 衍生许可，商用前需核对 LICENSE）
- [sczhou/CodeFormer](https://github.com/sczhou/CodeFormer)
  - NeurIPS 2022，基于 Codebook Lookup Transformer 的鲁棒盲人脸修复，可通过保真度权重 `w` 权衡清晰度与身份还原（非商用研究许可为主）

## 身份保持生成、驱动与换脸

- [instantX-research/InstantID](https://github.com/instantX-research/InstantID)
  - Apache-2.0, Python
  - 零样本身份保持文生图（基于 SDXL + IdentityNet，依赖 InsightFace `antelopev2` 提取身份特征，注意底层人脸权重许可）
- [KlingAIResearch/LivePortrait](https://github.com/KlingAIResearch/LivePortrait)
  - 高效人像表情与头部动作驱动动画（前身为 `KwaiVGI/LivePortrait`）
- [facefusion/facefusion](https://github.com/facefusion/facefusion)
  - 集成换脸、高清修复、口型与遮挡处理的人脸处理平台

## 常用评测基准与指标

- **检测**：WIDER FACE（Easy / Medium / Hard AP）
- **1:1 核验**：LFW（已近饱和）、CFP-FP（大姿态正侧脸）、AgeDB-30（跨年龄）、CPLFW / CALFW
- **大规模与困难场景**：IJB-B / IJB-C（常用 `TAR@FAR=1e-4` 衡量低误识率下的通过率）、MFR / MR-ALL（跨人种与大规模干扰集）
