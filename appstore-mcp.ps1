# App Store Connect MCP - Windows PowerShell Wrapper
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
& node "$scriptDir\mcp-server\src\index.js" @args
