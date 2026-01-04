function out_img = my_spatial_filter(in_img, type, kernel_size, param1, param2)
    % Spatial filtering
    % type: 'mean', 'median', 'bilateral'
    % kernel_size: e.g. 3 or 5 (window size w in bilateral is usually radius, here we use full size)
    
    if nargin < 3
        kernel_size = 3;
    end

    if strcmp(type, 'bilateral')
        % Param1: sigma_s (space), Param2: sigma_r (range/color)
        if nargin < 4, param1 = 3; end
        if nargin < 5, param2 = 0.1; end % 0.1 for double [0,1] image usually, but here inputs might be uint8
        
        % Check if input is uint8, bilateral usually works on double [0,1] or adjusted sigma
        is_uint8 = isa(in_img, 'uint8');
        if is_uint8
            % If uint8, sigma_r should be larger (e.g., 10-30) or convert image to double [0,1]
            % Let's convert to double [0,1] for consistency with standard bilateral impl
            in_img_dbl = im2double(in_img);
            out_img = filter_bilateral(in_img_dbl, floor(kernel_size/2), param1, param2);
            out_img = im2uint8(out_img);
        else
            out_img = filter_bilateral(in_img, floor(kernel_size/2), param1, param2);
        end
        return;
    end
    
    % Existing Mean/Median Logic
    if size(in_img, 3) > 1
        out_img = in_img;
        for c = 1:size(in_img, 3)
            out_img(:,:,c) = single_channel_filter(in_img(:,:,c), type, kernel_size);
        end
    else
        out_img = single_channel_filter(in_img, type, kernel_size);
    end
end

function out = single_channel_filter(in, type, k)
    [H, W] = size(in);
    pad = floor(k / 2);
    
    padded_img = padarray(in, [pad pad], 'replicate');
    out = zeros(H, W, class(in));
    
    for i = 1:H
        for j = 1:W
            patch = padded_img(i:i+2*pad, j:j+2*pad);
            if strcmp(type, 'mean')
                val = mean(patch(:));
            elseif strcmp(type, 'median')
                val = median(patch(:));
            else
                val = in(i, j);
            end
            out(i, j) = val;
        end
    end
end

function filter_image = filter_bilateral(image, w, sigma_s, sigma_r)
    % Bilateral Filter Implementation (Optimized)
    % image: double [0,1]
    % w: radius (kernel size = 2w+1)
    
    w = floor(w); 
    [X, Y] = meshgrid(-w:w, -w:w);
    
    % Spatial weights (Gaussian) - Precomputed
    Gs = exp(-(X.^2 + Y.^2) / (2 * sigma_s^2));
    
    dim = size(image);
    filter_image = zeros(dim);
    
    % Iterate over pixels
    for i = 1:dim(1)
        for j = 1:dim(2)
            % Determine region boundaries (handle borders)
            iMin = max(i - w, 1);
            iMax = min(i + w, dim(1));
            jMin = max(j - w, 1);
            jMax = min(j + w, dim(2));
            
            % Extract local patch
            I = image(iMin:iMax, jMin:jMax, :);
            
            % Extract current pixel value
            curr_val = image(i, j, :);
            
            % Range weights (Gaussian of color difference)
            % Compute squared Euclidean distance in color space
            % For grayscale: (I - val).^2
            % For RGB: sum((I - val).^2, 3)
            dL = I - curr_val;
            dist_sq = sum(dL.^2, 3);
            Gr = exp(-dist_sq / (2 * sigma_r^2));
            
            % Extract corresponding spatial weights
            % Map global coordinates (iMin:iMax) to kernel coordinates
            gs_r_start = (iMin - i) + w + 1;
            gs_r_end   = (iMax - i) + w + 1;
            gs_c_start = (jMin - j) + w + 1;
            gs_c_end   = (jMax - j) + w + 1;
            
            Gs_local = Gs(gs_r_start:gs_r_end, gs_c_start:gs_c_end);
            
            % Combined weight
            W = Gr .* Gs_local;
            
            % Normalization
            W_sum = sum(W(:));
            
            if W_sum > 0
                % Apply weights
                % W is 2D, I can be 3D. 
                % MATLAB R2016b+ supports implicit expansion for W .* I
                weighted_I = bsxfun(@times, I, W); % Use bsxfun for compatibility or implicit expansion
                
                % Sum over spatial dimensions (1 and 2)
                filter_image(i, j, :) = sum(sum(weighted_I, 1), 2) / W_sum;
            else
                filter_image(i, j, :) = curr_val;
            end
        end
    end
end
