function rotated_image = my_imrotate(image, theta)
    % Bilinear Interpolation for Image Rotation (Based on README)
    % theta: Angle in degrees
    
    [h, w, c] = size(image);
    image = double(image);

    % Calculate new dimensions
    new_h = round(h * abs(cosd(theta)) + w * abs(sind(theta)));
    new_w = round(h * abs(sind(theta)) + w * abs(cosd(theta)));

    rotated_image = zeros(new_h, new_w, c);

    % Center of rotation
    center_x = w / 2;
    center_y = h / 2;
    new_center_x = new_w / 2;
    new_center_y = new_h / 2;

    for x_ = 1:new_w
        for y_ = 1:new_h
            % Coordinates relative to new center
            x_rel = x_ - new_center_x;
            y_rel = y_ - new_center_y;

            % Inverse transform to find original coordinates
            % x = x'cos - y'sin + cx
            % y = x'sin + y'cos + cy
            % Note: README formula might vary slightly on sign depending on coord system, 
            % assuming standard counter-clockwise rotation here.
            
            new_x = cosd(theta) * x_rel - sind(theta) * y_rel + center_x;
            new_y = sind(theta) * x_rel + cosd(theta) * y_rel + center_y;

            % Bilinear Interpolation
            a = new_x - floor(new_x);
            b = new_y - floor(new_y);
            
            x1 = floor(new_x);
            y1 = floor(new_y);
            
            % Boundary checks
            if x1 >= 1 && x1 < w && y1 >= 1 && y1 < h
                % Inside image
                % Interpolate
                f_top = image(y1, x1, :) + a * (image(y1, x1 + 1, :) - image(y1, x1, :));
                f_bot = image(y1 + 1, x1, :) + a * (image(y1 + 1, x1 + 1, :) - image(y1 + 1, x1, :));
                val = f_top + b * (f_bot - f_top);
                
                rotated_image(y_, x_, :) = val;
            end
        end
    end

    rotated_image = uint8(rotated_image);
end
