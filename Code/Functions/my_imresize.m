function new_image = my_imresize(image, scale)
    % Vectorized Bilinear Interpolation for Image Resizing
    % scale: Scaling factor
    
    [h, w, c] = size(image);
    new_h = round(h * scale);
    new_w = round(w * scale);
    
    % Handle edge case where new dimensions might be 0
    if new_h < 1, new_h = 1; end
    if new_w < 1, new_w = 1; end
    
    % Create grid of coordinates for the new image
    [X, Y] = meshgrid(1:new_w, 1:new_h);
    
    % Inverse mapping to source coordinates
    % Using (X - 0.5) / scale + 0.5 to align centers properly, 
    % or just simple X / scale as per previous simple implementation.
    % Let's stick to the simple one for consistency with previous logic but faster.
    U = X / scale;
    V = Y / scale;
    
    % Floor to get top-left integer coordinates
    X1 = floor(U);
    Y1 = floor(V);
    
    % Calculate weights (decimal parts)
    A = U - X1;
    B = V - Y1;
    
    % Constrain coordinates to valid range [1, w-1] / [1, h-1]
    % This ensures X1+1 and Y1+1 are always valid (max w, max h)
    X1(X1 < 1) = 1;
    X1(X1 > w - 1) = w - 1;
    Y1(Y1 < 1) = 1;
    Y1(Y1 > h - 1) = h - 1;
    
    % Calculate coordinates for the 4 neighbors
    X2 = X1 + 1;
    Y2 = Y1 + 1;
    
    % Convert to linear indices for fast lookup
    % Note: sub2ind is slow, calculation is faster: (col-1)*h + row
    ind1 = (X1 - 1) * h + Y1;
    ind2 = (X1 - 1) * h + Y2;
    ind3 = (X2 - 1) * h + Y1;
    ind4 = (X2 - 1) * h + Y2;
    
    % Initialize output
    % Use same class as input to save memory if possible, but calc needs double
    new_image = zeros(new_h, new_w, c, class(image));
    image_d = double(image);
    
    % Process each channel (vectorized within channel)
    for k = 1:c
        % Extract channel data
        channel = image_d(:, :, k);
        
        % Get pixel values
        I11 = channel(ind1); % Top-Left
        I12 = channel(ind2); % Bottom-Left
        I21 = channel(ind3); % Top-Right
        I22 = channel(ind4); % Bottom-Right
        
        % Interpolate
        % f(x,y) = (1-a)(1-b)I11 + a(1-b)I21 + (1-a)bI12 + abI22
        % This is equivalent to the two-step linear interpolation
        
        pixel_val = (1 - A) .* (1 - B) .* I11 + ...
                    A .* (1 - B) .* I21 + ...
                    (1 - A) .* B .* I12 + ...
                    A .* B .* I22;
                    
        new_image(:, :, k) = cast(pixel_val, class(image));
    end
end
