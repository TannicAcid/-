function out_img = my_bg_subtraction(bg_img, target_img, threshold)
    % Background Subtraction
    % Extract object by subtracting background from target image
    
    if nargin < 3
        threshold = 30;
    end
    
    % Ensure sizes match
    if any(size(bg_img) ~= size(target_img))
        out_img = target_img; % Return original if mismatch
        return;
    end
    
    % Convert to double for calculation
    bg = double(bg_img);
    tg = double(target_img);
    
    % Calculate absolute difference
    diff = abs(tg - bg);
    
    % If RGB, convert difference to gray magnitude or max channel
    if size(diff, 3) > 1
        diff = max(diff, [], 3);
    end
    
    % Thresholding
    mask = diff > threshold;
    
    % Morphological cleanup (Open then Close)
    se = strel('disk', 2);
    mask = imopen(mask, se);
    mask = imclose(mask, se);
    
    % Apply mask to target image
    out_img = target_img;
    if size(target_img, 3) > 1
        for c = 1:3
            ch = out_img(:,:,c);
            ch(~mask) = 0;
            out_img(:,:,c) = ch;
        end
    else
        out_img(~mask) = 0;
    end
end
