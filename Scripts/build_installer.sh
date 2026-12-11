#!/bin/bash
#
# Builds build/installer/AppealingCompose-<version>.pkg, which installs the input method
# into /Library/Input Methods.
#
# Usage:
#   Scripts/build_installer.sh
#
# Optional, for a signed and notarized installer (needs a paid Apple Developer account):
#   DEVELOPER_ID_APP="Developer ID Application: Name (TEAMID)"
#   DEVELOPER_ID_INSTALLER="Developer ID Installer: Name (TEAMID)"
#   NOTARY_PROFILE="profile-name"   # created with: xcrun notarytool store-credentials
#
# Without them the package is unsigned and Gatekeeper asks users to allow it in
# System Settings → Privacy & Security.
#

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
INSTALLER_DIR="$ROOT/Scripts/installer"
BUILD_DIR="$ROOT/build"
WORK_DIR="$BUILD_DIR/installer/work"
OUTPUT_DIR="$BUILD_DIR/installer"
IDENTIFIER="Wincohax.inputmethod.AppealingCompose"

cd "$ROOT"

VERSION=$(xcodebuild -project AppealingCompose.xcodeproj -scheme AppealingCompose -configuration Release -showBuildSettings 2>/dev/null \
    | awk -F' = ' '/ MARKETING_VERSION = / { print $2; exit }')
echo "==> Building AppealingCompose $VERSION"

# 1. Release build (Developer ID signing + hardened runtime when available, needed for notarization)
SIGNING_ARGS=()
if [ -n "${DEVELOPER_ID_APP:-}" ]; then
    SIGNING_ARGS=(CODE_SIGN_STYLE=Manual "CODE_SIGN_IDENTITY=$DEVELOPER_ID_APP" ENABLE_HARDENED_RUNTIME=YES "OTHER_CODE_SIGN_FLAGS=--timestamp")
fi

# generic destination so the app is universal (Apple silicon + Intel)
xcodebuild -project AppealingCompose.xcodeproj -scheme AppealingCompose -configuration Release \
    -destination 'generic/platform=macOS' \
    SYMROOT="$BUILD_DIR" ${SIGNING_ARGS[@]+"${SIGNING_ARGS[@]}"} clean build -quiet

APP="$BUILD_DIR/Release/AppealingCompose.app"
codesign --verify --deep --strict "$APP"

# 2. Payload: the app as it should land on disk
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR/root/Library/Input Methods" "$WORK_DIR/resources"
ditto "$APP" "$WORK_DIR/root/Library/Input Methods/AppealingCompose.app"

# pkgbuild marks app bundles as relocatable by default, so Installer would "update" any other copy with the
# same bundle id it finds (like one in a build folder) instead of installing to /Library/Input Methods.
pkgbuild --analyze --root "$WORK_DIR/root" "$WORK_DIR/component.plist" >/dev/null
plutil -replace 0.BundleIsRelocatable -bool NO "$WORK_DIR/component.plist"

chmod +x "$INSTALLER_DIR/scripts/preinstall" "$INSTALLER_DIR/scripts/postinstall"

pkgbuild --root "$WORK_DIR/root" \
    --component-plist "$WORK_DIR/component.plist" \
    --scripts "$INSTALLER_DIR/scripts" \
    --identifier "$IDENTIFIER" \
    --version "$VERSION" \
    --install-location / \
    "$WORK_DIR/AppealingCompose-component.pkg" >/dev/null

# 3. Installer UI: welcome, license and conclusion pages
cp "$INSTALLER_DIR/resources/"*.html "$WORK_DIR/resources/"
cp "$ROOT/LICENSE" "$WORK_DIR/resources/LICENSE.txt"
sed "s/__VERSION__/$VERSION/g" "$INSTALLER_DIR/distribution.xml" > "$WORK_DIR/distribution.xml"

PRODUCT="$OUTPUT_DIR/AppealingCompose-$VERSION.pkg"
PRODUCT_SIGNING=()
if [ -n "${DEVELOPER_ID_INSTALLER:-}" ]; then
    PRODUCT_SIGNING=(--sign "$DEVELOPER_ID_INSTALLER" --timestamp)
fi

productbuild --distribution "$WORK_DIR/distribution.xml" \
    --resources "$WORK_DIR/resources" \
    --package-path "$WORK_DIR" \
    ${PRODUCT_SIGNING[@]+"${PRODUCT_SIGNING[@]}"} \
    "$PRODUCT" >/dev/null

# 4. Notarization
if [ -n "${NOTARY_PROFILE:-}" ]; then
    if [ -z "${DEVELOPER_ID_INSTALLER:-}" ]; then
        echo "NOTARY_PROFILE needs DEVELOPER_ID_INSTALLER, skipping notarization" >&2
    else
        echo "==> Notarizing"
        xcrun notarytool submit "$PRODUCT" --keychain-profile "$NOTARY_PROFILE" --wait
        xcrun stapler staple "$PRODUCT"
    fi
fi

rm -rf "$WORK_DIR"
echo "==> $PRODUCT"
