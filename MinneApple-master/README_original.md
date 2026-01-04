# 数字图像处理大作业报告 - 果园果实检测

作者：[您的姓名]

Github主页：[您的Github主页链接]

项目仓库地址：[项目仓库链接]

[TOC]

## 前置开发环境

*   **Operating System**: Windows 11
*   **Python**: 3.8+
*   **Framework**: PyTorch, TorchVision
*   **Dependencies**: 
    *   pycocotools-windows
    *   opencv-python
    *   Pillow
    *   matplotlib

## 项目简介

本项目旨在利用深度学习技术解决果园环境下的果实（苹果）检测与分割问题。项目基于 **MinneApple** 数据集，采用 **Mask R-CNN** (Region-based Convolutional Neural Networks) 模型，实现了对图像中苹果的高精度定位（Bounding Box）和实例分割（Instance Segmentation）。

![Concept](imgs/concept.png)

## 算法原理：Mask R-CNN

Mask R-CNN 是在 Faster R-CNN 基础上的扩展，它在现有的分类和边界框回归分支之外，添加了一个用于预测目标掩码（Mask）的并行分支。

### 核心组件

1.  **Backbone (主干网络)**: 使用 **ResNet-50** 结合 **FPN (Feature Pyramid Network)** 进行特征提取。ResNet 用于提取图像的深层特征，FPN 则用于构建多尺度特征金字塔，以增强对不同大小目标的检测能力。
2.  **RPN (Region Proposal Network)**: 生成候选区域（Region Proposals），即可能包含目标的矩形框。
3.  **RoIAlign**: 替代了 Faster R-CNN 中的 RoIPool，通过双线性插值精确地提取特征图上的区域特征，解决了特征图与原始图像之间的对齐问题，这对像素级分割至关重要。
4.  **Heads (预测头)**: 包含三个分支：
    *   **Classification**: 预测目标的类别（Apple / Background）。
    *   **Box Regression**: 回归目标的边界框坐标。
    *   **Mask Prediction**: 预测目标的二进制掩码。

## 代码结构与实现

本项目的主要代码文件及其功能如下：

*   **`train_rcnn.py`**: 模型训练脚本。负责加载数据、初始化模型、执行训练循环、保存检查点（Checkpoints）。
*   **`evaluate_model.py`**: 模型评估脚本。加载训练好的模型，在测试集上进行推理，并计算 COCO 标准的 mAP (Mean Average Precision) 指标。
*   **`inference.py`**: 推理接口脚本。提供加载模型和对单张图片进行预测的函数，主要用于集成到 GUI 系统中。
*   **`data/apple_dataset.py`**: 自定义数据集类。继承自 `torch.utils.data.Dataset`，负责解析 MinneApple 数据集的图像和标注信息。
*   **`utility/`**: 包含 COCO 评估工具和一些辅助函数。

## 训练过程

### 训练命令

我们使用以下命令在 MinneApple 数据集上训练 Mask R-CNN 模型：

```bash
python train_rcnn.py --data_path /path/to/dataset --model mrcnn --epochs 50 --output-dir ./checkpoints
```

### 参数设置

*   **Epochs**: 50
*   **Batch Size**: 2 (默认)
*   **Optimizer**: SGD (Stochastic Gradient Descent)
*   **Learning Rate**: 0.005
*   **Momentum**: 0.9
*   **Weight Decay**: 0.0005
*   **Workers**: 0 (Windows 下为了避免多进程报错，设置为 0)

## 模型评估与结果

训练结束后，我们选取了第 50 个 Epoch 的模型 (`model_49.pth`) 进行性能评估。

### 评估命令

```bash
python evaluate_model.py
```

### 评估指标 (Metrics)

评估使用标准的 COCO API，主要指标包括：

*   **mAP (Mean Average Precision)**: 平均精度均值。
    *   **AP @ IoU=.50:.05:.95**: 在 IoU 阈值从 0.5 到 0.95 逐步增加时的平均 AP（主要指标）。
    *   **AP @ IoU=.50**: IoU 阈值为 0.5 时的 AP（PASCAL VOC 标准）。
    *   **AP @ IoU=.75**: IoU 阈值为 0.75 时的 AP（严格标准）。

