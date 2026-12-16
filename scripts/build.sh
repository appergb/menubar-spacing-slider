#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="MenuBarSpacingSlider"
BUILD_DIR="${ROOT_DIR}/build"
APP_BUNDLE="${BUILD_DIR}/${APP_NAME}.app"

rm -rf "${APP_BUNDLE}"
mkdir -p "${APP_BUNDLE}/Contents/MacOS" "${APP_BUNDLE}/Contents/Resources"

SOURCES=("${ROOT_DIR}/Sources/MenuBarSpacingSlider/"*.swift)

swiftc -O \
    "${SOURCES[@]}" \
    -o "${APP_BUNDLE}/Contents/MacOS/${APP_NAME}" \
    -framework Cocoa \
    -framework SwiftUI

cp "${ROOT_DIR}/Resources/Info.plist" "${APP_BUNDLE}/Contents/Info.plist"
codesign --force --deep --sign - "${APP_BUNDLE}"

echo "Built: ${APP_BUNDLE}"
echo "Run with: open \"${APP_BUNDLE}\""
