using System;
using System.IO;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace AppStoreConnectMCP
{
    public static class ClientInjector
    {
        public static (bool Success, string Message) InjectToClaude()
        {
            try
            {
                string appData = Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData);
                string claudeDir = Path.Combine(appData, "Claude");
                string configPath = Path.Combine(claudeDir, "claude_desktop_config.json");

                string currentDir = AppDomain.CurrentDomain.BaseDirectory;
                string scriptPath = Path.GetFullPath(Path.Combine(currentDir, "..", "appstore-mcp.cmd"));
                if (!File.Exists(scriptPath))
                {
                    scriptPath = Path.Combine(currentDir, "appstore-mcp.cmd");
                }

                return InjectConfig(configPath, new JsonObject
                {
                    ["command"] = scriptPath
                });
            }
            catch (Exception ex)
            {
                return (false, $"注入失败: {ex.Message}");
            }
        }

        public static (bool Success, string Message) InjectToCursor(int port = 18200)
        {
            try
            {
                string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                string cursorDir = Path.Combine(userProfile, ".cursor");
                string configPath = Path.Combine(cursorDir, "mcp.json");

                return InjectConfig(configPath, new JsonObject
                {
                    ["url"] = $"http://127.0.0.1:{port}/sse"
                });
            }
            catch (Exception ex)
            {
                return (false, $"注入失败: {ex.Message}");
            }
        }

        private static (bool Success, string Message) InjectConfig(string filePath, JsonObject serverConfig)
        {
            try
            {
                string dir = Path.GetDirectoryName(filePath)!;
                if (!Directory.Exists(dir))
                {
                    Directory.CreateDirectory(dir);
                }

                JsonObject root;
                if (File.Exists(filePath))
                {
                    string jsonText = File.ReadAllText(filePath);
                    root = JsonNode.Parse(jsonText) as JsonObject ?? new JsonObject();
                }
                else
                {
                    root = new JsonObject();
                }

                if (!root.ContainsKey("mcpServers") || root["mcpServers"] is not JsonObject)
                {
                    root["mcpServers"] = new JsonObject();
                }

                var mcpServers = root["mcpServers"]!.AsObject();
                mcpServers["appstore-connect"] = serverConfig;

                var options = new JsonSerializerOptions { WriteIndented = true };
                File.WriteAllText(filePath, root.ToJsonString(options));

                return (true, $"已成功写入配置文件: {filePath}\n请重启客户端即可生效。");
            }
            catch (Exception ex)
            {
                return (false, $"写入配置文件失败: {ex.Message}");
            }
        }
    }
}
