#!/bin/zsh
set -euo pipefail

# Optional: pass number of seconds to run (default 8)
SECONDS_TO_RUN="${1:-8}"

PROJECT="PingScanner.xcodeproj"
SCHEME="PingScanner"
CONFIG="Debug"
SDK="macosx"

buildsettings=$(xcodebuild -project "${PROJECT}" -scheme "${SCHEME}" -configuration "${CONFIG}" -sdk "${SDK}" -showBuildSettings 2>/dev/null)
BUILT_PRODUCTS_DIR=$(printf "%s\n" "$buildsettings" | awk -F' = ' '/BUILT_PRODUCTS_DIR/ {print $2; exit}')
FULL_PRODUCT_NAME=$(printf "%s\n" "$buildsettings" | awk -F' = ' '/FULL_PRODUCT_NAME/ {print $2; exit}')

if [[ -z "$BUILT_PRODUCTS_DIR" || -z "$FULL_PRODUCT_NAME" ]]; then
  echo "ERROR: Could not determine built product path. Run build-mac.zsh first."
  exit 1
fi

APP_PATH="${BUILT_PRODUCTS_DIR}/${FULL_PRODUCT_NAME}"
EXECUTABLE="${APP_PATH}/Contents/MacOS/${FULL_PRODUCT_NAME%.app}"

if [[ ! -x "${EXECUTABLE}" ]]; then
  echo "ERROR: Executable not found or not executable: ${EXECUTABLE}"
  ls -la "${APP_PATH}/Contents/MacOS" || true
  exit 1
fi

LOG="/tmp/pingscanner-mac-run.log"
rm -f "${LOG}"
echo "Launching ${EXECUTABLE} (stdout/stderr -> ${LOG}) for ${SECONDS_TO_RUN}s..."
nohup "${EXECUTABLE}" > "${LOG}" 2>&1 & disown
PID=$!

echo "Launched PID=${PID}"
sleep "${SECONDS_TO_RUN}"

if kill -0 "${PID}" 2>/dev/null; then
  echo "Stopping PID=${PID}"
  kill "${PID}" 2>/dev/null || true
fi

sleep 1
echo "=== Last 200 lines of ${LOG} ==="
tail -n 200 "${LOG}" || echo "(no log captured)"
