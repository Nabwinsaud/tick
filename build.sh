#!/bin/bash
# Build Tick.app, install it in ~/Applications and pack Tick.zip for other Macs (Apple silicon, macOS 14+).
set -e
cd "$(dirname "$0")"
app=~/Applications/Tick.app
pkill -x Tick || true
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
swiftc -O -target arm64-apple-macos14.0 main.swift ClockView.swift -o "$app/Contents/MacOS/Tick"
cp Tick.icns "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.nabwinsaud.tick</string>
<key>CFBundleName</key><string>Tick</string>
<key>CFBundleExecutable</key><string>Tick</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>Tick</string>
<key>CFBundleShortVersionString</key><string>1.1.0</string>
<key>CFBundleVersion</key><string>3</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - "$app"
rm -f Tick.zip
ditto -c -k --keepParent "$app" Tick.zip
open "$app"
