@echo off
chcp 65001 >nul
setlocal

:: 直接运行游戏（不进编辑器）。首次会导入资源，之后秒开。
set "GODOT=E:\AI\chatgptdot游戏开发\灯灭之前\B2\BTLF-B2\Godot.exe"
set "PROJ=E:\AI\游戏开发\tristram\Tristram Post Jam 逆向源码"

if not exist "%GODOT%" (
    echo [错误] 找不到 Godot 引擎: %GODOT%
    echo 请修改本脚本第 5 行的 GODOT 变量。
    pause
    exit /b 1
)

if not exist "%PROJ%\project.godot" (
    echo [错误] 找不到项目文件。
    pause
    exit /b 1
)

echo 正在运行 Tristram ...
"%GODOT%" --path "%PROJ%"

endlocal
