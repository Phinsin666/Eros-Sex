#!/usr/bin/env bash
set -euo pipefail

echo "==> Checking Xcode & XcodeGen..."
if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "Error: xcodebuild not found. Please install Xcode from the App Store."
  exit 1
fi

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "Installing xcodegen via Homebrew..."
  brew install xcodegen
fi

echo "==> Generating ErosSex.xcodeproj..."
xcodegen generate

echo "==> Building Release iPhoneOS app (unsigned)..."
rm -rf build dist
xcodebuild \
  -project ErosSex.xcodeproj \
  -scheme ErosSex \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  build

echo "==> Packaging Eros-Sex-unsigned.ipa..."
mkdir -p dist/Payload
cp -r build/Build/Products/Release-iphoneos/ErosSex.app dist/Payload/
rm -rf dist/Payload/ErosSex.app/_CodeSignature
(cd dist && zip -qry Eros-Sex-unsigned.ipa Payload)

echo "==> Done! Output: $(pwd)/dist/Eros-Sex-unsigned.ipa"
