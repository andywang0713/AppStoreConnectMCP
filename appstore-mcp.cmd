@echo off
setlocal
set "DIR=%~dp0"
node "%DIR%mcp-server\src\index.js" %*
