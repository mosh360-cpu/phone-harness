#!/bin/sh
set -eu

if [ "$(uname -s)" != "Darwin" ]; then
  echo "Native iPhone setup requires macOS and Xcode." >&2
  exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "Install Xcode from the Mac App Store, then run this script again." >&2
  exit 1
fi

if ! command -v xcodegen >/dev/null 2>&1; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "Install Homebrew, then run this script again." >&2
    exit 1
  fi
  brew install xcodegen
fi

cd "$(dirname "$0")"
xcodegen generate
open PhoneHarnessNative.xcodeproj
