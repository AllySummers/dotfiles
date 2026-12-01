#!/usr/bin/env bash
#MISE description="Install the Claude Code notification sender with Claude Desktop's icon"
#MISE raw=true

set -euo pipefail

icon="/Applications/Claude.app/Contents/Resources/electron.icns"
[[ -f $icon ]] || exit 0
notifier=$(mise which terminal-notifier)
app_name="Claude Code Notifier.app"
destination="$HOME/Applications/$app_name"
bundle_id="fr.julienxx.oss.terminal-notifier.claude-code"

# Customize a copy so mise can upgrade its signed release independently.
staging=$(mktemp -d)
trap 'rm -rf "$staging"' EXIT
bundle="$staging/$app_name"
ditto "${notifier%/Contents/MacOS/*}" "$bundle"
cp "$icon" "$bundle/Contents/Resources/Terminal.icns"
plutil -replace CFBundleIdentifier -string "$bundle_id" "$bundle/Contents/Info.plist"
plutil -replace CFBundleName -string "Claude Code Notifier" "$bundle/Contents/Info.plist"
codesign --force --sign - "$bundle"
codesign --verify --strict "$bundle"

mkdir -p "$destination"
rsync -ac --delay-updates "$bundle/" "$destination/"
