function out_img = my_edge_detect(in_img, operator)
    % Edge detection
    % operator: 'robert', 'prewitt', 'sobel', 'laplacian'
    
    if size(in_img, 3) > 1
        in_img = rgb2gray(in_img);
    end
    in_img = double(in_img);
    
    switch lower(operator)
        case 'robert'
            Gx = [1 0; 0 -1];
            Gy = [0 1; -1 0];
        case 'prewitt'
            Gx = [-1 0 1; -1 0 1; -1 0 1];
            Gy = [-1 -1 -1; 0 0 0; 1 1 1];
        case 'sobel'
            Gx = [-1 0 1; -2 0 2; -1 0 1];
            Gy = [-1 -2 -1; 0 0 0; 1 2 1];
        case 'laplacian'
            mask = [0 1 0; 1 -4 1; 0 1 0];
            out_img = conv2(in_img, mask, 'same');
            % Normalize result
            out_img = abs(out_img);
            out_img = (out_img / max(out_img(:))) * 255;
            out_img = uint8(out_img);
            return;
    end
    
    % For gradients
    img_x = conv2(in_img, Gx, 'same');
    img_y = conv2(in_img, Gy, 'same');
    
    grad = sqrt(img_x.^2 + img_y.^2);
    % Normalize
    if max(grad(:)) > 0
        grad = (grad / max(grad(:))) * 255;
    end
    out_img = uint8(grad);
end
