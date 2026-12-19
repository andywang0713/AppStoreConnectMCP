# App Store Connect MCP

在 Claude、Cursor 等 AI 客户端里，直接用说话的方式自动化管理你的 App Store。

不用每次都手动登录苹果开发者后台繁琐地点来点去。你只需要对 AI 说一句话，它就能帮你：
- 修改应用名称、副标题、多语言描述与搜索关键词
- 更新新版本更新说明（What's New）与支持网址
- 自动把本地截图按尺寸上传到对应机型槽位
- 关联打包好的 IPA 构建包并一键提交苹果官方审核
- 拉取用户真实评价并起草官方回复

本项目同时提供 **macOS 原生菜单栏应用**、**Windows 托盘与启动器** 以及 **开箱即用的网页控制台**。

> 📚 **平台详细图文教程**：
> - 🍎 [**macOS 图文使用教程** (docs/MACOS_USAGE.md)](docs/MACOS_USAGE.md)
> - 🪟 [**Windows 图文使用教程** (docs/WINDOWS_USAGE.md)](docs/WINDOWS_USAGE.md)

---

> ### ⚠️ 密钥安全提醒与企业使用建议
> 
> 1. **关于苹果密钥安全（重要）**：  
>    苹果的 `.p8` 密钥拥有操作你整个开发者账号的最高权限（能改线上文案、能传包、能直接提交审核）。一旦泄露风险极高。**强烈建议只在本地电脑保存密钥**。本项目所有配置只存放在你本机的 `~/.appstoreconnect/` 目录，绝对不会上传到任何外部服务器。请妥善保管好自己的 `.p8` 文件。
>
> 2. **如果是公司或企业团队使用**：  
>    如果是多人团队或企业开发，不建议每个人电脑都存一份高权限私钥。**建议基于本项目进行二次开发（二开）**：
>    - **集中管理密钥**：把私钥统一放在公司的安全服务器上（如对接入内部 KMS 或凭据系统），客户端只发请求，不接触原始密钥；
>    - **增加审批流程**：像“一键提交审核”这种关键操作，最好在内部接一个企微或钉钉审批，避免手滑误提审；
>    - **操作日志留痕**：把每个人让 AI 做了什么修改记录下来，出了问题随时能对账查原因。

---

## 📸 界面预览

| 商店凭证配置 | 接入指南与工具箱 | 实时调用日志监控 |
| :---: | :---: | :---: |
| ![](docs/images/mac-config.png) | ![](docs/images/mac-instructions.png) | ![](docs/images/mac-logs.png) |

> Windows 用户运行 `start-windows.cmd` 即刻在默认浏览器中体验控制面板：  
> ![](docs/images/web-dashboard.png)

---

## ✨ 功能特点

- **一键配置客户端**：不用到处找目录手动改 JSON，界面上点一下直接搞定 Claude Desktop 和 Cursor 配置。
- **实时运行日志**：提供直观的监控窗口，AI 每调用一个接口（成功还是报错）都能看得一清二楚，告别黑盒。
- **双平台支持**：
  - **Mac**：常驻顶部状态栏，内存只占 15MB，界面干净，自带全套矢量图标。
  - **Windows**：双击 `start-windows.cmd` 就能跑，自动在浏览器打开控制面板，也有系统托盘版。
- **24 个常用功能覆盖**：涵盖应用信息、截图、构建包、审核到用户评价的全流程。

---

## 🚀 快速上手

### 🍎 macOS 用户
1. 双击运行 `AppStoreConnectMCP.app`（或者终端运行 `open AppStoreConnectMCP.app`）。
2. 点击顶部菜单栏图标 -> **「商店配置...」**：
   - 填入 Issuer ID、Key ID，选择你的 `.p8` 密钥文件。
   - 点击 **「测试连接」**，验证成功后点 **「保存并应用」**。
3. 打开 **「使用说明...」** -> 点击 **`[一键注入到 Claude Desktop]`** 或 **`[一键注入到 Cursor]`**，重启客户端就能开用。

