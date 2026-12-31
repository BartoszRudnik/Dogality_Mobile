#!/bin/zsh

set -e

autoload -Uz is-at-least
DOGALITY_IOS_SDK_VERSION=$(xcrun --sdk iphoneos --show-sdk-version)
if ! is-at-least 27.1 "$DOGALITY_IOS_SDK_VERSION"; then
  print -u2 "Dogality requires the iOS 27.1 SDK or later for iPhone Duo. Select Xcode 27.1 or later in the workflow."
  exit 1
fi

cd "${CI_PRIMARY_REPOSITORY_PATH:?Missing checkout path}"
python3 tool/configure.py ios
unset FIREBASE_IOS_API_KEY REVENUECAT_IOS_API_KEY

git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$HOME/flutter"

export PATH="$PATH:$HOME/flutter/bin"

flutter doctor -v
flutter config --no-analytics
flutter precache --ios

flutter pub get

dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"

cd ios
pod install
cd ..

flutter build ipa --release \
  --dart-define-from-file=.dogality/ios.json \
  --build-number="${CI_BUILD_NUMBER:?Missing Xcode Cloud build number}" \
  --obfuscate \
  --split-debug-info=$CI_PRIMARY_REPOSITORY_PATH/debug-info

mkdir -p $CI_DERIVED_DATA_PATH/debug-symbols
cp -r $CI_PRIMARY_REPOSITORY_PATH/debug-info $CI_DERIVED_DATA_PATH/debug-symbols
