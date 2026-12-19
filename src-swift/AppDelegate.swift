import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var statusMenuItem: NSMenuItem!

    private var configWindowController: ConfigWindowController?
    private var instructionsWindowController: InstructionsWindowController?
    private var logWindowController: LogWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Run as accessory app: no Dock icon, menu bar only
        NSApp.setActivationPolicy(.accessory)

        setupStatusItem()

        // Listen for MCP server status updates
        MCPServerManager.shared.onStatusChanged = { [weak self] isRunning, message in
            self?.updateStatusMenu(isRunning: isRunning, message: message)
        }

        // Auto-start MCP server
        MCPServerManager.shared.start()

        // Notification observers for window routing
        NotificationCenter.default.addObserver(self, selector: #selector(openConfigWindow), name: NSNotification.Name("OpenConfigWindow"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(openInstructionsWindow), name: NSNotification.Name("OpenInstructionsWindow"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(openLogWindow), name: NSNotification.Name("OpenLogWindow"), object: nil)

        // If not configured yet, auto-open configuration window on first launch
        if !ConfigManager.shared.isConfigured() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                self.openConfigWindow()
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        MCPServerManager.shared.stop()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = SVGIcons.menuBarIcon
            button.imagePosition = .imageOnly
            button.toolTip = "App Store Connect MCP"
        }

        let menu = NSMenu()
        menu.autoenablesItems = false

        // 1. Status Header Item (Header with dot and subtitle)
        statusMenuItem = NSMenuItem(title: "App Store Connect", action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        statusMenuItem.image = SVGIcons.statusDot(isOnline: false, isConfigured: false)
        menu.addItem(statusMenuItem)

        menu.addItem(NSMenuItem.separator())

        // 2. 商店配置
        let configItem = NSMenuItem(title: "商店配置...", action: #selector(openConfigWindow), keyEquivalent: ",")
        configItem.target = self
        configItem.image = SVGIcons.gear
        menu.addItem(configItem)

        // 3. 使用说明
        let instructionsItem = NSMenuItem(title: "使用说明...", action: #selector(openInstructionsWindow), keyEquivalent: "i")
        instructionsItem.target = self
        instructionsItem.image = SVGIcons.book
        menu.addItem(instructionsItem)

        // 3.5 运行监控 (Live Traffic)
        let logItem = NSMenuItem(title: "运行监控 (Live Console)...", action: #selector(openLogWindow), keyEquivalent: "l")
        logItem.target = self
        logItem.image = SVGIcons.terminal
        menu.addItem(logItem)

        // 4. 复制客户端配置 Submenu
        let copySubmenu = NSMenu()

        let copyClaudeItem = NSMenuItem(title: "复制 Claude Desktop 配置 (Stdio)", action: #selector(copyClaudeConfig), keyEquivalent: "")
        copyClaudeItem.target = self
        copyClaudeItem.image = SVGIcons.terminal
        copySubmenu.addItem(copyClaudeItem)

        let copyCursorItem = NSMenuItem(title: "复制 Cursor / Windsurf 配置 (SSE)", action: #selector(copyCursorConfig), keyEquivalent: "")
        copyCursorItem.target = self
        copyCursorItem.image = SVGIcons.network
        copySubmenu.addItem(copyCursorItem)

        let copySSEUrlItem = NSMenuItem(title: "复制 SSE 服务地址 (URL)", action: #selector(copySSEUrl), keyEquivalent: "")
        copySSEUrlItem.target = self
        copySSEUrlItem.image = SVGIcons.network
        copySubmenu.addItem(copySSEUrlItem)

        let copyMenuItem = NSMenuItem(title: "复制客户端配置", action: nil, keyEquivalent: "")
        copyMenuItem.image = SVGIcons.copy
        copyMenuItem.submenu = copySubmenu
        menu.addItem(copyMenuItem)

        // 5. 重启服务
        let restartItem = NSMenuItem(title: "重启 MCP 服务", action: #selector(restartService), keyEquivalent: "r")
        restartItem.target = self
        restartItem.image = SVGIcons.refresh
        menu.addItem(restartItem)

        menu.addItem(NSMenuItem.separator())

        // 6. 退出
        let quitItem = NSMenuItem(title: "退出", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        quitItem.image = SVGIcons.power
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    private func updateStatusMenu(isRunning: Bool, message: String) {
        let configured = ConfigManager.shared.isConfigured()
        statusMenuItem.image = SVGIcons.statusDot(isOnline: isRunning, isConfigured: configured)

        if isRunning {
            if configured {
                let port = ConfigManager.shared.loadConfig().port
                let listenPort = port > 0 ? port : 18200
                statusMenuItem.title = "App Store Connect (Port \(listenPort))"
            } else {
                statusMenuItem.title = "App Store Connect (待配置)"
            }
        } else {
            statusMenuItem.title = "App Store Connect (服务已停止)"
        }
    }

    @objc func openConfigWindow() {
        if configWindowController == nil {
            configWindowController = ConfigWindowController()
        }
        NSApp.activate(ignoringOtherApps: true)
        configWindowController?.window?.makeKeyAndOrderFront(nil)
    }

    @objc func openInstructionsWindow() {
        if instructionsWindowController == nil {
            instructionsWindowController = InstructionsWindowController()
        }
        NSApp.activate(ignoringOtherApps: true)
        instructionsWindowController?.window?.makeKeyAndOrderFront(nil)
    }

    @objc func openLogWindow() {
        if logWindowController == nil {
            logWindowController = LogWindowController()
        }
        NSApp.activate(ignoringOtherApps: true)
        logWindowController?.window?.makeKeyAndOrderFront(nil)
    }

    @objc func copyClaudeConfig() {
        let config = """
        {
          "mcpServers": {
            "appstore-connect": {
              "command": "/Users/buddy/Sites/AppStoreConnectMCP/appstore-mcp"
            }
          }
        }
        """
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(config, forType: .string)
    }

    @objc func copyCursorConfig() {
        let port = ConfigManager.shared.loadConfig().port
        let listenPort = port > 0 ? port : 18200
        let config = """
        {
          "mcpServers": {
            "appstore-connect": {
              "url": "http://127.0.0.1:\(listenPort)/sse"
            }
          }
        }
        """
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(config, forType: .string)
    }

    @objc func copySSEUrl() {
        let port = ConfigManager.shared.loadConfig().port
        let listenPort = port > 0 ? port : 18200
        let url = "http://127.0.0.1:\(listenPort)/sse"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(url, forType: .string)
    }

    @objc func restartService() {
        MCPServerManager.shared.restart()
    }

    @objc func quitApp() {
        MCPServerManager.shared.stop()
        NSApp.terminate(nil)
    }
}
