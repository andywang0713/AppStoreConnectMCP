@echo off
title App Store Connect MCP - Windows
chcp 65001 >nul
echo ========================================================
echo   🍏 App Store Connect MCP - Windows 服务启动器
echo ========================================================
echo.

set "DIR=%~dp0"
cd /d "%DIR%mcp-server"

where node >nul 2>nul
if %errorlevel% neq 0 (
    echo [错误] 未检测到 Node.js，请先访问 https://nodejs.org 安装 Node.js (推荐 v18 或更高版本)。
    pause
    exit /b 1
)

if not exist node_modules (
    echo [1/2] 首次运行，正在安装依赖包...
    call npm install --silent
)

echo [2/2] 正在启动 App Store Connect MCP 本地服务 (端口 18200)...
echo.
echo 提示: 
echo  - 服务将在 http://127.0.0.1:18200 监听 SSE 与 Web 控制台
echo  - 正在自动为您打开控制面板页面...
echo.

start http://127.0.0.1:18200/
node src\index.js --sse --port 18200

pause
