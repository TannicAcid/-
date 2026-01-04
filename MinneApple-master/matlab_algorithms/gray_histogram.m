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
