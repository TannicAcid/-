function histogram = my_histogram(image)
    % Calculate gray histogram of an image
    % Based on README.md implementation
    
    if size(image, 3) == 3
        image = rgb2gray(image);
    end
    
    % Ensure uint8 [0, 255] for indexing
    if isa(image, 'double') || isa(image, 'single')
        if max(image(:)) <= 1.0
            image = uint8(image * 255);
        else
            image = uint8(image);
        end
    end
    
    histogram = zeros(256, 1);
    [height, width] = size(image);

    for x = 1:width
        for y = 1:height
            pixelValue = image(y, x) + 1; % 0~255 map to 1~256
            histogram(pixelValue) = histogram(pixelValue) + 1;
        end
    end
end
