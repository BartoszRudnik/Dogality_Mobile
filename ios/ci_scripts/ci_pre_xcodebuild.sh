#!/bin/zsh

set -e

export PATH="$PATH:$HOME/flutter/bin"
export PATH="$PATH:$HOME/.pub-cache/bin"

dart pub global activate flutterfire_cli
