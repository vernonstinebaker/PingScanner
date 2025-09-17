#!/bin/zsh
set -euo pipefail

# Run from project root (where PingScanner.xcodeproj lives)
PROJECT="PingScanner.xcodeproj"
SCHEME="PingScanner"
CONFIG="Debug"
SDK="macosx"

echo "Building ${SCHEME} (${CONFIG}) for macOS..."
xcodebuild -project "${PROJECT}" -scheme "${SCHEME}" -configuration "${CONFIG}" -sdk "${SDK}" build

echo "Reading build settings..."
buildsettings=$(xcodebuild -project "${PROJECT}" -scheme "${SCHEME}" -configuration "${CONFIG}" -sdk "${SDK}" -showBuildSettings 2>/dev/null)

BUILT_PRODUCTS_DIR=$(printf "%s\n" "$buildsettings" | awk -F' = ' '/BUILT_PRODUCTS_DIR/ {print $2; exit}')
FULL_PRODUCT_NAME=$(printf "%s\n" "$buildsettings" | awk -F' = ' '/FULL_PRODUCT_NAME/ {print $2; exit}')

if [[ -z "$BUILT_PRODUCTS_DIR" || -z "$FULL_PRODUCT_NAME" ]]; then
  echo "ERROR: Could not determine built product path from xcodebuild output."
  exit 1
fi

APP_PATH="${BUILT_PRODUCTS_DIR}/${FULL_PRODUCT_NAME}"
echo "Built app path: ${APP_PATH}"
