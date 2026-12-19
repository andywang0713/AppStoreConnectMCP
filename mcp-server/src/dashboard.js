function getDashboardHtml(config, configured, port) {
  return `<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>App Store Connect MCP - 控制面板</title>
  <style>
    :root {
      --bg: #FAFAFC;
      --card-bg: #FFFFFF;
      --text: #111113;
      --muted: #8E8E93;
      --border: #E5E5EA;
      --accent: #000000;
      --green: #34C759;
      --red: #FF3B30;
    }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      background: var(--bg);
      color: var(--text);
      line-height: 1.5;
      padding: 32px 20px;
    }
    .container { max-width: 860px; margin: 0 auto; }
    header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      margin-bottom: 24px;
      padding-bottom: 18px;
      border-bottom: 1px solid var(--border);
    }
    .logo-area { display: flex; align-items: center; gap: 14px; }
    .logo-badge {
      width: 42px; height: 42px;
      background: #111113;
      border-radius: 10px;
      display: flex; align-items: center; justify-content: center;
      color: #FFF; font-weight: bold; font-size: 20px;
    }
    h1 { font-size: 18px; font-weight: 700; }
    .subtitle { font-size: 12px; color: var(--muted); }
    .status-badge {
      display: inline-flex; align-items: center; gap: 6px;
      font-size: 11.5px; font-weight: 600;
      padding: 4px 10px; border-radius: 12px;
      background: #E8F8EE; color: #1B873F;
    }
    .status-badge.warning { background: #FFF4E5; color: #B25E00; }
    .status-dot { width: 7px; height: 7px; border-radius: 50%; background: currentColor; }

    .tabs { display: flex; gap: 8px; margin-bottom: 20px; }
    .tab-btn {
      padding: 7px 16px; border-radius: 8px; border: 1px solid var(--border);
      background: var(--card-bg); font-size: 12.5px; font-weight: 500;
      cursor: pointer; color: var(--text); transition: all 0.15s ease;
    }
    .tab-btn.active { background: #111113; color: #FFF; border-color: #111113; }

    .card {
      background: var(--card-bg);
      border: 1px solid var(--border);
      border-radius: 10px;
      padding: 24px;
      margin-bottom: 20px;
    }
    .form-group { margin-bottom: 18px; }
    label { display: block; font-size: 12.5px; font-weight: 600; margin-bottom: 6px; }
    input[type="text"], textarea {
      width: 100%; padding: 8px 12px;
      border: 1px solid var(--border); border-radius: 6px;
      font-size: 12.5px; font-family: inherit;
    }
    textarea { font-family: ui-monospace, SFMono-Regular, Consolas, monospace; font-size: 11.5px; resize: vertical; }
    .btn {
      display: inline-flex; align-items: center; justify-content: center;
      padding: 8px 18px; border-radius: 6px; font-size: 12.5px; font-weight: 600;
      border: 1px solid var(--border); background: #FFF; cursor: pointer;
    }
    .btn-primary { background: #111113; color: #FFF; border-color: #111113; }
    .btn-group { display: flex; gap: 10px; margin-top: 20px; }
    pre {
      background: #F4F4F6; padding: 14px; border-radius: 6px;
      font-family: ui-monospace, SFMono-Regular, Consolas, monospace;
      font-size: 12px; overflow-x: auto; margin: 10px 0;
    }
    .tool-item {
      padding: 12px 14px; border: 1px solid var(--border);
      border-radius: 8px; margin-bottom: 8px;
      display: flex; justify-content: space-between; align-items: center;
    }
    .tool-name { font-family: ui-monospace, SFMono-Regular, Consolas, monospace; font-weight: 700; font-size: 13px; }
    .tool-desc { font-size: 12px; color: #444; margin-top: 2px; }
    .tool-tag {
      font-size: 10px; font-weight: 600; padding: 2px 6px;
      border-radius: 4px; background: #EAEAEA; color: #555;
    }
    .search-box {
      width: 100%; padding: 10px 14px; margin-bottom: 14px;
      border: 1px solid var(--border); border-radius: 8px; font-size: 13px;
    }
  </style>
</head>
<body>
  <div class="container">
    <header>
      <div class="logo-area">
        <div class="logo-badge">A</div>
        <div>
          <h1>App Store Connect MCP</h1>
          <div class="subtitle">AI 开发者原生商店自动化调度中枢 · 跨平台支持 (macOS / Windows)</div>
        </div>
      </div>
      <div class="status-badge ${configured ? '' : 'warning'}">
        <span class="status-dot"></span>
        ${configured ? '服务运行中 · 凭据就绪' : '待配置 API 凭证'}
      </div>
    </header>

    <div class="tabs">
      <button class="tab-btn active" onclick="showTab('config')">商店配置</button>
      <button class="tab-btn" onclick="showTab('clients')">客户端接入</button>
      <button class="tab-btn" onclick="showTab('tools')">24 项工具箱</button>
    </div>

    <!-- Tab 1: Config -->
    <div id="tab-config" class="tab-content">
      <div class="card">
        <div class="form-group">
          <label>Issuer ID (发行者 ID)</label>
          <input type="text" id="issuerId" value="${config.issuerId || ''}" placeholder="例如: 57246542-96fe-1a63-e053-0824d011072a">
        </div>
        <div class="form-group">
          <label>Key ID (密钥 ID)</label>
          <input type="text" id="keyId" value="${config.keyId || ''}" placeholder="例如: 2X9R427KGK">
        </div>
        <div class="form-group">
          <label>AuthKey 私钥内容 (.p8 文件文本)</label>
          <textarea id="privateKey" rows="6" placeholder="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----">${config.privateKey || ''}</textarea>
        </div>
        <div class="form-group">
          <label>本地 SSE 监听端口</label>
          <input type="text" id="port" value="${port}" style="max-width: 120px;">
        </div>
        <div id="statusMsg" style="font-size: 12px; margin-top: 8px;"></div>
        <div class="btn-group">
          <button class="btn" onclick="testConnection()">测试连接</button>
          <button class="btn btn-primary" onclick="saveConfig()">保存并应用</button>
        </div>
      </div>
    </div>

    <!-- Tab 2: Clients -->
    <div id="tab-clients" class="tab-content" style="display: none;">
      <div class="card">
        <h3>Stdio 模式（本地进程直连 - 推荐）</h3>
        <p style="font-size: 12px; color: var(--muted); margin: 6px 0 12px;">适用于 Claude Desktop / Windsurf，客户端直接拉起命令：</p>
        <pre>{
  "mcpServers": {
    "appstore-connect": {
      "command": "${process.platform === 'win32' ? 'C:\\\\绝对路径\\\\appstore-mcp.cmd' : '/绝对路径/appstore-mcp'}"
    }
  }
}</pre>
      </div>

      <div class="card">
        <h3>SSE 模式（远程/常驻服务）</h3>
        <p style="font-size: 12px; color: var(--muted); margin: 6px 0 12px;">适用于 Cursor 或需要 HTTP/SSE 访问的环境：</p>
        <pre>{
  "mcpServers": {
    "appstore-connect": {
      "url": "http://127.0.0.1:${port}/sse"
    }
  }
}</pre>
      </div>
    </div>

    <!-- Tab 3: Tools -->
    <div id="tab-tools" class="tab-content" style="display: none;">
      <input type="text" id="searchTools" class="search-box" placeholder="搜索工具 (例如: 提审, 截图, 多语言, apps...)" oninput="filterTools()">
      <div id="toolsList"></div>
    </div>
  </div>

  <script>
    const tools = [
      { name: "asc_test_connection", tag: "连通性", desc: "测试 Apple 官方 API 连通性及开发者凭证授权状态" },
      { name: "asc_list_apps", tag: "版本提审", desc: "列出开发者账号下所有 App 基础元信息" },
      { name: "asc_get_app_details", tag: "版本提审", desc: "查看指定 App 详情（现行在售与当前待提审版本）" },
      { name: "asc_list_app_versions", tag: "版本提审", desc: "查询该 App 历史发布版本与流转审核状态" },
      { name: "asc_create_app_version", tag: "版本提审", desc: "为 App 创建待提审的新版本号 (例如 1.2.0)" },
      { name: "asc_attach_build_to_version", tag: "版本提审", desc: "将已上传验证通过的 IPA 构建包关联至待提审版本" },
      { name: "asc_submit_app_for_review", tag: "版本提审", desc: "将准备就绪的版本正式提交 Apple 官方审核" },
      { name: "asc_get_version_localizations", tag: "多语言文案", desc: "获取版本的所有多语言本地化文案与相关链接" },
      { name: "asc_update_version_localization", tag: "多语言文案", desc: "修改指定语言的应用描述、搜索关键词与更新日志" },
      { name: "asc_create_version_localization", tag: "多语言文案", desc: "新增目标语言本地化条目 (如 en-US, ja, ko)" },
      { name: "asc_delete_version_localization", tag: "多语言文案", desc: "删除指定的某语言本地化文案数据" },
      { name: "asc_get_app_infos", tag: "多语言文案", desc: "获取 App 基础信息容器与当前分类设置" },
      { name: "asc_update_app_info_localization", tag: "多语言文案", desc: "修改各语言下的应用主名称与副标题" },
      { name: "asc_update_app_categories", tag: "多语言文案", desc: "配置修改应用在 App Store 中的主分类与次分类" },
      { name: "asc_list_screenshot_sets", tag: "截图资产", desc: "查询各屏幕尺寸的截图集容器 (6.7寸、6.5寸、iPad等)" },
      { name: "asc_create_screenshot_set", tag: "截图资产", desc: "创建指定屏幕尺寸的截图集容器" },
      { name: "asc_upload_screenshot", tag: "截图资产", desc: "读取本地图片并自动分块上传至 Apple CDN 绑定" },
      { name: "asc_delete_screenshot", tag: "截图资产", desc: "根据截图 ID 删除指定已上传截图资产" },
      { name: "asc_get_review_detail", tag: "审核与构建", desc: "查看提审辅助信息及审核员登录凭证与备注" },
      { name: "asc_update_review_detail", tag: "审核与构建", desc: "更新提审演示账号、密码与审核员操作留言" },
      { name: "asc_list_builds", tag: "审核与构建", desc: "查询 Xcode / CI 上传的构建包 (IPA) 处理状态" },
      { name: "asc_get_submission_status", tag: "审核与构建", desc: "查询当前版本的提审流转进度与官方审核状态" },
      { name: "asc_list_customer_reviews", tag: "评分评价", desc: "获取 App Store 各地区用户的星级评分与文字评价" },
      { name: "asc_respond_to_customer_review", tag: "评分评价", desc: "以开发者官方身份公开发表对用户评价的回复" }
    ];

    function renderTools(list) {
      const container = document.getElementById('toolsList');
      container.innerHTML = list.map(t => \`
        <div class="tool-item">
          <div>
            <div class="tool-name">\${t.name}</div>
            <div class="tool-desc">\${t.desc}</div>
          </div>
          <span class="tool-tag">\${t.tag}</span>
        </div>
      \`).join('');
    }
    renderTools(tools);

    function filterTools() {
      const q = document.getElementById('searchTools').value.toLowerCase().trim();
      const filtered = tools.filter(t => t.name.toLowerCase().includes(q) || t.desc.toLowerCase().includes(q) || t.tag.toLowerCase().includes(q));
      renderTools(filtered);
    }

    function showTab(tab) {
      document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
      document.querySelectorAll('.tab-content').forEach(c => c.style.display = 'none');
      event.target.classList.add('active');
      document.getElementById('tab-' + tab).style.display = 'block';
    }

    async function testConnection() {
      const msg = document.getElementById('statusMsg');
      msg.style.color = '#0066CC';
      msg.textContent = '正在测试连接 Apple API...';
      try {
        const res = await fetch('/api/test-connection', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            issuerId: document.getElementById('issuerId').value.trim(),
            keyId: document.getElementById('keyId').value.trim(),
            privateKey: document.getElementById('privateKey').value.trim()
          })
        });
        const data = await res.json();
        if (data.success) {
          msg.style.color = '#1B873F';
          msg.textContent = '连接成功！' + (data.message || '');
        } else {
          msg.style.color = '#FF3B30';
          msg.textContent = '连接失败: ' + (data.message || '');
        }
      } catch (e) {
        msg.style.color = '#FF3B30';
        msg.textContent = '测试错误: ' + e.message;
      }
    }

    async function saveConfig() {
      const msg = document.getElementById('statusMsg');
      msg.style.color = '#0066CC';
      msg.textContent = '正在保存...';
      try {
        const res = await fetch('/api/save-config', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            issuerId: document.getElementById('issuerId').value.trim(),
            keyId: document.getElementById('keyId').value.trim(),
            privateKey: document.getElementById('privateKey').value.trim(),
            port: parseInt(document.getElementById('port').value.trim(), 10) || 18200
          })
        });
        const data = await res.json();
        if (data.success) {
          msg.style.color = '#1B873F';
          msg.textContent = '配置已保存成功！';
          setTimeout(() => location.reload(), 1000);
        } else {
          msg.style.color = '#FF3B30';
          msg.textContent = '保存失败: ' + data.message;
        }
      } catch (e) {
        msg.style.color = '#FF3B30';
        msg.textContent = '保存错误: ' + e.message;
      }
    }
  </script>
</body>
</html>`;
}

module.exports = { getDashboardHtml };
