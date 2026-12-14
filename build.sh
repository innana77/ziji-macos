#!/bin/zsh
set -eu
cd "${0:A:h}"
dest="字迹.app/Contents"
mkdir -p "$dest/MacOS"
cache="${TMPDIR:-/tmp}/ZijiBuild-$(id -u)"
mkdir -p "$cache/AppIcon.iconset" "$dest/Resources"
swiftc -module-cache-path "$cache" Icon.swift -o "$cache/Icon"
"$cache/Icon" "$cache/AppIcon.iconset" "$dest/Resources/AppIcon.icns"
swiftc -O -whole-module-optimization -module-cache-path "$cache" -target arm64-apple-macosx13.0 Stats.swift main.swift -o "$dest/MacOS/Ziji"
cp Info.plist "$dest/"
cp LICENSE "$dest/Resources/LICENSE"
codesign --force --sign - "字迹.app"
codesign --verify --strict "字迹.app"