### 评估结果

在测试集上的评估结果如下：

**1. 目标检测 (Bounding Box Detection)**

| Metric | IoU | Area | MaxDets | Result |
| :--- | :--- | :--- | :--- | :--- |
| **Average Precision (AP)** | 0.50:0.95 | all | 100 | **0.548** |
| **Average Precision (AP)** | **0.50** | **all** | **100** | **0.889** |
| **Average Precision (AP)** | 0.75 | all | 100 | 0.589 |

**2. 实例分割 (Instance Segmentation)**

| Metric | IoU | Area | MaxDets | Result |
| :--- | :--- | :--- | :--- | :--- |
| **Average Precision (AP)** | 0.50:0.95 | all | 100 | **0.551** |
| **Average Precision (AP)** | **0.50** | **all** | **100** | **0.888** |
| **Average Precision (AP)** | 0.75 | all | 100 | 0.597 |

可以看到，模型在 IoU=0.5 时，检测和分割的 mAP 均接近 **0.89**，表现出优秀的性能。

## GUI 系统集成

为了方便用户使用，我们将训练好的模型集成到了图形用户界面 (GUI) 中。

### 功能

*   **模型加载**: 自动加载 `fruit_maskrcnn.pth` 权重文件。
*   **图像检测**: 用户选择果园图片，系统调用 `inference.py` 进行推理。
*   **结果可视化**: 在界面上实时显示检测到的苹果边界框和分割掩码。

### 常见问题解决

在集成过程中，我们解决了以下问题：
1.  **Windows 多进程错误**: 在 `train_rcnn.py` 和 `evaluate_model.py` 中，将 `DataLoader` 的 `num_workers` 设置为 0，解决了 Windows 平台下的 `BrokenPipeError` / `OSError`。
2.  **权重加载不匹配**: 训练保存的 Checkpoint 包含优化器状态和 Epoch 信息，而推理时仅需模型参数。我们在 `inference.py` 中添加了逻辑，自动提取 Checkpoint 中的 `model` 键值进行加载。

## 灰度直方图

### 灰度直方图概念

灰度直方图是关于灰度级分布的函数，是对图像中灰度级分布的统计。灰度直方图是将数字图像中的所有像素，按照**灰度值大小，统计其出现的频次**。灰度直方图是灰度级的函数，它表示图像中具有某种灰度级的像素的个数，反映了图像中某种灰度出现的频率。

### 灰度直方图显示实现

在这个公式中，image(y,x)表示图像在坐标 (y,x) 处的灰度值，$δimage(y,x)+1,k$ 是代数符号， 用于判断灰度值是否等于 k，如果等于则为1，否则为0。整个公式对图像的所有像素进行遍历求和，得到每个灰度级别的像素数量。简单来说就是**对灰度在图像内计数。**
$$
\text{{histogram}}(k) = \sum_{x=1}^{width} \sum_{y=1}^{height} \delta_{\text{{image}}(y, x) + 1, k}
$$

```matlab
        % 统计图像灰度直方图
        % 图像的输入是单通道的灰度图
        function histogram = gray_histogram(app, image)
            histogram = zeros(256, 1);
            [height, width] = size(image);

            for x = 1:width
                for y = 1:height
                    pixelValue = image(y, x) + 1;	% 0~255 映射到 1 ~ 256
                    histogram(pixelValue) = histogram(pixelValue) + 1;
                end
            end
        end
```

绘制灰度直方图数组到坐标轴

```matlab
        % 绘制灰度直方图数组到坐标轴
        function draw_histogram(app, histogram)
            % 获取灰度直方图坐标轴组件
            axesHandle = app.UIAxesGrayHistogramHistgram;
            % 绘制直方图
            bar(axesHandle, histogram);

        end
```

图片读取回调函数

计算灰度图像，图像控件赋值，调用绘制灰度图数组到坐标轴函数。

