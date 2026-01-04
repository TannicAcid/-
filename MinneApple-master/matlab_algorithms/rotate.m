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
