# macOS 使用指南与图文教程 - App Store Connect MCP

本指南详细介绍在 macOS 环境下如何安装、配置与使用 App Store Connect MCP 原生状态栏应用，并实现与 Claude Desktop、Cursor 等 AI 客户端的无缝对接。

---

> ### ⚠️ 关键安全与企业开发建议（必读）
> 
> 1. **密钥权限影响极大，强烈推荐本地获取与存储**：  
>    App Store Connect API 密钥（`.p8` 私钥）具有极其敏感的核心权限。一旦泄露，攻击者可直接修改线上在售版本的文案、宣传图、甚至提交未经审核的恶意版本。**本项目全量采用本地安全模式**，凭证仅保留于本机安全目录 `~/.appstoreconnect/`，零云端中转。切勿将 `.p8` 私钥上传至任何第三方在线解析服务或公网代理。
>
> 2. **企业级团队开发建议进行“二次开发”**：  
>    对于大型团队或多租户企业级开发流程，不建议所有研发人员本机直接持有高权限管理员私钥。**强烈建议企业基于本项目开源代码进行二次开发（二开）**：
>    - **密钥中台化**：对接企业私有 KMS (Key Management Service) 或硬件加密机 (HSM)，实现签名凭证在安全内网完成，不落地到个人电脑。
>    - **发布审批流**：在提审（`asc_submit_app_for_review`）等高危接口前增加企业微信 / 钉钉或 OA 审批鉴权钩子。
>    - **审计追溯**：将实时监控日志接入企业统一日志中心（如 ELK / Datadog），实现所有 AI 操作记录可追溯、可审计。

---

## 📸 界面预览

### 1. 商店配置窗口 (Store Credentials)
用于录入 Issuer ID、Key ID 及导入 `.p8` 私钥文件，支持一键连通性测试。

![macOS 商店配置](../docs/images/mac-config.png)

### 2. 使用说明与工具箱矩阵 (Instructions & 24 Tools)
集成多客户端一键自动注入，并提供 24 项 API 能力的实时搜索与分类过滤。

![macOS 接入指南与工具箱](../docs/images/mac-instructions.png)

### 3. 实时运行监控控制台 (Live Traffic Console)
实时抓包 AI 发起的所有 MCP 协议请求，捕获出入参与 Apple 官方返回状态。

![macOS 运行监控控制台](../docs/images/mac-logs.png)

---

## 🚀 详细步骤

### 第一步：获取 Apple 开发者 API 凭证
1. 使用管理员或团队主账号访问 [App Store Connect](https://appstoreconnect.apple.com/) 并登录；
2. 点击顶部导航栏 **「用户与访问」** -> 切换至 **「集成 / 密钥」** 标签页（App Store Connect API）；
3. 点击 **「+」** 新建密钥：
   - 密钥名称：如 `mcp-server`
   - **访问权限**：必须选择 **「App 管理 (App Manager)」** 或 **「管理 (Admin)」**（*切勿选择「开发人员」，开发人员无提审与资料修改权限*）；
4. 复制页面顶部的 **Issuer ID**（UUID 格式）；
5. 复制列表中对应的 **Key ID**（10位大写字母数字）；
6. 下载并保存 `AuthKey_XXXXXXXXXX.p8` 密钥文件（*Apple 官方仅允许下载一次*）。

---

### 第二步：配置并启动 macOS 状态栏应用
1. 双击运行 `AppStoreConnectMCP.app`（或在终端执行 `open AppStoreConnectMCP.app`）；
2. 顶部菜单栏将出现 App Store Connect 罗盘图标；
3. 点击菜单栏图标 -> 选择 **「商店配置...」**：
   - 粘贴 Issuer ID 与 Key ID；
   - 点击 **「选取 .p8 文件...」**，选择刚刚下载的密钥文件（自动读取内容并校验）；
   - 点击左下角 **「测试连接」**，提示验证通过后点击 **「保存并应用」**；
   - 本地服务将自动在后台热重启。

---

### 第三步：AI 客户端一键接入

点击菜单栏图标 -> **「使用说明...」** -> 切换到 **「客户端接入」** 选项卡：

#### 方案 1：全自动一键注入（推荐）
- **Claude Desktop**：直接点击 **`[一键注入到 Claude Desktop]`**，系统将自动寻址并合并至 `~/Library/Application Support/Claude/claude_desktop_config.json`；
- **Cursor**：直接点击 **`[一键注入到 Cursor]`**，系统将自动写入 `~/.cursor/mcp.json`；
- 重启 AI 客户端应用即可直接生效！

#### 方案 2：手动配置文件配置
如果使用的是 Windsurf 或其他客户端，可在对应配置文件的 `mcpServers` 节点中添加：
```json
{
  "mcpServers": {
    "appstore-connect": {
      "command": "/Users/buddy/Sites/AppStoreConnectMCP/appstore-mcp"
    }
  }
}
```

---

### 第四步：在 AI 中自然语言交互提效
打开 Claude 或 Cursor，直接向 AI 下达指令，例如：
- *"帮我查询当前开发者账号下有哪些在售的 App，列出它们的 Bundle ID。"*
- *"准备发布 1.2.0 新版本，将已处理完成的最新 Build 关联绑定，并更新简体中文和英文的更新日志 (WhatsNew)。"*
- *"把本地桌面的 3 张截屏图片自动分块上传到 6.7 寸 iPhone 的截图集并绑定。"*
- *"查看一下最近 30 天 App Store 上的差评，整理一份摘要建议并给最新一条评价起草官方回复。"*

---

### 第五步：查看实时运行监控
在菜单栏点击 **「运行监控 (Live Console)...」**，即可在原生大表格中直观查看 AI 每一步调用苹果接口的时间戳、执行工具名、入参摘要与返回成功/错误状态，让后台调度全流程清晰可控。
