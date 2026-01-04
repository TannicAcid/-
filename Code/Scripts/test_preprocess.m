addpath(genpath('f:\数字图像大作业\Code\Functions'));
img = imread('f:\数字图像大作业\Images\test_fruit.png');
try
    disp('Starting bilateral filter...');
    % Verify parameters: 5 (double), 3 (double), 0.1 (double)
    img_filtered = my_spatial_filter(img, 'bilateral', 5, 3, 0.1);
    disp('Bilateral filter done.');
    
    kernel = [-1 -1 -1; -1 9 -1; -1 -1 -1];
    img_sharp = imfilter(img_filtered, kernel);
    disp('Sharpening done.');
    
    if size(img_sharp, 3) == 3
        lab = rgb2lab(img_sharp);
        L = lab(:,:,1) / 100;
        L = adapthisteq(L, 'NumTiles', [8 8], 'ClipLimit', 0.01);
        lab(:,:,1) = L * 100;
        img_final = lab2rgb(lab);
    else
        img_final = adapthisteq(img_sharp);
    end
    disp('CLAHE done.');
    % imshow(img_final); % Cannot show in batch mode
catch ME
    disp(['Error: ' ME.message]);
    disp(['Stack: ']);
    for k = 1:length(ME.stack)
        disp([ME.stack(k).file ' line ' num2str(ME.stack(k).line)]);
    end
end
