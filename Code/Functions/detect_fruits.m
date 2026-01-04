function [count, result_img] = detect_fruits(in_img)
    % Fruit detection based on color segmentation
    % Assumes reddish/orange fruits
    
    if size(in_img, 3) < 3
        % If grayscale, cannot use color. 
        count = 0;
        result_img = in_img;
        disp('Error: Fruit detection requires RGB image.');
        return;
    end
    
    % Ensure input is uint8 for consistent handling
    if isa(in_img, 'double') || isa(in_img, 'single')
        % Check range. If [0, 1], scale to 255
        if max(in_img(:)) <= 1.0
            in_img = im2uint8(in_img);
        else
            in_img = uint8(in_img);
        end
    end

    % Convert to HSV
    hsv = rgb2hsv(in_img);
    h = hsv(:,:,1);
    s = hsv(:,:,2);
    v = hsv(:,:,3);
    
    % Define thresholds for Red/Orange fruits
    % Red is near 0 and 1.
    % H: [0, 0.12] U [0.9, 1.0]
    % S: > 0.3
    % V: > 0.2
    mask1 = (h < 0.12) | (h > 0.9);
    mask2 = (s > 0.3);
    mask3 = (v > 0.2);
    
    mask = mask1 & mask2 & mask3;
    
    % Morphological operations to clean up
    se = strel('disk', 3);
    mask = imopen(mask, se);
    mask = imclose(mask, se);
    
    % Label components
    [L, num] = bwlabel(mask);
    stats = regionprops(L, 'BoundingBox', 'Area');
    
    % Filter small areas (noise)
    min_area = 100; 
    count = 0;
    
    result_img = in_img;
    
    boxes = [];
    for k = 1:num
        if stats(k).Area > min_area
            count = count + 1;
            boxes = [boxes; stats(k).BoundingBox];
        end
    end
    
    % Draw bounding boxes manually
    for k = 1:size(boxes, 1)
        bbox = round(boxes(k, :));
        x = bbox(1); y = bbox(2); w = bbox(3); h = bbox(4);
        result_img = draw_rect(result_img, x, y, w, h, [255, 255, 0], 2);
    end
end

function img = draw_rect(img, x, y, w, h, color, thickness)
    [H, W, ~] = size(img);
    
    x = max(1, x); y = max(1, y);
    w = min(w, W-x); h = min(h, H-y);
    
    % Clamp
    if w <=0 || h <= 0, return; end
    
    % Top and Bottom
    for t = 0:thickness-1
        if y+t <= H
             img(y+t, x:x+w, 1) = color(1);
             img(y+t, x:x+w, 2) = color(2);
             img(y+t, x:x+w, 3) = color(3);
        end
        if y+h-t >= 1
             img(y+h-t, x:x+w, 1) = color(1);
             img(y+h-t, x:x+w, 2) = color(2);
             img(y+h-t, x:x+w, 3) = color(3);
        end
    end
    
    % Left and Right
    for t = 0:thickness-1
        if x+t <= W
            img(y:y+h, x+t, 1) = color(1);
            img(y:y+h, x+t, 2) = color(2);
            img(y:y+h, x+t, 3) = color(3);
        end
        if x+w-t >= 1
            img(y:y+h, x+w-t, 1) = color(1);
            img(y:y+h, x+w-t, 2) = color(2);
            img(y:y+h, x+w-t, 3) = color(3);
        end
    end
end
