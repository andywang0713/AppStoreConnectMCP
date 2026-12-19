import Foundation

class ClientInjector {
    static let shared = ClientInjector()
    
    // 注入 Stdio 配置到 Claude Desktop
    func injectToClaude() -> (success: Bool, message: String) {
        let fileManager = FileManager.default
        let homeDir = fileManager.homeDirectoryForCurrentUser
        let configDir = homeDir.appendingPathComponent("Library/Application Support/Claude")
        let configPath = configDir.appendingPathComponent("claude_desktop_config.json")
        
        return injectConfig(to: configPath, isStdio: true)
    }
    
    // 注入 SSE 配置到 Cursor
    func injectToCursor() -> (success: Bool, message: String) {
        let fileManager = FileManager.default
        let homeDir = fileManager.homeDirectoryForCurrentUser
        let configDir = homeDir.appendingPathComponent(".cursor")
        let configPath = configDir.appendingPathComponent("mcp.json")
        
        return injectConfig(to: configPath, isStdio: false)
    }
    
    private func injectConfig(to fileURL: URL, isStdio: Bool) -> (success: Bool, message: String) {
        let fileManager = FileManager.default
        let dirURL = fileURL.deletingLastPathComponent()
        
        if !fileManager.fileExists(atPath: dirURL.path) {
            do {
                try fileManager.createDirectory(at: dirURL, withIntermediateDirectories: true)
            } catch {
                return (false, "无法创建配置目录")
            }
        }
        
        var jsonObj: [String: Any] = ["mcpServers": [String: Any]()]
        
        if fileManager.fileExists(atPath: fileURL.path) {
            do {
                let data = try Data(contentsOf: fileURL)
                if let parsed = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                    jsonObj = parsed
                }
            } catch {
                // Ignore parse error, overwrite
            }
        }
        
        var mcpServers = jsonObj["mcpServers"] as? [String: Any] ?? [String: Any]()
        
        var serverConfig: [String: Any] = [:]
        if isStdio {
            let scriptPath = Bundle.main.path(forResource: "appstore-mcp", ofType: nil) ?? "/Users/buddy/Sites/AppStoreConnectMCP/appstore-mcp"
            serverConfig = [
                "command": scriptPath
            ]
        } else {
            let port = ConfigManager.shared.loadConfig().port
            let listenPort = port > 0 ? port : 18200
            serverConfig = [
                "url": "http://127.0.0.1:\(listenPort)/sse"
            ]
        }
        
        mcpServers["appstore-connect"] = serverConfig
        jsonObj["mcpServers"] = mcpServers
        
        do {
            let outputData = try JSONSerialization.data(withJSONObject: jsonObj, options: [.prettyPrinted])
            try outputData.write(to: fileURL)
            return (true, "注入成功，请重启客户端应用即可生效。")
        } catch {
            return (false, "写入文件失败: \\(error.localizedDescription)")
        }
    }
}
