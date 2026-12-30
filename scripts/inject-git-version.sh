#!/bin/sh
set -e

DATE=$(git -C "${SRCROOT}" log -1 --format=%cs 2>/dev/null || true)
if [ -n "$DATE" ]; then
    DAY=$(echo "$DATE" | tr -d '-')
    NN=$(git -C "${SRCROOT}" log --format=%cs HEAD 2>/dev/null | grep -c "^${DATE}$" || echo 1)
    COMMIT=$(git -C "${SRCROOT}" rev-parse --short HEAD 2>/dev/null || echo "unknown")
else
    DATE=$(date -u +%Y-%m-%d)
    DAY=$(date -u +%Y%m%d)
    NN=1
    COMMIT="unknown"
fi

VERSION=$(echo "$DATE" | awk -F- '{printf "%d.%d.%d", $1, $2, $3}')
BUILD=$(printf "%s%02d" "$DAY" "$NN")
PLIST="${BUILT_PRODUCTS_DIR}/${INFOPLIST_PATH}"

setkey() {
    CUR=$(/usr/libexec/PlistBuddy -c "Print :$1" "$PLIST" 2>/dev/null || echo "")
    [ "$CUR" = "$3" ] && return 0
    /usr/libexec/PlistBuddy -c "Set :$1 $3" "$PLIST" 2>/dev/null \
        || /usr/libexec/PlistBuddy -c "Add :$1 $2 $3" "$PLIST"
}

if [ -f "$PLIST" ]; then
    setkey CFBundleShortVersionString string "$VERSION"
    setkey CFBundleVersion string "$BUILD"
    setkey GitCommit string "$COMMIT"
fi
