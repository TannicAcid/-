        % 绘制灰度直方图数组到坐标轴
        function draw_histogram(app, histogram)
            % 获取灰度直方图坐标轴组件
            axesHandle = app.UIAxesGrayHistogramHistgram;
            % 绘制直方图
            bar(axesHandle, histogram);

        end
