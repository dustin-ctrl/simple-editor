#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/.build"
APP_DIR="$ROOT_DIR/outputs/Simple Editor.app"
CONTENTS_DIR="$APP_DIR/Contents"
WIDGET_DIR="$CONTENTS_DIR/PlugIns/SimpleEditorWidgetExtension.appex"
WIDGET_CONTENTS_DIR="$WIDGET_DIR/Contents"

cd "$ROOT_DIR"
env \
    XDG_CACHE_HOME="$BUILD_DIR/cache" \
    CLANG_MODULE_CACHE_PATH="$BUILD_DIR/clang-cache" \
    SWIFTPM_MODULECACHE_OVERRIDE="$BUILD_DIR/swiftpm-cache" \
    swift build -c release

mkdir -p \
    "$CONTENTS_DIR/MacOS" \
    "$CONTENTS_DIR/Resources" \
    "$WIDGET_CONTENTS_DIR/MacOS"
cp "$BUILD_DIR/release/HeiseiEdit" "$CONTENTS_DIR/MacOS/HeiseiEdit"
cp "$ROOT_DIR/Resources/Info.plist" "$CONTENTS_DIR/Info.plist"
cp "$ROOT_DIR/Resources/AppIcon.icns" "$CONTENTS_DIR/Resources/AppIcon.icns"
printf 'APPL????' > "$CONTENTS_DIR/PkgInfo"
chmod +x "$CONTENTS_DIR/MacOS/HeiseiEdit"

SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)"
xcrun swiftc \
    -parse-as-library \
    -application-extension \
    -O \
    -target arm64-apple-macosx14.0 \
    -sdk "$SDK_PATH" \
    -framework SwiftUI \
    -framework WidgetKit \
    -Xlinker -e \
    -Xlinker _NSExtensionMain \
    "$ROOT_DIR/Widget/SimpleEditorWidget.swift" \
    -o "$WIDGET_CONTENTS_DIR/MacOS/SimpleEditorWidgetExtension"
cp "$ROOT_DIR/Widget/Info.plist" "$WIDGET_CONTENTS_DIR/Info.plist"

SIGN_IDENTITY="${SIMPLE_EDITOR_SIGN_IDENTITY:--}"
codesign --force --sign "$SIGN_IDENTITY" \
    --entitlements "$ROOT_DIR/Widget/SimpleEditorWidget.entitlements" \
    "$WIDGET_DIR"
codesign --force --sign "$SIGN_IDENTITY" \
    --entitlements "$ROOT_DIR/Resources/SimpleEditor.entitlements" \
    "$APP_DIR"

echo "Built: $APP_DIR"
