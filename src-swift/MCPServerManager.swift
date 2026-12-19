import Foundation

class MCPServerManager {
    static let shared = MCPServerManager()

    private var process: Process?
    private var outputPipe: Pipe?
    private(set) var isRunning: Bool = false

    var onStatusChanged: ((Bool, String) -> Void)?

    func start() {
        if isRunning {
            stop()
        }

        let config = ConfigManager.shared.loadConfig()
        let port = config.port > 0 ? config.port : 18200

        let scriptPath = findExecutableScript()

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/bin/bash")
        proc.arguments = [scriptPath, "--sse", "--port", "\(port)"]

        var env = ProcessInfo.processInfo.environment
        env["PATH"] = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:\(env["PATH"] ?? "")"
        proc.environment = env

        let pipe = Pipe()
        proc.standardOutput = pipe
        proc.standardError = pipe
        self.outputPipe = pipe

        pipe.fileHandleForReading.readabilityHandler = { handle in
            let data = handle.availableData
            if let str = String(data: data, encoding: .utf8), !str.isEmpty {
                let lines = str.components(separatedBy: .newlines)
                for line in lines where !line.isEmpty {
                    // Try to parse JSON log from Node.js
                    if line.starts(with: "{\"mcp_log\":") {
                        if let jsonData = line.data(using: .utf8),
                           let json = try? JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any],
                           let mcpLog = json["mcp_log"] as? [String: Any],
                           let tool = mcpLog["tool"] as? String,
                           let status = mcpLog["status"] as? String,
                           let message = mcpLog["message"] as? String {
                            LogManager.shared.appendLog(toolName: tool, status: status, details: message)
                        }
                    } else {
                        // Regular stdout/stderr
                        print("[Node]", line)
                    }
                }
            }
        }

        proc.terminationHandler = { [weak self] p in
            DispatchQueue.main.async {
                self?.isRunning = false
                self?.process = nil
                self?.onStatusChanged?(false, "服务已停止")
            }
        }

        do {
            try proc.run()
            self.process = proc
            self.isRunning = true
            DispatchQueue.main.async {
                let statusMsg = "服务运行中 · 端口 \(port)"
                self.onStatusChanged?(true, statusMsg)
            }
        } catch {
            print("Failed to start MCP server process: \(error)")
            self.isRunning = false
            DispatchQueue.main.async {
                self.onStatusChanged?(false, "启动失败: \(error.localizedDescription)")
            }
        }
    }

    func stop() {
        if let proc = process, proc.isRunning {
            proc.terminate()
            proc.waitUntilExit()
        }
        process = nil
        isRunning = false
        onStatusChanged?(false, "服务已停止")
    }

    func restart() {
        stop()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.start()
        }
    }

    private func findExecutableScript() -> String {
        // 1. Check bundle resource
        if let bundlePath = Bundle.main.path(forResource: "appstore-mcp", ofType: nil) {
            return bundlePath
        }

        // 2. Check current project directory
        let projectPath = "/Users/buddy/Sites/AppStoreConnectMCP/appstore-mcp"
        if FileManager.default.fileExists(atPath: projectPath) {
            return projectPath
        }

        return projectPath
    }

    // Call test connection endpoint or run node one-liner directly
    func testConnection(issuerId: String, keyId: String, privateKey: String, completion: @escaping (Bool, String) -> Void) {
        let config = ConfigManager.shared.loadConfig()
        let port = config.port > 0 ? config.port : 18200
        let url = URL(string: "http://127.0.0.1:\(port)/api/test-connection")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 12.0

        let payload: [String: String] = [
            "issuerId": issuerId,
            "keyId": keyId,
            "privateKey": privateKey
        ]

        guard let bodyData = try? JSONSerialization.data(withJSONObject: payload) else {
            completion(false, "数据格式化错误")
            return
        }
        request.httpBody = bodyData

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if error != nil {
                // If local server is not responding, test via CLI
                self.testConnectionViaCLI(issuerId: issuerId, keyId: keyId, privateKey: privateKey, completion: completion)
                return
            }

            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                completion(false, "无法解析服务器响应")
                return
            }

            let success = json["success"] as? Bool ?? false
            let message = json["message"] as? String ?? "未知响应"
            completion(success, message)
        }
        task.resume()
    }

    private func testConnectionViaCLI(issuerId: String, keyId: String, privateKey: String, completion: @escaping (Bool, String) -> Void) {
        let runnerScript = """
        const { AppStoreConnectClient } = require('/Users/buddy/Sites/AppStoreConnectMCP/mcp-server/src/api-client.js');
        const client = new AppStoreConnectClient({
          issuerId: process.argv[1],
          keyId: process.argv[2],
          privateKey: process.argv[3]
        });
        client.testConnection().then(res => {
          console.log(JSON.stringify(res));
        }).catch(err => {
          console.log(JSON.stringify({ success: false, message: err.message }));
        });
        """

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/node")
        proc.arguments = ["-e", runnerScript, issuerId, keyId, privateKey]

        let pipe = Pipe()
        proc.standardOutput = pipe
        proc.standardError = pipe

        do {
            try proc.run()
            proc.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
               let jsonData = output.data(using: .utf8),
               let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
                let success = json["success"] as? Bool ?? false
                let message = json["message"] as? String ?? output
                completion(success, message)
            } else {
                completion(false, "测试运行未返回有效结果")
            }
        } catch {
            completion(false, "测试执行失败: \(error.localizedDescription)")
        }
    }
}
