# App Store Connect MCP (macOS & Windows)

AI 时代原生 **App Store Connect 自动化调度中枢**。专为 iOS / macOS 开发者打造，封装 **App Store Connect REST API** 全套核心能力为 **MCP (Model Context Protocol)** 协议标准，支持在 Claude Desktop、Cursor、Windsurf、Gemini CLI 等主流 AI 客户端中，通过自然语言对话一键完成多语言文案修改、关键词优化、截图上传、构建包绑定与官方审核提审！

本项目同时提供 **macOS 原生菜单栏应用**、**Windows 原生系统托盘应用**、**跨平台 Web 控制台** 以及 **Stdio 命令行启动器**。

> 📚 **平台详细图文教程快速通道**：
> - 🍎 [**macOS 详细使用与图文指南** (docs/MACOS_USAGE.md)](docs/MACOS_USAGE.md)
> - 🪟 [**Windows 详细使用与图文指南** (docs/WINDOWS_USAGE.md)](docs/WINDOWS_USAGE.md)

---

> ### ⚠️ 关键安全警示与企业二开建议（必读）
> 
> 1. **密钥权限影响极大，强烈推荐本地获取与存储**：  
>    App Store Connect API 密钥（`.p8` 格式私钥）具有极高权限，若泄露可导致应用被恶意替换版本、线上在售文案与搜索关键词被篡改，甚至账号受损。**强烈推荐仅采用纯本地获取与存储方式**。本项目所有凭证均直接落地在本机安全路径（`~/.appstoreconnect/`），零云端中转，绝不上传任何公网第三方服务。
>
> 2. **企业级团队开发建议进行“二次开发 (二开)”**：  
>    在多人协作、外包交付或中大型企业发布流程中，生产密钥不应分散落地在个人电脑上。**强烈建议企业技术团队基于本项目开源代码进行二次开发**：
>    - **企业 KMS / HSM 托管**：改造为调用企业私有密钥管理系统（如 Vault / AWS KMS）动态签名，避免私钥落地个人机器；
>    - **集成内部审批工作流**：针对提审（`asc_submit_app_for_review`）、修改关键元数据等高危操作接入企业微信 / 钉钉 / 飞书的审批鉴权流程；
>    - **合规审计追溯**：将实时请求流接入企业内部 SIEM / ELK 审计日志系统，确保每一条 AI 自动化调度的合规可追溯。

---

## 📸 界面预览

| macOS 商店配置 | macOS 接入与工具箱 | macOS 实时运行抓包监控 |
| :---: | :---: | :---: |
| ![](docs/images/mac-config.png) | ![](docs/images/mac-instructions.png) | ![](docs/images/mac-logs.png) |

> Windows 用户运行 `start-windows.cmd` 即刻在默认浏览器中体验全功能 Web 控制面板：  
> ![](docs/images/web-dashboard.png)

---

## 🌟 核心特性

1. **多平台原生常驻支持**：
   - **macOS**：原生 Swift / Cocoa 编写，轻量常驻系统顶部状态栏（无 Dock 图标，内存占用 ~15MB）。
   - **Windows**：原生 C# .NET 8 系统托盘应用（NotifyIcon）+ 一键开箱即用启动器 `start-windows.cmd`。
   - **Web 控制台**：跨平台内置高质感极简白素控制面板 (`http://127.0.0.1:18200/`)。
2. **硬核能力：客户端一键配置注入 (One-Click Auto-Inject)**：
   - **无需手动查找目录或复制粘贴**，在界面上点击 `[一键注入到 Claude Desktop]` 或 `[一键注入到 Cursor]`，系统自动寻址配置文件并安全合并写入。
3. **硬核能力：实时运行监控抓包台 (Live Traffic Console)**：
   - 告别 AI 黑盒调用！提供独立抓包控制台，实时滚动展示 AI 客户端通过 MCP 发起调用的工具名、状态码（SUCCESS / ERROR）与出入参日志。
4. **统一自研矢量的极简白素设计**：
   - 严格遵照 Apple HIG 规范，自研绘制 15 款专属 24x24 矢量 SVG 图标库。
   - 纯净白素底色、深黑字阶、去除一切冗余解释文本，呈现顶级工具的精致干练质感。
