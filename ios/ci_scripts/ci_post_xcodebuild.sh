#!/bin/zsh

set -e

export PATH="$PATH:$HOME/flutter/bin:$HOME/.pub-cache/bin"

if [[ -n $CI_ARCHIVE_PATH ]]; then
  echo "Uploading dSYMs from $CI_ARCHIVE_PATH"
  $CI_DERIVED_DATA_PATH/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/upload-symbols \
    -gsp $CI_PRIMARY_REPOSITORY_PATH/ios/Runner/GoogleService-Info.plist \
    -p ios \
    $CI_ARCHIVE_PATH/dSYMs
fi
