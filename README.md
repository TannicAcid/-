# 数字图像处理 - 果实检测与计数系统

## 项目简介

本项目是为《数字图像处理》课程开发的综合性**果实检测与计数系统**。它结合了**传统图像处理算法**（基于 Matlab）与现代**深度学习技术**（基于 Python/PyTorch 的 Mask R-CNN），旨在对果园图像进行分析，特别是针对复杂环境（如遮挡、光照变化）下的苹果检测。

系统配备了用户友好的 **GUI（Matlab App Designer）**，允许用户执行各种图像处理任务，并运行深度学习推理以实现自动果实计数。

## 功能特性

### 1. 基础图像处理模块 (Matlab)
实现了经典的数字图像处理算法，用于图像质量增强和特征提取：
*   **直方图处理**：灰度直方图、直方图均衡化、直方图规定化（匹配）。
*   **图像增强**：线性变换、对数变换、指数变换。
*   **几何变换**：图像缩放、图像旋转。
*   **噪声与滤波**：
    *   **加噪**：椒盐噪声、高斯噪声。
    *   **空域滤波**：中值滤波、双边滤波（在去噪的同时保留边缘信息）。
    *   **频域滤波**：频域内的低通/高通滤波。
*   **边缘检测**：Roberts、Prewitt、Sobel、Laplacian 算子。
*   **背景差分**：基于背景建模的目标提取。

### 2. 深度学习模块 (Python + Matlab)
利用先进的实例分割模型实现鲁棒的果实检测：
*   **模型架构**：**Mask R-CNN** (Region-based Convolutional Neural Networks)。
*   **数据集**：在 **MinneApple** 数据集上进行训练，这是苹果检测领域具有挑战性的基准数据集。
*   **核心功能**：
    *   在复杂场景下检测苹果。
    *   生成边界框（Bounding Box）和分割掩码（Mask）。
    *   **自动计数**：精确统计视野内的果实数量。
*   **集成方式**：训练好的 PyTorch 模型通过 Python 接口（或离线推理脚本）集成到 Matlab GUI 中，实现“一键检测”。

## 系统要求

*   **Matlab**: R2024b (需要 App Designer 及相关工具箱)
    *   Image Processing Toolbox
    *   Computer Vision Toolbox
*   **Python**: 3.8+
    *   PyTorch, Torchvision
    *   Numpy, Pillow, OpenCV
*   **硬件**：建议使用 GPU 进行深度学习推理（本项目在 NVIDIA RTX 4060 Laptop 上测试通过）。

## 目录结构

```
.
├── Code/
│   ├── DeepLearning/   # 深度学习模型权重 (.pth) 和训练相关脚本
│   ├── Functions/      # 图像处理算法的 Matlab 实现
│   ├── GUI/            # Matlab App Designer 源码 (FruitApp.m)
│   ├── Python/         # 用于推理和数据准备的 Python 脚本
│   └── Scripts/        # 辅助工具和测试脚本
├── Images/             # 用于存放输入/输出图像的目录
├── MinneApple-master/  # 原始数据集工具代码 (引用)
└── README.md           # 项目说明文档
```

## 使用指南

### 1. 环境配置
1.  确保已安装 **Matlab R2024b**。
2.  安装 Python 依赖库：
    ```bash
    pip install torch torchvision numpy opencv-python pillow
    ```
3.  如果在 Matlab 中直接调用 Python，请确保配置了正确的 Python 环境（参考 Matlab 文档 `pyenv`）。

### 2. 启动 GUI
1.  打开 Matlab。
2.  导航至 `Code/GUI` 目录。
3.  运行 `FruitApp.m`，或在 App Designer 中打开并点击 **运行 (Run)**。

### 3. 功能操作
*   **图像处理**：加载图像 -> 选择功能标签页（直方图、滤波、边缘检测等） -> 调整参数 -> 点击应用。
*   **果实检测**：切换到“深度学习 (Deep Learning)”标签页 -> 加载图像 -> 点击“检测 (Detect)” -> 查看检测框、分割结果及计数统计。

## 作者信息

*   **姓名**：陈竹阳
*   **学号**：19230121
*   **完成时间**：2026年1月

## 致谢
*   **MinneApple Dataset**：感谢提供高质量的苹果检测数据集。
*   **课程**：数字图像处理。
