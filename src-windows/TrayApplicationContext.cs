using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Text.Json;
using System.Windows.Forms;

namespace AppStoreConnectMCP
{
    public class TrayApplicationContext : ApplicationContext
    {
        private readonly NotifyIcon notifyIcon;
        private Process? nodeProcess;
        private ToolStripMenuItem statusMenuItem = null!;

        public TrayApplicationContext()
        {
            notifyIcon = new NotifyIcon
            {
                Icon = SystemIcons.Application,
                Visible = true,
                Text = "App Store Connect MCP"
            };

            BuildContextMenu();
            StartServer();
        }

        private void BuildContextMenu()
        {
            var menu = new ContextMenuStrip();

            statusMenuItem = new ToolStripMenuItem("App Store Connect (正在启动...)") { Enabled = false };
            menu.Items.Add(statusMenuItem);
            menu.Items.Add(new ToolStripSeparator());

            menu.Items.Add("商店配置...", null, (s, e) => OpenConfigWindow());
            menu.Items.Add("一键注入到 Claude Desktop", null, (s, e) => InjectClaude());
            menu.Items.Add("一键注入到 Cursor", null, (s, e) => InjectCursor());
            menu.Items.Add("打开 Web 控制台 ↗", null, (s, e) => OpenDashboard());
            menu.Items.Add(new ToolStripSeparator());

            menu.Items.Add("重启服务", null, (s, e) => RestartServer());
            menu.Items.Add("退出", null, (s, e) => ExitApp());

            notifyIcon.ContextMenuStrip = menu;
            notifyIcon.DoubleClick += (s, e) => OpenDashboard();
        }

        private void StartServer()
        {
            try
            {
                string baseDir = AppDomain.CurrentDomain.BaseDirectory;
                string scriptPath = Path.GetFullPath(Path.Combine(baseDir, "..", "mcp-server", "src", "index.js"));
                if (!File.Exists(scriptPath))
                {
                    scriptPath = Path.Combine(baseDir, "mcp-server", "src", "index.js");
                }

                var psi = new ProcessStartInfo
                {
                    FileName = "node",
                    Arguments = $"\"{scriptPath}\" --sse --port 18200",
                    UseShellExecute = false,
                    CreateNoWindow = true,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true
                };

                nodeProcess = Process.Start(psi);
                statusMenuItem.Text = "App Store Connect (运行中 · 端口 18200)";
            }
            catch (Exception ex)
            {
                statusMenuItem.Text = "App Store Connect (启动失败)";
                MessageBox.Show($"启动后台 MCP 服务失败: {ex.Message}\n请确保已安装 Node.js 并加入 PATH 环境变量。", "启动错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void OpenDashboard()
        {
            try
            {
                Process.Start(new ProcessStartInfo
                {
                    FileName = "http://127.0.0.1:18200/",
                    UseShellExecute = true
                });
            }
            catch { }
        }

        private void OpenConfigWindow()
        {
            var form = new ConfigForm();
            form.ShowDialog();
        }

        private void InjectClaude()
        {
            var result = ClientInjector.InjectToClaude();
            MessageBox.Show(result.Message, result.Success ? "注入成功" : "注入失败", MessageBoxButtons.OK, result.Success ? MessageBoxIcon.Information : MessageBoxIcon.Warning);
        }

        private void InjectCursor()
        {
            var result = ClientInjector.InjectToCursor();
            MessageBox.Show(result.Message, result.Success ? "注入成功" : "注入失败", MessageBoxButtons.OK, result.Success ? MessageBoxIcon.Information : MessageBoxIcon.Warning);
        }

        private void RestartServer()
        {
            if (nodeProcess != null && !nodeProcess.HasExited)
            {
                nodeProcess.Kill();
            }
            StartServer();
        }

        private void ExitApp()
        {
            if (nodeProcess != null && !nodeProcess.HasExited)
            {
                nodeProcess.Kill();
            }
            notifyIcon.Visible = false;
            Application.Exit();
        }
    }
}
