---
title: Face Glossary
tags:
  - Glossary
  - Face
  - CV
---

# Face Glossary

- [Face Models](./README.md)
- [Face Awesome](./face-awesome.md)
- [InsightFace](./insightface.md)

## 缩写

| abbr. | stand for                       | means                   | desc                                                               |
| ----- | ------------------------------- | ----------------------- | ------------------------------------------------------------------ |
| FR    | Face Recognition                | 人脸识别                | 广义指检测、对齐、特征提取与比对；狭义指提取特征并判定身份         |
| FD    | Face Detection                  | 人脸检测                | 在图像或视频帧中定位人脸边界框（bbox）及基础关键点                 |
| PAD   | Presentation Attack Detection   | 呈现攻击检测 / 防伪     | 判断输入是否为真人活体，防范打印照片、屏幕翻拍、3D 面具等攻击      |
| FAS   | Face Anti-Spoofing              | 人脸防欺诈 / 活体检测   | 与 PAD 基本同义，常见于算法论文与竞赛命名                          |
| FIQA  | Face Image Quality Assessment   | 人脸图像质量评估        | 评估单张人脸用于识别的可用性（清晰度、光照、姿态、遮挡、分辨率）   |
| IPD   | Inter-Pupillary Distance        | 瞳距（像素）            | 左右眼瞳孔中心距离，常作为人脸可用分辨率门槛（如 ≥ 40px～60px）    |
| 3DMM  | 3D Morphable Model              | 三维可变形人脸模型      | 用低维形状与表情基底参数化表示 3D 人脸网格（如 BFM、FLAME）        |
| FACS  | Facial Action Coding System     | 面部动作编码系统        | 将面部肌肉运动拆解为标准动作单元（AU / Action Units）              |
| AU    | Action Unit                     | 面部动作单元            | FACS 中的基本表情肌肉动作（如扬眉、眨眼、嘴角上扬）                |
| FAR   | False Accept Rate               | 误识率 / 误通过率       | 将不同人误判为同一人的比例；高安全场景常要求 `1e-4`～`1e-6`        |
| FRR   | False Reject Rate               | 拒识率 / 误拒率         | 将同一人误判为不同人的比例                                         |
| TAR   | True Accept Rate                | 正确通过率（`1 - FRR`） | 论文与评测常以 `TAR@FAR=1e-4` 衡量低误识率下的召回能力             |
| EER   | Equal Error Rate                | 等错误率                | 调整阈值使 `FAR == FRR` 时的错误率，越低越好                       |
| CMC   | Cumulative Match Characteristic | 累积匹配特性曲线        | 1:N 检索评测曲线，常见指标为 Rank-1 / Rank-5 命中率                |
| ReID  | Re-Identification               | 行人/目标重识别         | 跨摄像头或无正脸场景下结合人体外观（衣服、体型）进行身份关联       |
| PFC   | Partial FC                      | 局部全连接采样          | InsightFace 提出的超大规模分类头采样训练法，可支撑百万级 ID 训练集 |

## 核心任务与流水线

| en                        | cn              | desc                                                                                                        |
| ------------------------- | --------------- | ----------------------------------------------------------------------------------------------------------- |
| Face Detection            | 人脸检测        | 输出人脸矩形框 `bbox`、置信度与通常 5 个基础关键点（双眼、鼻尖、左右嘴角）                                  |
| Face Landmarks            | 人脸关键点      | 标定五官轮廓与结构点，常见规格有 5 点、68 点、98 点、106 点（2D）与 468/478 点（3D Mesh）                   |
| Face Alignment            | 人脸对齐        | 基于 5 点关键点做相似变换（Similarity Transform）旋转缩放裁剪为标准尺寸（如 `112×112`），消除姿态与尺度差异 |
| Face Embedding            | 人脸特征向量    | 识别主干网络输出的高维向量（常见 128-d / 512-d），经 L2 归一化后落在单位超球面上                            |
| Face Verification (1:1)   | 人脸核验        | 比较两张人脸向量的余弦相似度或欧氏距离，判断是否为同一人                                                    |
| Face Identification (1:N) | 人脸检索 / 辨识 | 在已注册底库（Gallery）中检索与查询人脸（Probe）最相似的身份                                                |
| Face Clustering           | 人脸聚类        | 无标签场景下按特征向量相似度将相册人脸聚成人物簇（常用 DBSCAN / HDBSCAN / Chinese Whispers）                |
| Face Parsing              | 人脸语义分割    | 像素级分割皮肤、眉毛、眼睛、嘴唇、头发、配饰等区域，常用于美颜、换脸融合与遮挡处理                          |
| Face Attributes           | 人脸属性分析    | 预测年龄、性别、表情、是否戴眼镜/口罩、胡须等辅助属性                                                       |
| Face Restoration          | 人脸修复 / 增强 | 对模糊、低清、压缩受损的人脸图像进行复原与高清重建（如 GFPGAN、CodeFormer）                                 |
| Face Swapping             | 换脸            | 将源人物的身份特征迁移至目标人脸图像或视频，同时保留目标的表情、光照与姿态                                  |
| Face Reenactment          | 表情/人像驱动   | 用驱动视频或音频的头部姿态、表情与口型驱动静态人像（如 LivePortrait、Talking Head）                         |
| ID-Preserving Generation  | 身份保持生成    | 在文生图/图生图扩散模型中注入人脸特征，使生成结果保持指定人物长相（如 InstantID、IP-Adapter FaceID）        |

