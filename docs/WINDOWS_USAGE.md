# Windows 使用教程 - App Store Connect MCP

这个教程教你如何在 Windows 上使用 App Store Connect MCP，让 Claude 和 Cursor 直接帮你管理 App Store。

---

> ### ⚠️ 密钥安全提醒与企业二开建议
> 
> 1. **关于苹果密钥安全（重要）**：  
>    苹果的 `.p8` 密钥拥有操作你整个开发者账号的最高权限（能改线上文案、能传包、能直接提交审核）。一旦泄露风险极高。**强烈建议只在本地电脑保存密钥**。本项目所有配置只存放在你本机的 `%USERPROFILE%\.appstoreconnect\` 目录，绝对不会上传到任何外部服务器。请妥善保管好自己的 `.p8` 文件。
>
> 2. **如果是公司或企业团队使用**：  
>    如果是多人团队或企业开发，不建议每个人电脑都存一份高权限私钥。**建议基于本项目进行二次开发（二开）**：
>    - **集中管理密钥**：把私钥统一放在公司的安全服务器上，客户端只发请求，不接触原始密钥；
>    - **增加审批流程**：像“一键提交审核”这种关键操作，最好在内部接一个企微或钉钉审批，避免手滑误提审；
>    - **操作日志留痕**：把每个人让 AI 做了什么修改记录下来，出了问题随时能对账查原因。

---

## 📸 Windows 控制面板预览

在 Windows 上启动后，你的默认浏览器会自动打开这个控制面板（界面非常干净，没有广告）：

![Windows 控制面板](../docs/images/web-dashboard.png)

---

## 🚀 启动方法（两种方式任选其一）

### 方式一：双击一键启动脚本（最简单，不用装任何编译工具）

1. **先确保电脑装了 Node.js**：  
   如果没装，去 [Node.js 官网](https://nodejs.org/) 下载安装（推荐 v18 或更高版本），安装时一路下一步就行。
2. **双击运行脚本**：  
   在项目根目录，直接双击 **`start-windows.cmd`**。
   - 脚本会自动把后台服务跑起来（默认端口 18200）。
   - 浏览器会自动弹开控制面板网页 `http://127.0.0.1:18200/`。
3. **填入配置**：  
   - 网页里填上你在苹果后台拿到的 **Issuer ID** 和 **Key ID**。
   - 把你的 `.p8` 私钥文件用记事本打开，把里面的全部文字复制贴到私钥框里。
   - 点 **「测试连接」**，看到连接成功后点 **「保存并应用」**。

---

### 方式二：自己编译 Windows 托盘版 (`src-windows`)

如果你希望像普通 Windows 软件一样在右下角任务栏有个常驻小图标：

1. 确保电脑装了 [.NET 8 SDK](https://dotnet.microsoft.com/download)。
2. 进到 `src-windows` 文件夹，双击运行 **`build-windows.bat`**。
3. 编译完成后，双击运行生成的 `dist-windows\AppStoreConnectMCP.exe`。
4. 任务栏右下角就会出现图标，右键点击可以呼出菜单：
   - **商店配置...**：打开原生设置弹窗填密钥；
   - **一键注入到 Claude Desktop / Cursor**：自动把配置写进你的 AI 软件；
   - **打开 Web 控制台 ↗**：在浏览器里看完整面板。

---

## 🤖 怎么接进你的 AI 客户端？

### 1. Claude Desktop for Windows
打开 Claude 的配置文件：  
`%APPDATA%\Claude\claude_desktop_config.json`  
*(可以按键盘 Win + R，粘贴上面的路径回车打开)*

在 `mcpServers` 里面加上这段：
```json
{
  "mcpServers": {
    "appstore-connect": {
      "command": "C:\\你的项目目录\\AppStoreConnectMCP\\appstore-mcp.cmd"
    }
  }
}
```
*(注意：路径里的斜杠要打两个 `\\` 转义)*

---

### 2. Cursor / Windsurf (SSE 模式)
在软件的 MCP 设置里，类型选 SSE，URL 填：
```
http://127.0.0.1:18200/sse
```

保存后把 AI 客户端关掉重新打开，就可以直接在 Windows 上跟 AI 说话管理你的 App Store 了！
