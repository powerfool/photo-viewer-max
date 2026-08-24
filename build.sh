#!/bin/bash
# Builds PhotoViewerMax in Release mode and installs it to ~/Applications.
# Run this after making code changes in Xcode to refresh the standalone app.
set -euo pipefail

cd "$(dirname "$0")"

echo "Building Release configuration..."
xcodebuild -project PhotoViewerMax.xcodeproj \
  -scheme PhotoViewerMax \
  -configuration Release \
  build

RELEASE_APP=$(find ~/Library/Developer/Xcode/DerivedData/PhotoViewerMax-*/Build/Products/Release \
  -maxdepth 1 -name "PhotoViewerMax.app" | head -n 1)

if [ -z "$RELEASE_APP" ]; then
  echo "Could not find built PhotoViewerMax.app in DerivedData." >&2
  exit 1
fi

mkdir -p ~/Applications
echo "Installing to ~/Applications/PhotoViewerMax.app..."

RUNNING=$(pgrep -x PhotoViewerMax || true)
if [ -n "$RUNNING" ]; then
  echo "Quitting running PhotoViewerMax..."
  kill "$RUNNING" || true
  sleep 1
fi

rm -rf ~/Applications/PhotoViewerMax.app
cp -R "$RELEASE_APP" ~/Applications/PhotoViewerMax.app

echo "Done. Launching..."
open ~/Applications/PhotoViewerMax.app