## 表示学习与损失函数

| en                     | cn                 | desc                                                                             |
| ---------------------- | ------------------ | -------------------------------------------------------------------------------- |
| Cosine Similarity      | 余弦相似度         | 两个 L2 归一化人脸向量的点积，范围 `[-1, 1]`，最常用作身份相似度度量             |
| Metric Learning        | 度量学习           | 训练特征空间使类内（同一人）样本聚拢、类间（不同人）样本分离                     |
| Angular Margin Loss    | 角度间隔损失       | 在超球面角度空间施加额外惩罚间隔以增强区分度，是现代人脸识别主流范式             |
| ArcFace                | 加性角度间隔损失   | Additive Angular Margin Loss，在夹角 `θ` 上直接加常数 margin `m`（`cos(θ + m)`） |
| CosFace                | 余弦间隔损失       | Large Margin Cosine Loss，在余弦值上减去常数 margin（`cos(θ) - m`）              |
| AdaFace                | 质量自适应间隔损失 | 根据特征向量范数（隐式反映图像质量）动态调整 margin，提升模糊/低质图识别鲁棒性   |
| Triplet Loss           | 三元组损失         | 用 Anchor / Positive / Negative 三元组拉近同类、推远异类（经典 FaceNet 使用）    |
| Gallery / Probe        | 底库 / 查询样本    | 检索评测术语：Gallery 是已入库人脸集合，Probe 是待检索的查询人脸                 |
| Open-Set vs Closed-Set | 开集 vs 闭集识别   | 闭集假设查询人必在底库中；开集允许查询人为未知陌生人，需设相似度阈值拒识         |

## 姿态与三维几何

| en                 | cn                       | desc                                                                           |
| ------------------ | ------------------------ | ------------------------------------------------------------------------------ |
| Head Pose          | 头部姿态                 | 用三个欧拉角描述头部朝向：Yaw（左右转头）、Pitch（抬头低头）、Roll（左右歪头） |
| Yaw / Pitch / Roll | 偏航角 / 俯仰角 / 翻滚角 | 大 Yaw/Pitch 角度会导致侧脸遮挡与识别率下降，入库注册通常限制为近正面          |
| Face Mesh          | 人脸三维网格             | 稠密 3D 顶点与三角面片表示，用于 AR 特效、表情驱动与精细对齐                   |
| Blendshapes        | 表情混合形状             | 一组标准基础表情权重系数（如 ARKit 52 个 blendshape），用于驱动 3D 虚拟形象    |

## 活体检测与防伪

| en                        | cn                   | desc                                                                                 |
| ------------------------- | -------------------- | ------------------------------------------------------------------------------------ |
| Passive / Silent Liveness | 静默活体（无配合）   | 仅凭单帧或多帧 RGB 画面判断真假，无需用户做动作，体验好但抗攻击难度更高              |
| Active Liveness           | 配合式活体           | 要求用户按随机指令眨眼、张嘴、摇头或读数字，结合时序动作防静态攻击                   |
| Presentation Attack       | 呈现攻击（物理攻击） | 在摄像头前展示纸质照片、手机/平板翻拍视频、硅胶/3D 面具等物理伪造物                  |
| Injection Attack          | 注入攻击（数字攻击） | 绕过物理摄像头，通过虚拟摄像头、Hook 或篡改视频流直接注入换脸/AI 生成画面            |
| NIR / Depth Liveness      | 近红外 / 深度活体    | 结合结构光、ToF 深度图或近红外摄像头过滤屏幕翻拍与平面照片（如 Face ID）             |
| APCER / BPCER / ACER      | 活体攻击评测指标     | ISO/IEC 30107-3 标准：APCER（攻击误判真人率）、BPCER（真人误拒率）、ACER（两者均值） |

## 常见数据集与评测基准

| 名称                           | 类型         | 说明                                                                        |
| ------------------------------ | ------------ | --------------------------------------------------------------------------- |
| WIDER FACE                     | 检测基准     | 含大量小人脸、遮挡、极端姿态，分 Easy / Medium / Hard 三个难度 AP           |
| LFW                            | 1:1 核验基准 | Labeled Faces in the Wild，早期经典基准，现代模型精度已超 99.7% 趋于饱和    |
| CFP-FP                         | 跨姿态核验   | Celebrities in Frontal-Profile，重点评测正脸与侧脸比对                      |
| AgeDB-30                       | 跨年龄核验   | 重点评测跨 30 年年龄差的同人比对能力                                        |
| IJB-B / IJB-C                  | 综合困难基准 | NIST IARPA Janus 基准，涵盖低画质视频帧与复杂姿态，常报告 `TAR@FAR=1e-4`    |
| MS1M / Glint360K / WebFace600K | 大规模训练集 | 学术界广泛用于训练 ArcFace 等识别模型；多数仅限非商用研究，衍生权重同样受限 |
