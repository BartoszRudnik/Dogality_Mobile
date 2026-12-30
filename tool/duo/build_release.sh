#!/bin/bash
# Local archive/export only. This script never uploads or submits a build.
set -euo pipefail
cd "$(dirname "$0")/../.."
BUILD_NUMBER="${1:-2026.10.26}"
VERSION_NAME="${2:-1.17.0}"
python3 tool/configure.py ios
flutter build ios --config-only --release --no-codesign --no-pub --dart-define-from-file=.dogality/ios.json \
  --target lib/main.dart --build-number="$BUILD_NUMBER" --build-name="$VERSION_NAME"
xcodebuild -quiet -workspace ios/Runner.xcworkspace -scheme Runner \
  -configuration Release -destination 'generic/platform=iOS' \
  -archivePath build/ios/archive/Runner.xcarchive archive \
  CODE_SIGN_IDENTITY='Apple Development' FLUTTER_TARGET=lib/main.dart
codesign --verify --deep --strict \
  build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app
xcodebuild -exportArchive -archivePath build/ios/archive/Runner.xcarchive \
  -exportPath build/ios/ipa -exportOptionsPlist tool/duo/ExportOptions.plist
