#!/bin/sh
set -e

echo "CI_WORKSPACE: $CI_WORKSPACE"
cd "$CI_WORKSPACE"

git clone https://github.com/flutter/flutter.git -b stable "$HOME/flutter"
export PATH="$PATH:$HOME/flutter/bin"

flutter --version
flutter precache --ios
flutter pub get

cd ios
pod install --repo-update
