#!/bin/bash
set -euo pipefail

build_platform() {
    local sdk="$1" triple="$2" sdk_path
    sdk_path="$(xcrun --sdk "$sdk" --show-sdk-path)"
    swift build --scratch-path ".build/$sdk" --triple "$triple" --sdk "$sdk_path"
}

if [[ $# == 2 ]]; then
    build_platform "$1" "$2"
elif [[ $# == 0 ]]; then
    build_platform iphoneos arm64-apple-ios16.0
    build_platform appletvos arm64-apple-tvos16.0
    build_platform watchos arm64_32-apple-watchos9.0
    build_platform xros arm64-apple-xros1.0
else
    echo "Usage: $0 [sdk target-triple]" >&2
    exit 2
fi
