#!/usr/bin/env bash
set -e

APP_NAME="HorizonLauncher"
ARCH="$(uname -m)"
DIST_DIR="$(pwd)/dist"
APP_DIR="$(pwd)/AppDir"

echo "Building AppImage for Linux ($ARCH)..."

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/usr/bin"
mkdir -p "$APP_DIR/usr/lib"
mkdir -p "$APP_DIR/usr/share/horizon/emulator"
mkdir -p "$APP_DIR/usr/share/horizon/avd"

cp "../../launcher/bin/$APP_NAME" "$APP_DIR/usr/bin/"
cp -r "../../emulator_bin/"* "$APP_DIR/usr/share/horizon/emulator/"
cp -r "../../avd_payload/"* "$APP_DIR/usr/share/horizon/avd/"

cat << 'EOF' > "$APP_DIR/AppRun"
#!/bin/sh
HERE="$(dirname "$(readlink -f "${0}")")"
export PATH="${HERE}/usr/bin:${PATH}"
export LD_LIBRARY_PATH="${HERE}/usr/lib:${LD_LIBRARY_PATH}"
exec "${HERE}/usr/bin/HorizonLauncher" "$@"
EOF
chmod +x "$APP_DIR/AppRun"

cat << 'EOF' > "$APP_DIR/horizon-launcher.desktop"
[Desktop Entry]
Name=Horizon Launcher
Exec=HorizonLauncher
Icon=horizon
Type=Application
Categories=Game;
EOF

mkdir -p "$DIST_DIR"
appimagetool "$APP_DIR" "$DIST_DIR/HorizonClient_Linux_${ARCH}.AppImage"
echo "Generated $DIST_DIR/HorizonClient_Linux_${ARCH}.AppImage"
