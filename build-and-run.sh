#!/bin/bash

# 家财本 iOS 快速构建脚本

PROJECT_PATH="$(cd "$(dirname "$0")" && pwd)/JiaAssetsApp/JiaAssetsApp.xcodeproj"
SCHEME="JiaAssetsApp"

echo "🏠 家财本 iOS 构建脚本"
echo "========================"

# 检查 Xcode
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ 错误：未找到 Xcode，请安装 Xcode"
    exit 1
fi

# 显示可用设备
echo ""
echo "📱 可用设备："
Instruments -s devices 2>/dev/null | grep -E "(iPhone|iPad)" | head -5

echo ""
echo "🔨 开始构建..."

# 构建项目
xcodebuild -project "$PROJECT_PATH" \
    -scheme "$SCHEME" \
    -destination 'platform=iOS Simulator,name=iPhone 17' \
    build

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 构建成功！"
    echo ""
    echo "下一步操作："
    echo "1. 打开 Xcode: open $PROJECT_PATH"
    echo "2. 连接你的 iPhone"
    echo "3. 选择你的设备并点击运行 (Cmd+R)"
else
    echo ""
    echo "❌ 构建失败，请检查错误信息"
fi
