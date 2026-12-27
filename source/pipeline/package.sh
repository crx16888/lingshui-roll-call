#!/bin/bash
set -euo pipefail
base="$(cd "$(dirname "$0")/.." && pwd)"
work="${ROLLCALL_WORK:-$base/../../work}"
mkdir -p "$work/logs" "$work/tmp"
work="$(cd "$work" && pwd)"
godot="${GODOT_BIN:-$work/tools/Godot.app/Contents/MacOS/Godot}"
app="$work/tmp/Lingshui.app"
cd "$base/game"
"$godot" --headless --path . --import > "$work/logs/import-export.log" 2>&1
"$godot" --headless --path . --export-release macOS "$app" > "$work/logs/export.log" 2>&1 || { tail -50 "$work/logs/export.log"; exit 1; }
if grep -E 'SCRIPT ERROR|^ERROR:' "$work/logs/import-export.log" "$work/logs/export.log"; then exit 1; fi
ditto "$base/licenses" "$app/Contents/Resources/Attribution"
plutil -replace CFBundleName -string '凌水·晚点名' "$app/Contents/Info.plist"
plutil -replace CFBundleDisplayName -string '凌水·晚点名' "$app/Contents/Info.plist"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --deep "$app"
du -sh "$app"
