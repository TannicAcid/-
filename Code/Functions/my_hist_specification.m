function out_img = my_hist_specification(in_img, ref_img)
    % Histogram Specification (Matching)
    % Matches the histogram of in_img to ref_img
    
    if size(in_img, 3) > 1
        in_img = rgb2gray(in_img);
    end
    if size(ref_img, 3) > 1
        ref_img = rgb2gray(ref_img);
    end
    
    % Compute Histograms
    L = 256;
    [h_in, ~] = imhist(in_img);
    [h_ref, ~] = imhist(ref_img);
    
    % Compute CDFs
    cdf_in = cumsum(h_in) / numel(in_img);
    cdf_ref = cumsum(h_ref) / numel(ref_img);
    
    % Compute Mappings
    % s_k = T(r_k) = (L-1)*CDF_in(r_k)
    % z_q = G(z_q) = (L-1)*CDF_ref(z_q)
    % We want z = G^-1(s) = G^-1(T(r))
    
    s_values = round((L-1) * cdf_in);
    z_values = round((L-1) * cdf_ref);
    
    % Create mapping M(r) -> z
    map = zeros(L, 1, 'uint8');
    
    for i = 1:L
        % For each level i in input (which maps to s_values(i))
        % Find closest value in z_values
        s = s_values(i);
        [~, idx] = min(abs(z_values - s));
        % idx is 1-based index, so the gray level is idx-1
        map(i) = idx - 1;
    end
    
    % Apply mapping
    out_img = map(double(in_img) + 1);
end
