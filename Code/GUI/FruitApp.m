classdef FruitApp < matlab.apps.AppBase

    % Properties (Type annotations removed for compatibility)
    properties (Access = public)
        UIFigure
        GridLayout
        ControlPanel
        
        % Axes
        AxOriginal
        AxProcessed
        AxHist
        
        % Tabs
        TabBasic
        TabEnhance
        TabGeom
        TabFilter
        TabEdge
        TabFruit
        
        % App Data
        OriginalImage
        ProcessedImage
        BgImage
        
        % Layout Helper Data
        IsLegacy = false;
        GridRows = {}; % For legacy layout simulation
    end

    methods (Access = private)
        
        % --- Compatibility Helpers ---
        
        function fig = createFigure(app, varargin)
            % Check for essential App Designer components (R2019b+ required for uigridlayout)
            hasUiFigure = ~isempty(which('uifigure'));
            hasUiGrid = ~isempty(which('uigridlayout'));
            hasUiButton = ~isempty(which('uibutton'));
            
            if hasUiFigure && hasUiGrid && hasUiButton
                try
                    fig = uifigure(varargin{:});
                    app.IsLegacy = false;
                catch
                    % Fallback if uifigure fails at runtime
                    fig = figure('NumberTitle', 'off', 'MenuBar', 'none', 'ToolBar', 'none', varargin{:});
                    app.IsLegacy = true;
                end
            else
                % Fallback for older Matlab versions
                fig = figure('NumberTitle', 'off', 'MenuBar', 'none', 'ToolBar', 'none', varargin{:});
                app.IsLegacy = true;
            end
        end
        
        function ax = createAxes(app, parent, varargin)
            if app.IsLegacy
                % Legacy axes
                ax = axes('Parent', parent, varargin{:});
            else
                ax = uiaxes(parent, varargin{:});
            end
        end
        
        function tg = createTabGroup(app, parent)
            if app.IsLegacy
                % Try uitabgroup (introduced R2014b)
                try
                    tg = uitabgroup(parent);
                catch
                    tg = uitabgroup(parent); 
                end
            else
                tg = uitabgroup(parent);
            end
        end
        
        function t = createTab(app, parent, varargin)
            if app.IsLegacy
                t = uitab(parent, varargin{:});
            else
                t = uitab(parent, varargin{:});
            end
        end
        
        function grid = createGridLayout(app, parent, varargin)
            if app.IsLegacy
                % Use uiflowcontainer for vertical stacking (VBox)
                try
                    grid = uiflowcontainer('Parent', parent, 'FlowDirection', 'TopDown', 'Margin', 5);
                catch
                    grid = uipanel('Parent', parent, 'BorderType', 'none');
                end
            else
                grid = uigridlayout(parent, varargin{:});
            end
        end
        
        function btn = createButton(app, parent, varargin)
            if app.IsLegacy
                args = varargin;
                for i = 1:2:length(args)
                    if strcmpi(args{i}, 'Text')
                        args{i} = 'String';
                    elseif strcmpi(args{i}, 'ButtonPushedFcn')
                        args{i} = 'Callback';
                    end
                end
                btn = uicontrol(parent, 'Style', 'pushbutton', args{:});
            else
                btn = uibutton(parent, varargin{:});
            end
        end
        
        function lbl = createLabel(app, parent, varargin)
            if app.IsLegacy
                args = varargin;
                for i = 1:2:length(args)
                    if strcmpi(args{i}, 'Text')
                        args{i} = 'String';
                    end
                end
                % Use text style
                lbl = uicontrol(parent, 'Style', 'text', 'HorizontalAlignment', 'left', args{:});
            else
                lbl = uilabel(parent, varargin{:});
            end
        end
        
        function sp = createSpinner(app, parent, varargin)
            if app.IsLegacy
                args = varargin;
                val = 0;
                for i = 1:2:length(args)
                    if strcmpi(args{i}, 'Value')
                        val = args{i+1};
                        args{i} = 'String';
                        args{i+1} = num2str(val);
                    elseif strcmpi(args{i}, 'Limits')
                        args{i} = 'UserData'; % Store limits
                    elseif strcmpi(args{i}, 'Step')
                        args{i} = 'Tag'; % Dummy
                    end
                end
                sp = uicontrol(parent, 'Style', 'edit', 'BackgroundColor', 'white', args{:});
            else
                sp = uispinner(parent, varargin{:});
            end
        end
        
        function addToGrid(app, parentGrid, component, row, col, widthSpec)
            % Optimized addToGrid for Row-based Layout
            % parentGrid is assumed to be a VBox (1 col, N rows)
            % widthSpec: 'fit', '1x', '100x', etc. Default 'fit'.
            
            if nargin < 6, widthSpec = 'fit'; end
            
            % Manage Row Container
            % Use UserData to store handles to row containers
            rows = get(parentGrid, 'UserData');
            if isempty(rows) || ~isstruct(rows), rows = struct(); end
            rowKey = sprintf('r%d', row);
            
            if ~isfield(rows, rowKey)
                if app.IsLegacy
                    % Legacy: HBox in VBox
                    rowContainer = uiflowcontainer('Parent', parentGrid, 'FlowDirection', 'LeftToRight');
                    set(rowContainer, 'HeightLimits', [30 35]); % Fixed row height
                else
                    % Modern: Grid (1 Row, N Cols) in Main Grid
                    rowContainer = uigridlayout(parentGrid);
                    rowContainer.RowHeight = {'1x'}; 
                    rowContainer.ColumnWidth = {}; % Will be dynamic
                    rowContainer.Padding = [0 0 0 0];
                    rowContainer.RowSpacing = 0;
                    rowContainer.ColumnSpacing = 5;
                    
                    rowContainer.Layout.Row = row;
                    rowContainer.Layout.Column = 1;
                end
                rows.(rowKey) = rowContainer;
                set(parentGrid, 'UserData', rows);
            end
            rowContainer = rows.(rowKey);
            
            % Add Component to Row
            set(component, 'Parent', rowContainer);
            
            if ~app.IsLegacy
                % Modern: Configure Sub-Grid Cell
                component.Layout.Row = 1;
                component.Layout.Column = col;
                
                % Update ColumnWidth of the Sub-Grid
                cw = rowContainer.ColumnWidth;
                % Fill up to 'col'
                if length(cw) < col
                    for k = length(cw)+1 : col
                        cw{k} = 'fit'; % Default for gaps
                    end
                end
                cw{col} = widthSpec;
                rowContainer.ColumnWidth = cw;
            else
                % Legacy: Flow Layout handles order naturally. 
                % 'col' is ignored, order of addition matters.
            end
        end
        
        function val = getValue(app, ui_obj)
            try
                val = ui_obj.Value;
            catch
                % Fallback
                val = str2double(get(ui_obj, 'String'));
                if isnan(val), val = 0; end
            end
        end

        % --- Callbacks ---
        
        function onLoadImage(app, ~, ~)
            [file, path] = uigetfile({'*.jpg;*.png;*.bmp', 'Image Files'});
            if isequal(file, 0), return; end
            img = imread(fullfile(path, file));
            app.OriginalImage = img;
            app.ProcessedImage = img;
            imshow(app.OriginalImage, 'Parent', app.AxOriginal);
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onReset(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            app.ProcessedImage = app.OriginalImage;
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onSave(app, ~, ~)
            if isempty(app.ProcessedImage), return; end
            [file, path] = uiputfile('result.png');
            if isequal(file, 0), return; end
            imwrite(app.ProcessedImage, fullfile(path, file));
        end
        
        function updateHistogram(app)
            if isempty(app.ProcessedImage), return; end
            if size(app.ProcessedImage, 3) > 1
                gray = rgb2gray(app.ProcessedImage);
            else
                gray = app.ProcessedImage;
            end
            counts = my_histogram(gray);
            bar(app.AxHist, counts);
            title(app.AxHist, '灰度直方图');
            xlabel(app.AxHist, 'Gray Level');
            ylabel(app.AxHist, 'Pixel Count');
            xlim(app.AxHist, [0 255]);
        end
        
        function onHistEq(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            app.ProcessedImage = my_histeq(app.OriginalImage);
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onHistMatch(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            [file, path] = uigetfile({'*.jpg;*.png;*.bmp', 'Reference Image'}, '选择直方图匹配参考图');
            if isequal(file, 0), return; end
            ref_img = imread(fullfile(path, file));
            app.ProcessedImage = my_hist_specification(app.OriginalImage, ref_img);
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onGrayTrans(app, type, p1, p2, p3)
            if isempty(app.OriginalImage), return; end
            if size(app.OriginalImage, 3) > 1
                img = rgb2gray(app.OriginalImage);
            else
                img = app.OriginalImage;
            end
            if nargin < 5
                app.ProcessedImage = my_gray_transform(img, type, p1, p2);
            else
                app.ProcessedImage = my_gray_transform(img, type, p1, p2, p3);
            end
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onResize(app, scale)
            if isempty(app.OriginalImage), return; end
            app.ProcessedImage = my_imresize(app.OriginalImage, scale);
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            
            % Update title to show resolution change
            newSize = size(app.ProcessedImage);
            title(app.AxProcessed, sprintf('处理后图像 (%dx%d)', newSize(2), newSize(1)));
            
            app.updateHistogram();
        end
        
        function onRotate(app, angle)
            if isempty(app.OriginalImage), return; end
            app.ProcessedImage = my_imrotate(app.OriginalImage, angle);
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onNoise(app, type, p1, p2)
            if isempty(app.OriginalImage), return; end
            if strcmp(type, 'salt & pepper')
                 app.ProcessedImage = imnoise(app.OriginalImage, type, p1);
            elseif strcmp(type, 'gaussian')
                 app.ProcessedImage = imnoise(app.OriginalImage, type, p1, p2);
            end
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onSpatialFilter(app, type, p1, p2)
            if isempty(app.OriginalImage), return; end
            if strcmp(type, 'bilateral')
                app.ProcessedImage = my_spatial_filter(app.OriginalImage, type, 5, p1, p2);
            else
                app.ProcessedImage = my_spatial_filter(app.OriginalImage, type, 3);
            end
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onFreqFilter(app, type)
            if isempty(app.OriginalImage), return; end
            app.ProcessedImage = my_freq_filter(app.OriginalImage, type, 50);
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onEdge(app, type)
            if isempty(app.OriginalImage), return; end
            app.ProcessedImage = my_edge_detect(app.OriginalImage, type);
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end
        
        function onDetectFruit(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            [count, res_img] = detect_fruits(app.OriginalImage);
            app.ProcessedImage = res_img;
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            if app.IsLegacy
                 msgbox(sprintf('检测到 %d 个果实 (颜色法)。', count), '检测结果');
            else
                 uialert(app.UIFigure, sprintf('检测到 %d 个果实 (颜色法)。', count), '检测结果');
            end
        end
        
        function onLoadBg(app, ~, ~)
            [file, path] = uigetfile({'*.jpg;*.png;*.bmp', 'Background Image'}, '选择背景图像');
            if isequal(file, 0), return; end
            app.BgImage = imread(fullfile(path, file));
            if app.IsLegacy
                msgbox('背景图像加载成功！', '提示');
            else
                uialert(app.UIFigure, '背景图像加载成功！', '提示');
            end
        end
        
        function onBgSub(app, ~, ~)
            if isempty(app.OriginalImage) || isempty(app.BgImage)
                if app.IsLegacy
                    errordlg('请先加载原始图像和背景图像 (或使用"估算背景")。', '错误');
                else
                    uialert(app.UIFigure, '请先加载原始图像和背景图像 (或使用"估算背景")。', '错误');
                end
                return;
            end
            app.ProcessedImage = my_bg_subtraction(app.BgImage, app.OriginalImage, 30);
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end

        function onEstimateBg(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            
            % Call estimate background function
            app.BgImage = my_estimate_background(app.OriginalImage);
            
            % Show the estimated background briefly or in a separate window?
            % Ideally, show it in 'Processed' view so user knows what happened.
            imshow(app.BgImage, 'Parent', app.AxProcessed);
            title(app.AxProcessed, '估算的背景图像');
            
            if app.IsLegacy
                msgbox('背景已估算生成。现在点击"背景差分提取目标"。', '提示');
            else
                uialert(app.UIFigure, '背景已估算生成。\n现在点击"背景差分提取目标"。', '提示');
            end
        end

        function onDetectFruitDL(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            guiDir = fileparts(mfilename('fullpath'));
            projectRoot = fullfile(guiDir, '..', '..');
            
            try
                projectRootFile = java.io.File(projectRoot);
                projectRoot = char(projectRootFile.getCanonicalPath());
            catch
                [~, attrib] = fileattrib(projectRoot);
                projectRoot = attrib.Name;
            end
            
            pythonScript = fullfile(projectRoot, 'Code', 'Python', 'inference.py');
            modelPath = fullfile(projectRoot, 'Code', 'DeepLearning', 'fruit_maskrcnn.pth');
            tempInput = fullfile(projectRoot, 'Images', 'temp_input.png');
            tempOutput = fullfile(projectRoot, 'Images', 'temp_output.png');
            
            % Use ProcessedImage to allow user to apply preprocessing (filtering/enhancement) first
            % Ensure it's in uint8 range for saving
            imgToSave = app.ProcessedImage;
            if isa(imgToSave, 'double') && max(imgToSave(:)) <= 1
                imgToSave = im2uint8(imgToSave);
            end
            imwrite(imgToSave, tempInput);
            
            tempInput = strrep(tempInput, '\', '/');
            tempOutput = strrep(tempOutput, '\', '/');
            modelPath = strrep(modelPath, '\', '/');
            pythonScript = strrep(pythonScript, '\', '/');
            
            pause(0.5); 
            % 使用指定环境的 Python 解释器
            pythonCmd = 'F:\数字图像大作业\minneapple_env\python.exe'; 
            cmd = sprintf('"%s" "%s" --image "%s" --model "%s" --output "%s"', ...
                pythonCmd, pythonScript, tempInput, modelPath, tempOutput);
            
            % Show progress
            h = waitbar(0, '正在检测与计数......');
            
            [status, cmdOut] = system(cmd);
            
            if isvalid(h), close(h); end
            
            if status == 0 && exist(tempOutput, 'file')
                app.ProcessedImage = imread(tempOutput);
                imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
                countToken = regexp(cmdOut, 'COUNT:(\d+)', 'tokens');
                if ~isempty(countToken)
                    count = countToken{1}{1};
                else
                    count = '?';
                end
                if app.IsLegacy
                    msgbox(sprintf('检测完成！数量: %s', count), '成功');
                else
                    uialert(app.UIFigure, sprintf('检测完成！\n检测到 %s 个果实。', count), '成功');
                end
            else
                if app.IsLegacy
                    errordlg(sprintf('失败 (Code %d)\n%s', status, cmdOut), '错误');
                else
                    uialert(app.UIFigure, sprintf('失败 (Code %d)\n%s', status, cmdOut), '错误');
                end
            end
        end

        % --- New Visualization Callbacks ---

        function onShowHistComparison(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            
            if size(app.OriginalImage, 3) > 1
                gray = rgb2gray(app.OriginalImage);
            else
                gray = app.OriginalImage;
            end
            
            eq_img = histeq(gray);
            
            figure('Name', '直方图均衡化对比', 'NumberTitle', 'off');
            subplot(1, 2, 1);
            imhist(gray); title('原图直方图');
            subplot(1, 2, 2);
            imhist(eq_img); title('均衡化后直方图');
        end

        function onShowTransformComparison(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            
            % Log: c * log(1 + r). c=1.5 maps 1->1 approx.
            img_log = my_gray_transform(app.OriginalImage, 'log', 1.5, 0);
            
            % Exp: b^(c*(r-a)) - 1. 
            % a=0.4 (center), b=1.5 (base), c=10 (scale)
            img_exp = my_gray_transform(app.OriginalImage, 'exp', 0.4, 1.5, 10);
            
            figure('Name', '变换效果对比', 'NumberTitle', 'off');
            subplot(1, 2, 1);
            imshow(img_log); title('对数变换 (c=1.5)');
            subplot(1, 2, 2);
            imshow(img_exp); title('指数变换 (a=0.4, b=1.5)');
        end

        function onShowBgSubProcess(app, ~, ~)
            if isempty(app.OriginalImage) || isempty(app.BgImage)
                if app.IsLegacy
                    errordlg('请先加载原始图像和背景图像。', '错误');
                else
                    uialert(app.UIFigure, '请先加载原始图像和背景图像。', '错误');
                end
                return;
            end
            
            if size(app.OriginalImage, 3) == 3
                gray_obj = rgb2gray(app.OriginalImage);
                gray_bg = rgb2gray(app.BgImage);
            else
                gray_obj = app.OriginalImage;
                gray_bg = app.BgImage;
            end
            
            diff = abs(double(gray_obj) - double(gray_bg));
            threshold = 30;
            mask = diff > threshold;
            se = strel('disk', 3);
            mask = imopen(mask, se);
            
            res = app.OriginalImage;
            if size(res, 3) == 3
                for k = 1:3
                    ch = res(:,:,k);
                    ch(~mask) = 0;
                    res(:,:,k) = ch;
                end
            else
                res(~mask) = 0;
            end
            
            figure('Name', '背景差分过程', 'NumberTitle', 'off');
            subplot(2, 2, 1); imshow(app.BgImage); title('背景图像');
            subplot(2, 2, 2); imshow(app.OriginalImage); title('含目标图像');
            subplot(2, 2, 3); imshow(mask); title('差分掩码 (Mask)');
            subplot(2, 2, 4); imshow(res); title('最终提取结果');
        end

        function onShowGeomComparison(app, type)
            if isempty(app.OriginalImage), return; end
            
            figure('Name', [type '变换对比'], 'NumberTitle', 'off');
            subplot(1, 2, 1);
            imshow(app.OriginalImage); title('原始图像');
            
            if strcmp(type, '缩放')
                % 缩小为 0.1 倍
                img_res = my_imresize(app.OriginalImage, 0.1);
                subplot(1, 2, 2);
                imshow(img_res); title('缩放 (0.1倍)');
            elseif strcmp(type, '旋转')
                % 旋转 45 度
                img_res = my_imrotate(app.OriginalImage, 45);
                subplot(1, 2, 2);
                imshow(img_res); title('旋转 (45度)');
            end
        end

        function onShowFilterComparison(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            
            % 1. 加椒盐噪声
            img_salt = imnoise(app.OriginalImage, 'salt & pepper', 0.05);
            % 2. 中值滤波去除椒盐
            img_median = my_spatial_filter(img_salt, 'median', 3);
            
            % 3. 加高斯噪声
            img_gauss = imnoise(app.OriginalImage, 'gaussian', 0, 0.01);
            % 4. 双边滤波去除高斯
            img_bilateral = my_spatial_filter(img_gauss, 'bilateral', 5, 3, 0.1);
            
            figure('Name', '噪声与滤波对比', 'NumberTitle', 'off');
            
            subplot(2, 2, 1); imshow(img_salt); title('椒盐噪声 (0.05)');
            subplot(2, 2, 2); imshow(img_median); title('中值滤波去噪结果');
            
            subplot(2, 2, 3); imshow(img_gauss); title('高斯噪声 (Var=0.01)');
            subplot(2, 2, 4); imshow(img_bilateral); title('双边滤波去噪结果');
        end

        function onShowFreqComparison(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            
            if size(app.OriginalImage, 3) > 1
                gray = rgb2gray(app.OriginalImage);
            else
                gray = app.OriginalImage;
            end
            
            % FFT
            F = fftshift(fft2(double(gray)));
            S = log(1 + abs(F)); % Spectrum
            S = mat2gray(S); % Normalize for display
            
            % Filters
            cutoff = 50;
            img_lp = my_freq_filter(gray, 'lowpass', cutoff);
            img_hp = my_freq_filter(gray, 'highpass', cutoff);
            
            figure('Name', '频域滤波对比', 'NumberTitle', 'off');
            
            subplot(2, 2, 1); imshow(gray); title('原始灰度图');
            subplot(2, 2, 2); imshow(S); title('傅里叶频谱图');
            
            subplot(2, 2, 3); imshow(img_lp); title(['低通滤波 (D0=' num2str(cutoff) ')']);
            subplot(2, 2, 4); imshow(img_hp); title(['高通滤波 (D0=' num2str(cutoff) ')']);
        end

        function onShowEdgeComparison(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            
            img_sobel = my_edge_detect(app.OriginalImage, 'sobel');
            img_prewitt = my_edge_detect(app.OriginalImage, 'prewitt');
            img_robert = my_edge_detect(app.OriginalImage, 'robert');
            img_laplacian = my_edge_detect(app.OriginalImage, 'laplacian');
            
            figure('Name', '边缘检测算子对比', 'NumberTitle', 'off');
            
            subplot(2, 2, 1); imshow(img_sobel); title('Sobel 算子');
            subplot(2, 2, 2); imshow(img_prewitt); title('Prewitt 算子');
            subplot(2, 2, 3); imshow(img_robert); title('Robert 算子');
            subplot(2, 2, 4); imshow(img_laplacian); title('Laplacian 算子');
        end


    end

    methods (Access = private)
        function onCLAHE(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            % Contrast Limited Adaptive Histogram Equalization
            % Good for preprocessing before detection as it enhances local details
            if size(app.OriginalImage, 3) == 3
                % Convert to LAB to enhance L channel only (prevents color distortion)
                lab = rgb2lab(app.OriginalImage);
                % Scale to 0-1 for adapthisteq if needed, but adapthisteq handles doubles
                L = lab(:,:,1) / 100;
                L = adapthisteq(L, 'NumTiles', [8 8], 'ClipLimit', 0.01);
                lab(:,:,1) = L * 100;
                app.ProcessedImage = lab2rgb(lab);
            else
                app.ProcessedImage = adapthisteq(app.OriginalImage);
            end
            imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
            app.updateHistogram();
        end

        function onAutoPreprocess(app, ~, ~)
            if isempty(app.OriginalImage), return; end
            
            % Show progress
            h = waitbar(0, '正在进行预处理，包括双边滤波、拉普拉斯锐化、CLAHE...');
            
            try
                img = app.OriginalImage;
                
                % 1. Bilateral Filtering (Req #4, Case 2: Smoothing)
                % Removes noise while preserving edges
                % Using window size 5 (radius 2) for speed
                img = my_spatial_filter(img, 'bilateral', 5, 3, 0.1);
                
                waitbar(0.4, h);
                
                % 2. Laplacian Sharpening (Req #5: Edge Operator, Case 2: Sharpening)
                % Enhances edges by subtracting the Laplacian
                % Kernel approximation:
                %    [ -1 -1 -1 ]
                %    [ -1  9 -1 ]  = Original + (Original - Average) ~ Sharpen
                %    [ -1 -1 -1 ]
                kernel = [-1 -1 -1; -1 9 -1; -1 -1 -1];
                img = imfilter(img, kernel);
                
                waitbar(0.7, h);
                
                % 3. CLAHE (Req #1: Hist Eq, Req #2: Enhancement)
                % Improves local contrast
                if size(img, 3) == 3
                    lab = rgb2lab(img);
                    L = lab(:,:,1) / 100;
                    L = adapthisteq(L, 'NumTiles', [8 8], 'ClipLimit', 0.01);
                    lab(:,:,1) = L * 100;
                    img = lab2rgb(lab);
                    img = im2uint8(img); % Ensure uint8 for consistency
                else
                    img = adapthisteq(img);
                end
                
                app.ProcessedImage = img;
                imshow(app.ProcessedImage, 'Parent', app.AxProcessed);
                app.updateHistogram();
                
                waitbar(1, h, '完成');
                pause(0.5);
                close(h);
                
                if app.IsLegacy
                     msgbox(sprintf('已完成综合预处理：\n1. 双边滤波\n2. 拉普拉斯锐化\n3. CLAHE'), '预处理完成');
                else
                     uialert(app.UIFigure, sprintf('已完成综合预处理：\n1. 双边滤波 (平滑去噪)\n2. 拉普拉斯锐化 (边缘增强)\n3. CLAHE (对比度增强)'), '预处理完成');
                end
                
            catch ME
                if isvalid(h), close(h); end
                stackTrace = '';
                for k = 1:min(length(ME.stack), 3)
                    stackTrace = sprintf('%s\n%s line %d', stackTrace, ME.stack(k).file, ME.stack(k).line);
                end
                
                if app.IsLegacy
                    errordlg(['预处理出错: ' ME.message stackTrace], '错误');
                else
                    uialert(app.UIFigure, ['预处理出错: ' ME.message stackTrace], '错误');
                end
            end
        end
    end

    methods (Access = public)

        function createComponents(app)
            % Create UIFigure
            app.UIFigure = app.createFigure('Position', [100 100 1100 750], 'Name', '果园果实检测系统');

            % Main Layout
            if app.IsLegacy
                % Legacy: Absolute Positioning
                % Top: Images
                app.AxOriginal = app.createAxes(app.UIFigure, 'Units', 'normalized', 'Position', [0.05 0.45 0.42 0.50]);
                title(app.AxOriginal, '原始图像');
                set(app.AxOriginal, 'XTick', [], 'YTick', []);
                
                app.AxProcessed = app.createAxes(app.UIFigure, 'Units', 'normalized', 'Position', [0.53 0.45 0.42 0.50]);
                title(app.AxProcessed, '处理后图像');
                set(app.AxProcessed, 'XTick', [], 'YTick', []);
                
                % Bottom Left: Histogram
                app.AxHist = app.createAxes(app.UIFigure, 'Units', 'normalized', 'Position', [0.05 0.08 0.42 0.28]);
                title(app.AxHist, '灰度直方图');
                
                % Bottom Right: Controls
                app.ControlPanel = app.createTabGroup(app.UIFigure);
                set(app.ControlPanel, 'Units', 'normalized', 'Position', [0.53 0.08 0.42 0.28]);
                
            else
                % Modern: Grid Layout
                g = uigridlayout(app.UIFigure);
                g.RowHeight = {'1x', 280}; % Top for images, Bottom fixed height for controls/hist
                g.ColumnWidth = {'1x', '1x'};
                g.Padding = [10 10 10 10];
                g.RowSpacing = 10;
                g.ColumnSpacing = 10;
                
                app.AxOriginal = uiaxes(g);
                app.AxOriginal.Layout.Row = 1;
                app.AxOriginal.Layout.Column = 1;
                app.AxOriginal.Title.String = '原始图像';
                app.AxOriginal.Box = 'on';
                app.AxOriginal.XTick = [];
                app.AxOriginal.YTick = [];
                
                app.AxProcessed = uiaxes(g);
                app.AxProcessed.Layout.Row = 1;
                app.AxProcessed.Layout.Column = 2;
                app.AxProcessed.Title.String = '处理后图像';
                app.AxProcessed.Box = 'on';
                app.AxProcessed.XTick = [];
                app.AxProcessed.YTick = [];
                
                app.AxHist = uiaxes(g);
                app.AxHist.Layout.Row = 2;
                app.AxHist.Layout.Column = 1;
                app.AxHist.Title.String = '灰度直方图';
                app.AxHist.Box = 'on';
                
                app.ControlPanel = uitabgroup(g);
                app.ControlPanel.Layout.Row = 2;
                app.ControlPanel.Layout.Column = 2;
            end

            % -- Tab Basic (Histogram Processing) --
            app.TabBasic = app.createTab(app.ControlPanel, 'Title', '直方图处理');
            gBasic = app.createGridLayout(app.TabBasic);
            if ~app.IsLegacy
                % VBox configuration for Tabs
                gBasic.ColumnWidth = {'1x'};
                gBasic.RowHeight = {'fit', 'fit'}; 
                gBasic.Padding = [10 10 10 10];
            end
            
            % Row 1
            app.addToGrid(gBasic, app.createButton(gBasic, 'Text', '加载图像', 'ButtonPushedFcn', @app.onLoadImage), 1, 1);
            app.addToGrid(gBasic, app.createButton(gBasic, 'Text', '重置图像', 'ButtonPushedFcn', @app.onReset), 1, 2);
            app.addToGrid(gBasic, app.createButton(gBasic, 'Text', '保存结果', 'ButtonPushedFcn', @app.onSave), 1, 3);
            
            % Row 2: Histogram
            app.addToGrid(gBasic, app.createButton(gBasic, 'Text', '灰度直方图', 'ButtonPushedFcn', @(btn,event) app.updateHistogram()), 2, 1);
            app.addToGrid(gBasic, app.createButton(gBasic, 'Text', '直方图均衡化', 'ButtonPushedFcn', @app.onHistEq), 2, 2);
            app.addToGrid(gBasic, app.createButton(gBasic, 'Text', '直方图匹配', 'ButtonPushedFcn', @app.onHistMatch), 2, 3);
            
            % -- Tab Enhance (Contrast Enhancement) --
            app.TabEnhance = app.createTab(app.ControlPanel, 'Title', '对比增强');
            gEnhance = app.createGridLayout(app.TabEnhance);
            if ~app.IsLegacy
                gEnhance.ColumnWidth = {'1x'};
                gEnhance.RowHeight = {'fit', 'fit'};
                gEnhance.Padding = [10 10 10 10];
            end

            % Row 1: Linear & Log
            app.addToGrid(gEnhance, app.createButton(gEnhance, 'Text', '线性变换', 'ButtonPushedFcn', @(btn,event) app.onGrayTrans('linear', 1.2, 10)), 1, 1, 'fit');
            app.addToGrid(gEnhance, app.createButton(gEnhance, 'Text', '对数变换', 'ButtonPushedFcn', @(btn,event) app.onGrayTrans('log', 1, 0)), 1, 2, 'fit');
            
            % Row 2: Exp Transform
            app.addToGrid(gEnhance, app.createLabel(gEnhance, 'Text', 'Exp a:'), 2, 1, 'fit');
            spA = app.createSpinner(gEnhance, 'Limits', [0 255], 'Value', 10, 'Step', 1);
            app.addToGrid(gEnhance, spA, 2, 2, '50x');
            app.addToGrid(gEnhance, app.createLabel(gEnhance, 'Text', 'b:'), 2, 3, 'fit');
            spB = app.createSpinner(gEnhance, 'Limits', [0.1 5], 'Value', 1.5, 'Step', 0.1);
            app.addToGrid(gEnhance, spB, 2, 4, '50x');
            app.addToGrid(gEnhance, app.createLabel(gEnhance, 'Text', 'c:'), 2, 5, 'fit');
            spC = app.createSpinner(gEnhance, 'Limits', [0.1 50], 'Value', 0.5, 'Step', 0.1);
            app.addToGrid(gEnhance, spC, 2, 6, '50x');
            app.addToGrid(gEnhance, app.createButton(gEnhance, 'Text', '指数变换', 'ButtonPushedFcn', @(btn,event) app.onGrayTrans('exp', app.getValue(spA), app.getValue(spB), app.getValue(spC))), 2, 7, 'fit');

            % -- Tab Geometry --
            app.TabGeom = app.createTab(app.ControlPanel, 'Title', '几何变换');
            gGeom = app.createGridLayout(app.TabGeom);
            if ~app.IsLegacy
                gGeom.ColumnWidth = {'1x'};
                gGeom.RowHeight = {'fit', 'fit', 'fit'};
                gGeom.Padding = [10 10 10 10];
            end
            
            % Row 1: Resize
            app.addToGrid(gGeom, app.createLabel(gGeom, 'Text', '缩放比例:'), 1, 1, 'fit');
            spScale = app.createSpinner(gGeom, 'Limits', [0.1 5], 'Value', 0.5, 'Step', 0.1);
            app.addToGrid(gGeom, spScale, 1, 2, '60x');
            app.addToGrid(gGeom, app.createButton(gGeom, 'Text', '执行缩放', 'ButtonPushedFcn', @(btn,event) app.onResize(app.getValue(spScale))), 1, 3, 'fit');
            
            % Row 2: Rotate
            app.addToGrid(gGeom, app.createLabel(gGeom, 'Text', '旋转角度:'), 2, 1, 'fit');
            spAngle = app.createSpinner(gGeom, 'Limits', [-360 360], 'Value', 45, 'Step', 5);
            app.addToGrid(gGeom, spAngle, 2, 2, '60x');
            app.addToGrid(gGeom, app.createButton(gGeom, 'Text', '执行旋转', 'ButtonPushedFcn', @(btn,event) app.onRotate(app.getValue(spAngle))), 2, 3, 'fit');
            
            % Row 3: Quick Actions (Optional, keep simple)
            app.addToGrid(gGeom, app.createButton(gGeom, 'Text', '显示缩放对比', 'ButtonPushedFcn', @(btn,event) app.onShowGeomComparison('缩放')), 3, 1, 'fit');
            app.addToGrid(gGeom, app.createButton(gGeom, 'Text', '显示旋转对比', 'ButtonPushedFcn', @(btn,event) app.onShowGeomComparison('旋转')), 3, 2, 'fit');

            % -- Tab Filter --
            app.TabFilter = app.createTab(app.ControlPanel, 'Title', '加噪和滤波模块');
            gFilter = app.createGridLayout(app.TabFilter);
            if ~app.IsLegacy
                gFilter.ColumnWidth = {'1x'};
                gFilter.RowHeight = {'fit', 'fit', 'fit'};
                gFilter.Padding = [10 10 10 10];
            end
            
            % Row 1: Noise
            app.addToGrid(gFilter, app.createLabel(gFilter, 'Text', '椒盐:'), 1, 1, 'fit');
            spSalt = app.createSpinner(gFilter, 'Limits', [0 1], 'Value', 0.05, 'Step', 0.01);
            app.addToGrid(gFilter, spSalt, 1, 2, '50x');
            app.addToGrid(gFilter, app.createButton(gFilter, 'Text', '添加椒盐', 'ButtonPushedFcn', @(btn,event) app.onNoise('salt & pepper', app.getValue(spSalt))), 1, 3, 'fit');
            
            app.addToGrid(gFilter, app.createLabel(gFilter, 'Text', '高斯Var:'), 1, 4, 'fit');
            spVar = app.createSpinner(gFilter, 'Limits', [0 1], 'Value', 0.01, 'Step', 0.01);
            app.addToGrid(gFilter, spVar, 1, 5, '50x');
            app.addToGrid(gFilter, app.createButton(gFilter, 'Text', '添加高斯', 'ButtonPushedFcn', @(btn,event) app.onNoise('gaussian', 0, app.getValue(spVar))), 1, 6, 'fit');
            
            % Row 2: Standard Filter
            app.addToGrid(gFilter, app.createButton(gFilter, 'Text', '中值滤波', 'ButtonPushedFcn', @(btn,event) app.onSpatialFilter('median')), 2, 1);
            app.addToGrid(gFilter, app.createButton(gFilter, 'Text', '低通滤波', 'ButtonPushedFcn', @(btn,event) app.onFreqFilter('lowpass')), 2, 2);
            app.addToGrid(gFilter, app.createButton(gFilter, 'Text', '高通滤波', 'ButtonPushedFcn', @(btn,event) app.onFreqFilter('highpass')), 2, 3);
            app.addToGrid(gFilter, app.createButton(gFilter, 'Text', '频域对比演示', 'ButtonPushedFcn', @app.onShowFreqComparison), 2, 4);

            % Row 3: Bilateral
            app.addToGrid(gFilter, app.createLabel(gFilter, 'Text', 'Sigma_S:'), 3, 1, 'fit');
            spSS = app.createSpinner(gFilter, 'Limits', [0.1 20], 'Value', 3, 'Step', 0.1);
            app.addToGrid(gFilter, spSS, 3, 2, '50x');
            app.addToGrid(gFilter, app.createLabel(gFilter, 'Text', 'Sigma_R:'), 3, 3, 'fit');
            spSR = app.createSpinner(gFilter, 'Limits', [0.01 1], 'Value', 0.1, 'Step', 0.01);
            app.addToGrid(gFilter, spSR, 3, 4, '50x');
            app.addToGrid(gFilter, app.createButton(gFilter, 'Text', '双边滤波', 'ButtonPushedFcn', @(btn,event) app.onSpatialFilter('bilateral', app.getValue(spSS), app.getValue(spSR))), 3, 5, 'fit');
            app.addToGrid(gFilter, app.createButton(gFilter, 'Text', '综合对比演示', 'ButtonPushedFcn', @app.onShowFilterComparison), 3, 6, 'fit');

            % -- Tab Edge --
            app.TabEdge = app.createTab(app.ControlPanel, 'Title', '边缘检测');
            gEdge = app.createGridLayout(app.TabEdge);
            if ~app.IsLegacy
                gEdge.ColumnWidth = {'1x'};
                gEdge.RowHeight = {'fit'};
                gEdge.Padding = [10 10 10 10];
            end
            
            app.addToGrid(gEdge, app.createButton(gEdge, 'Text', 'Sobel', 'ButtonPushedFcn', @(btn,event) app.onEdge('sobel')), 1, 1);
            app.addToGrid(gEdge, app.createButton(gEdge, 'Text', 'Prewitt', 'ButtonPushedFcn', @(btn,event) app.onEdge('prewitt')), 1, 2);
            app.addToGrid(gEdge, app.createButton(gEdge, 'Text', 'Robert', 'ButtonPushedFcn', @(btn,event) app.onEdge('robert')), 1, 3);
            app.addToGrid(gEdge, app.createButton(gEdge, 'Text', 'Laplacian', 'ButtonPushedFcn', @(btn,event) app.onEdge('laplacian')), 1, 4);
            app.addToGrid(gEdge, app.createButton(gEdge, 'Text', '算子效果对比', 'ButtonPushedFcn', @app.onShowEdgeComparison), 1, 5);

            % -- Tab Fruit (Detection & Counting) --
            app.TabFruit = app.createTab(app.ControlPanel, 'Title', '果实检测计数');
            gFruit = app.createGridLayout(app.TabFruit);
            if ~app.IsLegacy
                gFruit.ColumnWidth = {'1x'};
                gFruit.RowHeight = {'fit', 'fit'};
                gFruit.Padding = [10 10 10 10];
            end
            
            app.addToGrid(gFruit, app.createButton(gFruit, 'Text', '预处理', 'ButtonPushedFcn', @app.onAutoPreprocess, 'BackgroundColor', [0.8 0.9 1], 'Tooltip', '双边滤波 -> 拉普拉斯 -> CLAHE'), 1, 1);
            app.addToGrid(gFruit, app.createButton(gFruit, 'Text', '检测与计数', 'ButtonPushedFcn', @app.onDetectFruitDL, 'BackgroundColor', [0.8 1 0.8]), 2, 1);
        end

        function app = FruitApp()
            p = fileparts(mfilename('fullpath'));
            addpath(genpath(fullfile(p, '..', 'Functions')));
            createComponents(app);
            
            % Show the figure
            if app.IsLegacy
                 set(app.UIFigure, 'Visible', 'on');
            else
                 app.UIFigure.Visible = 'on';
            end
        end
    end
end