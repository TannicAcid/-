        % 线性灰度级增强
        function new_image = linear_enhance(~, image, tan_alpha)
            % 对每个像素应用线性变换
            new_image = tan_alpha * double(image);
            new_image = uint8(max(0, min(255, new_image)));
        end
