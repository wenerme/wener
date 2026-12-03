---
title: Face Models
tags:
  - Model
  - Face
  - CV
---

# Face Models

人脸分析、识别、活体检测、修复与生成模型索引。

- [Face Awesome](./face-awesome.md) - 按任务分类的开源项目、模型与基准索引
- [Face Glossary](./face-glossary.md) - 人脸检测、对齐、识别、活体与评测术语速查
- [InsightFace](./insightface.md) - RetinaFace / SCRFD / ArcFace 与 ONNX Model Zoo 速查

## 任务划分

| 任务               | 英文                        | 常见输出                           | 典型模型 / 工具                                        |
| ------------------ | --------------------------- | ---------------------------------- | ------------------------------------------------------ |
| 人脸检测           | Face Detection              | 边界框 + 5 关键点                  | SCRFD、RetinaFace、YuNet、BlazeFace（MediaPipe）       |
| 关键点与对齐       | Alignment / Landmarks       | 5 / 68 / 106 / 478 关键点、3D 姿态 | InsightFace 2d106/3d68、MediaPipe Face Landmarker、FAN |
| 特征提取与识别     | Recognition / Embedding     | 128～512 维 L2 归一化向量          | ArcFace、AdaFace、SFace、FaceNet                       |
| 属性分析           | Attributes                  | 年龄、性别、表情、头部姿态         | InsightFace、DeepFace、Human                           |
| 活体检测           | Anti-Spoofing / Liveness    | 真人 / 翻拍 / 面具判定分数         | Silent-Face-Anti-Spoofing、InsightFace Liveness addon  |
| 人脸修复           | Face Restoration            | 高清复原人脸图像                   | GFPGAN、CodeFormer                                     |
| 身份保持生成与驱动 | ID Generation / Reenactment | 保持身份生图、表情驱动、换脸       | InstantID、LivePortrait、FaceFusion                    |

## 典型识别流水线

```text
Image
  -> Detection (bbox + 5 landmarks)
  -> Similarity Transform Align (通常裁剪为 112x112)
  -> Recognition Backbone (ArcFace / SFace / AdaFace)
  -> L2-Normalized Embedding (如 512-d)
  -> Cosine Similarity / 向量检索 / 聚类
```

- **检测与识别解耦**：检测模型只负责定位人脸和 5 个基础关键点（双眼、鼻尖、左右嘴角），仿射对齐后送入识别模型提取向量；对齐方式必须与识别模型训练时一致，否则识别率会明显下降。
- **常见落地场景**：
  - 1:1 核验（Verification）：两张人脸向量计算余弦相似度，与阈值比较。
  - 1:N 检索（Identification）：将人脸向量写入向量库（如 pgvector、Milvus、Qdrant）按内积/余弦检索。
  - 相册聚类（Clustering）：如 Immich、digiKam 的人物聚类（常用 InsightFace / OpenCV Zoo 模型提取向量后做 DBSCAN / HDBSCAN）。

:::caution 许可与合规

人脸领域必须严格区分 **代码许可** 与 **预训练权重许可**。许多学术训练权重受训练集（如 MS1M、Glint360K 等）限制，仅允许**非商用研究**（例如 InsightFace 官方 Model Zoo 代码为 MIT，但官方预训练模型全部为 Non-Commercial）。商业产品需确认权重授权，或优先评估许可清晰的可商用模型（如 OpenCV Zoo 的 YuNet MIT + SFace Apache-2.0），或使用合规数据集自行训练。

:::
