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
