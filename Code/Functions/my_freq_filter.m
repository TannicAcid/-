function out_img = my_freq_filter(in_img, type, cutoff)
    % Frequency domain filtering (Ideal Lowpass/Highpass)
    % type: 'lowpass', 'highpass'
    % cutoff: frequency cutoff radius
    
    if size(in_img, 3) > 1
        in_img = rgb2gray(in_img);
    end
    
    [H, W] = size(in_img);
    
    % FFT and Shift
    F = fftshift(fft2(double(in_img)));
    
    % Create mask
    cx = floor(W/2) + 1;
    cy = floor(H/2) + 1;
    [X, Y] = meshgrid(1:W, 1:H);
    D = sqrt((X-cx).^2 + (Y-cy).^2);
    
    if strcmp(lower(type), 'lowpass')
        H_filter = double(D <= cutoff);
    else
        H_filter = double(D > cutoff);
    end
    
    % Apply filter
    G = F .* H_filter;
    
    % Inverse FFT
    g = real(ifft2(ifftshift(G)));
    
    % Clip and convert
    g(g > 255) = 255;
    g(g < 0) = 0;
    out_img = uint8(g);
end
