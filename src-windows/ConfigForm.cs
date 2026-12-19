using System;
using System.Drawing;
using System.IO;
using System.Net.Http;
using System.Text;
using System.Text.Json;
using System.Windows.Forms;

namespace AppStoreConnectMCP
{
    public class ConfigForm : Form
    {
        private TextBox txtIssuerId = null!;
        private TextBox txtKeyId = null!;
        private TextBox txtPrivateKey = null!;
        private TextBox txtPort = null!;
        private Label lblKeyPath = null!;
        private Label lblStatus = null!;
        private string privateKeyPath = "";

        public ConfigForm()
        {
            InitializeComponent();
            LoadConfig();
        }

        private void InitializeComponent()
        {
            this.Text = "商店配置 - App Store Connect MCP";
            this.Size = new Size(540, 560);
            this.StartPosition = FormStartPosition.CenterScreen;
            this.FormBorderStyle = FormBorderStyle.FixedDialog;
            this.MaximizeBox = false;
            this.BackColor = Color.FromArgb(250, 250, 252);
            this.Font = new Font("Segoe UI", 9F, FontStyle.Regular);

            int margin = 24;
            int y = 20;

            var title = new Label
            {
                Text = "App Store Connect 商店配置",
                Font = new Font("Segoe UI", 13F, FontStyle.Bold),
                Location = new Point(margin, y),
                AutoSize = true
            };
            this.Controls.Add(title);
            y += 40;

            // Issuer ID
            this.Controls.Add(new Label { Text = "Issuer ID (发行者 ID)", Location = new Point(margin, y), AutoSize = true, Font = new Font("Segoe UI", 9F, FontStyle.Bold) });
            y += 22;
            txtIssuerId = new TextBox { Location = new Point(margin, y), Width = 470, PlaceholderText = "例如: 57246542-96fe-1a63-e053-0824d011072a" };
            this.Controls.Add(txtIssuerId);
            y += 36;

            // Key ID
            this.Controls.Add(new Label { Text = "Key ID (密钥 ID)", Location = new Point(margin, y), AutoSize = true, Font = new Font("Segoe UI", 9F, FontStyle.Bold) });
            y += 22;
            txtKeyId = new TextBox { Location = new Point(margin, y), Width = 470, PlaceholderText = "例如: 2X9R427KGK" };
            this.Controls.Add(txtKeyId);
            y += 36;

            // Private Key (.p8)
            this.Controls.Add(new Label { Text = "AuthKey 私钥 (.p8 文件或内容)", Location = new Point(margin, y), AutoSize = true, Font = new Font("Segoe UI", 9F, FontStyle.Bold) });
            var btnChoose = new Button { Text = "选择 .p8 文件...", Location = new Point(370, y - 4), Width = 124, Height = 26 };
            btnChoose.Click += BtnChoose_Click;
            this.Controls.Add(btnChoose);
            y += 24;

            lblKeyPath = new Label { Text = "未选择文件（可直接粘贴在下方文本框）", Location = new Point(margin, y), Width = 470, ForeColor = Color.Gray };
            this.Controls.Add(lblKeyPath);
            y += 20;

            txtPrivateKey = new TextBox { Location = new Point(margin, y), Width = 470, Height = 140, Multiline = true, ScrollBars = ScrollBars.Vertical, Font = new Font("Consolas", 8.5F) };
            this.Controls.Add(txtPrivateKey);
            y += 150;

            // Port
            this.Controls.Add(new Label { Text = "本地 SSE 端口 (默认 18200)", Location = new Point(margin, y + 4), AutoSize = true });
            txtPort = new TextBox { Location = new Point(margin + 200, y), Width = 80, Text = "18200" };
            this.Controls.Add(txtPort);
            y += 36;

            lblStatus = new Label { Text = "", Location = new Point(margin, y), Width = 470, Height = 20 };
            this.Controls.Add(lblStatus);
            y += 26;

            // Buttons
            var btnTest = new Button { Text = "测试连接", Location = new Point(margin, y), Width = 100, Height = 30 };
            btnTest.Click += BtnTest_Click;
            this.Controls.Add(btnTest);

            var btnSave = new Button { Text = "保存配置", Location = new Point(394, y), Width = 100, Height = 30 };
            btnSave.Click += BtnSave_Click;
            this.Controls.Add(btnSave);
        }

