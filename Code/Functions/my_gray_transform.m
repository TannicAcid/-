function out_img = my_gray_transform(in_img, type, param1, param2, param3)
    % Gray scale transformations
    % type: 'linear', 'log', 'gamma', 'exp'
    % linear: param1=k, param2=b (0-255)
    % log: param1=c
    % gamma: param1=c, param2=gamma
    % exp: param1=a, param2=b, param3=c -> b^(c*(r-a)) - 1
    
    % Convert to double [0, 1] usually, but README 'exp' uses specific formula.
    % README exp: b^(c*(image - a)) - 1. Here image likely 0-1 or 0-255?
    % Let's assume input to this function is uint8, so we convert to double.
    % If we use README formula directly, 'a' is likely in range [0, 1] if image is [0, 1].
    
    in_img_dbl = im2double(in_img);
    
    switch lower(type)
        case 'linear'
            k = param1;
            b = param2 / 255.0;
            out_img = k * in_img_dbl + b;
            
        case 'log'
            c = param1;
            out_img = c * log(1 + in_img_dbl);
            
        case 'gamma'
            c = param1;
            g = param2;
            out_img = c * (in_img_dbl .^ g);
            
        case 'exp'
            % README: b^(c * (image - a)) - 1
            % Defaults if missing
            if nargin < 3, a = 0.5; else, a = param1; end
            if nargin < 4, b = 1.5; else, b = param2; end
            if nargin < 5, c = 10; else, c = param3; end
            
            out_img = (b .^ (c * (in_img_dbl - a))) - 1;
            
        otherwise
            out_img = in_img_dbl;
    end
    
    % Clip to [0, 1]
    out_img(out_img > 1) = 1;
    out_img(out_img < 0) = 0;
    
    % Convert back to uint8
    out_img = im2uint8(out_img);
end
