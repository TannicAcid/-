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
