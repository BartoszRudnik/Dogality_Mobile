#!/bin/sh
set -e

echo "Start ci_post_clone"
cd "$CI_WORKSPACE/repository"

git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$HOME/flutter"
export PATH="$PATH:$HOME/flutter/bin"

flutter --version
flutter precache --ios
flutter pub get

pod install --project-directory=ios --repo-update
