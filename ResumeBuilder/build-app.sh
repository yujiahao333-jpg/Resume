#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="ResumeBuilder"
APP_DISPLAY_NAME="简历生成器"
INSTALL_DIR="${HOME}/Applications"
BUNDLE_DIR="${INSTALL_DIR}/${APP_DISPLAY_NAME}.app"
BINARY_PATH="${PROJECT_DIR}/.build/release/${APP_NAME}"

echo "==> 编译 Release 版本..."
cd "${PROJECT_DIR}"
swift build -c release

echo "==> 安装到 ${INSTALL_DIR}/ ..."
mkdir -p "${INSTALL_DIR}"
rm -rf "${BUNDLE_DIR}"
mkdir -p "${BUNDLE_DIR}/Contents/MacOS"
mkdir -p "${BUNDLE_DIR}/Contents/Resources"

cp "${BINARY_PATH}" "${BUNDLE_DIR}/Contents/MacOS/${APP_NAME}"
chmod +x "${BUNDLE_DIR}/Contents/MacOS/${APP_NAME}"

# 复制图标
if [ -f "${PROJECT_DIR}/AppIcon.icns" ]; then
    cp "${PROJECT_DIR}/AppIcon.icns" "${BUNDLE_DIR}/Contents/Resources/AppIcon.icns"
fi

cat > "${BUNDLE_DIR}/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleExecutable</key>
    <string>ResumeBuilder</string>
    <key>CFBundleIdentifier</key>
    <string>com.resumebuilder.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>简历生成器</string>
    <key>CFBundleDisplayName</key>
    <string>简历生成器</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIconName</key>
    <string>AppIcon</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSUIElement</key>
    <false/>
</dict>
</plist>
PLIST

echo "==> 完成！应用已安装到: ${BUNDLE_DIR}"
echo "    可在 Launchpad 中找到「简历生成器」，或直接双击打开"

# 启动应用
open "${BUNDLE_DIR}"
