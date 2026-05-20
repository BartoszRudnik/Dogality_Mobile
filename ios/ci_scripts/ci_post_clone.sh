#!/bin/zsh

set -e
set -x

rm -rf $HOME/flutter

git clone https://github.com/flutter/flutter.git \
  --branch stable \
  $HOME/flutter

export PATH="$HOME/flutter/bin:$HOME/flutter/bin/cache/dart-sdk/bin:$PATH"

flutter --version
dart --version

flutter config --no-analytics
flutter precache --ios

cd $CI_PRIMARY_REPOSITORY_PATH

flutter clean
flutter pub get

dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"

flutterfire --version

# Regenerate iOS configs
flutter build ios --config-only --no-codesign