5. **双传输模式 (Stdio & SSE)**：
   - **Stdio 模式**：macOS (`appstore-mcp`) / Windows (`appstore-mcp.cmd` / `.ps1`) 零网络开销按需秒级拉起。
   - **SSE 模式**：后台常驻服务，监听 `http://127.0.0.1:18200/sse`，支持多智能体并发调用。
6. **24 项全套商店自动化工具覆盖**：
   - 多语言文案与描述修改、关键词维护、版本管理、IPA 构建包关联、截图自动化上传、审核账号指引配置、官方一键提审、用户真实评分与官方回复。

---

## 📁 跨平台工程结构

```
AppStoreConnectMCP/
├── mcp-server/             # 核心跨平台 MCP 服务端 (Node.js + MCP SDK)
│   ├── src/
│   │   ├── index.js        # SSE / Stdio 引擎主入口
│   │   ├── tools.js        # 24 项 App Store Connect 官方工具集
│   │   ├── api-client.js   # Apple REST API 通信与分块上传
│   │   ├── jwt.js          # Apple ES256 官方 JWT 签名与缓存
│   │   ├── config.js       # 跨平台凭证管理 (~/.appstoreconnect/)
│   │   └── dashboard.js    # 内置极简 Web 控制面板
│   └── package.json
├── src-swift/              # macOS 原生状态栏应用源码 (Swift / Cocoa)
│   ├── AppDelegate.swift
│   ├── ConfigWindowController.swift
│   ├── InstructionsWindowController.swift
│   ├── LogWindowController.swift
│   ├── ClientInjector.swift
│   └── SVGIcons.swift      # 15 款自研统一风格矢量图标
├── src-windows/            # Windows 原生系统托盘应用源码 (C# .NET 8 WinForms)
│   ├── AppStoreConnectMCP.csproj
│   ├── Program.cs
│   ├── TrayApplicationContext.cs
│   ├── ConfigForm.cs
│   └── ClientInjector.cs
├── appstore-mcp            # macOS / Linux Stdio 启动脚本
├── appstore-mcp.cmd        # Windows CMD Stdio 启动脚本
├── appstore-mcp.ps1        # Windows PowerShell Stdio 启动脚本
├── start-windows.cmd       # Windows 一键服务启动与 Web 打开脚本
└── build.sh                # macOS 原生打包构建脚本
```

---

## 🚀 快速上手

### 🍎 macOS 用户

1. **直接启动应用**：
   双击 `AppStoreConnectMCP.app` 或终端运行：
   ```bash
   open AppStoreConnectMCP.app
   ```
2. **源码编译打包**（可选）：
   ```bash
   bash build.sh
   ```
3. **配置凭证**：点击菜单栏图标 -> **「商店配置...」** 输入 Issuer ID、Key ID 并选取 `.p8` 私钥即可。

---

### 🪟 Windows 用户

