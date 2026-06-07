#!/usr/bin/env bash

set -e

APP_NAME="notepad"
DEB_DIR="notepad-deb"
PUBLISH_DIR="bin/Release"

echo "🧹 Cleaning old build..."
rm -rf "$PUBLISH_DIR"

echo "📦 Reading version from Debian control file..."
VERSION=$(grep -i "^Version:" "$DEB_DIR/DEBIAN/control" | awk '{print $2}')

if [ -z "$VERSION" ]; then
    echo "❌ Could not read version from control file"
    exit 1
fi

echo "➡️ Version detected: $VERSION"

DEB_NAME="${APP_NAME}_${VERSION}_amd64.deb"

echo "📦 Publishing .NET app..."
dotnet publish -c Release -r linux-x64 --self-contained true

PUBLISH_PATH=$(find "$PUBLISH_DIR" -type d -name "publish" | head -n 1)

if [ -z "$PUBLISH_PATH" ]; then
    echo "❌ Publish folder not found!"
    exit 1
fi

echo "📁 Copying published files into Debian package..."
rm -rf "$DEB_DIR/usr/share/$APP_NAME"/*
mkdir -p "$DEB_DIR/usr/share/$APP_NAME"
cp -r "$PUBLISH_PATH"/* "$DEB_DIR/usr/share/$APP_NAME/"

echo "🔧 Ensuring executable permissions..."
chmod +x "$DEB_DIR/usr/share/$APP_NAME/$APP_NAME" || true

echo "📦 Building .deb..."
dpkg-deb --build "$DEB_DIR" "$DEB_NAME"

echo "✅ Built: $DEB_NAME"

echo "📥 Installing package..."
sudo dpkg -i "$DEB_NAME"

echo "🚀 Done! Run with: $APP_NAME"