### 🪟 Windows 用户
1. 确保电脑已安装 [Node.js](https://nodejs.org/) (推荐 v18 或更高版本)。
2. 双击根目录下的 **`start-windows.cmd`**。
3. 脚本会自动启动服务，并在浏览器自动打开控制面板 `http://127.0.0.1:18200/`。
4. 在网页中填入 Issuer ID、Key ID 并粘贴 `.p8` 密钥内容，点击测试连接并保存即可。

---

## 🤖 AI 客户端接入配置 (如果选择手动配置)

如果你不想用软件内的一键注入，也可以手动把以下配置加到你的 AI 客户端里：

### Claude Desktop
配置文件路径：
- **Mac**: `~/Library/Application Support/Claude/claude_desktop_config.json`
- **Windows**: `%APPDATA%\Claude\claude_desktop_config.json`

**Mac 配置**：
```json
{
  "mcpServers": {
    "appstore-connect": {
      "command": "/绝对路径/AppStoreConnectMCP/appstore-mcp"
    }
  }
}
```

**Windows 配置**：
```json
{
  "mcpServers": {
    "appstore-connect": {
      "command": "C:\\绝对路径\\AppStoreConnectMCP\\appstore-mcp.cmd"
    }
  }
}
```

### Cursor / Windsurf (SSE 模式)
在软件的 MCP 选项中填入：
```json
{
  "mcpServers": {
    "appstore-connect": {
      "url": "http://127.0.0.1:18200/sse"
    }
  }
}
```

---

## 🛠️ 支持的 24 项能力清单

| 工具名 | 分类 | 一句话能干嘛 |
| :--- | :--- | :--- |
| `asc_test_connection` | 连通性 | 测测 API 能不能连通、密钥正不正确 |
| `asc_list_apps` | 版本提审 | 查账号下一共有哪些 App（名字、Bundle ID、SKU） |
| `asc_get_app_details` | 版本提审 | 看指定 App 正在卖的版本和正在准备提审的版本 |
| `asc_list_app_versions` | 版本提审 | 看所有历史版本号和状态（在售/审核中/被拒） |
| `asc_create_app_version` | 版本提审 | 新建一个待提审版本号（比如建个 1.2.0） |
| `asc_attach_build_to_version`| 版本提审 | **把传好的 IPA 包绑定到准备提审的版本上** |
| `asc_submit_app_for_review` | 版本提审 | **资料和包搞定后，一键提交给苹果官方审核** |
| `asc_get_version_localizations`| 多语言文案 | 查看当前版本填写的描述、关键词和更新日志 |
| `asc_update_version_localization`| 多语言文案 | **一键改中文/英文等各语言的描述、关键词与更新说明** |
| `asc_create_version_localization`| 多语言文案 | 给版本添加新语言支持（如 en-US, ja, ko） |
| `asc_delete_version_localization`| 多语言文案 | 删除某个语言的资料 |
| `asc_get_app_infos` | 多语言文案 | 看 App 的基础分类信息和名称容器 |
| `asc_update_app_info_localization`| 多语言文案 | **改 App 在商店显示的名字、副标题与隐私网址** |
| `asc_update_app_categories` | 多语言文案 | 改 App 在 App Store 的主分类和次分类（如工具、效率） |
| `asc_list_screenshot_sets` | 截图资产 | 查各个尺寸（6.7寸、6.5寸、iPad等）的截图列表 |
| `asc_create_screenshot_set` | 截图资产 | 创建指定尺寸的截图槽位 |
| `asc_upload_screenshot` | 截图资产 | **读取本地图片文件，全自动分块上传到苹果 CDN** |
| `asc_delete_screenshot` | 截图资产 | 删掉某张已上传的截图 |
| `asc_get_review_detail` | 审核与构建 | 查看填写的提审测试账号、密码和审核员联系电话 |
| `asc_update_review_detail` | 审核与构建 | **更新演示账号密码，以及给苹果审核员的留言说明** |
| `asc_list_builds` | 审核与构建 | 查 Xcode / CI 上传的 IPA 包处理完没有（变成 VALID 就能用） |
| `asc_get_submission_status` | 审核与构建 | 查当前版本审核到哪一步了（排队中/正在审核/被拒/通过） |
| `asc_list_customer_reviews` | 评分评价 | 拉取用户的星级评分和文字评论内容 |
| `asc_respond_to_customer_review`| 评分评价 | **以开发者身份在 App Store 公开回复用户评价** |

---

## 📁 项目目录一览

```
AppStoreConnectMCP/
├── mcp-server/             # 核心 MCP 服务端 (Node.js)
│   ├── src/
│   │   ├── index.js        # 服务主入口
│   │   ├── tools.js        # 24 项工具实现
│   │   ├── api-client.js   # 负责调苹果官方接口与分块上传
│   │   ├── jwt.js          # 生成苹果官方要求的 ES256 签名 Token
│   │   ├── config.js       # 配置文件读写 (~/.appstoreconnect/)
│   │   └── dashboard.js    # 控制面板网页
│   └── package.json
├── src-swift/              # Mac 顶部菜单栏原生应用 (Swift / Cocoa)
├── src-windows/            # Windows 托盘应用源码 (C# .NET 8)
├── appstore-mcp            # Mac / Linux 命令行启动脚本
├── appstore-mcp.cmd        # Windows CMD 启动脚本
├── appstore-mcp.ps1        # Windows PowerShell 启动脚本
├── start-windows.cmd       # Windows 一键启动脚本
└── build.sh                # Mac 应用打包编译脚本
```

---

## 🔒 隐私声明

- **不经过任何外部服务器**：你的 Issuer ID、Key ID 和 `.p8` 私钥全都在你自己电脑的 `~/.appstoreconnect/` 目录里，绝不上传到任何第三方云端。
- **纯本地通信**：AI 客户端与本工具的所有通信都在本机（`127.0.0.1` 本地端口）或系统标准命令行管道内完成。

---

## 📄 开源协议

MIT License
