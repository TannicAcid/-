        % 非线性指数变换
        function new_image = exp_enhance(~, image, a, b, c)
            new_image = power(b, c * (image - a)) - 1;
            new_image = uint8(max(0, min(255, new_image)));
        end
