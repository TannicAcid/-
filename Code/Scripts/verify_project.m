% Verify Project
addpath('Code/Functions');

% 1. Generate Image
H = 400; W = 600;
img = zeros(H, W, 3, 'uint8');
% Green background (Leaves)
img(:,:,1) = 34; img(:,:,2) = 139; img(:,:,3) = 34; 

% Add Random Red Fruits
num_fruits = 5;
rng(42);
for k = 1:num_fruits
    cx = randi([50, W-50]);
    cy = randi([50, H-50]);
    radius = randi([20, 40]);
    
    % Draw circle
    [X, Y] = meshgrid(1:W, 1:H);
    dist = sqrt((X-cx).^2 + (Y-cy).^2);
    mask = dist <= radius;
    
    % Red fruit
    r_chan = img(:,:,1); r_chan(mask) = 220; img(:,:,1) = r_chan;
    g_chan = img(:,:,2); g_chan(mask) = 50; img(:,:,2) = g_chan;
    b_chan = img(:,:,3); b_chan(mask) = 0; img(:,:,3) = b_chan;
end

if ~exist('Images', 'dir')
    mkdir('Images');
end
imwrite(img, 'Images/test_fruit.png');
disp('Test image created at Images/test_fruit.png');

% 2. Test Detection
[count, res_img] = detect_fruits(img);
fprintf('Detected Fruits: %d (Expected around: %d)\n', count, num_fruits);

% 3. Test Basic Funcs
try
    if size(img, 3) > 1
        gray = rgb2gray(img);
    else
        gray = img;
    end
    out1 = my_histeq(gray);
    disp('HistEq: OK');
    out2 = my_imresize(img, 0.5);
    disp('Resize: OK');
    out3 = my_edge_detect(img, 'sobel');
    disp('Edge: OK');
catch e
    disp(['Error in basic functions: ' e.message]);
end

disp('To run the GUI, execute:');
disp('>> addpath(''Code/GUI'');');
disp('>> app = FruitApp();');
