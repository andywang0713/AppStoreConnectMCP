import Cocoa

class ConfigWindowController: NSWindowController {
    private var issuerField: NSTextField!
    private var keyIdField: NSTextField!
    private var keyPathLabel: NSTextField!
    private var keyTextView: NSTextView!
    private var keyTextScroll: NSScrollView!
    private var toggleKeyTextBtn: NSButton!
    private var portField: NSTextField!
    private var statusBox: NSView!
    private var statusLabel: NSTextField!
    private var progressIndicator: NSProgressIndicator!

    private var privateKeyContent: String = ""
    private var privateKeyPath: String = ""

    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 580, height: 620),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "商店配置 - App Store Connect MCP"
        window.center()
        window.isReleasedWhenClosed = false
        window.backgroundColor = NSColor(white: 0.98, alpha: 1.0)

        self.init(window: window)
        setupUI()
        loadCurrentConfig()
    }

    private func setupUI() {
        guard let contentView = window?.contentView else { return }

        let container = NSView(frame: contentView.bounds)
        container.autoresizingMask = [.width, .height]
        contentView.addSubview(container)

        // 1. Brand Icon Header
        let logoImageView = NSImageView(frame: NSRect(x: 28, y: 552, width: 42, height: 42))
        logoImageView.image = SVGIcons.brandLogo
        container.addSubview(logoImageView)

        let titleLabel = NSTextField(labelWithString: "App Store Connect 商店配置")
        titleLabel.font = NSFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = NSColor(white: 0.11, alpha: 1.0)
        titleLabel.frame = NSRect(x: 80, y: 572, width: 340, height: 22)
        container.addSubview(titleLabel)

        let subtitleLabel = NSTextField(labelWithString: "本地安全存储 · 仅保存在 ~/.appstoreconnect/ · 支持 Stdio 与 SSE")
        subtitleLabel.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        subtitleLabel.textColor = NSColor(white: 0.52, alpha: 1.0)
        subtitleLabel.frame = NSRect(x: 80, y: 554, width: 360, height: 16)
        container.addSubview(subtitleLabel)

        // Top Right: Direct Portal Link Button
        let portalBtn = NSButton(title: "生成 API 密钥 ↗", target: self, action: #selector(openPortal))
        portalBtn.bezelStyle = .rounded
        portalBtn.font = NSFont.systemFont(ofSize: 11.5, weight: .medium)
        portalBtn.image = SVGIcons.externalLink
        portalBtn.imagePosition = .imageTrailing
        portalBtn.frame = NSRect(x: 432, y: 558, width: 120, height: 28)
        container.addSubview(portalBtn)

        let divider = NSBox(frame: NSRect(x: 28, y: 538, width: 524, height: 1))
        divider.boxType = .separator
        container.addSubview(divider)

        // 2. Form Card Container (Clean Minimalist White Card)
        let formCard = NSView(frame: NSRect(x: 28, y: 84, width: 524, height: 442))
        formCard.wantsLayer = true
        formCard.layer?.backgroundColor = NSColor.white.cgColor
        formCard.layer?.borderColor = NSColor(white: 0.88, alpha: 1.0).cgColor
        formCard.layer?.borderWidth = 0.8
        formCard.layer?.cornerRadius = 8.0
        container.addSubview(formCard)

        // Field 1: Issuer ID
        let issuerTitle = NSTextField(labelWithString: "Issuer ID")
        issuerTitle.font = NSFont.systemFont(ofSize: 12.5, weight: .semibold)
        issuerTitle.textColor = NSColor(white: 0.11, alpha: 1.0)
        issuerTitle.frame = NSRect(x: 18, y: 406, width: 488, height: 18)
        formCard.addSubview(issuerTitle)

        issuerField = NSTextField(frame: NSRect(x: 18, y: 374, width: 488, height: 26))
        issuerField.placeholderString = "例如: 57246542-96fe-1a63-e053-0824d011072a"
        issuerField.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        formCard.addSubview(issuerField)

        // Field 2: Key ID
        let keyIdTitle = NSTextField(labelWithString: "Key ID")
        keyIdTitle.font = NSFont.systemFont(ofSize: 12.5, weight: .semibold)
        keyIdTitle.textColor = NSColor(white: 0.11, alpha: 1.0)
        keyIdTitle.frame = NSRect(x: 18, y: 334, width: 488, height: 18)
        formCard.addSubview(keyIdTitle)

        keyIdField = NSTextField(frame: NSRect(x: 18, y: 302, width: 488, height: 26))
        keyIdField.placeholderString = "例如: 2X9R427KGK"
        keyIdField.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        formCard.addSubview(keyIdField)

        // Field 3: Private Key (.p8)
        let keyTitle = NSTextField(labelWithString: "AuthKey 私钥文件 (.p8)")
        keyTitle.font = NSFont.systemFont(ofSize: 12.5, weight: .semibold)
        keyTitle.textColor = NSColor(white: 0.11, alpha: 1.0)
        keyTitle.frame = NSRect(x: 18, y: 262, width: 300, height: 18)
        formCard.addSubview(keyTitle)

        let chooseFileBtn = NSButton(title: "选取 .p8 文件...", target: self, action: #selector(chooseKeyFile))
        chooseFileBtn.bezelStyle = .rounded
        chooseFileBtn.font = NSFont.systemFont(ofSize: 11.5)
        chooseFileBtn.image = SVGIcons.key
        chooseFileBtn.imagePosition = .imageLeading
        chooseFileBtn.frame = NSRect(x: 372, y: 258, width: 134, height: 26)
        formCard.addSubview(chooseFileBtn)

        keyPathLabel = NSTextField(labelWithString: "可点击右上方按钮选择，或在下方直接粘贴私钥内容")
        keyPathLabel.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        keyPathLabel.textColor = NSColor(white: 0.52, alpha: 1.0)
        keyPathLabel.frame = NSRect(x: 18, y: 240, width: 488, height: 16)
        formCard.addSubview(keyPathLabel)

        // Scrollable text area for .p8 key content
        keyTextScroll = NSScrollView(frame: NSRect(x: 18, y: 92, width: 488, height: 142))
        keyTextScroll.hasVerticalScroller = true
        keyTextScroll.borderType = .lineBorder

        keyTextView = NSTextView(frame: keyTextScroll.contentView.bounds)
        keyTextView.autoresizingMask = [.width, .height]
        keyTextView.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .regular)
        keyTextView.isAutomaticQuoteSubstitutionEnabled = false
        keyTextView.isAutomaticDashSubstitutionEnabled = false
        keyTextView.backgroundColor = NSColor(white: 0.98, alpha: 1.0)
        keyTextView.textContainerInset = NSSize(width: 8, height: 8)
        keyTextScroll.documentView = keyTextView
        formCard.addSubview(keyTextScroll)

        // Field 4: Port setting
        let portTitle = NSTextField(labelWithString: "本地服务端口 (SSE)")
        portTitle.font = NSFont.systemFont(ofSize: 12.5, weight: .semibold)
        portTitle.textColor = NSColor(white: 0.11, alpha: 1.0)
        portTitle.frame = NSRect(x: 18, y: 38, width: 220, height: 18)
        formCard.addSubview(portTitle)

        portField = NSTextField(frame: NSRect(x: 406, y: 34, width: 100, height: 26))
        portField.stringValue = "18200"
        portField.alignment = .center
        portField.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        formCard.addSubview(portField)

        // 3. Status Bar Box
        statusBox = NSView(frame: NSRect(x: 28, y: 52, width: 524, height: 24))
        container.addSubview(statusBox)

        progressIndicator = NSProgressIndicator(frame: NSRect(x: 0, y: 4, width: 16, height: 16))
        progressIndicator.style = .spinning
        progressIndicator.isDisplayedWhenStopped = false
        statusBox.addSubview(progressIndicator)

        statusLabel = NSTextField(labelWithString: "")
        statusLabel.font = NSFont.systemFont(ofSize: 11.5, weight: .medium)
        statusLabel.frame = NSRect(x: 24, y: 2, width: 500, height: 20)
        statusBox.addSubview(statusLabel)

        // 4. Bottom Action Buttons
        let testBtn = NSButton(title: "测试连接", target: self, action: #selector(testConnection))
        testBtn.bezelStyle = .rounded
        testBtn.font = NSFont.systemFont(ofSize: 12)
        testBtn.frame = NSRect(x: 24, y: 14, width: 100, height: 32)
        container.addSubview(testBtn)

        let cancelBtn = NSButton(title: "取消", target: self, action: #selector(cancelAction))
        cancelBtn.bezelStyle = .rounded
        cancelBtn.font = NSFont.systemFont(ofSize: 12)
        cancelBtn.frame = NSRect(x: 362, y: 14, width: 88, height: 32)
        container.addSubview(cancelBtn)

        let saveBtn = NSButton(title: "保存并应用", target: self, action: #selector(saveAction))
        saveBtn.bezelStyle = .rounded
        saveBtn.font = NSFont.systemFont(ofSize: 12, weight: .semibold)
        saveBtn.keyEquivalent = "\r"
        saveBtn.frame = NSRect(x: 452, y: 14, width: 104, height: 32)
        container.addSubview(saveBtn)
    }

    private func loadCurrentConfig() {
        let config = ConfigManager.shared.loadConfig()
        issuerField.stringValue = config.issuerId
        keyIdField.stringValue = config.keyId
        portField.stringValue = String(config.port > 0 ? config.port : 18200)

        privateKeyContent = config.privateKey
        privateKeyPath = config.privateKeyPath

        if !config.privateKeyPath.isEmpty {
            keyPathLabel.stringValue = "已导入本地密钥 \(config.privateKeyPath)"
        }
        if !config.privateKey.isEmpty {
            keyTextView.string = config.privateKey
        }
    }

    @objc private func openPortal() {
        if let url = URL(string: "https://appstoreconnect.apple.com/access/api") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func chooseKeyFile() {
        let panel = NSOpenPanel()
        panel.title = "选择 App Store Connect .p8 密钥文件"
        panel.allowedContentTypes = []
        panel.allowsOtherFileTypes = true
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false

        panel.beginSheetModal(for: window!) { [weak self] response in
            guard let self = self, response == .OK, let url = panel.url else { return }

            self.privateKeyPath = url.path
            self.keyPathLabel.stringValue = "已选择文件 \(url.lastPathComponent)"

            if let content = try? String(contentsOf: url, encoding: .utf8) {
                self.privateKeyContent = content
                self.keyTextView.string = content

                // Auto-detect Key ID from filename if AuthKey_XXXXXXXXXX.p8
                let filename = url.lastPathComponent
                if filename.hasPrefix("AuthKey_") && filename.hasSuffix(".p8") {
                    let extracted = filename.replacingOccurrences(of: "AuthKey_", with: "").replacingOccurrences(of: ".p8", with: "")
                    if self.keyIdField.stringValue.isEmpty {
                        self.keyIdField.stringValue = extracted
                    }
                }
            }
        }
    }

    @objc private func testConnection() {
        let issuerId = issuerField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let keyId = keyIdField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let keyContent = keyTextView.string.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !issuerId.isEmpty else {
            showStatus("请填写 Issuer ID", isError: true)
            return
        }
        guard !keyId.isEmpty else {
            showStatus("请填写 Key ID", isError: true)
            return
        }
        guard !keyContent.isEmpty else {
            showStatus("请提供 .p8 私钥文件或内容", isError: true)
            return
        }

        showTestingStatus("正在连接 Apple 官方 API 进行连通性测试...")

        MCPServerManager.shared.testConnection(issuerId: issuerId, keyId: keyId, privateKey: keyContent) { [weak self] success, message in
            DispatchQueue.main.async {
                self?.progressIndicator.stopAnimation(nil)
                if success {
                    self?.showStatus("连接成功！\(message)", isError: false)
                } else {
                    self?.showStatus("验证失败: \(message)", isError: true)
                }
            }
        }
    }

    @objc private func saveAction() {
        let issuerId = issuerField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let keyId = keyIdField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let keyContent = keyTextView.string.trimmingCharacters(in: .whitespacesAndNewlines)
        let port = Int(portField.stringValue) ?? 18200

        let config = AppStoreConfig(
            issuerId: issuerId,
            keyId: keyId,
            privateKey: keyContent,
            privateKeyPath: privateKeyPath,
            port: port
        )

        let success = ConfigManager.shared.saveConfig(config)
        if success {
            showStatus("配置已成功保存！正在重启后台服务...", isError: false)
            MCPServerManager.shared.restart()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                self.window?.close()
            }
        } else {
            showStatus("保存失败，请检查目录权限 (~/.appstoreconnect/)", isError: true)
        }
    }

    @objc private func cancelAction() {
        window?.close()
    }

    private func showTestingStatus(_ msg: String) {
        progressIndicator.startAnimation(nil)
        statusLabel.stringValue = msg
        statusLabel.textColor = NSColor(white: 0.2, alpha: 1.0)
    }

    private func showStatus(_ msg: String, isError: Bool) {
        progressIndicator.stopAnimation(nil)
        statusLabel.stringValue = msg
        statusLabel.textColor = isError ? NSColor.systemRed : NSColor(red: 0.1, green: 0.65, blue: 0.25, alpha: 1.0)
    }
}