        private void BtnChoose_Click(object? sender, EventArgs e)
        {
            using var ofd = new OpenFileDialog
            {
                Filter = "Apple 密钥文件 (*.p8)|*.p8|所有文件 (*.*)|*.*",
                Title = "选择 AuthKey_XXXX.p8 文件"
            };
            if (ofd.ShowDialog() == DialogResult.OK)
            {
                privateKeyPath = ofd.FileName;
                lblKeyPath.Text = $"已选文件: {Path.GetFileName(ofd.FileName)}";
                txtPrivateKey.Text = File.ReadAllText(ofd.FileName);

                string fname = Path.GetFileName(ofd.FileName);
                if (fname.StartsWith("AuthKey_") && fname.EndsWith(".p8"))
                {
                    string key = fname.Replace("AuthKey_", "").Replace(".p8", "");
                    if (string.IsNullOrWhiteSpace(txtKeyId.Text))
                    {
                        txtKeyId.Text = key;
                    }
                }
            }
        }

        private void LoadConfig()
        {
            try
            {
                string home = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                string configPath = Path.Combine(home, ".appstoreconnect", "config.json");
                if (File.Exists(configPath))
                {
                    using var doc = JsonDocument.Parse(File.ReadAllText(configPath));
                    var root = doc.RootElement;
                    if (root.TryGetProperty("issuerId", out var iss)) txtIssuerId.Text = iss.GetString();
                    if (root.TryGetProperty("keyId", out var kid)) txtKeyId.Text = kid.GetString();
                    if (root.TryGetProperty("privateKey", out var pkey)) txtPrivateKey.Text = pkey.GetString();
                    if (root.TryGetProperty("privateKeyPath", out var ppath))
                    {
                        privateKeyPath = ppath.GetString() ?? "";
                        if (!string.IsNullOrEmpty(privateKeyPath)) lblKeyPath.Text = $"已加载: {Path.GetFileName(privateKeyPath)}";
                    }
                    if (root.TryGetProperty("port", out var pt)) txtPort.Text = pt.GetInt32().ToString();
                }
            }
            catch { }
        }

        private async void BtnTest_Click(object? sender, EventArgs e)
        {
            lblStatus.ForeColor = Color.Blue;
            lblStatus.Text = "正在连接 Apple API 测试...";

            try
            {
                using var client = new HttpClient();
                var payload = new
                {
                    issuerId = txtIssuerId.Text.Trim(),
                    keyId = txtKeyId.Text.Trim(),
                    privateKey = txtPrivateKey.Text.Trim()
                };
                var content = new StringContent(JsonSerializer.Serialize(payload), Encoding.UTF8, "application/json");
                var res = await client.PostAsync("http://127.0.0.1:18200/api/test-connection", content);
                string result = await res.Content.ReadAsStringAsync();

                if (res.IsSuccessStatusCode && result.Contains("\"success\":true"))
                {
                    lblStatus.ForeColor = Color.Green;
                    lblStatus.Text = "连接成功！凭证有效。";
                }
                else
                {
                    lblStatus.ForeColor = Color.Red;
                    lblStatus.Text = "验证失败: 请检查 Issuer ID、Key ID 与私钥内容。";
                }
            }
            catch (Exception ex)
            {
                lblStatus.ForeColor = Color.Red;
                lblStatus.Text = $"测试请求失败: {ex.Message}";
            }
        }

        private void BtnSave_Click(object? sender, EventArgs e)
        {
            try
            {
                string home = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                string dir = Path.Combine(home, ".appstoreconnect");
                if (!Directory.Exists(dir)) Directory.CreateDirectory(dir);

                string configPath = Path.Combine(dir, "config.json");
                int.TryParse(txtPort.Text.Trim(), out int port);
                if (port <= 0) port = 18200;

                var config = new
                {
                    issuerId = txtIssuerId.Text.Trim(),
                    keyId = txtKeyId.Text.Trim(),
                    privateKey = txtPrivateKey.Text.Trim(),
                    privateKeyPath = privateKeyPath,
                    port = port
                };

                File.WriteAllText(configPath, JsonSerializer.Serialize(config, new JsonSerializerOptions { WriteIndented = true }));
                MessageBox.Show("配置已成功保存至 ~/.appstoreconnect/config.json", "保存成功", MessageBoxButtons.OK, MessageBoxIcon.Information);
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"保存失败: {ex.Message}", "错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
