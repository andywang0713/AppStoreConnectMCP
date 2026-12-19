import Cocoa

struct ToolItem {
    let name: String
    let category: String
    let summary: String
}

class InstructionsWindowController: NSWindowController, NSTableViewDataSource, NSTableViewDelegate, NSSearchFieldDelegate {
    private var segmentControl: NSSegmentedControl!
    private var contentContainer: NSView!

    // 3 Subviews
    private var credentialsView: NSView!
    private var clientsView: NSView!
    private var toolsView: NSView!

    // Tools Table & Filtering
    private var searchField: NSSearchField!
    private var categorySegment: NSSegmentedControl!
    private var toolsCountLabel: NSTextField!
    private var tableView: NSTableView!
    private var emptyStateLabel: NSTextField!

    private let allTools: [ToolItem] = [
        ToolItem(name: "asc_test_connection", category: "连通性", summary: "测试 Apple 官方 API 连通性及开发者凭证授权状态"),
        ToolItem(name: "asc_list_apps", category: "版本提审", summary: "列出开发者账号下所有 App 基础元信息"),
        ToolItem(name: "asc_get_app_details", category: "版本提审", summary: "查看指定 App 详情（现行在售与当前待提审版本）"),
        ToolItem(name: "asc_list_app_versions", category: "版本提审", summary: "查询该 App 历史发布版本与流转审核状态"),
        ToolItem(name: "asc_create_app_version", category: "版本提审", summary: "为 App 创建待提审的新版本号 (例如 1.2.0)"),
        ToolItem(name: "asc_attach_build_to_version", category: "版本提审", summary: "将已上传验证通过的 IPA 构建包关联至待提审版本"),
        ToolItem(name: "asc_submit_app_for_review", category: "版本提审", summary: "将准备就绪的版本正式提交 Apple 官方审核"),
        ToolItem(name: "asc_get_version_localizations", category: "多语言文案", summary: "获取版本的所有多语言本地化文案与相关链接"),
        ToolItem(name: "asc_update_version_localization", category: "多语言文案", summary: "修改指定语言的应用描述、搜索关键词与更新日志"),
        ToolItem(name: "asc_create_version_localization", category: "多语言文案", summary: "新增目标语言本地化条目 (如 en-US, ja, ko)"),
        ToolItem(name: "asc_delete_version_localization", category: "多语言文案", summary: "删除指定的某语言本地化文案数据"),
        ToolItem(name: "asc_get_app_infos", category: "多语言文案", summary: "获取 App 基础信息容器与当前分类设置"),
        ToolItem(name: "asc_update_app_info_localization", category: "多语言文案", summary: "修改各语言下的应用主名称与副标题"),
        ToolItem(name: "asc_update_app_categories", category: "多语言文案", summary: "配置修改应用在 App Store 中的主分类与次分类"),
        ToolItem(name: "asc_list_screenshot_sets", category: "截图资产", summary: "查询各屏幕尺寸的截图集容器 (6.7寸、6.5寸、iPad等)"),
        ToolItem(name: "asc_create_screenshot_set", category: "截图资产", summary: "创建指定屏幕尺寸的截图集容器"),
        ToolItem(name: "asc_upload_screenshot", category: "截图资产", summary: "读取本地图片并自动分块上传至 Apple CDN 绑定"),
        ToolItem(name: "asc_delete_screenshot", category: "截图资产", summary: "根据截图 ID 删除指定已上传截图资产"),
        ToolItem(name: "asc_get_review_detail", category: "审核与构建", summary: "查看提审辅助信息及审核员登录凭证与备注"),
        ToolItem(name: "asc_update_review_detail", category: "审核与构建", summary: "更新提审演示账号、密码与审核员操作留言"),
        ToolItem(name: "asc_list_builds", category: "审核与构建", summary: "查询 Xcode / CI 上传的构建包 (IPA) 处理状态"),
        ToolItem(name: "asc_get_submission_status", category: "审核与构建", summary: "查询当前版本的提审流转进度与官方审核状态"),
        ToolItem(name: "asc_list_customer_reviews", category: "评分评价", summary: "获取 App Store 各地区用户的星级评分与文字评价"),
        ToolItem(name: "asc_respond_to_customer_review", category: "评分评价", summary: "以开发者官方身份公开发表对用户评价的回复")
    ]

