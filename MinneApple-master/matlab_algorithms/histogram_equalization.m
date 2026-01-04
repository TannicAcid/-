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