#### 方式一：一键脚本免编译开箱即用（推荐）
1. 确保已安装 [Node.js](https://nodejs.org/) (v18+)；
2. 双击根目录下的 **`start-windows.cmd`**；
3. 脚本将自动安装依赖并启动服务，同时在默认浏览器弹出 `http://127.0.0.1:18200/` 控制面板，您可在网页中完成商店配置、测试连接与工具检索。

#### 方式二：编译 Windows 原生托盘应用
1. 确保已安装 [.NET 8 SDK](https://dotnet.microsoft.com/download)；
2. 进入 `src-windows` 目录，双击执行 `build-windows.bat` 或在终端运行：
   ```cmd
   cd src-windows
   dotnet publish -c Release -r win-x64 --self-contained -p:PublishSingleFile=true -o ..\dist-windows
   ```
3. 运行 `dist-windows\AppStoreConnectMCP.exe`，任务栏右下角通知区域即出现托盘图标，右键可呼出配置、监控与一键注入菜单。

---

## 🤖 AI 客户端接入 (支持自动注入与手动配置)

### 1. 自动注入（最推荐）
在界面的「客户端接入」面板点击 **`[一键注入到 Claude Desktop]`** 或 **`[一键注入到 Cursor]`**，应用将全自动写入系统路径，重启 AI 客户端即可直接生效！

### 2. 手动配置

#### A. Claude Desktop (Stdio 模式)
在配置文件中添加：

**macOS** (`~/Library/Application Support/Claude/claude_desktop_config.json`)：
```json
{
  "mcpServers": {
    "appstore-connect": {
      "command": "/绝对路径/AppStoreConnectMCP/appstore-mcp"
    }
  }
}
```

**Windows** (`%APPDATA%\Claude\claude_desktop_config.json`)：
```json
{
  "mcpServers": {
    "appstore-connect": {
      "command": "C:\\绝对路径\\AppStoreConnectMCP\\appstore-mcp.cmd"
    }
  }
}
```

#### B. Cursor / Windsurf (SSE 模式)
无论 Windows 还是 macOS，服务启动后只需填入：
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

## 🛠️ 支持的 24 项 App Store Connect 自动化能力清单

| 工具调用名 | 类别 | 核心能力摘要 |
| :--- | :--- | :--- |
| `asc_test_connection` | 连通性 | 测试 Apple 官方 API 连通性及开发者凭证授权状态 |
| `asc_list_apps` | 版本提审 | 列出开发者账号下所有 App 基础元信息 (名称、Bundle ID、SKU) |
| `asc_get_app_details` | 版本提审 | 查看指定 App 详情（现行在售与当前待提审版本） |
| `asc_list_app_versions` | 版本提审 | 查询历史发布版本与流转审核状态 (READY_FOR_SALE, WAITING...) |
| `asc_create_app_version` | 版本提审 | 为 App 创建待提审的新版本号 (例如 1.2.0) |
| `asc_attach_build_to_version`| 版本提审 | **【核心】关联构建包：将已上传验证的 IPA 绑定至待提审版本** |
| `asc_submit_app_for_review` | 版本提审 | **【核心】一键提审：将资料与包齐备的版本正式提交 Apple 官方审核** |
| `asc_get_version_localizations`| 多语言文案 | 获取版本的所有多语言本地化文案与相关链接 |
| `asc_update_version_localization`| 多语言文案 | **【核心】一键更新指定语言下的描述、关键词、更新说明、宣传文案、支持网址** |
| `asc_create_version_localization`| 多语言文案 | 新增目标语言本地化条目 (如 en-US, ja, ko 等) |
| `asc_delete_version_localization`| 多语言文案 | 删除指定的某语言本地化文案数据 |
| `asc_get_app_infos` | 多语言文案 | 获取 App 基础信息容器与当前分类设置 |
| `asc_update_app_info_localization`| 多语言文案 | **【核心】修改各语言下的应用主名称 (Name)、副标题 (Subtitle) 及隐私协议** |
| `asc_update_app_categories` | 多语言文案 | 配置修改应用在 App Store 中的主分类与次分类 |
| `asc_list_screenshot_sets` | 截图资产 | 查询各屏幕尺寸的截图集容器 (6.7寸、6.5寸、iPad等) |
| `asc_create_screenshot_set` | 截图资产 | 创建指定屏幕尺寸的截图集容器 |
| `asc_upload_screenshot` | 截图资产 | **【核心】分块直传：读取本地图片并自动申请凭证上传至 Apple CDN 绑定** |
| `asc_delete_screenshot` | 截图资产 | 根据截图 ID 从当前截屏集中删除指定图片资产 |
| `asc_get_review_detail` | 审核与构建 | 查看提审辅助信息及审核员登录凭证与备注 |
| `asc_update_review_detail` | 审核与构建 | **【核心】配置演示测试账号、密码、联系电话与审核员操作留言 Notes** |
| `asc_list_builds` | 审核与构建 | 查询 Xcode / CI 上传的构建包 (IPA) 处理流转状态 (VALID) |
| `asc_get_submission_status` | 审核与构建 | 查询当前版本的提审流转进度与官方审核状态 |
| `asc_list_customer_reviews` | 评分评价 | 获取 App Store 各地区用户的星级评分与文字评价 |
| `asc_respond_to_customer_review`| 评分评价 | **【核心】官方回复：以开发者官方身份公开发表对用户评价的官方解答** |

---

## 🔒 隐私与安全性

- **零云端中转**：所有 Issuer ID、Key ID 与 `.p8` 私钥文件均仅加密存储在您的本地计算机（`~/.appstoreconnect/`），绝不上传任何第三方云服务器。
- **纯本地通信**：AI 客户端与本 MCP 服务的通信全部在 `127.0.0.1` 环回网络或标准 Stdio IPC 管道内完成。

---

## 📄 开源协议

本项目基于 MIT License 许可协议开源。
