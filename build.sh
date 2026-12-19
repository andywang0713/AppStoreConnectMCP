#!/bin/bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

echo "=== [1/4] 编译 Swift 状态栏应用 ==="
mkdir -p dist
swiftc -O -target arm64-apple-macos13.0 src-swift/*.swift -o dist/AppStoreConnectMCP

echo "=== [2/4] 打包 macOS .app 应用程序 ==="
APP_BUNDLE="AppStoreConnectMCP.app"
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp dist/AppStoreConnectMCP "$APP_BUNDLE/Contents/MacOS/AppStoreConnectMCP"
chmod +x "$APP_BUNDLE/Contents/MacOS/AppStoreConnectMCP"

# Write Info.plist
cat << 'EOF' > "$APP_BUNDLE/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>AppStoreConnectMCP</string>
    <key>CFBundleIdentifier</key>
    <string>com.buddy.appstoreconnect-mcp</string>
    <key>CFBundleName</key>
    <string>AppStoreConnectMCP</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
EOF

echo "=== [3/4] 签名应用 (Ad-hoc) ==="
codesign --force --deep --sign - "$APP_BUNDLE"

echo "=== [4/4] 准备命令行启动器 ==="
chmod +x "$DIR/appstore-mcp"

echo ""
echo "🎉 编译构建完成！"
echo "应用位置: $DIR/$APP_BUNDLE"
echo "CLI 路径: $DIR/appstore-mcp"
