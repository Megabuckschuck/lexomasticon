#!/usr/bin/env bash
# One-shot iOS patch for the Lexomasticon iPad app (macOS only).
# Run ONCE from the repo root right after copying ios/ from a fresh
# `flutter create` scaffold (see docs/DEVELOPMENT.md), then commit ios/.
# Later bundle-id changes: Xcode > Runner target > General > Bundle Identifier.
set -euo pipefail

PBX=ios/Runner.xcodeproj/project.pbxproj
PLIST=ios/Runner/Info.plist
[ -f "$PBX" ] && [ -f "$PLIST" ] || { echo "ios/ scaffold not found - run from the repo root"; exit 1; }
grep -q 'com.lexomasticon.lexomasticon' "$PBX" || { echo "unexpected pbxproj (already patched?)"; exit 1; }

sed -i '' 's/TARGETED_DEVICE_FAMILY = "1,2";/TARGETED_DEVICE_FAMILY = 2;/g' "$PBX"
sed -i '' 's/com\.lexomasticon\.lexomasticon/com.kivaragroup.lexomasticon/g' "$PBX"
# Xcode 27 rejects the template's 13.0 (supported range starts at 15.0).
sed -i '' 's/IPHONEOS_DEPLOYMENT_TARGET = 13.0;/IPHONEOS_DEPLOYMENT_TARGET = 15.0;/g' "$PBX"
/usr/libexec/PlistBuddy -c "Delete :ITSAppUsesNonExemptEncryption" "$PLIST" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :ITSAppUsesNonExemptEncryption bool false" "$PLIST"
/usr/libexec/PlistBuddy -c "Delete :UIStatusBarStyle" "$PLIST" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :UIStatusBarStyle string UIStatusBarStyleLightContent" "$PLIST"

if grep -q 'TARGETED_DEVICE_FAMILY = "1,2";' "$PBX"; then echo "device family not fully patched"; exit 1; fi
grep -n 'TARGETED_DEVICE_FAMILY\|PRODUCT_BUNDLE_IDENTIFIER\|IPHONEOS_DEPLOYMENT_TARGET' "$PBX"
/usr/libexec/PlistBuddy -c "Print :CFBundleDisplayName" -c "Print :UISupportedInterfaceOrientations~ipad" "$PLIST"
echo "Verify above: display name = Lexomasticon, 4 iPad orientations, family 2, bundle id com.kivaragroup.lexomasticon, project deployment target 15.0 (targets use Xcode's recommended 17.0)"
