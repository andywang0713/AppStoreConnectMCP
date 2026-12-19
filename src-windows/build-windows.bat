@echo off
title Build AppStoreConnectMCP - Windows
cd /d "%~dp0"
echo Building Windows Release...
dotnet publish -c Release -r win-x64 --self-contained -p:PublishSingleFile=true -o ..\dist-windows
echo.
if %errorlevel% equ 0 (
    echo [OK] Build Success! Output: dist-windows\AppStoreConnectMCP.exe
) else (
    echo [ERR] Build Failed. Please ensure .NET 8 SDK is installed.
)
pause