```matlab
        % Image clicked function: IImgHistogramInput
        function ImgHistogramInputOnClicked(app, event)
            [filename, pathname] = uigetfile({'*.jpg;*.png;*.bmp', 'Image Files (*.jpg, *.png, *.bmp)'}, '选择图像文件');
            if isequal(filename, 0) || isequal(pathname, 0)
                return;
            end
            fullFilePath = fullfile(pathname, filename);
            imgData = imread(fullFilePath);
            app.IImgHistogramInput.ImageSource = imgData;
            gray_image = rgb2gray(imgData);
            app.ImgHistogramGray.ImageSource =  cat(3, gray_image, gray_image, gray_image);
            histogram = gray_histogram(app, rgb2gray(app.IImgHistogramInput.ImageSource));
            draw_histogram(app, histogram);
        end
```

![img](https://pic.leetcode.cn/1733140148-GJtNvc-image.png)

### 直方图均衡化

采用直方图均衡化，可以把原始图像的直方图变换为均匀分布（均衡）的形式，这样就增加了像素之间灰度值差别的动态范围，从而达到增强图像整体对比度的效果。

换言之，直方图均衡化的基本原理是：**对在图像中像素个数多的灰度值（即对画面起主要作用的灰度值）进行展宽，而对像素个数少的灰度值（即对画面不起主要作用的灰度值）进行归并**，从而**增大对比度，使图像清晰，达到增强的目的。**


```matlab
        % 直方图均衡化
        function equalized_image  = histogram_equalization(~, image)

            histgram = imhist(image);
            [h, w] = size(image);
            equalized_image = zeros(h, w, 'uint8'); % 初始化为uint8图像
            s = zeros(256);
            s(1) = histgram(1);

            for t = 2 : 256
                s(t) = s(t - 1) + histgram(t);
            end

            for x = 1: w
                for y = 1: h
                	% s数组是求前缀和，然后求向下取整进行平坦化
                    equalized_image(y, x) = uint8(255 * s(image(y, x) + 1) / (w * h));
                end
            end
        end
```

![img](https://pic.leetcode.cn/1733140187-sHRJIr-image.png)



### 总结

灰度直方图通过统计频次的方式显示图像的灰度分布信息。为了增强图像的对比度效果，直方图均衡化的方法，是通过将频次较多的灰度值进行展宽，出现频次较少的灰度值进行合并，从而达到增强对比度的效果。

## 图像增强

### 线性灰度增强

$$
g(x, y) = tan\alpha \cdot f(x, y)
$$

```matlab
        % 线性灰度级增强
        function new_image = linear_enhance(~, image, tan_alpha)
            % 对每个像素应用线性变换
            new_image = tan_alpha * double(image);
            new_image = uint8(max(0, min(255, new_image)));
        end
```

### 非线性对数增强

由于对数曲线在像素值较低的区域斜率大，在像素值较高的区域斜率较小，所以图像经过对数变换后，**较暗区域的对比度将有所提升，**所以就可以增强图像的暗部细节。

对数变换可以将图像的低灰度值部分扩展，显示出低灰度部分更多的细节，将其高灰度值部分压缩，减少高灰度值部分的细节，从而达到强调图像低灰度部分的目的。变换方法：
$$
g(x, y) = c \cdot log [f(x, y) + 1]
$$

```matlab
 		% 非线性对数变换
        function new_image = log_enhance(~, image, c)
            new_image = c * log(1 + double(image));
            new_image = uint8(max(0, min(255, new_image)));
        end
```

### 非线性指数增强

指数变换的作用是扩展图像的高灰度级、压缩低灰度级。虽然幂次变换也有这个功能，但是图像经过指数变换后对比度更高，高灰度级也被扩展到了更宽的范围。
$$
g(x, y) = b ^ {  c \cdot [f(x, y) - \alpha]  } - 1
$$

```matlab
        % 非线性指数变换
        function new_image = exp_enhance(~, image, a, b, c)
            new_image = power(b, c * (image - a)) - 1;
            new_image = uint8(max(0, min(255, new_image)));
        end
```

![img](https://pic.leetcode.cn/1733140245-NUfzez-image.png)

![img](https://pic.leetcode.cn/1733140272-drFDsC-image.png)

![img](https://pic.leetcode.cn/1733140298-vheSOC-image.png)

可视化控件中，使用了微调器Spinner获取各类变换的参数值。

```matlab
        % Value changed function: SpinnerEnhanceTan
        function SpinnerEnhanceTanValueChanged(app, event)
            value = app.SpinnerEnhanceTan.Value;
            new_image = linear_enhance(app, rgb2gray(app.ImgEnhanceGray.ImageSource), value);
            app.ImgEnhanceLinear.ImageSource = cat(3, new_image, new_image, new_image);
        end

        % Value changed function: SpinnerEnhanceLog
        function SpinnerEnhanceLogValueChanged(app, event)
            value = app.SpinnerEnhanceLog.Value;
            new_image = log_enhance(app, rgb2gray(app.ImgEnhanceGray.ImageSource), value);
            app.ImgEnhanceLog.ImageSource = cat(3, new_image, new_image, new_image);
        end

        % Button pushed function: BtnEnhanceExp
        function BtnEnhanceExpButtonPushed(app, event)
            a = app.SpinnerEnhanceExpa.Value;
            b = app.SpinnerEnhanceExpb.Value;
            c = app.SpinnerEnhanceExpc.Value;
            new_image = exp_enhance(app, rgb2gray(app.ImgEnhanceGray.ImageSource), a, b, c);
            app.ImgEnhanceExp.ImageSource = cat(3, new_image, new_image, new_image);
        end
```

### 总结

在图像灰度增强中，线性增强通过对元素值乘上增强系数，实现提亮的效果；而对数增强，由于对数函数在低灰度值部分的斜率较大，在高灰度值部分的斜率较小，因而可以实现对暗部提亮的暗部增强效果；而指数函数通过调整参数，可以实现展宽图像的高灰度级，压缩图像的低灰度级。可以看到参数的调整可以实现非常好的对比度效果。

## 图像旋转缩放

### 双线性插值

双线性插值是一种在离散的数据点之间估算数值的插值方法，其主要应用之一是图像缩放。算法的基本思想是利用目标像素周围的四个邻近像素的值，通过线性插值的方式计算目标像素的值。分别是$ (x,y),(x+1,y),(x,y+1),(x+1,y+1)(x,y),(x+1,y),(x,y+1),(x+1,y+1)$
$$
I'(x', y') = (1 - a)(1 - b)I(x, y) + a(1 - b)I(x + 1, y) + (1 - a)bI(x, y + 1) + abI(x + 1, y + 1)
$$

其中，

$$
x = \frac{x'}{k_x}, \quad y = \frac{y'}{k_y}
$$

```matlab
 % 图像缩放
        function new_image = scale(~, image, k_x, k_y)
            [h, w, ~] = size(image);
            new_h = round(h * k_y); % 更改画布大小
            new_w = round(w * k_x);

            new_image = zeros(new_h, new_w, 3);  % Initialize the output image with 3 channels for RGB.

            for x_ = 1:new_w
                for y_ = 1:new_h
                    x = x_ / k_x;
                    y = y_ / k_y;
                    a = x - floor(x);
                    b = y - floor(y);
                    x = floor(x);
                    y = floor(y);

                    x = max(1, min(w - 1, x));
                    y = max(1, min(h - 1, y));

                    f_x_y_b = image(y, x, :) + b * (image(y + 1, x, :) - image(y, x, :));
                    f_x_1_y_b = image(y, x + 1, :) + b * (image(y + 1, x + 1, :) - image(y, x + 1, :));
                    f_x_a_y_b = f_x_y_b + a * (f_x_1_y_b - f_x_y_b);
                    new_image(y_, x_, :) = f_x_a_y_b;
                end
            end

            new_image = uint8(new_image);  % 转换为 uint8 类型以便正确显示
        end
```

图像旋转采用逆变换思想+双线性插值。

新的图像大小由原始图像的宽度 w 和高度 h 以及旋转角度 θ 决定。
$$
new_h=round(h⋅∣cos(θ)∣+w⋅∣sin(θ)∣) \\
new_w=round(h⋅∣sin⁡(θ)∣+w⋅∣cos⁡(θ)∣) \\
$$
逆变换公式为：

$(x,y)(x,y) 是旋转后图像中的像素坐标，(new_x,new_y)(new_x,new_y) 是对应于原始图像中的坐标。$
$$
new_x=cos⁡(θ)⋅(x−center_x)−sin⁡(θ)⋅(y−center_y)+center_x
\\
new_y=sin⁡(θ)⋅(x−center_x)+cos⁡(θ)⋅(y−center_y)+center_y
$$


```matlab
 % 图像旋转
        function rotated_image = rotate(~, image, theta)
            [h, w, ~] = size(image);

            % 计算旋转后的图像大小，round四舍五入确保是整数
            new_h = round(h * abs(cosd(theta)) + w * abs(sind(theta)));
            new_w = round(h * abs(sind(theta)) + w * abs(cosd(theta)));

            rotated_image = zeros(new_h, new_w, 3);

            % 计算旋转中心
            center_x = w / 2;
            center_y = h / 2;

            for x_ = 1:new_w
                for y_ = 1:new_h
                    x = x_ - center_x;
                    y = y_ - center_y;

                    % 根据逆变换公式，计算旋转后的坐标
                    % 这是在原图中的位置
                    new_x = cosd(theta) * x - sind(theta) * y + center_x;
                    new_y = sind(theta) * x + cosd(theta) * y + center_y;

                    % 使用双线性插值估算颜色值
                    a = new_x - floor(new_x);
                    b = new_y - floor(new_y);
                    x1 = max(1, min(w - 1, floor(new_x)));
                    y1 = max(1, min(h - 1, floor(new_y)));
                    x2 = min(x1 + 1, w);
                    y2 = min(y1 + 1, h);

                    f_x_y_b = image(y1, x1, :) + b * (image(y2, x1, :) - image(y1, x1, :));
                    f_x_1_y_b = image(y1, x2, :) + b * (image(y2, x2, :) - image(y1, x2, :));
                    f_x_a_y_b = f_x_y_b + a * (f_x_1_y_b - f_x_y_b);
                    rotated_image(y_, x_, :) = f_x_a_y_b;
                end
            end

            rotated_image = uint8(rotated_image);
        end

```

![img](https://pic.leetcode.cn/1733272961-QxVXWh-image.png)

![img](https://pic.leetcode.cn/1733273002-hbCzXN-image.png)

使用Slider输入缩放倍数：

![image.png](https://pic.leetcode.cn/1703162950-kooALd-image.png)

使用Knob组件，输入旋转角度：

![image.png](https://pic.leetcode.cn/1703163011-cACxDy-image.png)

## 加噪与去噪

### 加噪

椒盐噪声

椒盐噪声(salt-and-pepper noise)又称脉冲噪声，它随机改变一些像素值，在二值图像上表现为使一些像素点变白，一些像素点变黑。 是由图像传感器，传输信道，解码处理等产生的黑白相间的亮暗点噪声，也就是老人们比较熟悉的所谓“雪花”。

```matlab
        function SliderNFsaltDValueChanged(app, event)
            value = app.SliderNFsaltD.Value;
            app.ImgNFnoise.ImageSource =  imnoise(app.ImgNFInput.ImageSource, 'salt & pepper', value);
        end
```

高斯噪声

```matlab
        % Button pushed function: BtnNFg
        function BtnNFgButtonPushed(app, event)
            m = app.SliderNFgm.Value;    % 均值
            Var = app.SpinnerNFgVar.Value;   % 方差
            app.ImgNFnoise.ImageSource = imnoise(app.ImgNFInput.ImageSource,'gaussian',m, Var);
        end
```

![img](https://pic.leetcode.cn/1733273073-NAqkFf-image.png)

![img](https://pic.leetcode.cn/1733273108-iDjqMJ-image.png)

### 去噪

#### 空间域滤波

由图像像元组成的空间。在图像空间中以长度(距离)为自变量直接对像元值进行处理称为空间域处理。



#### 频率域滤波

以频率(即波数)为自变量描述图像的特征,可以将一幅图像像元值在空间上的变化分解为具有不同振幅、空间频率和相位的简振函数的线性叠加,图像中各种频率成分的组成和分布称为空间频谱。这种对图像的频率特征进行分解、处理和分析称为频率域处理或波数域处理。



#### 双边滤波

双边滤波与传统的高斯滤波不同，双边滤波考虑了像素之间的空间距离和像素值之间的颜色差异。这使得它能够在平滑图像的同时保留图像的细节和边缘信息。
$$
I'(x, y) = \frac{1}{W_p} \sum_{(i, j) \in \Omega} I(i, j) \cdot w(i, j, x, y)
$$

$$
Ω 表示像素 (i,j)(i,j) 的邻域，通常是一个窗口或者一个卷积核。

W_p 是归一化权重，确保滤波后的像素值在 0 到 1 之间。
$$



其中：
$$
w(i, j, x, y) = w_s(i, j, x, y) \cdot w_r(i, j, x, y)
$$

空间域权重：空间距离越近，权重越大

$$
w_s(i, j, x, y) = e^{-\frac{(i - x)^2 + (j - y)^2}{2 \sigma_s^2}}
$$

像素值权重：像素值越相近，权重越大

$$
w_r(i, j, x, y) = e^{-\frac{(I(i, j) - I(x, y))^2}{2 \sigma_r^2}}
$$


```matlab
 % 双边滤波
        function filter_image = filter_double(~, image, w, sigma_s, sigma_r)
            image = im2double(image);

            [X, Y] = meshgrid(-w:w, -w:w);

            % 计算邻域内的空间权值
            Gs = exp(-(X.^2 + Y.^2) / (2 * sigma_s^2));

            dim = size(image);
            filter_image = zeros(dim);

            for i = 1:dim(1)
                for j = 1:dim(2)
                    % 确定作用区域
                    iMin = max(i - w, 1);
                    iMax = min(i + w, dim(1));
                    jMin = max(j - w, 1);
                    jMax = min(j + w, dim(2));

                    I = image(iMin:iMax, jMin:jMax, :); % 提取该区域的源图像值赋给 I
                    % 计算灰度临近权值
                    Gr = exp(-(sum((I - image(i, j, :)).^2, 3)) / (2 * sigma_r^2));

                    % W 为Gr 和 G的乘积
                    W = Gr .* Gs((iMin:iMax) - i + w + 1, (jMin:jMax) - j + w + 1);
                    filter_image(i, j, :) = sum(sum(W .* I, 1), 2) / sum(W(:));
                end
            end
        end
```



基于模糊技术的加权均值滤波

```matlab
 % 基于模糊技术的加权均值滤波
        function filter_image = filter_mohu(~, image, N)
            % N = N;
            [m, n] = size(image);
            image = double(image);
            filter_image = image;
            % 计算权重的分母
            sNum = N^2 - 1;

            % 计算卷积核的半径
            N = (N - 1) / 2;

            % 遍历图像的像素
            for i = 1 + N : m - N
                for j = 1 + N : n - N
                    sum = 0;

                    % 计算局部像素差的平方和
                    for m = i - N : i + N
                        for n = j - N : j + N
                            d = (image(i, j) - image(m, n))^2;
                            sum = sum + d;
                        end
                    end

                    % 计算模糊参数 beta
                    beta = sum / sNum;
                    sum2 = 0;
                    sum3 = 0;

                    % 应用加权均值滤波
                    for m = i - N : i + N
                        for n = j - N : j + N
                            d = (image(i, j) - image(m, n))^2;
                            % 计算权重
                            mu = exp(-d / beta);
                            % 加权均值的分子
                            sum2 = sum2 + mu / beta * image(m, n);
                            % 加权均值的分母
                            sum3 = sum3 + mu / beta;
                        end
                    end

                    % 更新结果图像的像素值
                    filter_image(i, j) = sum2 / sum3;
                end
            end

            % 将结果图像转换为8位无符号整数型
            filter_image = uint8(filter_image);
        end
```

滤波效果如下：

![img](https://pic.leetcode.cn/1733273355-lnCcbX-image.png)

![img](https://pic.leetcode.cn/1733273313-wLvJyc-image.png)

### 总结

在滤波中，双边滤波通过在高斯滤波的基础上，考虑到像素值相近程度的权重影响，再加上空间距离的权重影响，实现了图像的滤波。但如果参数调整过大，虽然平滑度更高，但是图像的模糊程度也更高。

基于模糊技术的平滑滤波，在计算时间复杂度上过高，但是当$n$ 达到7以上的时候，效果比较好。

## 边缘检测

图像边缘是图像最基本的特征，所谓**边缘**(Edge) 是指图像局部特性的不连续性。灰度或结构, 颜色等信息的突变处称之为**边缘**。例如，灰度级的突变、颜色的突变、纹理结构的突变等。边缘是一个区域的结束，也是另一个区域的开始，利用该特征可以分割图像。

### 一阶导数的边缘算子

通过模板作为核与图像的每个像素点做卷积和运算，然后选取合适的阈值来提取图像的边缘。常见的有Roberts算子、Sobel算子和Prewitt算子。

### 二阶导数的边缘算子

依据于二阶导数过零点，常见的有Laplacian 算子，此类算子对噪声敏感。

### Roberts算子

**Roberts算子**又称为交叉微分算法，它是基于交叉差分的梯度算法，通过局部差分计算检测边缘线条。常用来处理具有陡峭的低噪声图像，当图像边缘接近于正45度或负45度时，该算法处理效果更理想。其缺点是对边缘的定位不太准确，提取的边缘线条较粗。

```matlab
        function new_image = edge_roberts(~, f, T)

            [m, n] = size(f);
            new_image = zeros(m, n);

            for i = 2:m-1
                for j = 2:n-1
                    new_image(i,j)=abs(f(i+1,j+1)-f(i,j))+abs(f(i,j+1)-f(i+1,j));
                    if new_image(i,j)<T
                        new_image(i,j)=0;
                    else
                        new_image(i,j)=255;
                    end
                end
            end
            new_image = uint8(new_image);
        end
```



### Sobel算子

```matlab
 function new_image = edge_sobel(~, f, T)
            [m, n] = size(f);
            new_image = zeros(m, n);

            for i = 2:m-1
                for j = 2:n-1
                    new_image(i,j)=abs(f(i-1,j-1)+2*f(i,j-1)+f(i+1,j-1)-f(i-1,j+1)-2*f(i,j+1)-f(i+1,j+1))+abs(f(i+1,j-1)+2*f(i+1,j)+f(i+1,j+1)-f(i-1,j-1)-2*f(i-1,j)-f(i-1,j+1));
                    if new_image(i, j) < T
                        new_image(i, j) = 0;
                    else
                        new_image(i, j) = 255;
                    end
                end
            end
            new_image = uint8(new_image);
        end

```



### Prewitt算子

```matlab
function new_image = edge_prewitt(~, f, T)
            [m, n] = size(f);
            new_image = zeros(m, n);

            for i = 2:m-1
                for j = 2:n-1

                    new_image(i,j)=abs(f(i-1,j-1)+f(i,j-1)+f(i+1,j-1)-f(i-1,j+1)-f(i,j+1)-f(i+1,j+1))+abs(f(i+1,j-1)+f(i+1,j)+f(i+1,j+1)-f(i-1,j-1)-f(i-1,j)-f(i-1,j+1));

                    if new_image(i, j) < T
                        new_image(i, j) = 0;
                    else
                        new_image(i, j) = 255;
                    end
                end
            end
            new_image = uint8(new_image);
        end
```

### 拉普拉斯算子

```matlab
function new_image = edge_laplacian(~, f, T)
            [m, n] = size(f);
            new_image = zeros(m, n);

            for i = 2:m-1
                for j = 2:n-1
                    new_image(i,j) = 4 * f(i, j) - f(i-1, j) - f(i+1, j) - f(i, j-1) - f(i, j+1);

                    if new_image(i, j) < T
                        new_image(i, j) = 0;
                    else
                        new_image(i, j) = 255;
                    end
                end
            end
            new_image = uint8(new_image);
        end

```

![img](https://pic.leetcode.cn/1733273461-LTfhLN-image.png)

![img](https://pic.leetcode.cn/1733275248-agRCSN-image.png)

### 总结

Robert它是基于交叉差分的梯度算法，通过局部差分计算检测边缘线条。常用来处理具有陡峭的低噪声图像，当图像边缘接近于正45度或负45度时，该算法处理效果更理想。其缺点是对边缘的定位不太准确，提取的边缘线条较粗。

而拉普拉斯是二阶微分算子，而且对于噪声敏感，在本问题中，效果十分不好，无法准确提取出边缘。
