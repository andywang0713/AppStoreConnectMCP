import Cocoa

class LogWindowController: NSWindowController, NSTableViewDataSource, NSTableViewDelegate {
    private var tableView: NSTableView!
    
    convenience init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 860, height: 600),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "运行监控 - App Store Connect MCP"
        window.minSize = NSSize(width: 700, height: 400)
        window.center()
        window.isReleasedWhenClosed = false
        window.backgroundColor = NSColor(white: 0.98, alpha: 1.0)
        
        self.init(window: window)
        setupUI()
        
        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: NSNotification.Name("NewLogEntry"), object: nil)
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
        
        let titleLabel = NSTextField(labelWithString: "实时运行监控 (Live Traffic)")
        titleLabel.font = NSFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = NSColor(white: 0.11, alpha: 1.0)
        titleLabel.frame = NSRect(x: 0, y: 24, width: 340, height: 22)
        headerView.addSubview(titleLabel)
        
        let subtitleLabel = NSTextField(labelWithString: "实时追踪 AI 客户端通过 MCP 协议发起的 App Store Connect API 调用日志")
        subtitleLabel.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        subtitleLabel.textColor = NSColor(white: 0.52, alpha: 1.0)
        subtitleLabel.frame = NSRect(x: 0, y: 6, width: 440, height: 16)
        headerView.addSubview(subtitleLabel)
        
        let clearBtn = NSButton(title: "清除日志", target: self, action: #selector(clearLogs))
        clearBtn.bezelStyle = .rounded
        clearBtn.font = NSFont.systemFont(ofSize: 11.5, weight: .medium)
        clearBtn.frame = NSRect(x: headerView.bounds.width - 100, y: 12, width: 100, height: 28)
        clearBtn.autoresizingMask = [.minXMargin]
        headerView.addSubview(clearBtn)
        
        let headerDivider = NSBox(frame: NSRect(x: 28, y: contentView.bounds.height - 78, width: contentView.bounds.width - 56, height: 1))
        headerDivider.autoresizingMask = [.width, .minYMargin]
        headerDivider.boxType = .separator
        rootContainer.addSubview(headerDivider)
        
        // 2. Log Table
        let scroll = NSScrollView(frame: NSRect(x: 28, y: 20, width: contentView.bounds.width - 56, height: contentView.bounds.height - 110))
        scroll.autoresizingMask = [.width, .height]
        scroll.hasVerticalScroller = true
        scroll.borderType = .bezelBorder
        
        tableView = NSTableView(frame: scroll.contentView.bounds)
        tableView.autoresizingMask = [.width, .height]
        tableView.headerView = nil
        tableView.rowHeight = 60
        tableView.backgroundColor = NSColor(white: 0.99, alpha: 1.0)
        tableView.intercellSpacing = NSSize(width: 0, height: 6)
        
        let col = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("LogColumn"))
        col.width = scroll.contentView.bounds.width - 16
        col.resizingMask = .autoresizingMask
        tableView.addTableColumn(col)
        
        tableView.dataSource = self
        tableView.delegate = self
        scroll.documentView = tableView
        rootContainer.addSubview(scroll)
    }
    
    @objc private func reloadData() {
        tableView.reloadData()
    }
    
    @objc private func clearLogs() {
        LogManager.shared.clearLogs()
    }
    
    // MARK: - NSTableViewDataSource & Delegate
    func numberOfRows(in tableView: NSTableView) -> Int {
        let count = LogManager.shared.logs.count
        return count == 0 ? 1 : count // Show empty state if 0
    }
    
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let logs = LogManager.shared.logs
        if logs.isEmpty {
            let emptyLabel = NSTextField(labelWithString: "暂无调用日志，等待 AI 客户端发起请求...")
            emptyLabel.font = NSFont.systemFont(ofSize: 13, weight: .regular)
            emptyLabel.textColor = NSColor(white: 0.6, alpha: 1.0)
            emptyLabel.alignment = .center
            emptyLabel.frame = NSRect(x: 0, y: 20, width: tableView.bounds.width, height: 20)
            let cell = NSTableCellView()
            cell.addSubview(emptyLabel)
            emptyLabel.autoresizingMask = [.width]
            return cell
        }
        
        let log = logs[row]
        let cellId = NSUserInterfaceItemIdentifier("LogCell")
        var cell = tableView.makeView(withIdentifier: cellId, owner: self) as? LogCellView
        if cell == nil {
            cell = LogCellView(frame: NSRect(x: 0, y: 0, width: tableView.bounds.width, height: 60))
            cell?.identifier = cellId
        }
        cell?.configure(log: log)
        return cell
    }
}

