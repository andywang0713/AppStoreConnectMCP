import Foundation

struct AppStoreConfig: Codable {
    var issuerId: String
    var keyId: String
    var privateKey: String
    var privateKeyPath: String
    var port: Int

    init(issuerId: String = "", keyId: String = "", privateKey: String = "", privateKeyPath: String = "", port: Int = 18200) {
        self.issuerId = issuerId
        self.keyId = keyId
        self.privateKey = privateKey
        self.privateKeyPath = privateKeyPath
        self.port = port
    }
}

class ConfigManager {
    static let shared = ConfigManager()

    private let configDir: URL
    private let configFile: URL

    init() {
        let home = FileManager.default.homeDirectoryForCurrentUser
        configDir = home.appendingPathComponent(".appstoreconnect", isDirectory: true)
        configFile = configDir.appendingPathComponent("config.json")
        ensureDirectoryExists()
    }

    private func ensureDirectoryExists() {
        if !FileManager.default.fileExists(atPath: configDir.path) {
            try? FileManager.default.createDirectory(at: configDir, withIntermediateDirectories: true, attributes: [
                .posixPermissions: 0o700
            ])
        }
    }

    func loadConfig() -> AppStoreConfig {
        ensureDirectoryExists()
        guard FileManager.default.fileExists(atPath: configFile.path),
              let data = try? Data(contentsOf: configFile),
              var config = try? JSONDecoder().decode(AppStoreConfig.self, from: data) else {
            return AppStoreConfig()
        }

        // If privateKey is empty but privateKeyPath exists, read it
        if config.privateKey.isEmpty && !config.privateKeyPath.isEmpty {
            if let content = try? String(contentsOfFile: config.privateKeyPath, encoding: .utf8) {
                config.privateKey = content
            }
        }

        // Check standard location AuthKey_<keyId>.p8
        if config.privateKey.isEmpty && !config.keyId.isEmpty {
            let standardKeyPath = configDir.appendingPathComponent("AuthKey_\(config.keyId).p8").path
            if FileManager.default.fileExists(atPath: standardKeyPath),
               let content = try? String(contentsOfFile: standardKeyPath, encoding: .utf8) {
                config.privateKey = content
                config.privateKeyPath = standardKeyPath
            }
        }

        return config
    }

    func saveConfig(_ config: AppStoreConfig) -> Bool {
        ensureDirectoryExists()
        var updated = config

        // Save privateKey file in ~/.appstoreconnect/AuthKey_<keyId>.p8
        if !updated.privateKey.isEmpty && !updated.keyId.isEmpty {
            let keyFile = configDir.appendingPathComponent("AuthKey_\(updated.keyId).p8")
            do {
                try updated.privateKey.trimmingCharacters(in: .whitespacesAndNewlines).write(to: keyFile, atomically: true, encoding: .utf8)
                try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: keyFile.path)
                updated.privateKeyPath = keyFile.path
            } catch {
                print("Failed to write private key file: \(error)")
            }
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        guard let data = try? encoder.encode(updated) else { return false }

        do {
            try data.write(to: configFile, options: .atomic)
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: configFile.path)
            return true
        } catch {
            print("Failed to save config: \(error)")
            return false
        }
    }

    func isConfigured() -> Bool {
        let c = loadConfig()
        return !c.issuerId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
               !c.keyId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
               !c.privateKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
