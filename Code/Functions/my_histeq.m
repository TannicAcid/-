function out_img = my_histeq(in_img)
    % Manual implementation of Histogram Equalization
    % Input: Gray scale image (uint8)
    
    if size(in_img, 3) > 1
        % If RGB, convert to grayscale simply for this assignment's context
        % Or we could equalize V channel in HSV. 
        % Standard assignment usually expects grayscale HE.
        in_img = rgb2gray(in_img); 
    end
    
    [H, W] = size(in_img);
    num_pixels = H * W;
    
    % Calculate Histogram
    counts = zeros(256, 1);
    for i = 1:H
        for j = 1:W
            val = in_img(i, j) + 1; % +1 for 1-based index
            counts(val) = counts(val) + 1;
        end
    end
    
    % Calculate CDF
    cdf = zeros(256, 1);
    cdf(1) = counts(1);
    for k = 2:256
        cdf(k) = cdf(k-1) + counts(k);
    end
    
    % Normalize and Map
    % s_k = round((L-1) * CDF(r_k))
    map = round((cdf / num_pixels) * 255);
    
    % Apply mapping
    out_img = uint8(zeros(H, W));
    for i = 1:H
        for j = 1:W
            val = in_img(i, j) + 1;
            out_img(i, j) = map(val);
        end
    end
end
