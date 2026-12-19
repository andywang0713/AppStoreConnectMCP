# Windows 使用指南与图文教程 - App Store Connect MCP

本指南详细介绍在 Windows 环境下如何启动、配置与使用 App Store Connect MCP 服务，并通过一键启动脚本或 Windows 托盘应用将 Apple 官方商店能力接入 Claude Desktop、Cursor 等 AI 智能体客户端。

---

> ### ⚠️ 关键安全与企业开发建议（必读）
> 
> 1. **密钥权限影响极大，强烈推荐本地获取与存储**：  
>    App Store Connect API 密钥（`.p8` 私钥）具有极其敏感的核心权限。一旦泄露，攻击者可直接修改线上在售版本的文案、宣传图、甚至提交未经审核的恶意版本。**本项目全量采用本地安全模式**，凭证仅保留于本机安全目录（Windows 位于 `%USERPROFILE%\.appstoreconnect\`），零云端中转。切勿将 `.p8` 私钥上传至任何第三方在线解析服务或公网代理。
>
> 2. **企业级团队开发建议进行“二次开发”**：  
>    对于大型团队或多租户企业级开发流程，不建议所有研发人员本机直接持有高权限管理员私钥。**强烈建议企业基于本项目开源代码进行二次开发（二开）**：
>    - **密钥中台化**：对接企业私有 KMS (Key Management Service) 或硬件加密机 (HSM)，实现签名凭证在安全内网完成，不落地到个人电脑。
>    - **发布审批流**：在提审（`asc_submit_app_for_review`）等高危接口前增加企业微信 / 钉钉或 OA 审批鉴权钩子。
>    - **审计追溯**：将实时监控日志接入企业统一日志中心（如 ELK / Datadog），实现所有 AI 操作记录可追溯、可审计。

---

## 📸 界面预览 (Web 控制面板与 Windows 托盘)

Windows 启动后将在默认浏览器中呈现极简自适应控制面板（完全对标 macOS 统一视觉规范）：

![Windows Web 控制面板](../docs/images/web-dashboard.png)

---

## 🚀 详细运行方式

在 Windows 下支持两种启动方式：

### 方式一：一键启动脚本（免编译开箱即用，最推荐）

1. **环境准备**：
   前往 [Node.js 官方网站](https://nodejs.org/) 下载并安装 LTS 版本（v18 或更高版本），安装时勾选 `Add to PATH`；
2. **启动服务**：
   在本项目根目录下，直接双击运行 **`start-windows.cmd`**；
   - 脚本会自动检测依赖，首次运行将无感完成 `npm install`；
   - 随后在本地后台拉起 MCP 核心服务（默认监听端口 `18200`）；
   - 并在您的默认浏览器（如 Edge、Chrome）中自动打开 **`http://127.0.0.1:18200/`** 控制面板；
3. **录入 API 凭证**：
   - 在弹出的控制面板中，填入在 Apple 开发者后台获取的 **Issuer ID** 与 **Key ID**；
   - 在私钥框中粘贴 `AuthKey_XXXXXXXXXX.p8` 文件的完整文本；
   - 点击 **「测试连接」**，验证返回成功后点击 **「保存并应用」**。
   - *（凭据将安全保存在 `%USERPROFILE%\.appstoreconnect\config.json`，与 macOS 逻辑保持一致）*

---

### 方式二：编译 Windows 原生系统托盘应用 (`src-windows`)

如果您希望像在 macOS 上一样拥有一个常驻右下角通知区域的系统托盘小图标：

1. 确保安装了 [.NET 8 SDK](https://dotnet.microsoft.com/download)；
2. 进入 `src-windows` 目录，双击执行 `build-windows.bat` 或在终端运行：
   ```cmd
   cd src-windows
   dotnet publish -c Release -r win-x64 --self-contained -p:PublishSingleFile=true -o ..\dist-windows
   ```
3. 编译完成后，双击运行 `dist-windows\AppStoreConnectMCP.exe`；
4. 任务栏右下角即可看到常驻托盘图标，右键点击可弹出菜单：
   - **商店配置...**：弹出 Windows 原生 WinForms 凭证配置对话框；
   - **一键注入到 Claude Desktop**：自动寻址写入 `%APPDATA%\Claude\claude_desktop_config.json`；
   - **一键注入到 Cursor**：自动寻址写入 `%USERPROFILE%\.cursor\mcp.json`；
   - **打开 Web 控制台 ↗**：一键在浏览器中查看全功能面板；
   - **重启服务 / 退出**。

---

## 🤖 Windows AI 客户端接入配置

### 1. Claude Desktop for Windows 接入
在 Windows 上，Claude Desktop 的配置文件路径位于：  
`%APPDATA%\Claude\claude_desktop_config.json`  
*(可通过 Win+R 输入 `%APPDATA%\Claude` 快速打开)*

在 `mcpServers` 节点中添加：
```json
{
  "mcpServers": {
    "appstore-connect": {
      "command": "C:\\绝对路径\\AppStoreConnectMCP\\appstore-mcp.cmd"
    }
  }
}
```
*(注意路径中的反斜杠必须双写转义 `\\`)*

---

### 2. Cursor / Windsurf / 外部网络客户端 (SSE 模式)
无论使用的是托盘应用还是一键批处理脚本，只要本地服务已在端口 18200 运行，即可在客户端的 MCP 配置中填写：

```json
{
  "mcpServers": {
    "appstore-connect": {
      "url": "http://127.0.0.1:18200/sse"
    }
  }
}
```

保存后重启客户端，即可在 Windows 下通过对话直接操控 Apple App Store Connect 的 24 项全套自动化能力！