    private var filteredTools: [ToolItem] = []

    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 820, height: 660),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "使用说明 - App Store Connect MCP"
        window.minSize = NSSize(width: 760, height: 560)
        window.center()
        window.isReleasedWhenClosed = false
        window.backgroundColor = NSColor(white: 0.98, alpha: 1.0)

        self.init(window: window)
        filteredTools = allTools
        setupUI()
    }

    private func setupUI() {
        guard let contentView = window?.contentView else { return }

        let rootContainer = NSView(frame: contentView.bounds)
        rootContainer.autoresizingMask = [.width, .height]
        contentView.addSubview(rootContainer)

        // 1. Header Bar
        let headerView = NSView(frame: NSRect(x: 28, y: contentView.bounds.height - 70, width: contentView.bounds.width - 56, height: 56))
        headerView.autoresizingMask = [.width, .minYMargin]
        rootContainer.addSubview(headerView)

        let logoView = NSImageView(frame: NSRect(x: 0, y: 6, width: 42, height: 42))
        logoView.image = SVGIcons.brandLogo
        headerView.addSubview(logoView)

        let titleLabel = NSTextField(labelWithString: "App Store Connect MCP")
        titleLabel.font = NSFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = NSColor(white: 0.11, alpha: 1.0)
        titleLabel.frame = NSRect(x: 52, y: 24, width: 340, height: 22)
        headerView.addSubview(titleLabel)

        let subtitleLabel = NSTextField(labelWithString: "本地原生状态栏应用 · 一键为 Claude、Cursor 与 Windsurf 赋能 24 项商店自动化")
        subtitleLabel.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        subtitleLabel.textColor = NSColor(white: 0.52, alpha: 1.0)
        subtitleLabel.frame = NSRect(x: 52, y: 6, width: 440, height: 16)
        headerView.addSubview(subtitleLabel)

        // Top Right Action Buttons
        let openConfigBtn = NSButton(title: "商店配置...", target: self, action: #selector(openConfigWindowAction))
        openConfigBtn.bezelStyle = .rounded
        openConfigBtn.font = NSFont.systemFont(ofSize: 11.5, weight: .medium)
        openConfigBtn.image = SVGIcons.gear
        openConfigBtn.imagePosition = .imageLeading
        openConfigBtn.frame = NSRect(x: headerView.bounds.width - 240, y: 12, width: 104, height: 28)
        openConfigBtn.autoresizingMask = [.minXMargin]
        headerView.addSubview(openConfigBtn)

        let openWebBtn = NSButton(title: "开发者后台 ↗", target: self, action: #selector(openAppleDevPortal))
        openWebBtn.bezelStyle = .rounded
        openWebBtn.font = NSFont.systemFont(ofSize: 11.5, weight: .medium)
        openWebBtn.image = SVGIcons.externalLink
        openWebBtn.imagePosition = .imageTrailing
        openWebBtn.frame = NSRect(x: headerView.bounds.width - 130, y: 12, width: 130, height: 28)
        openWebBtn.autoresizingMask = [.minXMargin]
        headerView.addSubview(openWebBtn)

        let headerDivider = NSBox(frame: NSRect(x: 28, y: contentView.bounds.height - 78, width: contentView.bounds.width - 56, height: 1))
        headerDivider.autoresizingMask = [.width, .minYMargin]
        headerDivider.boxType = .separator
        rootContainer.addSubview(headerDivider)

        // 2. Interactive Navigation Tabs (Segmented Control)
        segmentControl = NSSegmentedControl(
            labels: ["凭证准备", "客户端接入", "24 项工具箱"],
            trackingMode: .selectOne,
            target: self,
            action: #selector(segmentChanged)
        )
        segmentControl.setImage(SVGIcons.key, forSegment: 0)
        segmentControl.setImage(SVGIcons.terminal, forSegment: 1)
        segmentControl.setImage(SVGIcons.tools, forSegment: 2)
        segmentControl.segmentStyle = .texturedRounded
        segmentControl.selectedSegment = 0
        segmentControl.font = NSFont.systemFont(ofSize: 12, weight: .medium)
        segmentControl.frame = NSRect(x: 28, y: contentView.bounds.height - 116, width: contentView.bounds.width - 56, height: 28)
        segmentControl.autoresizingMask = [.width, .minYMargin]
        rootContainer.addSubview(segmentControl)

        // 3. Dynamic Content Container
        contentContainer = NSView(frame: NSRect(x: 28, y: 18, width: contentView.bounds.width - 56, height: contentView.bounds.height - 144))
        contentContainer.autoresizingMask = [.width, .height]
        rootContainer.addSubview(contentContainer)

        setupCredentialsView()
        setupClientsView()
        setupToolsView()

        showTab(0)
    }

    // MARK: - Tab Switching
    @objc private func segmentChanged() {
        showTab(segmentControl.selectedSegment)
    }

    private func showTab(_ index: Int) {
        credentialsView.isHidden = (index != 0)
        clientsView.isHidden = (index != 1)
        toolsView.isHidden = (index != 2)
    }

    // MARK: - Tab 1: Credentials View (Clean 3 Cards)
    private func setupCredentialsView() {
        credentialsView = NSView(frame: contentContainer.bounds)
        credentialsView.autoresizingMask = [.width, .height]
        contentContainer.addSubview(credentialsView)

        let cardWidth = credentialsView.bounds.width
        let cardHeight: CGFloat = 138
        let spacing: CGFloat = 14

        // Card 1: 登录与创建密钥
        let card1 = createCardView(frame: NSRect(x: 0, y: credentialsView.bounds.height - cardHeight, width: cardWidth, height: cardHeight))
        card1.autoresizingMask = [.width, .minYMargin]
        credentialsView.addSubview(card1)

        let card1Title = NSTextField(labelWithString: "第一步：在 Apple 开发者后台创建 API 密钥")
        card1Title.font = NSFont.systemFont(ofSize: 13.5, weight: .bold)
        card1Title.textColor = NSColor(white: 0.11, alpha: 1.0)
        card1Title.frame = NSRect(x: 18, y: cardHeight - 34, width: cardWidth - 180, height: 20)
        card1.addSubview(card1Title)

        let card1WebBtn = NSButton(title: "打开后台 ↗", target: self, action: #selector(openAppleDevPortal))
        card1WebBtn.bezelStyle = .rounded
        card1WebBtn.font = NSFont.systemFont(ofSize: 11)
        card1WebBtn.image = SVGIcons.externalLink
        card1WebBtn.imagePosition = .imageTrailing
        card1WebBtn.frame = NSRect(x: cardWidth - 120, y: cardHeight - 38, width: 104, height: 26)
        card1WebBtn.autoresizingMask = [.minXMargin]
        card1.addSubview(card1WebBtn)

        let card1Desc = NSTextField(labelWithString: "1. 浏览器访问 https://appstoreconnect.apple.com 并登录管理员账号。\n2. 点击顶部导航「用户与访问」，切换到「集成」或「密钥」标签页 (App Store Connect API)。\n3. 点击「+」新建密钥，名称可填「mcp-server」或任意名称。")
        card1Desc.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        card1Desc.textColor = NSColor(white: 0.22, alpha: 1.0)
        card1Desc.frame = NSRect(x: 18, y: 16, width: cardWidth - 36, height: 72)
        card1.addSubview(card1Desc)

        // Card 2: 关键权限说明 (高亮 App 管理与 Admin)
        let card2Y = credentialsView.bounds.height - (cardHeight * 2 + spacing)
        let card2 = createCardView(frame: NSRect(x: 0, y: card2Y, width: cardWidth, height: cardHeight))
        card2.autoresizingMask = [.width, .minYMargin]
        credentialsView.addSubview(card2)

        let card2Title = NSTextField(labelWithString: "第二步：正确选择访问权限等级（至关重要）")
        card2Title.font = NSFont.systemFont(ofSize: 13.5, weight: .bold)
        card2Title.textColor = NSColor(white: 0.11, alpha: 1.0)
        card2Title.frame = NSRect(x: 18, y: cardHeight - 34, width: cardWidth - 36, height: 20)
        card2.addSubview(card2Title)

        let card2Desc = NSTextField(labelWithString: "• 推荐权限：访问权限请选择「App 管理 (App Manager)」或「管理 (Admin)」。\n• 权限警告：切勿选择「开发人员 (Developer)」，该权限无权编辑应用公开文案、关键词与发起提审！")
        card2Desc.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        card2Desc.textColor = NSColor(white: 0.22, alpha: 1.0)
        card2Desc.frame = NSRect(x: 18, y: cardHeight - 84, width: cardWidth - 36, height: 44)
        card2.addSubview(card2Desc)

        // Card 3: 复制三要素与保存
        let card3Y = credentialsView.bounds.height - (cardHeight * 3 + spacing * 2)
        let card3 = createCardView(frame: NSRect(x: 0, y: card3Y, width: cardWidth, height: cardHeight))
        card3.autoresizingMask = [.width, .minYMargin]
        credentialsView.addSubview(card3)

        let card3Title = NSTextField(labelWithString: "第三步：获取凭证三要素并录入本地配置")
        card3Title.font = NSFont.systemFont(ofSize: 13.5, weight: .bold)
        card3Title.textColor = NSColor(white: 0.11, alpha: 1.0)
        card3Title.frame = NSRect(x: 18, y: cardHeight - 34, width: cardWidth - 180, height: 20)
        card3.addSubview(card3Title)

        let openConfigBtn2 = NSButton(title: "打开商店配置 ↗", target: self, action: #selector(openConfigWindowAction))
        openConfigBtn2.bezelStyle = .rounded
        openConfigBtn2.font = NSFont.systemFont(ofSize: 11)
        openConfigBtn2.image = SVGIcons.gear
        openConfigBtn2.imagePosition = .imageLeading
        openConfigBtn2.frame = NSRect(x: cardWidth - 140, y: cardHeight - 38, width: 124, height: 26)
        openConfigBtn2.autoresizingMask = [.minXMargin]
        card3.addSubview(openConfigBtn2)

        let card3Desc = NSTextField(labelWithString: "1. 在密钥页面顶部复制「Issuer ID」(UUID 格式)，在列表行复制「Key ID」(10位字符串)。\n2. 下载 AuthKey_XXXXXXXXXX.p8 私钥文件（Apple 仅允许下载一次，请妥善保存）。\n3. 点击上方按钮录入这三项信息，点击「测试连接」验证通过后保存即可。")
        card3Desc.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        card3Desc.textColor = NSColor(white: 0.22, alpha: 1.0)
        card3Desc.frame = NSRect(x: 18, y: 38, width: cardWidth - 36, height: 56)
        card3.addSubview(card3Desc)
    }

    // MARK: - Tab 2: Clients Integration View
    private func setupClientsView() {
        clientsView = NSView(frame: contentContainer.bounds)
        clientsView.autoresizingMask = [.width, .height]
        contentContainer.addSubview(clientsView)

        let cardWidth = (clientsView.bounds.width - 16) / 2
        let cardHeight = clientsView.bounds.height - 4

        // Left Card: Stdio (Recommended)
        let leftCard = createCardView(frame: NSRect(x: 0, y: 0, width: cardWidth, height: cardHeight))
        leftCard.autoresizingMask = [.width, .height, .maxXMargin]
        clientsView.addSubview(leftCard)

        let stdioHeader = NSTextField(labelWithString: "方式一：Stdio 本地进程模式 (推荐)")
        stdioHeader.font = NSFont.systemFont(ofSize: 13.5, weight: .bold)
        stdioHeader.textColor = NSColor(white: 0.11, alpha: 1.0)
        stdioHeader.frame = NSRect(x: 18, y: cardHeight - 34, width: cardWidth - 36, height: 20)
        leftCard.addSubview(stdioHeader)

        let stdioSub = NSTextField(labelWithString: "适用: Claude Desktop、Windsurf 客户端直连\n特点: 零网络开销 · 客户端自动按需拉起 · 纯本机极速响应")
        stdioSub.font = NSFont.systemFont(ofSize: 11.5, weight: .regular)
        stdioSub.textColor = NSColor(white: 0.45, alpha: 1.0)
        stdioSub.frame = NSRect(x: 18, y: cardHeight - 74, width: cardWidth - 36, height: 32)
        leftCard.addSubview(stdioSub)

        let stdioCode = """
        {
          "mcpServers": {
            "appstore-connect": {
              "command": "/绝对路径/appstore-mcp"
            }
          }
        }
        """
        let stdioCodeBox = createCodeBox(code: stdioCode, frame: NSRect(x: 18, y: 88, width: cardWidth - 36, height: cardHeight - 174))
        stdioCodeBox.autoresizingMask = [.width, .height]
        leftCard.addSubview(stdioCodeBox)

        let injectClaudeBtn = NSButton(title: "一键注入到 Claude Desktop", target: self, action: #selector(injectToClaude(_:)))
        injectClaudeBtn.bezelStyle = .rounded
        injectClaudeBtn.font = NSFont.systemFont(ofSize: 12, weight: .medium)
        injectClaudeBtn.image = SVGIcons.terminal
        injectClaudeBtn.imagePosition = .imageLeading
        injectClaudeBtn.frame = NSRect(x: 18, y: 38, width: cardWidth - 36, height: 32)
        injectClaudeBtn.autoresizingMask = [.width, .maxYMargin]
        leftCard.addSubview(injectClaudeBtn)

        // Right Card: SSE (Network / Background Service)
        let rightCard = createCardView(frame: NSRect(x: cardWidth + 16, y: 0, width: cardWidth, height: cardHeight))
        rightCard.autoresizingMask = [.width, .height, .minXMargin]
        clientsView.addSubview(rightCard)

        let sseHeader = NSTextField(labelWithString: "方式二：SSE 远程/本地服务模式")
        sseHeader.font = NSFont.systemFont(ofSize: 13.5, weight: .bold)
        sseHeader.textColor = NSColor(white: 0.11, alpha: 1.0)
        sseHeader.frame = NSRect(x: 18, y: cardHeight - 34, width: cardWidth - 36, height: 20)
        rightCard.addSubview(sseHeader)

        let sseSub = NSTextField(labelWithString: "适用: Cursor MCP、各类 Web 前端或外部网络智能体\n特点: 本应用常驻后台提供 HTTP/SSE (自动处理状态流转)")
        sseSub.font = NSFont.systemFont(ofSize: 11.5, weight: .regular)
        sseSub.textColor = NSColor(white: 0.45, alpha: 1.0)
        sseSub.frame = NSRect(x: 18, y: cardHeight - 74, width: cardWidth - 36, height: 32)
        rightCard.addSubview(sseSub)

        let sseCode = """
        {
          "mcpServers": {
            "appstore-connect": {
              "url": "http://127.0.0.1:18200/sse"
            }
          }
        }
        """
        let sseCodeBox = createCodeBox(code: sseCode, frame: NSRect(x: 18, y: 88, width: cardWidth - 36, height: cardHeight - 174))
        sseCodeBox.autoresizingMask = [.width, .height]
        rightCard.addSubview(sseCodeBox)

        let injectCursorBtn = NSButton(title: "一键注入到 Cursor", target: self, action: #selector(injectToCursor(_:)))
        injectCursorBtn.bezelStyle = .rounded
        injectCursorBtn.font = NSFont.systemFont(ofSize: 12, weight: .medium)
        injectCursorBtn.image = SVGIcons.network
        injectCursorBtn.imagePosition = .imageLeading
        injectCursorBtn.frame = NSRect(x: 18, y: 38, width: cardWidth - 36, height: 32)
        injectCursorBtn.autoresizingMask = [.width, .maxYMargin]
        rightCard.addSubview(injectCursorBtn)
    }

    // MARK: - Tab 3: 24 Tools Matrix (Interactive Search & Category Tabs)
    private func setupToolsView() {
        toolsView = NSView(frame: contentContainer.bounds)
        toolsView.autoresizingMask = [.width, .height]
        contentContainer.addSubview(toolsView)

        let width = toolsView.bounds.width

        // Top Search Bar & Category Filter
        let filterBar = NSView(frame: NSRect(x: 0, y: toolsView.bounds.height - 38, width: width, height: 38))
        filterBar.autoresizingMask = [.width, .minYMargin]
        toolsView.addSubview(filterBar)

        searchField = NSSearchField(frame: NSRect(x: 0, y: 4, width: 250, height: 28))
        searchField.placeholderString = "搜索工具或功能 (如: 提审, 截图, 文案...)"
        searchField.font = NSFont.systemFont(ofSize: 12)
        searchField.delegate = self
        searchField.target = self
        searchField.action = #selector(onSearchChanged)
        filterBar.addSubview(searchField)

        categorySegment = NSSegmentedControl(
            labels: ["全部 (24)", "版本提审", "多语言文案", "截图资产", "审核构建", "评分评价", "连通性"],
            trackingMode: .selectOne,
            target: self,
            action: #selector(onCategoryChanged)
        )
        categorySegment.segmentStyle = .roundRect
        categorySegment.selectedSegment = 0
        categorySegment.font = NSFont.systemFont(ofSize: 11, weight: .medium)
        categorySegment.frame = NSRect(x: 260, y: 5, width: width - 380, height: 26)
        categorySegment.autoresizingMask = [.width]
        filterBar.addSubview(categorySegment)

        toolsCountLabel = NSTextField(labelWithString: "共 24 项")
        toolsCountLabel.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        toolsCountLabel.textColor = NSColor(white: 0.52, alpha: 1.0)
        toolsCountLabel.alignment = .right
        toolsCountLabel.frame = NSRect(x: width - 110, y: 10, width: 110, height: 16)
        toolsCountLabel.autoresizingMask = [.minXMargin]
        filterBar.addSubview(toolsCountLabel)

        // Scrollable TableView for Tools
        let scroll = NSScrollView(frame: NSRect(x: 0, y: 0, width: width, height: toolsView.bounds.height - 46))
        scroll.autoresizingMask = [.width, .height]
        scroll.hasVerticalScroller = true
        scroll.borderType = .bezelBorder

        tableView = NSTableView(frame: scroll.contentView.bounds)
        tableView.autoresizingMask = [.width, .height]
        tableView.headerView = nil
        tableView.rowHeight = 44
        tableView.backgroundColor = NSColor(white: 0.99, alpha: 1.0)
        tableView.intercellSpacing = NSSize(width: 0, height: 6)

        let col = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("ToolColumn"))
        col.width = width - 24
        tableView.addTableColumn(col)

        tableView.dataSource = self
        tableView.delegate = self
        scroll.documentView = tableView
        toolsView.addSubview(scroll)

        // Empty state label
        emptyStateLabel = NSTextField(labelWithString: "未找到与关键词匹配的工具，请尝试其他搜索词")
        emptyStateLabel.font = NSFont.systemFont(ofSize: 13, weight: .medium)
        emptyStateLabel.textColor = NSColor(white: 0.52, alpha: 1.0)
        emptyStateLabel.alignment = .center
        emptyStateLabel.frame = NSRect(x: 0, y: (toolsView.bounds.height - 46) / 2, width: width, height: 24)
        emptyStateLabel.autoresizingMask = [.width, .minYMargin, .maxYMargin]
        emptyStateLabel.isHidden = true
        toolsView.addSubview(emptyStateLabel)
    }

    // MARK: - TableView DataSource & Delegate
    func numberOfRows(in tableView: NSTableView) -> Int {
        return filteredTools.count
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        guard row < filteredTools.count else { return nil }
        let tool = filteredTools[row]

        let cellIdentifier = NSUserInterfaceItemIdentifier("ToolRowCell")
        var cellView = tableView.makeView(withIdentifier: cellIdentifier, owner: self) as? ToolRowCellView
        if cellView == nil {
            cellView = ToolRowCellView(frame: NSRect(x: 0, y: 0, width: tableView.bounds.width, height: 64))
            cellView?.identifier = cellIdentifier
        }

        cellView?.configure(tool: tool)
        return cellView
    }

    // MARK: - Search & Category Filter Logic
    @objc private func onSearchChanged() {
        filterTools()
    }

    func controlTextDidChange(_ obj: Notification) {
        filterTools()
    }

    @objc private func onCategoryChanged() {
        filterTools()
    }

    private func filterTools() {
        let query = searchField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let catIndex = categorySegment.selectedSegment

        let selectedCategory: String?
        switch catIndex {
        case 1: selectedCategory = "版本提审"
        case 2: selectedCategory = "多语言文案"
        case 3: selectedCategory = "截图资产"
        case 4: selectedCategory = "审核与构建"
        case 5: selectedCategory = "评分评价"
        case 6: selectedCategory = "连通性"
        default: selectedCategory = nil
        }

        filteredTools = allTools.filter { tool in
            let matchCat = (selectedCategory == nil) || (tool.category == selectedCategory)
            if !matchCat { return false }

            if query.isEmpty { return true }
            return tool.name.lowercased().contains(query) ||
                   tool.summary.lowercased().contains(query) ||
                   tool.category.lowercased().contains(query)
        }

        tableView.reloadData()
        emptyStateLabel.isHidden = !filteredTools.isEmpty
        toolsCountLabel.stringValue = "共 \(filteredTools.count) / 24 项"
    }

    // MARK: - Helper UI Builders
    private func createCardView(frame: NSRect) -> NSView {
        let card = NSView(frame: frame)
        card.wantsLayer = true
        card.layer?.backgroundColor = NSColor.white.cgColor
        card.layer?.borderColor = NSColor(white: 0.88, alpha: 1.0).cgColor
        card.layer?.borderWidth = 0.8
        card.layer?.cornerRadius = 8.0
        return card
    }

    private func createCodeBox(code: String, frame: NSRect) -> NSScrollView {
        let scroll = NSScrollView(frame: frame)
        scroll.hasVerticalScroller = true
        scroll.borderType = .lineBorder

        let textView = NSTextView(frame: scroll.contentView.bounds)
        textView.autoresizingMask = [.width, .height]
        textView.isEditable = false
        textView.isSelectable = true
        textView.font = NSFont.monospacedSystemFont(ofSize: 11.5, weight: .regular)
        textView.textColor = NSColor(white: 0.15, alpha: 1.0)
        textView.backgroundColor = NSColor(white: 0.97, alpha: 1.0)
        textView.textContainerInset = NSSize(width: 12, height: 12)
        textView.string = code
        scroll.documentView = textView
        return scroll
    }

    // MARK: - In-place Feedback Copy Handlers (Zero Annoying Modals)
    @objc private func injectToClaude(_ sender: NSButton) {
        let result = ClientInjector.shared.injectToClaude()
        if result.success {
            showButtonSuccessFeedback(sender, originalTitle: "一键注入到 Claude Desktop", originalImage: SVGIcons.terminal)
            showNotification(title: "成功写入配置", message: result.message)
        } else {
            showNotification(title: "写入失败", message: result.message)
        }
    }

    @objc private func injectToCursor(_ sender: NSButton) {
        let result = ClientInjector.shared.injectToCursor()
        if result.success {
            showButtonSuccessFeedback(sender, originalTitle: "一键注入到 Cursor", originalImage: SVGIcons.network)
            showNotification(title: "成功写入配置", message: result.message)
        } else {
            showNotification(title: "写入失败", message: result.message)
        }
    }

    private func showButtonSuccessFeedback(_ button: NSButton, originalTitle: String, originalImage: NSImage) {
        button.title = "已成功 ✓"
        button.image = SVGIcons.check
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak button] in
            button?.title = originalTitle
            button?.image = originalImage
        }
    }

    private func showNotification(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .informational
        alert.addButton(withTitle: "好的")
        if let win = window {
            alert.beginSheetModal(for: win, completionHandler: nil)
        } else {
            alert.runModal()
        }
    }

    @objc private func openAppleDevPortal() {
        if let url = URL(string: "https://appstoreconnect.apple.com/access/api") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func openConfigWindowAction() {
        NotificationCenter.default.post(name: NSNotification.Name("OpenConfigWindow"), object: nil)
    }
}

// MARK: - Interactive Custom Row Cell View for Tool Matrix
class ToolRowCellView: NSTableCellView {
    private var cardView: NSView!
    private var nameLabel: NSTextField!
    private var categoryBadge: NSTextField!
    private var summaryLabel: NSTextField!
    private var copyBtn: NSButton!
    private var currentToolName: String = ""

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    private func setupCell() {
        cardView = NSView(frame: NSRect(x: 2, y: 1, width: bounds.width - 4, height: bounds.height - 2))
        cardView.autoresizingMask = [.width, .height]
        cardView.wantsLayer = true
        cardView.layer?.backgroundColor = NSColor.white.cgColor
        cardView.layer?.borderColor = NSColor(white: 0.90, alpha: 1.0).cgColor
        cardView.layer?.borderWidth = 0.75
        cardView.layer?.cornerRadius = 6.0
        addSubview(cardView)

        let centerY = (bounds.height - 2 - 18) / 2

        // Tool Name
        nameLabel = NSTextField(labelWithString: "")
        nameLabel.font = NSFont.monospacedSystemFont(ofSize: 12.5, weight: .bold)
        nameLabel.textColor = NSColor(white: 0.11, alpha: 1.0)
        nameLabel.frame = NSRect(x: 14, y: centerY, width: 280, height: 18)
        cardView.addSubview(nameLabel)

        // Category Badge
        categoryBadge = NSTextField(labelWithString: "")
        categoryBadge.font = NSFont.systemFont(ofSize: 10, weight: .medium)
        categoryBadge.textColor = NSColor(white: 0.35, alpha: 1.0)
        categoryBadge.alignment = .center
        categoryBadge.wantsLayer = true
        categoryBadge.layer?.backgroundColor = NSColor(white: 0.94, alpha: 1.0).cgColor
        categoryBadge.layer?.cornerRadius = 4.0
        categoryBadge.frame = NSRect(x: 300, y: centerY, width: 72, height: 18)
        cardView.addSubview(categoryBadge)

        // Summary Description
        summaryLabel = NSTextField(labelWithString: "")
        summaryLabel.font = NSFont.systemFont(ofSize: 11.5, weight: .regular)
        summaryLabel.textColor = NSColor(white: 0.22, alpha: 1.0)
        summaryLabel.frame = NSRect(x: 382, y: centerY, width: cardView.bounds.width - 470, height: 18)
        summaryLabel.autoresizingMask = [.width]
        cardView.addSubview(summaryLabel)

        // Copy Tool Name Button
        copyBtn = NSButton(title: "复制", target: self, action: #selector(copyAction))
        copyBtn.bezelStyle = .rounded
        copyBtn.font = NSFont.systemFont(ofSize: 11)
        copyBtn.frame = NSRect(x: cardView.bounds.width - 78, y: (bounds.height - 2 - 26) / 2, width: 66, height: 26)
        copyBtn.autoresizingMask = [.minXMargin]
        cardView.addSubview(copyBtn)
    }

    func configure(tool: ToolItem) {
        currentToolName = tool.name
        nameLabel.stringValue = tool.name
        categoryBadge.stringValue = tool.category
        summaryLabel.stringValue = tool.summary
        copyBtn.title = "复制"
        copyBtn.image = nil
    }

    @objc private func copyAction() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(currentToolName, forType: .string)

        copyBtn.title = "已复制 ✓"
        copyBtn.image = SVGIcons.check
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.copyBtn.title = "复制"
            self?.copyBtn.image = nil
        }
    }
}
