function bg_img = my_estimate_background(img)
    % Estimate background using Morphological Opening
    % This assumes foreground objects are smaller than the structuring element.
    % Ideally, this removes the foreground objects to reconstruct the background.
    
    % Define a structuring element. Size should be larger than the radius of fruits.
    % Adjust '15' based on typical fruit size in the image.
    se = strel('disk', 15); 
    
    % Apply morphological opening to each channel
    if size(img, 3) == 3
        bg_img = img;
        for c = 1:3
            % Opening: Erosion then Dilation. Removes small bright details.
            bg_img(:,:,c) = imopen(img(:,:,c), se);
        end
    else
        bg_img = imopen(img, se);
    end
    
    % Optional: Apply a slight blur to smooth out artifacts from the structural element
    h = fspecial('average', [5 5]);
    bg_img = imfilter(bg_img, h, 'replicate');
end
