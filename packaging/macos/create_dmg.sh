#!/usr/bin/env bash
set -e

APP_NAME="Horizon Launcher"
ARCH="$(uname -m)"
DIST_DIR="$(pwd)/dist"
BUNDLE_DIR="$DIST_DIR/${APP_NAME}.app"

echo "Creating macOS bundle and DMG for $ARCH..."

rm -rf "$BUNDLE_DIR"
mkdir -p "$BUNDLE_DIR/Contents/MacOS"
mkdir -p "$BUNDLE_DIR/Contents/Resources"
mkdir -p "$BUNDLE_DIR/Contents/SharedSupport/emulator"
mkdir -p "$BUNDLE_DIR/Contents/SharedSupport/avd"

cp "../../launcher/bin/HorizonLauncher" "$BUNDLE_DIR/Contents/MacOS/"
cp -r "../../emulator_bin/"* "$BUNDLE_DIR/Contents/SharedSupport/emulator/"
cp -r "../../avd_payload/"* "$BUNDLE_DIR/Contents/SharedSupport/avd/"

cat << 'EOF' > "$BUNDLE_DIR/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleExecutable</key>
	<string>HorizonLauncher</string>
	<key>CFBundleIdentifier</key>
	<string>com.horizon.launcher</string>
	<key>CFBundleName</key>
	<string>Horizon Launcher</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0.0</string>
</dict>
</plist>
EOF

hdiutil create -volname "${APP_NAME}" -srcfolder "$BUNDLE_DIR" -ov -format UDZO "$DIST_DIR/HorizonClient_macOS_${ARCH}.dmg"
echo "Generated $DIST_DIR/HorizonClient_macOS_${ARCH}.dmg"
