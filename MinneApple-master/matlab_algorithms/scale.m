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
