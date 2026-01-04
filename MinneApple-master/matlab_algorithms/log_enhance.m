 		% 非线性对数变换
        function new_image = log_enhance(~, image, c)
            new_image = c * log(1 + double(image));
            new_image = uint8(max(0, min(255, new_image)));
        end
