@echo off
set PYTHON_EXE=F:\数字图像大作业\minneapple_env\python.exe
set SCRIPT=F:\数字图像大作业\Code\Python\inference.py
set IMAGE=F:\数字图像大作业\Code\Data\test\images\20150919_174151_image1.png
set MODEL=F:\数字图像大作业\Code\DeepLearning\fruit_maskrcnn.pth
set OUTPUT=F:\数字图像大作业\inference_result.png

echo Running inference with MinneApple Env...
"%PYTHON_EXE%" "%SCRIPT%" --image "%IMAGE%" --model "%MODEL%" --output "%OUTPUT%"

if %errorlevel% neq 0 (
    echo Inference Failed!
) else (
    echo Inference Success! Output saved to %OUTPUT%
)
pause
