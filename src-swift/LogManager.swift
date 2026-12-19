import Foundation

struct LogEntry {
    let timestamp: Date
    let toolName: String
    let status: String // "SUCCESS" or "ERROR"
    let details: String
}

class LogManager {
    static let shared = LogManager()
    
    private(set) var logs: [LogEntry] = []
    
    func appendLog(toolName: String, status: String, details: String) {
        let entry = LogEntry(timestamp: Date(), toolName: toolName, status: status, details: details)
        DispatchQueue.main.async {
            self.logs.insert(entry, at: 0)
            if self.logs.count > 100 {
                self.logs.removeLast()
            }
            NotificationCenter.default.post(name: NSNotification.Name("NewLogEntry"), object: nil)
        }
    }
    
    func clearLogs() {
        DispatchQueue.main.async {
            self.logs.removeAll()
            NotificationCenter.default.post(name: NSNotification.Name("NewLogEntry"), object: nil)
        }
    }
}
