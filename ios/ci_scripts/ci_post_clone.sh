#!/bin/zsh

set -e

git clone https://github.com/flutter/flutter.git --depth 1 -b stable $HOME/flutter

export PATH="$PATH:$HOME/flutter/bin"

flutter doctor -v
flutter config --no-analytics
flutter precache --ios

cd $CI_PRIMARY_REPOSITORY_PATH

flutter pub get

dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"

which flutterfire || echo "WARNING: flutterfire not in PATH"

cd ios
pod install
cd ..

