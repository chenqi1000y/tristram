@echo off
chcp 65001 >nul
setlocal

:: Godot 4.8 stable 引擎（本机已存在，4.8 兼容打开 4.3 项目）
set "GODOT=E:\AI\chatgptdot游戏开发\灯灭之前\B2\BTLF-B2\Godot.exe"

:: 项目目录（逆向源码版本）
set "PROJ=E:\AI\游戏开发\tristram\Tristram Post Jam 逆向源码"

if not exist "%GODOT%" (
    echo [错误] 找不到 Godot 引擎: %GODOT%
    echo 请修改本脚本第 5 行的 GODOT 变量为你的 Godot 4.3+ 可执行文件路径。
    pause
    exit /b 1
)

if not exist "%PROJ%\project.godot" (
    echo [错误] 找不到项目文件: %PROJ%\project.godot
    pause
    exit /b 1
)

echo 正在启动 Tristram (LD55) ...
echo 引擎: %GODOT%
echo 项目: %PROJ%
echo.

:: --editor 打开编辑器（可看报错/改代码），去掉 --editor 则直接运行游戏
:: 首次运行会自动导入资源，之后秒开。
"%GODOT%" --editor --path "%PROJ%"

endlocal
