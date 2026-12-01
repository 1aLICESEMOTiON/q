#!/usr/bin/env bash
# Build a bare iOS .app with the iPhoneOS SDK and package it as an unsigned IPA.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
APP_NAME="NinebotKey"
BUNDLE_ID="com.ninebotkey.app"
MIN_IOS="15.0"
BUILD="$ROOT/build"
APP="$BUILD/Payload/$APP_NAME.app"

xcodebuild -version
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
echo "Using iOS SDK: $SDK"
rm -rf "$BUILD"
mkdir -p "$APP"

xcrun --sdk iphoneos swiftc \
  -sdk "$SDK" \
  -target "arm64-apple-ios${MIN_IOS}" \
  -module-name "$APP_NAME" \
  -swift-version 5 \
  -parse-as-library \
  -O \
  -whole-module-optimization \
  -emit-executable \
  AES128.swift Frame.swift V2Crypto.swift Models.swift Session.swift ContentView.swift NinebotKeyApp.swift \
  -o "$APP/$APP_NAME"

cp Info.plist "$APP/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $BUNDLE_ID" "$APP/Info.plist" >/dev/null
/usr/libexec/PlistBuddy -c "Set :CFBundleExecutable $APP_NAME" "$APP/Info.plist" >/dev/null
chmod +x "$APP/$APP_NAME"

( cd "$BUILD" && /usr/bin/zip -qry "${APP_NAME}-unsigned.ipa" Payload )
ls -lh "$BUILD/${APP_NAME}-unsigned.ipa"
echo "IPA created: $BUILD/${APP_NAME}-unsigned.ipa"