class LogCellView: NSTableCellView {
    private var timeLabel: NSTextField!
    private var toolLabel: NSTextField!
    private var statusBadge: NSTextField!
    private var detailsLabel: NSTextField!
    
    private let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df
    }()
    
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        let card = NSView(frame: NSRect(x: 4, y: 2, width: bounds.width - 8, height: bounds.height - 4))
        card.autoresizingMask = [.width, .height]
        card.wantsLayer = true
        card.layer?.backgroundColor = NSColor.white.cgColor
        card.layer?.borderColor = NSColor(white: 0.92, alpha: 1.0).cgColor
        card.layer?.borderWidth = 1.0
        card.layer?.cornerRadius = 6.0
        addSubview(card)
        
        timeLabel = NSTextField(labelWithString: "")
        timeLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular)
        timeLabel.textColor = NSColor(white: 0.52, alpha: 1.0)
        timeLabel.frame = NSRect(x: 16, y: 32, width: 60, height: 16)
        card.addSubview(timeLabel)
        
        toolLabel = NSTextField(labelWithString: "")
        toolLabel.font = NSFont.monospacedSystemFont(ofSize: 12.5, weight: .bold)
        toolLabel.textColor = NSColor(white: 0.11, alpha: 1.0)
        toolLabel.frame = NSRect(x: 84, y: 30, width: 260, height: 18)
        card.addSubview(toolLabel)
        
        statusBadge = NSTextField(labelWithString: "")
        statusBadge.font = NSFont.systemFont(ofSize: 10, weight: .bold)
        statusBadge.alignment = .center
        statusBadge.wantsLayer = true
        statusBadge.layer?.cornerRadius = 4.0
        statusBadge.frame = NSRect(x: 350, y: 31, width: 50, height: 16)
        card.addSubview(statusBadge)
        
        detailsLabel = NSTextField(labelWithString: "")
        detailsLabel.font = NSFont.systemFont(ofSize: 11.5, weight: .regular)
        detailsLabel.textColor = NSColor(white: 0.3, alpha: 1.0)
        detailsLabel.lineBreakMode = .byTruncatingTail
        detailsLabel.frame = NSRect(x: 16, y: 8, width: card.bounds.width - 32, height: 16)
        detailsLabel.autoresizingMask = [.width]
        card.addSubview(detailsLabel)
    }
    
    func configure(log: LogEntry) {
        timeLabel.stringValue = dateFormatter.string(from: log.timestamp)
        toolLabel.stringValue = log.toolName
        detailsLabel.stringValue = log.details
        
        statusBadge.stringValue = log.status
        if log.status == "SUCCESS" {
            statusBadge.textColor = NSColor(red: 0.1, green: 0.5, blue: 0.2, alpha: 1.0)
            statusBadge.layer?.backgroundColor = NSColor(red: 0.9, green: 0.98, blue: 0.9, alpha: 1.0).cgColor
        } else {
            statusBadge.textColor = NSColor(red: 0.8, green: 0.1, blue: 0.1, alpha: 1.0)
            statusBadge.layer?.backgroundColor = NSColor(red: 0.98, green: 0.9, blue: 0.9, alpha: 1.0).cgColor
        }
    }
}
